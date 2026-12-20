import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'timer_model.dart';

/// Programma e annulla il promemoria di fine timer.
abstract class ReminderService {
  Future<void> schedule(String timerId, DateTime at, String title);
  Future<void> cancel(String timerId);
}

/// Dati salvati: attività, timer attivo, numero di timer completati.
class TimerSnapshot {
  const TimerSnapshot({required this.presets, this.active, this.completed = 0});

  final List<ActivityPreset> presets;
  final ActiveTimer? active;
  final int completed;
}

abstract class TimerStorage {
  Future<TimerSnapshot> load();
  Future<void> save(TimerSnapshot snapshot);
}

/// Salvataggio locale in SharedPreferences, come un unico JSON.
class SharedPrefsTimerStorage implements TimerStorage {
  static const _key = 'timer.v1';

  @override
  Future<TimerSnapshot> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const TimerSnapshot(presets: []);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final presets = (json['presets'] as List<dynamic>)
        .map((e) => ActivityPreset.fromJson(e as Map<String, dynamic>))
        .toList();
    final active = json['active'];
    return TimerSnapshot(
      presets: presets,
      active: active == null ? null : ActiveTimer.fromJson(active as Map<String, dynamic>),
      completed: json['completed'] as int? ?? 0,
    );
  }

  @override
  Future<void> save(TimerSnapshot s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'presets': s.presets.map((p) => p.toJson()).toList(),
        'active': s.active?.toJson(),
        'completed': s.completed,
      }),
    );
  }
}

/// Stato del pianificatore: attività, un solo timer attivo alla volta, promemoria.
class TimerStore extends ChangeNotifier {
  TimerStore(
    this._storage,
    this._reminders, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final TimerStorage _storage;
  final ReminderService _reminders;
  final DateTime Function() _clock;

  List<ActivityPreset> _presets = [];
  ActiveTimer? _active;
  int _completed = 0;
  int _seq = 0;

  /// Istante corrente secondo l'orologio dello store (iniettabile nei test).
  DateTime get now => _clock();

  List<ActivityPreset> get presets => List.unmodifiable(_presets);
  ActiveTimer? get active => _active;
  int get completed => _completed;

  Future<void> load() async {
    final s = await _storage.load();
    _presets = s.presets;
    _active = s.active;
    _completed = s.completed;
    final a = _active;
    if (a != null && a.running) {
      await _reminders.schedule(a.id, a.endsAt(_clock())!, a.title);
    }
    notifyListeners();
  }

  /// Aggiunge un'attività. Titolo vuoto o durata non positiva vengono ignorati.
  Future<ActivityPreset?> addPreset({required String title, required int fictionalMinutes}) async {
    final clean = title.trim();
    if (clean.isEmpty || fictionalMinutes <= 0) return null;
    final p = ActivityPreset(
      id: '${_clock().microsecondsSinceEpoch}-${_seq++}',
      title: clean,
      fictionalMinutes: fictionalMinutes,
    );
    _presets = [..._presets, p];
    await _persist();
    return p;
  }

  Future<void> removePreset(String id) async {
    _presets = _presets.where((p) => p.id != id).toList();
    await _persist();
  }

  /// Avvia un'attività. Ritorna false se c'è già un timer attivo.
  Future<bool> start(ActivityPreset preset) async {
    if (_active != null) return false;
    final now = _clock();
    final timer = ActiveTimer(
      id: '${now.microsecondsSinceEpoch}-${_seq++}',
      title: preset.title,
      fictionalDuration: preset.fictionalDuration,
      elapsedReal: Duration.zero,
      startedAt: now,
    );
    _active = timer;
    await _reminders.schedule(timer.id, timer.endsAt(now)!, timer.title);
    await _persist();
    return true;
  }

  Future<void> pause() async {
    final a = _active;
    if (a == null || !a.running) return;
    final now = _clock();
    _active = a.pause(now);
    await _reminders.cancel(a.id);
    await _persist();
  }

  Future<void> resume() async {
    final a = _active;
    if (a == null || a.running) return;
    final now = _clock();
    _active = a.resume(now);
    await _reminders.schedule(a.id, _active!.endsAt(now)!, a.title);
    await _persist();
  }

  Future<void> cancel() async {
    final a = _active;
    if (a == null) return;
    _active = null;
    await _reminders.cancel(a.id);
    await _persist();
  }

  /// Chiamato periodicamente dalla UI. Se il timer è finito, lo registra come completato.
  Future<bool> checkFinished() async {
    final a = _active;
    if (a == null || !a.isFinishedAt(_clock())) return false;
    _active = null;
    _completed++;
    await _reminders.cancel(a.id);
    await _persist();
    return true;
  }

  Future<void> _persist() async {
    await _storage.save(TimerSnapshot(presets: _presets, active: _active, completed: _completed));
    notifyListeners();
  }
}
