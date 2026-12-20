import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/todo/todo_model.dart';
import 'package:plus_one_hour/todo/todo_store.dart';

import 'support/memory_storage.dart';

void main() {
  late MemoryTodoStorage storage;
  late TodoStore store;
  var tick = 0;

  setUp(() {
    storage = MemoryTodoStorage();
    tick = 0;
    store = TodoStore(
      storage,
      clock: () => DateTime(2026, 12, 19, 8, 0).add(Duration(minutes: tick++)),
    );
  });

  test('aggiungere un\'attività la rende visibile e la salva', () async {
    await store.add(title: 'Pagare la bolletta');
    expect(store.items.map((t) => t.title), ['Pagare la bolletta']);
    expect(storage.saved.length, 1);
  });

  test('un titolo vuoto o di soli spazi viene ignorato', () async {
    await store.add(title: '   ');
    expect(store.items, isEmpty);
    expect(storage.saved, isEmpty);
  });

  test('il titolo viene ripulito dagli spazi ai bordi', () async {
    await store.add(title: '  Chiamare Anna  ');
    expect(store.items.single.title, 'Chiamare Anna');
  });

  test('toggle segna come fatta e poi di nuovo da fare', () async {
    await store.add(title: 'Studiare');
    final id = store.items.single.id;
    await store.toggle(id);
    expect(store.items.single.done, isTrue);
    await store.toggle(id);
    expect(store.items.single.done, isFalse);
  });

  test('remove elimina l\'attività', () async {
    await store.add(title: 'A');
    await store.add(title: 'B');
    await store.remove(store.items.first.id);
    expect(store.items.map((t) => t.title), ['B']);
  });

  test('le attività da fare vengono prima di quelle completate', () async {
    await store.add(title: 'Finita');
    await store.add(title: 'Da fare');
    await store.toggle(store.items.firstWhere((t) => t.title == 'Finita').id);
    expect(store.items.map((t) => t.title), ['Da fare', 'Finita']);
  });

  test('a parità di stato, le scadenze prime, poi quelle senza scadenza', () async {
    await store.add(title: 'Senza scadenza');
    await store.add(
      title: 'Tardi',
      dueAt: DateTime(2026, 12, 19, 20, 0),
    );
    await store.add(
      title: 'Presto',
      dueAt: DateTime(2026, 12, 19, 9, 0),
    );
    expect(
      store.items.map((t) => t.title),
      ['Presto', 'Tardi', 'Senza scadenza'],
    );
  });

  test('a parità di scadenza, la priorità alta viene prima', () async {
    final due = DateTime(2026, 12, 19, 10, 0);
    await store.add(title: 'Bassa', priority: Priority.low, dueAt: due);
    await store.add(title: 'Alta', priority: Priority.high, dueAt: due);
    expect(store.items.map((t) => t.title), ['Alta', 'Bassa']);
  });

  test('load ricarica le attività salvate', () async {
    await store.add(title: 'Persistente');
    final reloaded = TodoStore(storage);
    await reloaded.load();
    expect(reloaded.items.single.title, 'Persistente');
  });

  test('il JSON di un\'attività fa il giro completo', () {
    final t = TodoItem(
      id: 'x',
      title: 'Test',
      priority: Priority.high,
      createdAt: DateTime.utc(2026, 12, 19, 8),
      dueAt: DateTime.utc(2026, 12, 19, 14, 30),
      done: true,
    );
    final back = TodoItem.fromJson(t.toJson());
    expect(back.title, t.title);
    expect(back.priority, t.priority);
    expect(back.dueAt, t.dueAt);
    expect(back.done, t.done);
  });
}
