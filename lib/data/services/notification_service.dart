import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:momentum/domain/reminders.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Schedules local notifications.
abstract interface class NotificationService {
  Future<void> init();

  /// Replaces every pending notification with [reminders].
  Future<void> replaceAll(List<Reminder> reminders);
}

/// Used in tests and on platforms without notifications.
class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> init() async {}

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {}
}

class LocalNotificationService implements NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Lembretes',
      channelDescription: 'Lembretes de hábitos, tarefas e resumo semanal',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_notification',
    ),
    iOS: DarwinNotificationDetails(),
  );

  @override
  Future<void> init() async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      debugPrint('Momentum: timezone fallback to UTC ($e)');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    await init();
    await _plugin.cancelAllPendingNotifications();
    final now = tz.TZDateTime.now(tz.local);
    var id = 0;
    for (final r in reminders) {
      id++;
      final weekly = r.weekday != null;
      final when = weekly
          ? _nextWeekly(now, r.weekday!, r.minutes!)
          : tz.TZDateTime.from(r.at!, tz.local);
      if (!weekly && !when.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: when,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: r.title,
        body: r.body,
        payload: r.key,
        matchDateTimeComponents: weekly
            ? DateTimeComponents.dayOfWeekAndTime
            : null,
      );
    }
  }

  static tz.TZDateTime _nextWeekly(tz.TZDateTime now, int weekday, int min) {
    var d = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      min ~/ 60,
      min % 60,
    );
    while (d.weekday != weekday || !d.isAfter(now)) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }
}
