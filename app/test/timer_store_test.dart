import 'package:flutter_test/flutter_test.dart';
import 'package:plus_one_hour/timer/timer_model.dart';
import 'package:plus_one_hour/timer/timer_store.dart';

import 'support/memory_storage.dart';

void main() {
  late MemoryTimerStorage storage;
  late FakeReminders reminders;
  late TimerStore store;
  late DateTime now;
  const hourPreset = ActivityPreset(id: 'h', title: 'Studio', fictionalMinutes: 60);

  setUp(() {
    storage = MemoryTimerStorage();
    reminders = FakeReminders();
    now = DateTime(2026, 12, 19, 10);
    store = TimerStore(storage, reminders, clock: () => now);
  });

  test('avviare un\'attività programma il promemoria alla fine reale', () async {
    expect(await store.start(hourPreset), isTrue);
    final id = store.active!.id;
    expect(reminders.scheduled[id], now.add(const Duration(minutes: 57, seconds: 36)));
  });

  test('non si avvia un secondo timer mentre ce n\'è uno', () async {
    await store.start(hourPreset);
    expect(await store.start(hourPreset), isFalse);
  });

  test('pausa annulla il promemoria, ripresa lo riprogramma', () async {
    await store.start(hourPreset);
    final id = store.active!.id;
    now = now.add(const Duration(minutes: 10));
    await store.pause();
    expect(reminders.scheduled.containsKey(id), isFalse);
    now = now.add(const Duration(minutes: 30));
    await store.resume();
    expect(reminders.scheduled[id], now.add(const Duration(minutes: 47, seconds: 36)));
  });

  test('annullare rimuove il timer e il promemoria', () async {
    await store.start(hourPreset);
    await store.cancel();
    expect(store.active, isNull);
    expect(reminders.scheduled, isEmpty);
  });

  test('checkFinished registra il completamento alla fine reale', () async {
    await store.start(hourPreset);
    now = now.add(const Duration(minutes: 57));
    expect(await store.checkFinished(), isFalse);
    now = now.add(const Duration(minutes: 36));
    expect(await store.checkFinished(), isTrue);
    expect(store.active, isNull);
    expect(store.completed, 1);
  });

  test('le attività si aggiungono, si rifiutano se vuote e si eliminano', () async {
    expect(await store.addPreset(title: '  ', fictionalMinutes: 30), isNull);
    expect(await store.addPreset(title: 'Corsa', fictionalMinutes: 0), isNull);
    final p = await store.addPreset(title: 'Corsa', fictionalMinutes: 30);
    expect(store.presets.single.title, 'Corsa');
    await store.removePreset(p!.id);
    expect(store.presets, isEmpty);
  });

  test('stato salvato e ricaricato, con promemoria riprogrammato', () async {
    await store.addPreset(title: 'Lettura', fictionalMinutes: 60);
    await store.start(hourPreset);
    final id = store.active!.id;

    final fresh = FakeReminders();
    final reloaded = TimerStore(storage, fresh, clock: () => now);
    await reloaded.load();
    expect(reloaded.presets.length, 1);
    expect(reloaded.active?.id, id);
    expect(fresh.scheduled.containsKey(id), isTrue);
  });
}
