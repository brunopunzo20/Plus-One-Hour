import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'timer_store.dart';

/// Promemoria di fine timer tramite notifiche locali di sistema.
/// Non richiede connessione. Va inizializzato una volta all'avvio con [init].
class LocalReminderService implements ReminderService {
  LocalReminderService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'timer_end';
  static const _channelName = 'Fine timer';

  Future<void> init() async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: false,
          requestSoundPermission: true,
        ),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Id numerico stabile per una notifica, derivato dall'id del timer.
  /// Non usa hashCode: quello di Dart non è garantito uguale tra avvii diversi.
  static int notificationId(String timerId) {
    var h = 0x811c9dc5;
    for (final unit in timerId.codeUnits) {
      h = ((h ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return h;
  }

  @override
  Future<void> schedule(String timerId, DateTime at, String title) async {
    // Usare UTC mantiene lo stesso istante assoluto senza dipendere dal fuso locale.
    final when = tz.TZDateTime.from(at, tz.getLocation('UTC'));
    await _plugin.zonedSchedule(
      id: notificationId(timerId),
      title: 'Plus One Hour',
      body: 'Hai completato: $title',
      scheduledDate: when,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(String timerId) =>
      _plugin.cancel(id: notificationId(timerId));
}
