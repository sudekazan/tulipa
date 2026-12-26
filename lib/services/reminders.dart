import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The words of the reminder, in the player's language.
typedef ReminderText = ({String title, String body, String channel});

/// One notification a day at most, only when the player switched it on.
abstract class Reminders {
  /// Asks for permission. False when the player said no.
  Future<bool> askPermission();

  /// Plans the coming week again. Leaves today out when [skipToday] is set.
  Future<void> schedule(ReminderText text, {required bool skipToday});

  Future<void> cancel();
}

/// When reminders come: 19:00 on each of the next [reminderDays] days.
///
/// A week is planned at a time, so someone who stops playing is left alone.
const reminderHour = 19;
const reminderDays = 7;

List<DateTime> reminderTimes(DateTime now, {required bool skipToday}) => [
  for (var i = 0; i < reminderDays; i++)
    if (DateTime(now.year, now.month, now.day + i, reminderHour) case final time
        when time.isAfter(now) && !(i == 0 && skipToday))
      time,
];

class DeviceReminders implements Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _ready = _init();

  Future<void> _init() async {
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (error) {
      debugPrint('Unknown time zone: $error');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked when the player turns the reminder on.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<bool> askPermission() async {
    await _ready;
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> schedule(ReminderText text, {required bool skipToday}) async {
    await cancel();
    final times = reminderTimes(DateTime.now(), skipToday: skipToday);
    for (final (id, time) in times.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: text.title,
        body: text.body,
        scheduledDate: tz.TZDateTime(
          tz.local,
          time.year,
          time.month,
          time.day,
          time.hour,
        ),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails('daily', text.channel),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> cancel() async {
    await _ready;
    await _plugin.cancelAll();
  }
}
