import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'event_model.dart';

/// Persistenza degli eventi. Interfaccia separata per poterla sostituire nei test.
abstract class EventStorage {
  Future<List<CalendarEvent>> load();
  Future<void> save(List<CalendarEvent> events);
}

/// Salvataggio locale in SharedPreferences, come lista JSON.
class SharedPrefsEventStorage implements EventStorage {
  static const _key = 'events.v1';

  @override
  Future<List<CalendarEvent>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<CalendarEvent> events) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(events.map((e) => e.toJson()).toList()),
    );
  }
}

/// Stato del calendario. Gli eventi sono mantenuti ordinati per inizio della prima occorrenza.
class EventStore extends ChangeNotifier {
  EventStore(this._storage, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final EventStorage _storage;
  final DateTime Function() _clock;
  List<CalendarEvent> _events = [];
  int _seq = 0;

  List<CalendarEvent> get events {
    final copy = [..._events]..sort((a, b) => a.start.compareTo(b.start));
    return List.unmodifiable(copy);
  }

  Future<void> load() async {
    _events = await _storage.load();
    notifyListeners();
  }

  /// Crea un evento. Il titolo viene ripulito; un titolo vuoto viene ignorato.
  Future<CalendarEvent?> add({
    required String title,
    required DateTime start,
    required Duration duration,
    required int colorValue,
    Recurrence recurrence = Recurrence.none,
  }) async {
    final clean = title.trim();
    if (clean.isEmpty) return null;
    final now = _clock();
    final event = CalendarEvent(
      id: '${now.microsecondsSinceEpoch}-${_seq++}',
      title: clean,
      start: start,
      duration: duration,
      colorValue: colorValue,
      recurrence: recurrence,
    );
    _events = [..._events, event];
    await _persist();
    return event;
  }

  /// Sostituisce l'evento con lo stesso id.
  Future<void> update(CalendarEvent event) async {
    _events = [
      for (final e in _events)
        if (e.id == event.id) event else e,
    ];
    await _persist();
  }

  Future<void> remove(String id) async {
    _events = _events.where((e) => e.id != id).toList();
    await _persist();
  }

  Future<void> _persist() async {
    await _storage.save(_events);
    notifyListeners();
  }
}
