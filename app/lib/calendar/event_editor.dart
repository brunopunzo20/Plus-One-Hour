import 'package:flutter/material.dart';

import '../clock/clock_skins.dart';
import '../core/fictional_time.dart';
import '../ui/number_stepper.dart';
import 'event_model.dart';
import 'event_store.dart';

/// Colori selezionabili per gli eventi.
const List<int> eventColorChoices = [
  0xFFFFB547, // ambra
  0xFFFF6B3D, // braci
  0xFF4FD1C5, // acqua
  0xFF9F7AEA, // glicine
];

/// Durate fittizie selezionabili, in minuti.
const List<int> durationChoices = [15, 30, 45, 60, 90, 120, 180];

/// Foglio per creare o modificare un evento. Ore e durate sono fittizie.
/// Modificare un evento ricorrente cambia tutta la serie.
class EventEditorSheet extends StatefulWidget {
  const EventEditorSheet({
    super.key,
    required this.store,
    required this.palette,
    required this.day,
    this.existing,
  });

  final EventStore store;
  final ClockPalette palette;

  /// Giorno selezionato nel calendario (usato per un nuovo evento).
  final DateTime day;

  /// Evento da modificare, o null per crearne uno nuovo.
  final CalendarEvent? existing;

  @override
  State<EventEditorSheet> createState() => _EventEditorSheetState();
}

class _EventEditorSheetState extends State<EventEditorSheet> {
  late final TextEditingController _title;
  late int _hour;
  late int _minute;
  late int _durationMinutes;
  late Recurrence _recurrence;
  late int _color;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    final fict = FictionalTime.fromRealDateTime(e?.start ?? DateTime.now());
    _hour = e == null ? 9 : fict.hour;
    _minute = e == null ? 0 : (fict.minute ~/ 5) * 5;
    _durationMinutes = e == null
        ? 60
        : _nearestDuration(e.duration.inMinutes);
    _recurrence = e?.recurrence ?? Recurrence.none;
    _color = e?.colorValue ?? eventColorChoices.first;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  static int _nearestDuration(int minutes) {
    var best = durationChoices.first;
    for (final d in durationChoices) {
      if ((d - minutes).abs() < (best - minutes).abs()) best = d;
    }
    return best;
  }

  /// Istante reale di inizio: per una modifica resta nel giorno originale, per una nuova nel giorno scelto.
  DateTime _startInstant() {
    final day = widget.existing?.start ?? widget.day;
    return FictionalTime.realInstantOnDay(
      day,
      FictionalTime.fromHourMinute(_hour, _minute),
    );
  }

  Future<void> _save() async {
    final e = widget.existing;
    final duration = Duration(minutes: _durationMinutes);
    if (e == null) {
      await widget.store.add(
        title: _title.text,
        start: _startInstant(),
        duration: duration,
        colorValue: _color,
        recurrence: _recurrence,
      );
    } else {
      final clean = _title.text.trim();
      if (clean.isEmpty) return;
      await widget.store.update(
        e.copyWith(
          title: clean,
          start: _startInstant(),
          duration: duration,
          colorValue: _color,
          recurrence: _recurrence,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final e = widget.existing;
    if (e == null) return;
    await widget.store.remove(e.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final isEdit = widget.existing != null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('event-title'),
            controller: _title,
            autofocus: !isEdit,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(color: p.hand),
            decoration: InputDecoration(
              hintText: 'Titolo dell\'evento',
              hintStyle: TextStyle(color: p.subtleText),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: p.subtleText),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Inizio (ore fittizie)', style: TextStyle(color: p.subtleText, fontSize: 12)),
          Row(
            children: [
              NumberStepper(
                label: 'ore',
                value: _hour,
                max: FictionalTime.hoursPerDay - 1,
                step: 1,
                color: p.hand,
                onChanged: (v) => setState(() => _hour = v),
              ),
              const SizedBox(width: 12),
              NumberStepper(
                label: 'minuti',
                value: _minute,
                max: 55,
                step: 5,
                color: p.hand,
                onChanged: (v) => setState(() => _minute = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Durata (fittizia)', style: TextStyle(color: p.subtleText, fontSize: 12)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final d in durationChoices)
                ChoiceChip(
                  key: Key('duration-$d'),
                  label: Text(_durationLabel(d)),
                  selected: _durationMinutes == d,
                  selectedColor: p.accent,
                  labelStyle: TextStyle(
                    color: _durationMinutes == d ? p.background : p.hand,
                  ),
                  onSelected: (_) => setState(() => _durationMinutes = d),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<Recurrence>(
            segments: const [
              ButtonSegment(value: Recurrence.none, label: Text('Una volta')),
              ButtonSegment(value: Recurrence.daily, label: Text('Ogni giorno')),
              ButtonSegment(value: Recurrence.weekly, label: Text('Ogni settimana')),
            ],
            selected: {_recurrence},
            onSelectionChanged: (s) => setState(() => _recurrence = s.first),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final c in eventColorChoices)
                GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    key: Key('color-$c'),
                    margin: const EdgeInsets.only(right: 12),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(c),
                      border: _color == c
                          ? Border.all(color: p.hand, width: 2.5)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('event-save'),
            style: FilledButton.styleFrom(
              backgroundColor: p.accent,
              foregroundColor: p.background,
            ),
            onPressed: _save,
            child: Text(isEdit ? 'Salva modifiche' : 'Aggiungi evento'),
          ),
          if (isEdit)
            TextButton(
              key: const Key('event-delete'),
              onPressed: _delete,
              child: Text('Elimina', style: TextStyle(color: p.accent)),
            ),
        ],
      ),
    );
  }

  static String _durationLabel(int minutes) {
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h h' : '$h h $m min';
  }
}
