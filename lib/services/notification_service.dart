import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import 'chelle_engine.dart';

/// هندلر دکمه‌های اعلان در پس‌زمینه (وقتی برنامه بسته است)
@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    if (response.actionId == 'quick_small_today') {
      await DatabaseHelper.instance.markAllUnloggedDateAsSmall();
    }
  } catch (e) {
    debugPrint('notificationTapBackground error: $e');
  }
}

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
  static const int consecutiveFailureMotivationId = 1098;
  static const int inactivityMotivationId = 1099;
  static const int customReminderIdBase = 3000;
  static const int milestoneIdBase = 200000;
  static const String channelId = 'mohandes_talabeh_daily_v1';
  static const String channelName = 'یادآور شبانه مهندس طلبه';
  static const String channelDesc =
      'یادآوری روزانه برای ثبت وضعیت لقمه‌های عادت‌های چله';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// فراخوانی‌شونده در حالت پیش‌زمینه هنگام لمس دکمه‌های اکشن نوتیفیکیشن
  void Function(String? actionId)? onForegroundNotificationAction;

  static const List<AndroidNotificationAction> _dailyQuickActions = [
    AndroidNotificationAction(
      'quick_small_today',
      'تیک لقمه کوچک همه',
      showsUserInterface: false,
      cancelNotification: true,
    ),
    AndroidNotificationAction(
      'open_app',
      'ثبت دقیق',
      showsUserInterface: true,
      cancelNotification: true,
    ),
  ];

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

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) async {
        if (response.actionId == 'quick_small_today') {
          if (onForegroundNotificationAction != null) {
            onForegroundNotificationAction!(response.actionId);
          } else {
            await DatabaseHelper.instance.markAllUnloggedDateAsSmall();
          }
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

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

  Future<void> scheduleCustomReminders(List<CustomReminder> reminders) async {
    await init();
    await _plugin.cancel(dailyReminderId);
    final pending = await _plugin.pendingNotificationRequests();
    for (final req in pending) {
      if (req.id >= customReminderIdBase && req.id < milestoneIdBase) {
        await _plugin.cancel(req.id);
      }
    }

    final perms = await checkPermissions();
    if (!perms.notificationGranted) {
      return;
    }

    final now = tz.TZDateTime.now(tz.local);
    final modes = perms.exactAlarmGranted
        ? [
            AndroidScheduleMode.alarmClock,
            AndroidScheduleMode.exactAllowWhileIdle,
            AndroidScheduleMode.inexactAllowWhileIdle,
          ]
        : [AndroidScheduleMode.inexactAllowWhileIdle];

    for (final reminder in reminders) {
      if (!reminder.enabled || reminder.id == null) continue;
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        reminder.hour,
        reminder.minute,
      );
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDesc,
          icon: 'ic_stat_chelle',
          color: const Color(0xFF0D7377),
          importance: Importance.max,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          styleInformation: BigTextStyleInformation(reminder.body),
          actions: _dailyQuickActions,
        ),
      );

      await _zonedScheduleWithFallback(
        id: customReminderIdBase + reminder.id!,
        title: reminder.title,
        body: reminder.body,
        scheduled: scheduled,
        details: details,
        modes: modes,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> _zonedScheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduled,
    required NotificationDetails details,
    required List<AndroidScheduleMode> modes,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    for (final mode in modes) {
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          scheduled,
          details,
          androidScheduleMode: mode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: matchDateTimeComponents,
        );
        return;
      } catch (e) {
        debugPrint('zonedSchedule failed with $mode: $e');
      }
    }
  }

  /// زمان‌بندی اعلان تحلیل دوره‌ای (پیش‌فرض روزهای ۱۰، ۲۰، ۳۰ و ۴۰ چله) برای هر عادت فعال
  Future<void> scheduleMilestoneNotifications(
    List<HabitCycleProgress> activeList, {
    int intervalDays = 10,
  }) async {
    await init();
    final pending = await _plugin.pendingNotificationRequests();
    for (final req in pending) {
      if (req.id >= milestoneIdBase) {
        await _plugin.cancel(req.id);
      }
    }

    final perms = await checkPermissions();
    if (!perms.notificationGranted) return;

    final now = tz.TZDateTime.now(tz.local);
    final milestones = ChelleEngine.milestoneDaysForInterval(intervalDays);
    final modes = perms.exactAlarmGranted
        ? [
            AndroidScheduleMode.alarmClock,
            AndroidScheduleMode.exactAllowWhileIdle,
            AndroidScheduleMode.inexactAllowWhileIdle,
          ]
        : [AndroidScheduleMode.inexactAllowWhileIdle];

    for (final item in activeList) {
      final cycleId = item.cycle.id;
      if (cycleId == null) continue;

      for (final milestone in milestones) {
        if (milestone < item.cycle.baselineDay) {
          continue; // این بازه مربوط به قبل از ثبت عادت در برنامه است
        }
        final targetKey =
            JalaliUtils.addDays(item.cycle.startDate, milestone - 1);
        final dt = JalaliUtils.parseDateKey(targetKey);
        final scheduled = tz.TZDateTime(
          tz.local,
          dt.year,
          dt.month,
          dt.day,
          19,
          30,
        );
        if (!scheduled.isAfter(now)) continue;

        final notifId = milestoneIdBase + cycleId * 100 + milestone;
        final milestoneFa = toPersianDigits(milestone);
        final details = NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDesc,
            icon: 'ic_stat_chelle',
            color: const Color(0xFF0D7377),
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            styleInformation: BigTextStyleInformation(
              'امروز روز $milestoneFaام چله عادت «${item.habit.title}» است؛ نقاط ضعف و قوت خودت را در روزهای سپری‌شده بررسی و ثبت کن.',
            ),
          ),
        );

        await _zonedScheduleWithFallback(
          id: notifId,
          title: 'تحلیل روز $milestoneFaام چله | ${item.habit.title}',
          body: 'نقاط ضعف و قوت روزهای گذشته عادت «${item.habit.title}» رو بررسی کن',
          scheduled: scheduled,
          details: details,
          modes: modes,
        );
      }
    }
  }

  /// زمان‌بندی یادآور انگیزه در صورت سر نزدن چند روزه کاربر به برنامه
  Future<void> scheduleInactivityMotivationReminder({
    required bool hasActiveHabits,
  }) async {
    await init();
    await _plugin.cancel(inactivityMotivationId);
    if (!hasActiveHabits) return;

    final perms = await checkPermissions();
    if (!perms.notificationGranted) return;

    final now = tz.TZDateTime.now(tz.local);
    final futureDay = now.add(const Duration(days: 3));
    final scheduled = tz.TZDateTime(
      tz.local,
      futureDay.year,
      futureDay.month,
      futureDay.day,
      20,
      0,
    );

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        icon: 'ic_stat_chelle',
        color: Color(0xFFC8963E),
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
    );

    final modes = perms.exactAlarmGranted
        ? [
            AndroidScheduleMode.alarmClock,
            AndroidScheduleMode.exactAllowWhileIdle,
            AndroidScheduleMode.inexactAllowWhileIdle,
          ]
        : [AndroidScheduleMode.inexactAllowWhileIdle];

    await _zonedScheduleWithFallback(
      id: inactivityMotivationId,
      title: 'مهندس طلبه | وقت تجدید انگیزه',
      body: 'از انجام عادت هات عقب موندی؟ چک لیست انگیزه رو یه نگاهی بنداز',
      scheduled: scheduled,
      details: details,
      modes: modes,
    );
  }

  /// ارسال اعلان چک‌لیست انگیزه پس از شکست‌های پی‌درپی
  Future<void> showConsecutiveFailureMotivationNotification() async {
    await init();
    final perms = await checkPermissions();
    if (!perms.notificationGranted) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        icon: 'ic_stat_chelle',
        color: Color(0xFFC8963E),
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
    );

    try {
      await _plugin.show(
        consecutiveFailureMotivationId,
        'مهندس طلبه | وقت تجدید انگیزه',
        'از انجام عادت هات عقب موندی؟ چک لیست انگیزه رو یه نگاهی بنداز',
        details,
      );
    } catch (e) {
      debugPrint('showConsecutiveFailureMotivationNotification error: $e');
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
      actions: _dailyQuickActions,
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
