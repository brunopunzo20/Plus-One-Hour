import 'package:plus_one_hour/clock/clock_skins.dart';
import 'package:plus_one_hour/settings/skin_store.dart';
import 'package:plus_one_hour/timer/timer_store.dart';
import 'package:plus_one_hour/calendar/event_model.dart';
import 'package:plus_one_hour/calendar/event_store.dart';
import 'package:plus_one_hour/todo/todo_model.dart';
import 'package:plus_one_hour/todo/todo_store.dart';

/// Archiviazione in memoria per i test.
class MemoryTodoStorage implements TodoStorage {
  List<TodoItem> saved = [];

  @override
  Future<List<TodoItem>> load() async => List.of(saved);

  @override
  Future<void> save(List<TodoItem> items) async => saved = List.of(items);
}

/// Archiviazione eventi in memoria per i test.
class MemoryEventStorage implements EventStorage {
  List<CalendarEvent> saved = [];

  @override
  Future<List<CalendarEvent>> load() async => List.of(saved);

  @override
  Future<void> save(List<CalendarEvent> events) async => saved = List.of(events);
}

/// Archiviazione del pianificatore in memoria per i test.
class MemoryTimerStorage implements TimerStorage {
  TimerSnapshot saved = const TimerSnapshot(presets: []);

  @override
  Future<TimerSnapshot> load() async => saved;

  @override
  Future<void> save(TimerSnapshot snapshot) async => saved = snapshot;
}

/// Promemoria finti: registra le chiamate senza toccare il sistema.
class FakeReminders implements ReminderService {
  final Map<String, DateTime> scheduled = {};

  @override
  Future<void> schedule(String timerId, DateTime at, String title) async =>
      scheduled[timerId] = at;

  @override
  Future<void> cancel(String timerId) async => scheduled.remove(timerId);
}

/// Archiviazione dello stile in memoria per i test.
class MemorySkinStorage implements SkinStorage {
  ClockSkin? saved;

  @override
  Future<ClockSkin?> load() async => saved;

  @override
  Future<void> save(ClockSkin skin) async => saved = skin;
}
