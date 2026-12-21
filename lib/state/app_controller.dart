import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';

import '../data/database_helper.dart';
import '../models/extended_models.dart';
import '../models/models.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../services/chelle_engine.dart';
import '../services/notification_service.dart';
import '../services/widget_sync_service.dart';

class AppController extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final NotificationService _notifications = NotificationService.instance;

  bool isLoading = true;
  List<Habit> habits = [];
  List<ChelleCycle> cycles = [];
  List<HabitLog> logs = [];
  List<CycleAnalysis> analyses = [];
  List<MotivationLog> motivationLogs = [];
  List<SatanTacticEntry> satanTactics = [];
  List<CustomReminder> reminders = [];
  List<MusharatahEntry> musharatahEntries = [];
  List<MasteryTrack> masteryTracks = [];
  List<MasteryDayLog> masteryLogs = [];
  List<FinanceExpenseItem> financeExpenses = [];
  List<QuarterlyPlan> quarterlyPlans = [];
  List<YearlyPlanRow> yearlyPlanRows = [];
  List<YearlyReview> yearlyReviews = [];
  List<DailyPlanTask> dailyPlanTasks = [];
  List<DailyPlanReflection> dailyPlanReflections = [];
  Set<int> pendingNextChelleHabitIds = {};
  AppSettings settings = const AppSettings();
  bool consecutiveFailureMotivationBanner = false;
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

    _notifications.onForegroundNotificationAction = (actionId) {
      if (actionId == 'quick_small_today') {
        quickLogAllTodaySmall();
      }
    };

    await _notifications.init();
    await _reloadData();
    await refreshPermissions();
    await rescheduleNotifications();
    await _syncHomeWidget();

    isLoading = false;
    notifyListeners();
  }

  /// بازخوانی داده‌ها از دیتابیس (مفید هنگام برگشت از پس‌زمینه پس از اکشن نوتیفیکیشن)
  Future<void> reloadFromDisk() async {
    await _reloadData();
    await _checkNewlyCompletedCycles();
    await rescheduleNotifications();
    await _syncHomeWidget();
    notifyListeners();
  }

  Future<void> _syncHomeWidget() async {
    await WidgetSyncService.instance.updateTodayWidget(
      todayKey: todayKey,
      entries: entriesForDate(todayKey),
    );
  }

  Future<void> _checkNewlyCompletedCycles() async {
    var anyCompleted = false;
    for (final c in cycles) {
      if (c.status == CycleStatus.active &&
          ChelleEngine.isCycleComplete40Days(c, logs)) {
        final end40 = JalaliUtils.addDays(
          c.startDate,
          ChelleCycle.totalDays - 1,
        );
        await _db.updateCycle(c.copyWith(
          status: CycleStatus.completed,
          endDate: end40,
        ));
        await _db.setHabitNextChellePending(c.habitId, true);
        anyCompleted = true;
      }
    }
    if (anyCompleted) {
      await _reloadData();
    }
  }

  Future<void> _reloadData() async {
    habits = await _db.getHabits();
    cycles = await _db.getCycles();
    logs = await _db.getLogs();
    analyses = await _db.getAnalyses();
    motivationLogs = await _db.getMotivationLogs();
    satanTactics = await _db.getSatanTactics();
    reminders = await _db.getReminders();
    musharatahEntries = await _db.getMusharatahEntries();
    masteryTracks = await _db.getMasteryTracks();
    masteryLogs = await _db.getMasteryLogs();
    financeExpenses = await _db.getFinanceExpenses();
    quarterlyPlans = await _db.getQuarterlyPlans();
    yearlyPlanRows = await _db.getYearlyPlanRows();
    yearlyReviews = await _db.getYearlyReviews();
    dailyPlanTasks = await _db.getDailyPlanTasks();
    dailyPlanReflections = await _db.getDailyPlanReflections();
    pendingNextChelleHabitIds = await _db.getPendingNextChelleHabitIds();
    settings = await _db.getSettings();
  }

  Future<void> refreshPermissions() async {
    permissionStatus = await _notifications.checkPermissions();
    notifyListeners();
  }

  Future<void> rescheduleNotifications() async {
    final active = activeProgressList;
    await _notifications.scheduleCustomReminders(reminders);
    await _notifications.scheduleMilestoneNotifications(
      active,
      intervalDays: settings.analysisIntervalDays,
    );
    await _notifications.scheduleInactivityMotivationReminder(
      hasActiveHabits: active.isNotEmpty,
    );
    await _syncHomeWidget();
  }

  // -------------------- تم، امنیت پین و یادآور بکاپ --------------------

  ThemeMode get themeMode {
    switch (settings.themeMode) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  Future<void> updateThemeMode(String mode) async {
    settings = settings.copyWith(themeMode: mode);
    await _db.saveSettings(settings);
    notifyListeners();
  }

  bool get isPinEnabled => settings.isLockEnabled;

  bool verifyPin(String input) => settings.appPin == input;

  bool verifyRecoveryAnswer(String input) {
    final stored = settings.recoveryAnswer;
    if (stored == null || stored.trim().isEmpty) return false;
    return AppSettings.normalizeRecoveryAnswer(stored) ==
        AppSettings.normalizeRecoveryAnswer(input);
  }

  Future<void> setAppPin(
    String? pin, {
    String? recoveryQuestion,
    String? recoveryAnswer,
  }) async {
    settings = (pin == null || pin.trim().isEmpty)
        ? settings.copyWith(clearAppPin: true)
        : settings.copyWith(
            appPin: pin.trim(),
            recoveryQuestion: recoveryQuestion?.trim(),
            recoveryAnswer: recoveryAnswer != null
                ? AppSettings.normalizeRecoveryAnswer(recoveryAnswer)
                : null,
          );
    await _db.saveSettings(settings);
    notifyListeners();
  }

  bool get shouldShowBackupReminder {
    if (habits.isEmpty) return false;
    final hasMeaningfulHistory = logs.length >= 10 ||
        cycles.any((c) => c.status == CycleStatus.completed);
    if (!hasMeaningfulHistory) return false;

    if (settings.lastBackupReminderDismissedAt != null) {
      try {
        final dismissedAge = JalaliUtils.daysBetween(
          settings.lastBackupReminderDismissedAt!,
          todayKey,
        );
        if (dismissedAge < 14) return false;
      } catch (_) {}
    }

    if (settings.lastBackupAt == null || settings.lastBackupAt!.length < 10) {
      return true;
    }
    try {
      final lastBackupDate = settings.lastBackupAt!.substring(0, 10);
      return JalaliUtils.daysBetween(lastBackupDate, todayKey) >= 30;
    } catch (_) {
      return false;
    }
  }

  Future<void> dismissBackupReminder() async {
    settings = settings.copyWith(lastBackupReminderDismissedAt: todayKey);
    await _db.saveSettings(settings);
    notifyListeners();
  }

  Future<int> quickLogAllTodaySmall() async {
    final count = await _db.markAllUnloggedDateAsSmall(todayKey);
    await _reloadData();
    await _checkNewlyCompletedCycles();
    await rescheduleNotifications();
    notifyListeners();
    return count;
  }

  // -------------------- یادآوری‌های دلخواه --------------------

  Future<void> addCustomReminder({
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await _db.insertReminder(CustomReminder(
      title: title.trim(),
      body: body.trim(),
      hour: hour,
      minute: minute,
      enabled: true,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await _reloadData();
    await rescheduleNotifications();
    notifyListeners();
  }

  Future<void> updateCustomReminder(CustomReminder reminder) async {
    await _db.updateReminder(reminder);
    await _reloadData();
    await rescheduleNotifications();
    notifyListeners();
  }

  Future<void> deleteCustomReminder(int id) async {
    await _db.deleteReminder(id);
    await _reloadData();
    await rescheduleNotifications();
    notifyListeners();
  }

  Future<void> updateAnalysisInterval(int intervalDays) async {
    settings = settings.copyWith(analysisIntervalDays: intervalDays);
    await _db.saveSettings(settings);
    await rescheduleNotifications();
    notifyListeners();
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
    String finalBite = '',
    bool activateImmediately = true,
  }) async {
    final normalizedEmergency =
        emergencyBite.trim().isEmpty ? 'ندارد' : emergencyBite.trim();
    final nowIso = DateTime.now().toIso8601String();
    final id = await _db.insertHabit(Habit(
      title: title.trim(),
      category: category.trim(),
      smallBite: smallBite.trim(),
      specialBite: specialBite.trim(),
      emergencyBite: normalizedEmergency,
      finalBite: finalBite.trim(),
      createdAt: nowIso,
    ));

    if (activateImmediately) {
      await startNewChelleForHabit(
        habitId: id,
        smallBite: smallBite.trim(),
        specialBite: specialBite.trim(),
        emergencyBite: normalizedEmergency,
      );
    } else {
      await _reloadData();
      notifyListeners();
    }
    return id;
  }

  /// افزودن عادت با تاریخ شروع گذشته (همراه با چله‌های سپری‌شده، شکست‌های قبلی و ثبت روزهای چله فعلی)
  Future<int> addPastStartedHabitWithBackfill({
    required String title,
    required String category,
    required String startDateKey,
    required int initialFailures,
    required List<({String smallBite, String specialBite, String emergencyBite})>
        pastCompletedBites,
    required String activeSmallBite,
    required String activeSpecialBite,
    required String activeEmergencyBite,
    String finalBite = '',
    required Map<String, BiteType> activeDayLogs,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    final habitId = await _db.insertHabit(Habit(
      title: title.trim(),
      category: category.trim(),
      smallBite: activeSmallBite.trim(),
      specialBite: activeSpecialBite.trim(),
      emergencyBite: activeEmergencyBite.trim(),
      finalBite: finalBite.trim(),
      createdAt: nowIso,
      initialFailures: initialFailures,
    ));

    // ثبت چله‌های کامل‌شده گذشته (هر چله ۴۰ روز)
    for (var idx = 0; idx < pastCompletedBites.length; idx++) {
      final bites = pastCompletedBites[idx];
      final cStart = JalaliUtils.addDays(startDateKey, idx * ChelleCycle.totalDays);
      final cEnd = JalaliUtils.addDays(cStart, ChelleCycle.totalDays - 1);
      final cycleId = await _db.insertCycle(ChelleCycle(
        habitId: habitId,
        cycleNumber: idx + 1,
        attemptNumber: 1,
        startDate: cStart,
        endDate: cEnd,
        status: CycleStatus.completed,
        smallBite: bites.smallBite.trim(),
        specialBite: bites.specialBite.trim(),
        emergencyBite: bites.emergencyBite.trim(),
        createdAt: nowIso,
        baselineDay: ChelleCycle.totalDays,
      ));

      for (var d = 0; d < ChelleCycle.totalDays; d++) {
        await _db.upsertLog(HabitLog(
          habitId: habitId,
          cycleId: cycleId,
          dateKey: JalaliUtils.addDays(cStart, d),
          biteType: BiteType.small,
          updatedAt: nowIso,
        ));
      }
    }

    // چله فعلی که از تاریخ زیر آغاز شده و هنوز در حال ادامه است
    final activeStart = JalaliUtils.addDays(
      startDateKey,
      pastCompletedBites.length * ChelleCycle.totalDays,
    );
    final rawElapsed = JalaliUtils.daysBetween(activeStart, todayKey) + 1;
    final baselineDay = rawElapsed.clamp(1, ChelleCycle.totalDays);

    final activeCycleId = await _db.insertCycle(ChelleCycle(
      habitId: habitId,
      cycleNumber: pastCompletedBites.length + 1,
      attemptNumber: 1,
      startDate: activeStart,
      status: CycleStatus.active,
      smallBite: activeSmallBite.trim(),
      specialBite: activeSpecialBite.trim(),
      emergencyBite: activeEmergencyBite.trim(),
      createdAt: nowIso,
      baselineDay: baselineDay,
    ));

    for (final entry in activeDayLogs.entries) {
      await _db.upsertLog(HabitLog(
        habitId: habitId,
        cycleId: activeCycleId,
        dateKey: entry.key,
        biteType: entry.value,
        updatedAt: nowIso,
      ));
    }

    await _reloadData();

    // اگر کاربر تا روز ۴۰ام را کامل ثبت کرده باشد، وضعیت چله به اتمام رسیده علامت بخورد
    final createdActive =
        cycles.firstWhereOrNull((c) => c.id == activeCycleId);
    if (createdActive != null &&
        ChelleEngine.isCycleComplete40Days(createdActive, logs)) {
      final end40 = JalaliUtils.addDays(
        createdActive.startDate,
        ChelleCycle.totalDays - 1,
      );
      await _db.updateCycle(createdActive.copyWith(
        status: CycleStatus.completed,
        endDate: end40,
      ));
      await _db.setHabitNextChellePending(habitId, true);
      await _reloadData();
    }

    await rescheduleNotifications();
    notifyListeners();
    return habitId;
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
    await rescheduleNotifications();
    notifyListeners();
  }

  Future<void> deleteHabitFromTableA(int habitId) async {
    await _db.deleteHabit(habitId);
    await _reloadData();
    await rescheduleNotifications();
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
    await rescheduleNotifications();
    notifyListeners();
  }

  Future<void> dismissNextChellePending(int habitId) async {
    await _db.setHabitNextChellePending(habitId, false);
    await _reloadData();
    await rescheduleNotifications();
    notifyListeners();
  }

  /// جابجایی تاریخ شروع یک چله فعال پس از ایجاد
  Future<({bool ok, ChelleCycle? completedCycle})> changeActiveCycleStartDate({
    required ChelleCycle cycle,
    required String newStartDateKey,
    bool fillEmptyPastDaysWithSmall = false,
    Map<String, BiteType>? dayLogs,
  }) async {
    if (cycle.id == null) return (ok: false, completedCycle: null);

    final existingLogs = logs.where((l) => l.cycleId == cycle.id).toList();
    final existingByDate = <String, HabitLog>{};
    final nowIso = DateTime.now().toIso8601String();

    for (final l in existingLogs) {
      if (l.dateKey.compareTo(newStartDateKey) < 0 ||
          l.dateKey.compareTo(todayKey) > 0) {
        await _db.deleteLog(cycle.id!, l.dateKey);
      } else if (dayLogs != null && !dayLogs.containsKey(l.dateKey)) {
        await _db.deleteLog(cycle.id!, l.dateKey);
      } else {
        existingByDate[l.dateKey] = l;
      }
    }

    final elapsed =
        (JalaliUtils.daysBetween(newStartDateKey, todayKey) + 1)
            .clamp(1, ChelleCycle.totalDays);

    if (dayLogs != null) {
      for (final entry in dayLogs.entries) {
        if (entry.key.compareTo(newStartDateKey) < 0 ||
            entry.key.compareTo(todayKey) > 0) {
          continue;
        }
        await _db.upsertLog(HabitLog(
          habitId: cycle.habitId,
          cycleId: cycle.id!,
          dateKey: entry.key,
          biteType: entry.value,
          updatedAt: nowIso,
          note: existingByDate[entry.key]?.note,
        ));
      }
    } else if (fillEmptyPastDaysWithSmall) {
      final daysToYesterday = JalaliUtils.daysBetween(newStartDateKey, todayKey);
      for (var i = 0; i < daysToYesterday && i < ChelleCycle.totalDays; i++) {
        final dKey = JalaliUtils.addDays(newStartDateKey, i);
        if (!existingByDate.containsKey(dKey)) {
          await _db.upsertLog(HabitLog(
            habitId: cycle.habitId,
            cycleId: cycle.id!,
            dateKey: dKey,
            biteType: BiteType.small,
            updatedAt: nowIso,
          ));
        }
      }
    }

    final updatedCycle = cycle.copyWith(
      startDate: newStartDateKey,
      baselineDay: elapsed,
    );
    await _db.updateCycle(updatedCycle);
    _snoozedResetCycleIds.remove(cycle.id);
    await _reloadData();

    ChelleCycle? justCompleted;
    final refreshed = cycles.firstWhereOrNull((c) => c.id == cycle.id);
    if (refreshed != null &&
        refreshed.status == CycleStatus.active &&
        ChelleEngine.isCycleComplete40Days(refreshed, logs)) {
      final end40 = JalaliUtils.addDays(
        refreshed.startDate,
        ChelleCycle.totalDays - 1,
      );
      final doneCycle = refreshed.copyWith(
        status: CycleStatus.completed,
        endDate: end40,
      );
      await _db.updateCycle(doneCycle);
      await _db.setHabitNextChellePending(refreshed.habitId, true);
      await _reloadData();
      justCompleted = doneCycle;
    }

    await rescheduleNotifications();
    notifyListeners();
    return (ok: true, completedCycle: justCompleted);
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

    final existingNote = getLogForCycleOnDate(cycle.id!, dateKey)?.note;

    if (biteType == BiteType.missed) {
      await _db.upsertLog(HabitLog(
        habitId: cycle.habitId,
        cycleId: cycle.id!,
        dateKey: dateKey,
        biteType: BiteType.missed,
        updatedAt: DateTime.now().toIso8601String(),
        note: existingNote,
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
      cycle: cycle,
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
      note: existingNote,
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

    await rescheduleNotifications();
    notifyListeners();
    return (ok: true, error: null, completedCycle: justCompleted);
  }

  /// پاک کردن وضعیت ثبت‌شده یک روز (مثلاً در تب امروز قبل از پایان شب)
  Future<void> clearLogForDate(ChelleCycle cycle, String dateKey) async {
    if (cycle.id == null) return;
    await _db.deleteLog(cycle.id!, dateKey);
    await _reloadData();
    await rescheduleNotifications();
    notifyListeners();
  }

  /// ذخیره یا ویرایش یادداشت کوتاه روزانه برای یک عادت در تاریخ مشخص
  Future<void> saveLogNote({
    required ChelleCycle cycle,
    required String dateKey,
    required String note,
  }) async {
    if (cycle.id == null) return;
    final cleaned = note.trim();
    final existing = getLogForCycleOnDate(cycle.id!, dateKey);
    final nowIso = DateTime.now().toIso8601String();

    if (existing != null) {
      await _db.upsertLog(
        existing.copyWith(
          note: cleaned,
          clearNote: cleaned.isEmpty,
          updatedAt: nowIso,
        ),
      );
    } else if (cleaned.isNotEmpty) {
      await _db.upsertLog(HabitLog(
        habitId: cycle.habitId,
        cycleId: cycle.id!,
        dateKey: dateKey,
        biteType: BiteType.small,
        updatedAt: nowIso,
        note: cleaned,
      ));
    } else {
      return;
    }

    await _reloadData();
    await _checkNewlyCompletedCycles();
    await rescheduleNotifications();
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
    await rescheduleNotifications();

    // تشخیص شکست‌های پی‌درپی برای یادآوری چک‌لیست انگیزه
    final recentCutoff = JalaliUtils.addDays(todayKey, -7);
    final recentBrokenCount = cycles
        .where((c) =>
            c.status == CycleStatus.broken &&
            (c.endDate ?? '').compareTo(recentCutoff) >= 0)
        .length;
    if (cycle.attemptNumber >= 2 || recentBrokenCount >= 2) {
      consecutiveFailureMotivationBanner = true;
      await _notifications.showConsecutiveFailureMotivationNotification();
    }

    notifyListeners();
  }

  void dismissMotivationBanner() {
    consecutiveFailureMotivationBanner = false;
    notifyListeners();
  }

  // -------------------- تحلیل روزهای ۱۰، ۲۰ و ۳۰ --------------------

  int? pendingMilestoneForProgress(HabitCycleProgress progress) {
    final cycleId = progress.cycle.id;
    if (cycleId == null) return null;
    final milestones = ChelleEngine.milestoneDaysForInterval(
      settings.analysisIntervalDays,
    ).reversed;
    for (final m in milestones) {
      if (m < progress.cycle.baselineDay) continue;
      if (progress.currentDayNumber >= m) {
        final exists = analyses.any(
          (a) => a.cycleId == cycleId && a.milestoneDay == m,
        );
        if (!exists) return m;
      }
    }
    return null;
  }

  Future<void> saveCycleAnalysis({
    required int habitId,
    required int cycleId,
    required int milestoneDay,
    required String strengths,
    required String weaknesses,
    bool earlySpecial = false,
    bool earlyEmergency = false,
    bool excessiveSpecial = false,
    bool excessiveEmergency = false,
  }) async {
    await _db.upsertAnalysis(CycleAnalysis(
      habitId: habitId,
      cycleId: cycleId,
      milestoneDay: milestoneDay,
      strengths: strengths.trim(),
      weaknesses: weaknesses.trim(),
      earlySpecial: earlySpecial,
      earlyEmergency: earlyEmergency,
      excessiveSpecial: excessiveSpecial,
      excessiveEmergency: excessiveEmergency,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await _reloadData();
    await rescheduleNotifications();
    notifyListeners();
  }

  // -------------------- جدول مشارطه و محاسبه (هفتگی) --------------------

  Future<void> upsertMusharatahEntry(MusharatahEntry entry) async {
    await _db.upsertMusharatahEntry(entry);
    await _reloadData();
    notifyListeners();
  }

  Future<void> deleteMusharatahTopicWeek(
    String weekStartKey,
    String topicTitle,
  ) async {
    await _db.deleteMusharatahTopicWeek(weekStartKey, topicTitle);
    await _reloadData();
    notifyListeners();
  }

  // -------------------- جداول ملکه‌سازی و تثبیت (۳۶۰ روز / ۹ چله) --------------------

  Future<int> createMasteryTrack({
    int? habitId,
    required MasteryTrackType trackType,
    required String title,
    required String finalBite,
    String specialBite = '',
    String emergencyBite = 'ندارد',
    String? startDateKey,
  }) async {
    final id = await _db.insertMasteryTrack(MasteryTrack(
      habitId: habitId,
      trackType: trackType,
      title: title.trim(),
      finalBite: finalBite.trim(),
      specialBite: specialBite.trim(),
      emergencyBite: emergencyBite.trim().isEmpty ? 'ندارد' : emergencyBite.trim(),
      startDate: startDateKey ?? todayKey,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await _reloadData();
    notifyListeners();
    return id;
  }

  Future<void> deleteMasteryTrack(int trackId) async {
    await _db.deleteMasteryTrack(trackId);
    await _reloadData();
    notifyListeners();
  }

  Future<({bool ok, String? error, bool justCompleted360})> recordMasteryDay({
    required MasteryTrack track,
    required int dayNumber,
    required BiteType biteType,
  }) async {
    if (track.id == null) {
      return (ok: false, error: 'مسیر معتبر یافت نشد.', justCompleted360: false);
    }

    if (biteType == BiteType.missed) {
      await _db.updateMasteryTrack(track.copyWith(status: CycleStatus.broken));
      await _db.insertMasteryTrack(MasteryTrack(
        habitId: track.habitId,
        trackType: track.trackType,
        title: track.title,
        finalBite: track.finalBite,
        specialBite: track.specialBite,
        emergencyBite: track.emergencyBite,
        startDate: todayKey,
        attemptNumber: track.attemptNumber + 1,
        status: CycleStatus.active,
        createdAt: DateTime.now().toIso8601String(),
      ));
      await _reloadData();
      notifyListeners();
      return (ok: true, error: null, justCompleted360: false);
    }

    if (track.trackType == MasteryTrackType.stabilization &&
        biteType != BiteType.small) {
      return (
        ok: false,
        error: 'در جدول تثبیت فقط انجام «لقمه نهایی» ثبت می‌شود.',
        justCompleted360: false,
      );
    }

    final subChelleIdx = (dayNumber - 1) ~/ 40;
    final subCounts = ChelleEngine.countMasteryBitesInSubChelle(
      trackId: track.id!,
      chelleIndexZeroBased: subChelleIdx,
      logs: masteryLogs,
      excludeDayNumber: dayNumber,
    );

    if (biteType == BiteType.special) {
      if (!track.hasSpecialBite) {
        return (
          ok: false,
          error: 'برای این ملکه لقمه ویژه تعریف نشده است.',
          justCompleted360: false,
        );
      }
      if (subCounts.special >= ChelleCycle.maxSpecialBites) {
        return (
          ok: false,
          error: 'سهمیه ۷ لقمه ویژه در این چله تمام شده است.',
          justCompleted360: false,
        );
      }
    }

    if (biteType == BiteType.emergency) {
      if (!track.hasEmergencyBite) {
        return (
          ok: false,
          error: 'این ملکه لقمه اضطراری ندارد.',
          justCompleted360: false,
        );
      }
      if (subCounts.emergency >= ChelleCycle.maxEmergencyBites) {
        return (
          ok: false,
          error: 'سهمیه ۱ لقمه اضطراری در این چله تمام شده است.',
          justCompleted360: false,
        );
      }
    }

    final dKey = JalaliUtils.addDays(track.startDate, dayNumber - 1);
    await _db.upsertMasteryLog(MasteryDayLog(
      trackId: track.id!,
      dayNumber: dayNumber,
      dateKey: dKey,
      biteType: biteType,
      updatedAt: DateTime.now().toIso8601String(),
    ));
    await _reloadData();

    final completedCount = masteryLogs
        .where((l) => l.trackId == track.id && l.biteType.isCompleted)
        .length;
    var finished = false;
    if (completedCount >= MasteryTrack.totalDays &&
        track.status == CycleStatus.active) {
      await _db.updateMasteryTrack(track.copyWith(status: CycleStatus.completed));
      await _reloadData();
      finished = true;
    }
    notifyListeners();
    return (ok: true, error: null, justCompleted360: finished);
  }

  Future<void> clearMasteryDay(int trackId, int dayNumber) async {
    await _db.deleteMasteryLog(trackId, dayNumber);
    await _reloadData();
    notifyListeners();
  }

  // -------------------- جدول مدیریت مالی --------------------

  Future<void> saveFinanceExpense(FinanceExpenseItem item) async {
    if (item.id == null) {
      await _db.insertFinanceExpense(item);
    } else {
      await _db.updateFinanceExpense(item);
    }
    await _reloadData();
    notifyListeners();
  }

  Future<void> deleteFinanceExpense(int id) async {
    await _db.deleteFinanceExpense(id);
    await _reloadData();
    notifyListeners();
  }

  // -------------------- هدف‌نویسی و محاسبه ۳ماهه --------------------

  Future<int> saveQuarterlyPlan(QuarterlyPlan plan) async {
    int id;
    if (plan.id == null) {
      id = await _db.insertQuarterlyPlan(plan);
    } else {
      await _db.updateQuarterlyPlan(plan);
      id = plan.id!;
    }
    await _reloadData();
    notifyListeners();
    return id;
  }

  Future<void> deleteQuarterlyPlan(int id) async {
    await _db.deleteQuarterlyPlan(id);
    await _reloadData();
    notifyListeners();
  }

  // -------------------- برنامه‌ریزی و محاسبه سالیانه --------------------

  Future<void> saveYearlyPlanRow(YearlyPlanRow row) async {
    if (row.id == null) {
      await _db.insertYearlyPlanRow(row);
    } else {
      await _db.updateYearlyPlanRow(row);
    }
    await _reloadData();
    notifyListeners();
  }

  Future<void> deleteYearlyPlanRow(int id) async {
    await _db.deleteYearlyPlanRow(id);
    await _reloadData();
    notifyListeners();
  }

  Future<void> saveYearlyReview(YearlyReview review) async {
    await _db.upsertYearlyReview(review);
    await _reloadData();
    notifyListeners();
  }

  // -------------------- برنامه‌ریزی روزانه --------------------

  Future<void> saveDailyPlanTask(DailyPlanTask task) async {
    if (task.id == null) {
      await _db.insertDailyPlanTask(task);
    } else {
      await _db.updateDailyPlanTask(task);
    }
    await _reloadData();
    notifyListeners();
  }

  Future<void> deleteDailyPlanTask(int id) async {
    await _db.deleteDailyPlanTask(id);
    await _reloadData();
    notifyListeners();
  }

  Future<void> moveDailyTaskToDate(DailyPlanTask task, String targetDateKey) async {
    await _db.insertDailyPlanTask(DailyPlanTask(
      dateKey: targetDateKey,
      slot: task.slot,
      title: task.title,
      predictedTime: task.predictedTime,
      actualTime: '',
      status: DailyTaskStatus.pending,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await _reloadData();
    notifyListeners();
  }

  Future<void> saveDailyPlanReflection(DailyPlanReflection reflection) async {
    await _db.upsertDailyPlanReflection(reflection);
    await _reloadData();
    notifyListeners();
  }

  // -------------------- چک لیست انگیزه --------------------

  bool isMotivationCheckedToday(String itemTitle) {
    return motivationLogs.any(
      (l) => l.dateKey == todayKey && l.itemTitle == itemTitle,
    );
  }

  Future<void> toggleMotivationItemToday(String itemTitle, bool checked) async {
    await _db.toggleMotivationItem(
      dateKey: todayKey,
      itemTitle: itemTitle,
      checked: checked,
    );
    await _reloadData();
    notifyListeners();
  }

  // -------------------- تاکتیک‌های شیطان --------------------

  Future<void> addSatanTactic({
    required int habitId,
    required String tacticName,
    required String solutionText,
  }) async {
    await _db.insertSatanTactic(SatanTacticEntry(
      habitId: habitId,
      tacticName: tacticName,
      solutionText: solutionText.trim(),
      dateKey: todayKey,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await _reloadData();
    await rescheduleNotifications();
    notifyListeners();
  }

  Future<void> updateSatanTactic(SatanTacticEntry entry) async {
    await _db.updateSatanTactic(entry);
    await _reloadData();
    await rescheduleNotifications();
    notifyListeners();
  }

  Future<void> deleteSatanTactic(int id) async {
    await _db.deleteSatanTactic(id);
    await _reloadData();
    await rescheduleNotifications();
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
    await rescheduleNotifications();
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
      await rescheduleNotifications();
      notifyListeners();
      return (ok: true, message: 'پشتیبان با موفقیت بازیابی شد.');
    } catch (e) {
      return (ok: false, message: 'خطا در خواندن فایل پشتیبان: $e');
    }
  }
}
