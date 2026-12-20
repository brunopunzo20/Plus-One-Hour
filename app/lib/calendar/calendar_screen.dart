import 'package:flutter/material.dart';

import '../clock/clock_skins.dart';
import '../ui/skin_scope.dart';
import '../core/fictional_time.dart';
import 'event_editor.dart';
import 'event_model.dart';
import 'event_store.dart';

/// Vista giornaliera a 25 ore fittizie, con striscia della settimana.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.store, this.initialDay, this.clock});

  final EventStore store;
  final DateTime? initialDay;

  /// Orologio iniettabile per i test; di default l'ora reale.
  final DateTime Function()? clock;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const double _hourHeight = 56;
  static const double _gutter = 52;
  static const List<String> _weekLetters = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
  static const List<String> _weekdays = [
    'lunedì', 'martedì', 'mercoledì', 'giovedì', 'venerdì', 'sabato', 'domenica'
  ];
  static const List<String> _months = [
    'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno', 'luglio',
    'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre'
  ];

  final _scroll = ScrollController();
  late DateTime _day;

  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _day = _dateOnly(widget.initialDay ?? _now);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final hour = FictionalTime.fromRealDateTime(_now).hour;
      final target = ((hour - 2).clamp(0, 24)) * _hourHeight;
      _scroll.jumpTo(target.toDouble());
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool get _isToday => _dateOnly(_now) == _day;

  void _shift(int days) {
    setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));
  }

  void _goToday() => setState(() => _day = _dateOnly(_now));

  Future<void> _openEditor({CalendarEvent? existing}) {
    final palette = SkinScope.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.faceCenter,
      builder: (_) => EventEditorSheet(
        store: widget.store,
        palette: palette,
        day: _day,
        existing: existing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = SkinScope.of(context);
    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        foregroundColor: palette.hand,
        title: Text('Calendario', style: TextStyle(color: palette.hand, letterSpacing: 2)),
        actions: [
          if (!_isToday)
            TextButton(
              onPressed: _goToday,
              child: Text('Oggi', style: TextStyle(color: palette.accent)),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add-event'),
        backgroundColor: palette.accent,
        foregroundColor: palette.background,
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final occurrences = occurrencesOn(widget.store.events, _day);
          return Column(
            children: [
              _buildWeekStrip(palette),
              _buildDayHeader(palette),
              Expanded(child: _buildTimeline(palette, occurrences)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWeekStrip(ClockPalette p) {
    final monday = _day.subtract(Duration(days: _day.weekday - 1));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: _DayChip(
                key: ValueKey('day-$i'),
                letter: _weekLetters[i],
                number: DateTime(monday.year, monday.month, monday.day + i).day,
                selected: _dateOnly(DateTime(monday.year, monday.month, monday.day + i)) == _day,
                isToday: _dateOnly(DateTime(monday.year, monday.month, monday.day + i)) == _dateOnly(_now),
                palette: p,
                onTap: () => setState(() {
                  _day = DateTime(monday.year, monday.month, monday.day + i);
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayHeader(ClockPalette p) {
    final label = '${_weekdays[_day.weekday - 1]} ${_day.day} ${_months[_day.month - 1]}';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            key: const Key('prev-day'),
            icon: Icon(Icons.chevron_left, color: p.subtleText),
            onPressed: () => _shift(-1),
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.hand, fontSize: 15),
            ),
          ),
          IconButton(
            key: const Key('next-day'),
            icon: Icon(Icons.chevron_right, color: p.subtleText),
            onPressed: () => _shift(1),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(ClockPalette p, List<Occurrence> occurrences) {
    final height = FictionalTime.hoursPerDay * _hourHeight;
    return SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.only(bottom: 96),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final eventWidth = width - _gutter - 12;
            return Stack(
              children: [
                for (var h = 0; h < FictionalTime.hoursPerDay; h++)
                  Positioned(
                    top: h * _hourHeight,
                    left: 0,
                    right: 0,
                    child: Row(
                      children: [
                        SizedBox(
                          width: _gutter,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 12, top: 0),
                            child: Text(
                              '$h',
                              style: TextStyle(
                                color: h == 24 ? p.accent : p.subtleText,
                                fontSize: 12,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: p.tick.withValues(alpha: 0.12),
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final o in occurrences)
                  _eventBlock(o, p, eventWidth),
                if (_isToday) _nowLine(p, width),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _eventBlock(Occurrence o, ClockPalette p, double eventWidth) {
    final fict = FictionalTime.fromRealDateTime(o.start);
    final top = fict.fictionalMicros / 3600e6 * _hourHeight;
    final fictionalDuration = o.event.duration;
    final rawHeight = fictionalDuration.inMinutes / 60 * _hourHeight;
    final height = rawHeight < 28 ? 28.0 : rawHeight;
    final color = Color(o.event.colorValue);
    final endFict = FictionalTime.fromRealDateTime(o.end);
    return Positioned(
      top: top,
      left: _gutter,
      width: eventWidth,
      height: height,
      child: GestureDetector(
        key: ValueKey('event-${o.event.id}-${o.start.millisecondsSinceEpoch}'),
        onTap: () => _openEditor(existing: o.event),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 4, 8, 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(10),
            border: Border(left: BorderSide(color: color, width: 3)),
          ),
          child: Text(
            '${o.event.title}  ${fict.format().substring(0, 5)}–${endFict.format().substring(0, 5)}'
            '${o.event.recurrence == Recurrence.none ? '' : '  ↻'}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.hand, fontSize: 13),
          ),
        ),
      ),
    );
  }

  Widget _nowLine(ClockPalette p, double width) {
    final top = FictionalTime.fromRealDateTime(_now).fictionalMicros / 3600e6 * _hourHeight;
    return Positioned(
      top: top,
      left: _gutter - 4,
      right: 0,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: p.accent),
          ),
          Expanded(child: Container(height: 1.5, color: p.accent)),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    super.key,
    required this.letter,
    required this.number,
    required this.selected,
    required this.isToday,
    required this.palette,
    required this.onTap,
  });

  final String letter;
  final int number;
  final bool selected;
  final bool isToday;
  final ClockPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? p.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isToday && !selected ? Border.all(color: p.accent) : null,
        ),
        child: Column(
          children: [
            Text(letter, style: TextStyle(color: selected ? p.background : p.subtleText, fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              '$number',
              style: TextStyle(
                color: selected ? p.background : p.hand,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
