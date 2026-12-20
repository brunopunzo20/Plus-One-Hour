import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/calendar/calendar_screen.dart';
import 'package:plus_one_hour/calendar/event_store.dart';

import 'support/memory_storage.dart';

void main() {
  testWidgets('si crea un evento ricorrente e lo si vede il giorno dopo', (tester) async {
    final store = EventStore(MemoryEventStorage());
    await tester.pumpWidget(MaterialApp(
      home: CalendarScreen(
        store: store,
        initialDay: DateTime(2026, 12, 19),
        clock: () => DateTime(2026, 12, 19, 8),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-event')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('event-title')), 'Yoga');
    await tester.tap(find.text('Ogni giorno'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event-save')));
    await tester.pumpAndSettle();

    expect(store.events.single.title, 'Yoga');
    expect(find.textContaining('Yoga'), findsOneWidget);

    await tester.tap(find.byKey(const Key('next-day')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yoga'), findsOneWidget);
  });

  testWidgets('un evento singolo non compare il giorno dopo', (tester) async {
    final store = EventStore(MemoryEventStorage());
    await store.add(
      title: 'Dentista',
      start: DateTime(2026, 12, 19, 10),
      duration: const Duration(hours: 1),
      colorValue: 0xFFFFB547,
    );
    await tester.pumpWidget(MaterialApp(
      home: CalendarScreen(
        store: store,
        initialDay: DateTime(2026, 12, 19),
        clock: () => DateTime(2026, 12, 19, 8),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dentista'), findsOneWidget);

    await tester.tap(find.byKey(const Key('next-day')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dentista'), findsNothing);
  });
}
