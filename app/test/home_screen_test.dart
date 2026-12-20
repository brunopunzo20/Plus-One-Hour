import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/calendar/event_store.dart';
import 'package:plus_one_hour/clock/clock_painter.dart';
import 'package:plus_one_hour/clock/clock_skins.dart';
import 'package:plus_one_hour/core/fictional_time.dart';
import 'package:plus_one_hour/screens/home_screen.dart';
import 'package:plus_one_hour/settings/skin_store.dart';
import 'package:plus_one_hour/timer/timer_store.dart';
import 'package:plus_one_hour/todo/todo_store.dart';
import 'package:plus_one_hour/ui/skin_scope.dart';

import 'support/memory_storage.dart';

/// Monta la home come nell'app: stile in SkinScope, ricostruito quando lo stile cambia.
Future<SkinStore> pumpHome(WidgetTester tester) async {
  final skins = SkinStore(MemorySkinStorage());
  await tester.pumpWidget(
    ListenableBuilder(
      listenable: skins,
      builder: (context, _) => SkinScope(
        skin: skins.skin,
        child: MaterialApp(
          home: HomeScreen(
            todos: TodoStore(MemoryTodoStorage()),
            events: EventStore(MemoryEventStorage()),
            timers: TimerStore(MemoryTimerStorage(), FakeReminders()),
            skins: skins,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return skins;
}

void main() {
  testWidgets('la home mostra il quadrante e la lettura digitale', (tester) async {
    await pumpHome(tester);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.textContaining('ora reale'), findsOneWidget);
    expect(find.text('PLUS ONE HOUR'), findsOneWidget);
  });

  testWidgets('il dock porta alle quattro sezioni', (tester) async {
    await pumpHome(tester);
    expect(find.byKey(const Key('open-todo')), findsOneWidget);
    expect(find.byKey(const Key('open-calendar')), findsOneWidget);
    expect(find.byKey(const Key('open-timer')), findsOneWidget);
    expect(find.byKey(const Key('open-skins')), findsOneWidget);
  });

  testWidgets('un tocco sul quadrante passa allo stile successivo', (tester) async {
    final skins = await pumpHome(tester);
    expect(skins.skin, ClockSkin.night);

    await tester.tap(find.byKey(const Key('clock-dial')));
    await tester.pump();

    expect(skins.skin, ClockSkin.paper);
    final painter = tester.widget<CustomPaint>(find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is ClockPainter,
    )).painter! as ClockPainter;
    expect(painter.palette.background, ClockPalette.of(ClockSkin.paper).background);
  });

  testWidgets('aspetto del quadrante a un\'ora fissa per ogni stile (golden)', (tester) async {
    final time = FictionalTime.fromRealDateTime(DateTime(2026, 12, 19, 23, 30));
    for (final skin in ClockSkin.values) {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: ValueKey(skin),
            child: ColoredBox(
              color: ClockPalette.of(skin).background,
              child: Center(
                child: SizedBox(
                  width: 340,
                  height: 340,
                  child: CustomPaint(
                    painter: ClockPainter(time: time, palette: ClockPalette.of(skin)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byKey(ValueKey(skin)),
        matchesGoldenFile('goldens/clock_${skin.name}.png'),
      );
    }
  });

  testWidgets('il quadrante si disegna senza errori su tutti gli stili', (tester) async {
    for (final skin in ClockSkin.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 340,
            height: 340,
            child: CustomPaint(
              painter: ClockPainter(
                time: FictionalTime.fromRealDateTime(DateTime.now()),
                palette: ClockPalette.of(skin),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
