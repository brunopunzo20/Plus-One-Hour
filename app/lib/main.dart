import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'calendar/event_store.dart';
import 'settings/skin_store.dart';
import 'ui/skin_scope.dart';
import 'timer/local_reminder_service.dart';
import 'timer/timer_store.dart';
import 'todo/todo_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final todos = TodoStore(SharedPrefsTodoStorage());
  await todos.load();
  final events = EventStore(SharedPrefsEventStorage());
  await events.load();
  final reminders = LocalReminderService();
  await reminders.init();
  final timers = TimerStore(SharedPrefsTimerStorage(), reminders);
  await timers.load();
  final skins = SkinStore(SharedPrefsSkinStorage());
  await skins.load();
  runApp(PlusOneHourApp(todos: todos, events: events, timers: timers, skins: skins));
}

class PlusOneHourApp extends StatelessWidget {
  const PlusOneHourApp({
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
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: skins,
      builder: (context, _) => SkinScope(
        skin: skins.skin,
        child: MaterialApp(
          title: 'Plus One Hour',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
          home: HomeScreen(
            todos: todos,
            events: events,
            timers: timers,
            skins: skins,
          ),
        ),
      ),
    );
  }
}
