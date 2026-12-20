import 'dart:async' as async;

import 'package:flutter/material.dart';

import '../clock/clock_skins.dart';
import '../ui/skin_scope.dart';
import 'timer_model.dart';
import 'timer_store.dart';

/// Durate fittizie proposte per una nuova attività, in minuti.
const List<int> presetMinuteChoices = [15, 30, 45, 60, 90, 120];

/// Pianificatore: attività con durata fittizia e un timer alla volta.
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key, required this.store});

  final TimerStore store;

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  async.Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = async.Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _onTick() async {
    if (!mounted) return;
    final finished = await widget.store.checkFinished();
    if (!mounted) return;
    if (finished) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Attività completata')),
      );
    }
    setState(() {});
  }

  static String _hms(Duration d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  static String _realClock(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.hour)}:${two(d.minute)}';
  }

  static String _minutesLabel(int m) {
    if (m < 60) return '$m min';
    final h = m ~/ 60, rest = m % 60;
    return rest == 0 ? '$h h' : '$h h $rest min';
  }

  Future<void> _start(ActivityPreset p) async {
    final ok = await widget.store.start(p);
    if (!ok && mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('C\'è già un timer in corso')),
      );
    }
  }

  Future<void> _openAddSheet() {
    final palette = SkinScope.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.faceCenter,
      builder: (_) => _AddPresetSheet(store: widget.store, palette: palette),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = SkinScope.of(context);
    final store = widget.store;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        foregroundColor: p.hand,
        title: Text('Pianificatore', style: TextStyle(color: p.hand, letterSpacing: 2)),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add-preset'),
        backgroundColor: p.accent,
        foregroundColor: p.background,
        onPressed: _openAddSheet,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final now = store.now;
          final active = store.active;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (active != null) _activeCard(active, now, p) else _idleHint(p),
              const SizedBox(height: 24),
              Text(
                'ATTIVITÀ',
                style: TextStyle(color: p.subtleText, fontSize: 11, letterSpacing: 3),
              ),
              const SizedBox(height: 8),
              if (store.presets.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Nessuna attività. Tocca + per aggiungerne una.',
                    style: TextStyle(color: p.subtleText),
                  ),
                ),
              for (final preset in store.presets)
                _presetTile(preset, p, canStart: active == null),
              const SizedBox(height: 12),
              Text(
                'Un\'ora fittizia dura 57 min 36 s reali: le attività finiscono prima.',
                style: TextStyle(color: p.subtleText, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _idleHint(ClockPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        'Nessun timer in corso.\nAvvia un\'attività dalla lista.',
        textAlign: TextAlign.center,
        style: TextStyle(color: p.subtleText, height: 1.5),
      ),
    );
  }

  Widget _activeCard(ActiveTimer a, DateTime now, ClockPalette p) {
    final remainingFict = a.remainingFictionalAt(now);
    final remainingReal = a.remainingRealAt(now);
    final endsAt = a.endsAt(now);
    final elapsedFraction = a.realDuration.inMicroseconds == 0
        ? 1.0
        : (a.elapsedAt(now).inMicroseconds / a.realDuration.inMicroseconds).clamp(0.0, 1.0);
    return Container(
      key: const Key('active-timer'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.faceCenter,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(a.title, style: TextStyle(color: p.hand, fontSize: 18)),
          const SizedBox(height: 12),
          Text(
            _hms(remainingFict),
            key: const Key('remaining-fictional'),
            style: TextStyle(
              color: p.hand,
              fontSize: 48,
              fontWeight: FontWeight.w200,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text('tempo fittizio rimasto', style: TextStyle(color: p.subtleText, fontSize: 12)),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: elapsedFraction,
            color: p.accent,
            backgroundColor: p.hand.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 10),
          Text(
            a.running
                ? 'reali rimasti ${_hms(remainingReal)} · fine alle ${endsAt == null ? '--:--' : _realClock(endsAt)}'
                : 'in pausa · reali rimasti ${_hms(remainingReal)}',
            style: TextStyle(color: p.subtleText, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const Key('timer-toggle'),
                  style: FilledButton.styleFrom(
                    backgroundColor: p.accent,
                    foregroundColor: p.background,
                  ),
                  onPressed: () =>
                      a.running ? widget.store.pause() : widget.store.resume(),
                  child: Text(a.running ? 'Pausa' : 'Riprendi'),
                ),
              ),
              const SizedBox(width: 12),
              TextButton(
                key: const Key('timer-cancel'),
                onPressed: () => widget.store.cancel(),
                child: Text('Annulla', style: TextStyle(color: p.subtleText)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _presetTile(ActivityPreset preset, ClockPalette p, {required bool canStart}) {
    final realLabel = _hms(preset.realDuration);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: p.faceCenter,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 16, right: 4),
          title: Text(preset.title, style: TextStyle(color: p.hand)),
          subtitle: Text(
            '${_minutesLabel(preset.fictionalMinutes)} fittizi · $realLabel reali',
            style: TextStyle(color: p.subtleText, fontSize: 12),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: Key('start-${preset.id}'),
                icon: Icon(Icons.play_arrow_rounded, color: canStart ? p.accent : p.subtleText),
                onPressed: canStart ? () => _start(preset) : null,
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: p.subtleText),
                onPressed: () => widget.store.removePreset(preset.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddPresetSheet extends StatefulWidget {
  const _AddPresetSheet({required this.store, required this.palette});

  final TimerStore store;
  final ClockPalette palette;

  @override
  State<_AddPresetSheet> createState() => _AddPresetSheetState();
}

class _AddPresetSheetState extends State<_AddPresetSheet> {
  final _title = TextEditingController();
  int _minutes = 60;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await widget.store.addPreset(
      title: _title.text,
      fictionalMinutes: _minutes,
    );
    if (saved != null && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('preset-title'),
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(color: p.hand),
            decoration: InputDecoration(
              hintText: 'Nome dell\'attività',
              hintStyle: TextStyle(color: p.subtleText),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.subtleText)),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          Text('Durata fittizia', style: TextStyle(color: p.subtleText, fontSize: 12)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final m in presetMinuteChoices)
                ChoiceChip(
                  key: Key('preset-minutes-$m'),
                  label: Text(_TimerScreenState._minutesLabel(m)),
                  selected: _minutes == m,
                  selectedColor: p.accent,
                  labelStyle: TextStyle(color: _minutes == m ? p.background : p.hand),
                  onSelected: (_) => setState(() => _minutes = m),
                ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('preset-save'),
            style: FilledButton.styleFrom(backgroundColor: p.accent, foregroundColor: p.background),
            onPressed: _save,
            child: const Text('Aggiungi attività'),
          ),
        ],
      ),
    );
  }
}
