import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../services/chelle_engine.dart';
import '../services/notification_service.dart';

class AppController extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final NotificationService _notifications = NotificationService.instance;

  bool isLoading = true;
  List<Habit> habits = [];
  List<ChelleCycle> cycles = [];
  List<HabitLog> logs = [];
  Set<int> pendingNextChelleHabitIds = {};
  AppSettings settings = const AppSettings();
  NotificationPermissionStatus permissionStatus =
      const NotificationPermissionStatus(
    notificationGranted: true,
    exactAlarmGranted: true,
    batteryOptimizationIgnored: true,
  );

  /// روزهایی که کاربر در این نشست «فعلاً یادآوری کن» زده است
  final Set<int> _snoozedResetCycleIds = {};

  String get todayKey => JalaliUtils.todayKey();

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();

    await _notifications.init();
    await _reloadData();
    await refreshPermissions();

    await _notifications.scheduleDailyReminder(
      enabled: settings.notificationEnabled,
      hour: settings.notificationHour,
      minute: settings.notificationMinute,
    );

    isLoading = false;
    notifyListeners();
  }

  Future<void> _reloadData() async {
    habits = await _db.getHabits();
    cycles = await _db.getCycles();
    logs = await _db.getLogs();
    pendingNextChelleHabitIds = await _db.getPendingNextChelleHabitIds();
    settings = await _db.getSettings();
  }

  Future<void> refreshPermissions() async {
    permissionStatus = await _notifications.checkPermissions();
    notifyListeners();
  }

  Future<void> rescheduleNotifications() async {
    await _notifications.scheduleDailyReminder(
      enabled: settings.notificationEnabled,
      hour: settings.notificationHour,
      minute: settings.notificationMinute,
    );
  }

  Future<void> markOnboardingCompleted() async {
    if (settings.onboardingCompleted) return;
    settings = settings.copyWith(onboardingCompleted: true);
    await _db.saveSettings(settings);
    notifyListeners();
  }

  // -------------------- محاسبات چله --------------------

  List<HabitCycleProgress> get activeProgressList {
    return ChelleEngine.buildActiveProgressList(
      habits: habits,
      cycles: cycles,
      logs: logs,
      todayKey: todayKey,
    );
  }

  List<PendingResetItem> get pendingResets {
    final items = ChelleEngine.findPendingResets(
      habits: habits,
      cycles: cycles,
      logs: logs,
      todayKey: todayKey,
    );
    return items
        .where((item) => !_snoozedResetCycleIds.contains(item.cycle.id))
        .toList();
  }

  List<PendingNextChelleItem> get pendingNextChelles {
    final result = <PendingNextChelleItem>[];
    for (final habitId in pendingNextChelleHabitIds) {
      final habit = habits.firstWhereOrNull((h) => h.id == habitId);
      if (habit == null) continue;
      final hasActive = cycles.any(
        (c) => c.habitId == habitId && c.status == CycleStatus.active,
      );
      if (hasActive) continue;
      final completed = cycles
          .where((c) =>
              c.habitId == habitId && c.status == CycleStatus.completed)
          .toList()
        ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      if (completed.isNotEmpty) {
        result.add(PendingNextChelleItem(
          habit: habit,
          completedCycle: completed.first,
        ));
      }
    }
    return result;
  }

  HabitLog? getLogForCycleOnDate(int cycleId, String dateKey) {
    for (final l in logs) {
      if (l.cycleId == cycleId && l.dateKey == dateKey) return l;
    }
    return null;
  }

  List<({Habit habit, ChelleCycle cycle, HabitLog? log})> entriesForDate(
    String dateKey,
  ) {
    final result = <({Habit habit, ChelleCycle cycle, HabitLog? log})>[];
    for (final habit in habits) {
      if (habit.id == null) continue;
      final cycle = ChelleEngine.findCycleForHabitOnDate(
        habitId: habit.id!,
        dateKey: dateKey,
        cycles: cycles,
        todayKey: todayKey,
      );
      if (cycle == null || cycle.id == null) continue;
      final log = getLogForCycleOnDate(cycle.id!, dateKey);
      result.add((habit: habit, cycle: cycle, log: log));
    }
    return result;
  }

  // -------------------- مدیریت جدول الف --------------------

  Future<int> addHabitToTableA({
    required String title,
    required String category,
    required String smallBite,
    required String specialBite,
    required String emergencyBite,
    bool activateImmediately = true,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    final id = await _db.insertHabit(Habit(
      title: title.trim(),
      category: category.trim(),
      smallBite: smallBite.trim(),
      specialBite: specialBite.trim(),
      emergencyBite: emergencyBite.trim(),
      createdAt: nowIso,
    ));

    if (activateImmediately) {
      await startNewChelleForHabit(
        habitId: id,
        smallBite: smallBite.trim(),
        specialBite: specialBite.trim(),
        emergencyBite: emergencyBite.trim(),
      );
    } else {
      await _reloadData();
      notifyListeners();
    }
    return id;
  }

  Future<void> updateHabitInTableA(Habit habit) async {
    await _db.updateHabit(habit);
    final active = cycles.firstWhereOrNull(
      (c) => c.habitId == habit.id && c.status == CycleStatus.active,
    );
    if (active != null) {
      await _db.updateCycle(active.copyWith(
        smallBite: habit.smallBite,
        specialBite: habit.specialBite,
        emergencyBite: habit.emergencyBite,
      ));
    }
    await _reloadData();
    notifyListeners();
  }

  Future<void> deleteHabitFromTableA(int habitId) async {
    await _db.deleteHabit(habitId);
    await _reloadData();
    notifyListeners();
  }

  /// شروع یک چله جدید (یا چله بعدی با لقمه‌های ارتقایافته/ثابت) برای عادت
  Future<void> startNewChelleForHabit({
    required int habitId,
    required String smallBite,
    required String specialBite,
    required String emergencyBite,
  }) async {
    final habit = habits.firstWhereOrNull((h) => h.id == habitId) ??
        (await _db.getHabits()).firstWhereOrNull((h) => h.id == habitId);
    if (habit == null) return;

    final existingCycles =
        (await _db.getCycles()).where((c) => c.habitId == habitId).toList();
    final hasActive = existingCycles.any((c) => c.status == CycleStatus.active);
    if (hasActive) return;

    final completedCount =
        existingCycles.where((c) => c.status == CycleStatus.completed).length;

    // به‌روزرسانی لقمه‌های عادت در جدول الف در صورت ارتقا یا تغییر
    await _db.updateHabit(habit.copyWith(
      smallBite: smallBite.trim(),
      specialBite: specialBite.trim(),
      emergencyBite: emergencyBite.trim(),
    ));
    await _db.setHabitNextChellePending(habitId, false);

    await _db.insertCycle(ChelleCycle(
      habitId: habitId,
      cycleNumber: completedCount + 1,
      attemptNumber: 1,
      startDate: todayKey,
      status: CycleStatus.active,
      smallBite: smallBite.trim(),
      specialBite: specialBite.trim(),
      emergencyBite: emergencyBite.trim(),
      createdAt: DateTime.now().toIso8601String(),
    ));

    await _reloadData();
    notifyListeners();
  }

  Future<void> dismissNextChellePending(int habitId) async {
    await _db.setHabitNextChellePending(habitId, false);
    await _reloadData();
    notifyListeners();
  }

  // -------------------- ثبت و ویرایش روزانه + قوانین شکست --------------------

  /// ثبت یا تغییر لقمه برای یک تاریخ. در صورت نقض سهمیه یا شکست، پیام یا نتیجه برمی‌گرداند.
  Future<({bool ok, String? error, ChelleCycle? completedCycle})> recordBite({
    required ChelleCycle cycle,
    required String dateKey,
    required BiteType biteType,
  }) async {
    if (cycle.id == null) {
      return (ok: false, error: 'چله معتبر یافت نشد.', completedCycle: null);
    }

    if (biteType == BiteType.missed) {
      await _db.upsertLog(HabitLog(
        habitId: cycle.habitId,
        cycleId: cycle.id!,
        dateKey: dateKey,
        biteType: BiteType.missed,
        updatedAt: DateTime.now().toIso8601String(),
      ));

      if (cycle.status == CycleStatus.active) {
        await resetCycleAsBroken(cycle, breakDateKey: dateKey);
        return (ok: true, error: null, completedCycle: null);
      }

      await _reloadData();
      notifyListeners();
      return (ok: true, error: null, completedCycle: null);
    }

    final quotaError = ChelleEngine.validateBiteQuota(
      cycleId: cycle.id!,
      dateKey: dateKey,
      newBite: biteType,
      allLogs: logs,
    );
    if (quotaError != null) {
      return (ok: false, error: quotaError, completedCycle: null);
    }

    await _db.upsertLog(HabitLog(
      habitId: cycle.habitId,
      cycleId: cycle.id!,
      dateKey: dateKey,
      biteType: biteType,
      updatedAt: DateTime.now().toIso8601String(),
    ));

    await _reloadData();

    ChelleCycle? justCompleted;
    final refreshedCycle =
        cycles.firstWhereOrNull((c) => c.id == cycle.id) ?? cycle;
    if (refreshedCycle.status == CycleStatus.active &&
        ChelleEngine.isCycleComplete40Days(refreshedCycle, logs)) {
      final end40 = JalaliUtils.addDays(
        refreshedCycle.startDate,
        ChelleCycle.totalDays - 1,
      );
      final doneCycle = refreshedCycle.copyWith(
        status: CycleStatus.completed,
        endDate: end40,
      );
      await _db.updateCycle(doneCycle);
      await _db.setHabitNextChellePending(refreshedCycle.habitId, true);
      await _reloadData();
      justCompleted = doneCycle;
    }

    notifyListeners();
    return (ok: true, error: null, completedCycle: justCompleted);
  }

  /// پاک کردن وضعیت ثبت‌شده یک روز (مثلاً در تب امروز قبل از پایان شب)
  Future<void> clearLogForDate(ChelleCycle cycle, String dateKey) async {
    if (cycle.id == null) return;
    await _db.deleteLog(cycle.id!, dateKey);
    await _reloadData();
    notifyListeners();
  }

  /// شکستن چله فعلی یک عادت و شروع مجدد از روز ۱ (امروز)
  Future<void> resetCycleAsBroken(
    ChelleCycle cycle, {
    String? breakDateKey,
  }) async {
    if (cycle.id == null) return;
    final endKey = breakDateKey ?? JalaliUtils.addDays(todayKey, -1);

    await _db.updateCycle(cycle.copyWith(
      status: CycleStatus.broken,
      endDate: endKey.compareTo(cycle.startDate) < 0 ? cycle.startDate : endKey,
    ));

    await _db.insertCycle(ChelleCycle(
      habitId: cycle.habitId,
      cycleNumber: cycle.cycleNumber,
      attemptNumber: cycle.attemptNumber + 1,
      startDate: todayKey,
      status: CycleStatus.active,
      smallBite: cycle.smallBite,
      specialBite: cycle.specialBite,
      emergencyBite: cycle.emergencyBite,
      createdAt: DateTime.now().toIso8601String(),
    ));

    _snoozedResetCycleIds.remove(cycle.id);
    await _reloadData();
    notifyListeners();
  }

  void snoozeResetPrompt(int cycleId) {
    _snoozedResetCycleIds.add(cycleId);
    notifyListeners();
  }

  // -------------------- تنظیمات، اعلان و بکاپ --------------------

  Future<void> updateNotificationSettings({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    settings = settings.copyWith(
      notificationEnabled: enabled,
      notificationHour: hour,
      notificationMinute: minute,
    );
    await _db.saveSettings(settings);
    await _notifications.scheduleDailyReminder(
      enabled: enabled,
      hour: hour,
      minute: minute,
    );
    notifyListeners();
  }

  Future<String?> exportBackupAndShare() async {
    final jsonData = await _db.exportBackupJson();
    final dir = await getTemporaryDirectory();
    final stamp = JalaliUtils.formatNumeric(todayKey)
        .replaceAll('/', '-')
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9');
    final file = File(p.join(dir.path, 'mohandes_talabeh_backup_$stamp.json'));
    await file.writeAsString(jsonData);

    settings = settings.copyWith(lastBackupAt: DateTime.now().toIso8601String());
    await _db.saveSettings(settings);
    notifyListeners();

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'پشتیبان اپلیکیشن مهندس طلبه',
      text: 'فایل پشتیبان داده‌های مهندس طلبه',
    );
    return file.path;
  }

  Future<({bool ok, String message})> pickAndRestoreBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) {
      return (ok: false, message: 'فایلی انتخاب نشد.');
    }

    try {
      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      await _db.importBackupJson(content);
      _snoozedResetCycleIds.clear();
      await _reloadData();
      await _notifications.scheduleDailyReminder(
        enabled: settings.notificationEnabled,
        hour: settings.notificationHour,
        minute: settings.notificationMinute,
      );
      notifyListeners();
      return (ok: true, message: 'پشتیبان با موفقیت بازیابی شد.');
    } catch (e) {
      return (ok: false, message: 'خطا در خواندن فایل پشتیبان: $e');
    }
  }
}
