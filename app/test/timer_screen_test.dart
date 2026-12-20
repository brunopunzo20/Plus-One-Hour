import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/timer/timer_screen.dart';
import 'package:plus_one_hour/timer/timer_store.dart';

import 'support/memory_storage.dart';

void main() {
  testWidgets('avviare un\'attività mostra 01:00:00 fittizie e poi si mette in pausa', (tester) async {
    final now = DateTime(2026, 12, 19, 10);
    final store = TimerStore(MemoryTimerStorage(), FakeReminders(), clock: () => now);
    await store.addPreset(title: 'Studio', fictionalMinutes: 60);

    await tester.pumpWidget(MaterialApp(home: TimerScreen(store: store)));
    await tester.pump();
    expect(find.byKey(const Key('active-timer')), findsNothing);

    await tester.tap(find.byWidgetPredicate(
      (w) => w is IconButton && w.key != null && w.key.toString().contains('start-'),
    ));
    await tester.pump();

    expect(find.byKey(const Key('active-timer')), findsOneWidget);
    expect(find.text('01:00:00'), findsOneWidget);
    expect(find.text('Pausa'), findsOneWidget);

    await tester.tap(find.byKey(const Key('timer-toggle')));
    await tester.pump();
    expect(find.text('Riprendi'), findsOneWidget);

    // Svuota l'albero per fermare il ticker periodico.
    await tester.pumpWidget(const SizedBox());
  });
}
