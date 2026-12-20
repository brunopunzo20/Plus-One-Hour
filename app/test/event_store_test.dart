import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/calendar/event_model.dart';
import 'package:plus_one_hour/calendar/event_store.dart';

import 'support/memory_storage.dart';

void main() {
  late MemoryEventStorage storage;
  late EventStore store;

  setUp(() {
    storage = MemoryEventStorage();
    store = EventStore(storage);
  });

  test('aggiungere un evento lo salva', () async {
    await store.add(
      title: 'Palestra',
      start: DateTime(2026, 12, 19, 10),
      duration: const Duration(hours: 1),
      colorValue: 0xFF4FD1C5,
    );
    expect(store.events.single.title, 'Palestra');
    expect(storage.saved.length, 1);
  });

  test('un titolo vuoto non crea l\'evento', () async {
    final e = await store.add(
      title: '  ',
      start: DateTime(2026, 12, 19, 10),
      duration: const Duration(hours: 1),
      colorValue: 0xFF4FD1C5,
    );
    expect(e, isNull);
    expect(store.events, isEmpty);
  });

  test('update sostituisce l\'evento con lo stesso id', () async {
    final e = (await store.add(
      title: 'Vecchio',
      start: DateTime(2026, 12, 19, 10),
      duration: const Duration(hours: 1),
      colorValue: 0xFF4FD1C5,
    ))!;
    await store.update(e.copyWith(title: 'Nuovo', recurrence: Recurrence.daily));
    expect(store.events.single.title, 'Nuovo');
    expect(store.events.single.recurrence, Recurrence.daily);
    expect(store.events.single.id, e.id);
  });

  test('remove elimina l\'evento', () async {
    final e = (await store.add(
      title: 'Da togliere',
      start: DateTime(2026, 12, 19, 10),
      duration: const Duration(hours: 1),
      colorValue: 0xFF4FD1C5,
    ))!;
    await store.remove(e.id);
    expect(store.events, isEmpty);
  });

  test('gli eventi sono ordinati per inizio', () async {
    await store.add(title: 'Dopo', start: DateTime(2026, 12, 19, 15), duration: const Duration(hours: 1), colorValue: 1);
    await store.add(title: 'Prima', start: DateTime(2026, 12, 19, 8), duration: const Duration(hours: 1), colorValue: 1);
    expect(store.events.map((e) => e.title), ['Prima', 'Dopo']);
  });
}
