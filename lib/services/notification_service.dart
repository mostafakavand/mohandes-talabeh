import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationPermissionStatus {
  final bool notificationGranted;
  final bool exactAlarmGranted;
  final bool batteryOptimizationIgnored;

  const NotificationPermissionStatus({
    required this.notificationGranted,
    required this.exactAlarmGranted,
    required this.batteryOptimizationIgnored,
  });

  bool get isFullyReady =>
      notificationGranted && exactAlarmGranted && batteryOptimizationIgnored;

  bool get isEssentialReady => notificationGranted && exactAlarmGranted;
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int dailyReminderId = 1040;
  static const String channelId = 'mohandes_talabeh_daily_v1';
  static const String channelName = 'یادآور شبانه مهندس طلبه';
  static const String channelDesc =
      'یادآوری روزانه برای ثبت وضعیت لقمه‌های عادت‌های چله';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    try {
      final tzName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (e) {
      debugPrint('Timezone lookup fallback: $e');
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Tehran'));
      } catch (_) {}
    }

    const androidSettings = AndroidInitializationSettings('ic_stat_chelle');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDesc,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      ),
    );

    _initialized = true;
  }

  Future<NotificationPermissionStatus> checkPermissions() async {
    if (kIsWeb || !Platform.isAndroid) {
      return const NotificationPermissionStatus(
        notificationGranted: true,
        exactAlarmGranted: true,
        batteryOptimizationIgnored: true,
      );
    }

    await init();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final nativeNotif = await androidImpl?.areNotificationsEnabled();
    final permNotif = await Permission.notification.isGranted;
    final notifGranted = nativeNotif ?? permNotif;

    final nativeExact = await androidImpl?.canScheduleExactNotifications();
    final permExact = await Permission.scheduleExactAlarm.isGranted;
    final exactGranted = nativeExact ?? permExact;

    final batteryIgnored =
        await Permission.ignoreBatteryOptimizations.isGranted;

    return NotificationPermissionStatus(
      notificationGranted: notifGranted,
      exactAlarmGranted: exactGranted,
      batteryOptimizationIgnored: batteryIgnored,
    );
  }

  Future<bool> requestNotificationPermission() async {
    await init();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final res = await androidImpl.requestNotificationsPermission();
      if (res == true) return true;
    }
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<bool> requestExactAlarmPermission() async {
    await init();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.requestExactAlarmsPermission();
      final canExact = await androidImpl.canScheduleExactNotifications();
      if (canExact == true) return true;
    } else {
      await Permission.scheduleExactAlarm.request();
    }
    return Permission.scheduleExactAlarm.isGranted;
  }

  Future<bool> requestIgnoreBatteryOptimizations() async {
    final status = await Permission.ignoreBatteryOptimizations.request();
    return status.isGranted;
  }

  Future<void> openSystemAppSettings() async {
    await openAppSettings();
  }

  Future<void> scheduleDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    await init();
    await _plugin.cancel(dailyReminderId);

    if (!enabled) return;

    final perms = await checkPermissions();
    if (!perms.notificationGranted) {
      return;
    }

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      icon: 'ic_stat_chelle',
      color: Color(0xFF0D7377),
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
      styleInformation: BigTextStyleInformation(
        'وقت ثبت عادت‌های چله امروزت رسیده! قبل از ساعت ۱۲ شب وضعیت لقمه‌های کوچک، ویژه یا اضطراری رو ثبت کن.',
      ),
    );
    const details = NotificationDetails(android: androidDetails);

    final modes = perms.exactAlarmGranted
        ? [
            AndroidScheduleMode.alarmClock,
            AndroidScheduleMode.exactAllowWhileIdle,
            AndroidScheduleMode.inexactAllowWhileIdle,
          ]
        : [AndroidScheduleMode.inexactAllowWhileIdle];

    for (final mode in modes) {
      try {
        await _plugin.zonedSchedule(
          dailyReminderId,
          'یادآور مهندس طلبه | ثبت عادت‌های امشب',
          'قبل از پایان شب وضعیت عادت‌های امروزت رو ثبت کن 🌙',
          scheduled,
          details,
          androidScheduleMode: mode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
        return;
      } catch (e) {
        debugPrint('zonedSchedule failed with $mode: $e');
      }
    }
  }

  Future<({bool ok, String message})> showTestNotification() async {
    await init();
    final perms = await checkPermissions();
    if (!perms.notificationGranted) {
      final granted = await requestNotificationPermission();
      if (!granted) {
        return (
          ok: false,
          message:
              'مجوز نمایش اعلان داده نشده است. از بخش دسترسی‌ها اعلان را فعال کنید.',
        );
      }
    }

    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      icon: 'ic_stat_chelle',
      color: Color(0xFF0D7377),
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    try {
      await _plugin.show(
        9999,
        'اعلان آزمایشی مهندس طلبه',
        'سیستم یادآور شبانه مهندس طلبه فعال است و هر شب سر ساعت مشخص‌شده یادآوری می‌کند.',
        const NotificationDetails(android: androidDetails),
      );
      return (ok: true, message: 'اعلان آزمایشی ارسال شد.');
    } catch (e) {
      return (ok: false, message: 'خطا در ارسال اعلان: $e');
    }
  }
}
