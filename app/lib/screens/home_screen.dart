import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../calendar/calendar_screen.dart';
import '../calendar/event_store.dart';
import '../clock/clock_painter.dart';
import '../clock/clock_skins.dart';
import '../core/fictional_time.dart';
import '../settings/skin_store.dart';
import '../settings/skins_screen.dart';
import '../timer/timer_screen.dart';
import '../timer/timer_store.dart';
import '../todo/todo_screen.dart';
import '../todo/todo_store.dart';
import '../ui/skin_scope.dart';

/// Home: l'orologio a 25 ore è il protagonista. Un tocco sul quadrante cambia stile.
/// In basso, un dock minimale porta alle altre sezioni.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.todos,
    required this.events,
    required this.timers,
    required this.skins,
  });

  final TodoStore todos;
  final EventStore events;
  final TimerStore timers;
  final SkinStore skins;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      setState(() => _now = DateTime.now());
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final palette = SkinScope.of(context);
    final fictional = FictionalTime.fromRealDateTime(_now);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            Text(
              'PLUS ONE HOUR',
              style: TextStyle(
                color: palette.subtleText,
                fontSize: 11,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _dateLabel(_now),
              style: TextStyle(color: palette.subtleText, fontSize: 13),
            ),
            Expanded(
              child: Center(
                child: GestureDetector(
                  key: const Key('clock-dial'),
                  onTap: () => widget.skins.next(),
                  behavior: HitTestBehavior.opaque,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: CustomPaint(
                        painter: ClockPainter(time: fictional, palette: palette),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Text(
              fictional.format(),
              style: TextStyle(
                color: palette.hand,
                fontSize: 44,
                fontWeight: FontWeight.w200,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'ora reale ${_realLabel(_now)}',
              style: TextStyle(
                color: palette.subtleText,
                fontSize: 13,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 16),
            if (fictional.isPlusOneHour)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.accent.withValues(alpha: 0.5)),
                ),
                child: Text(
                  'ULTIMA ORA · +1',
                  style: TextStyle(
                    color: palette.accent,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
              )
            else
              const SizedBox(height: 26),
            const SizedBox(height: 24),
            _Dock(
              palette: palette,
              items: [
                _DockItem('open-todo', Icons.checklist_rounded, 'To-do',
                    () => _open(TodoScreen(store: widget.todos))),
                _DockItem('open-calendar', Icons.calendar_month_outlined, 'Calendario',
                    () => _open(CalendarScreen(store: widget.events))),
                _DockItem('open-timer', Icons.timer_outlined, 'Pianificatore',
                    () => _open(TimerScreen(store: widget.timers))),
                _DockItem('open-skins', Icons.palette_outlined, 'Stili',
                    () => _open(SkinsScreen(store: widget.skins))),
              ],
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  static const _weekdays = [
    'lunedì', 'martedì', 'mercoledì', 'giovedì', 'venerdì', 'sabato', 'domenica'
  ];
  static const _months = [
    'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno', 'luglio',
    'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre'
  ];

  static String _dateLabel(DateTime d) =>
      '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

  static String _realLabel(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
  }
}

class _DockItem {
  const _DockItem(this.keyName, this.icon, this.label, this.onTap);

  final String keyName;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _Dock extends StatelessWidget {
  const _Dock({required this.palette, required this.items});

  final ClockPalette palette;
  final List<_DockItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: palette.faceCenter.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.hand.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            IconButton(
              key: Key(item.keyName),
              tooltip: item.label,
              icon: Icon(item.icon, color: palette.hand.withValues(alpha: 0.8)),
              onPressed: item.onTap,
            ),
        ],
      ),
    );
  }
}
