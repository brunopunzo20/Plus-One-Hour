import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/todo/todo_screen.dart';
import 'package:plus_one_hour/todo/todo_store.dart';

import 'support/memory_storage.dart';

void main() {
  testWidgets('si aggiunge un\'attività dal foglio e la si completa', (tester) async {
    final store = TodoStore(MemoryTodoStorage());
    await tester.pumpWidget(MaterialApp(home: TodoScreen(store: store)));
    await tester.pump();

    expect(find.textContaining('Nessuna attività'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-todo')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('todo-title')), 'Comprare il pane');
    await tester.tap(find.byKey(const Key('todo-save')));
    await tester.pumpAndSettle();

    expect(find.text('Comprare il pane'), findsOneWidget);
    expect(find.textContaining('Nessuna attività'), findsNothing);

    await tester.tap(find.text('Comprare il pane'));
    await tester.pumpAndSettle();
    expect(store.items.single.done, isTrue);
  });

  testWidgets('con una scadenza l\'attività mostra l\'ora fittizia', (tester) async {
    final store = TodoStore(MemoryTodoStorage());
    await tester.pumpWidget(MaterialApp(home: TodoScreen(store: store)));
    await tester.pump();

    await tester.tap(find.byKey(const Key('add-todo')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('todo-title')), 'Riunione');
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('todo-save')));
    await tester.pumpAndSettle();

    expect(find.textContaining('entro '), findsOneWidget);
  });
}
