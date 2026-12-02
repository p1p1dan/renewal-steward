import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/dates.dart';
import '../core/enums.dart';
import '../core/expiry.dart';
import 'settings.dart';

class NotificationService {
  NotificationService();

  final _plugin = FlutterLocalNotificationsPlugin();
  var _ready = false;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.linux);

  Future<void> init() async {
    if (!isSupported) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (e) {
        debugPrint('时区初始化失败，改用 UTC：$e');
        tz.setLocalLocation(tz.UTC);
      }

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const linux = LinuxInitializationSettings(defaultActionName: '打开');
      const settings = InitializationSettings(android: android, linux: linux);
      await _plugin.initialize(settings: settings);

      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission();
      _ready = true;
    } catch (e, st) {
      debugPrint('通知服务初始化失败：$e\n$st');
      _ready = false;
    }
  }

  Future<void> sync(List<UpcomingItem> upcoming, AppSettings settings) async {
    if (!_ready || !isSupported) return;
    try {
      await _plugin.cancelAll();
      if (!settings.notificationsEnabled) return;

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'renewals',
          '续费提醒',
          channelDescription: '域名、服务器、静态 IP、Claude Team 等即将到期提醒',
          importance: Importance.high,
          priority: Priority.high,
        ),
        linux: LinuxNotificationDetails(),
      );

      var id = 1;
      final now = tz.TZDateTime.now(tz.local);
      for (final item in upcoming) {
        final expiry = item.expiry;
        if (expiry == null) continue;
        if (item.level == ExpiryLevel.expired) continue;
        for (final daysBefore in settings.reminderDays) {
          final fireDate = DateTime(
            expiry.year,
            expiry.month,
            expiry.day,
          ).subtract(Duration(days: daysBefore));
          var fire = tz.TZDateTime(
            tz.local,
            fireDate.year,
            fireDate.month,
            fireDate.day,
            9,
          );
          if (!fire.isAfter(now)) continue;
          final when = daysBefore == 0
              ? '今天到期'
              : daysBefore == 1
              ? '明天到期'
              : '$daysBefore 天后到期';
          await _plugin.zonedSchedule(
            id: id++,
            title: '续费提醒 · ${item.type.label}',
            body: '${item.title} $when（${formatIso(expiry)}）',
            scheduledDate: fire,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
          if (id > 64) return; // keep the schedule modest
        }
      }
    } catch (e, st) {
      debugPrint('同步通知失败：$e\n$st');
    }
  }
}
