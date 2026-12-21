import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:game_core/game_core.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

final class FlutterReminderDriver implements ReminderDriver {
  FlutterReminderDriver({this.icon = 'ic_gamecore_notification'});
  final String icon;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initialization;

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _initialize() async {
    if (!_supported) return;
    _initialization ??= () async {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: InitializationSettings(
          android: AndroidInitializationSettings(icon),
        ),
      );
    }();
    await _initialization!;
  }

  @override
  Future<bool> hasPermission() async {
    if (!_supported) return false;
    await _initialize();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    await _initialize();
    return (await _android?.requestNotificationsPermission()) ??
        await hasPermission();
  }

  @override
  Future<void> scheduleDaily(
    int id,
    ReminderTime time,
    String title,
    String body,
  ) async {
    if (!_supported)
      throw UnsupportedError('Android notifications are unavailable');
    await _initialize();
    final zone = tz.getLocation(
      (await FlutterTimezone.getLocalTimezone()).identifier,
    );
    final now = tz.TZDateTime.now(zone);
    var next = tz.TZDateTime(
      zone,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!next.isAfter(now)) {
      next = tz.TZDateTime(
        zone,
        now.year,
        now.month,
        now.day + 1,
        time.hour,
        time.minute,
      );
    }
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: next,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'gamecore_daily',
          'Игровые напоминания',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (!_supported) return;
    await _initialize();
    await _plugin.cancel(id: id);
  }
}
