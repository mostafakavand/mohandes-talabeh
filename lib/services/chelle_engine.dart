import '../models/models.dart';
import '../utils/jalali_utils.dart';

class ChelleEngine {
  ChelleEngine._();

  /// فهرست روزهای تحلیل یک چله ۴۰ روزه بر اساس فاصله تنظیمی کاربر (پیش‌فرض هر ۱۰ روز => ۱۰، ۲۰، ۳۰، ۴۰)
  static List<int> milestoneDaysForInterval(int intervalDays) {
    final step = intervalDays.clamp(2, ChelleCycle.totalDays);
    final list = <int>[];
    for (var d = step; d <= ChelleCycle.totalDays; d += step) {
      list.add(d);
    }
    return list;
  }

  /// بررسی تعداد سهمیه مصرف‌شده در یک چله (با امکان نادیده‌گرفتن یک روز در حال ویرایش)
  static ({int small, int special, int emergency}) countBitesInCycle(
    int cycleId,
    List<HabitLog> allLogs, {
    String? excludeDateKey,
  }) {
    var small = 0;
    var special = 0;
    var emergency = 0;

    for (final log in allLogs) {
      if (log.cycleId != cycleId) continue;
      if (excludeDateKey != null && log.dateKey == excludeDateKey) continue;
      switch (log.biteType) {
        case BiteType.small:
          small++;
        case BiteType.special:
          special++;
        case BiteType.emergency:
          emergency++;
        case BiteType.missed:
          break;
      }
    }
    return (small: small, special: special, emergency: emergency);
  }

  /// بررسی مجاز بودن ثبت یک نوع لقمه در چله مشخص
  static String? validateBiteQuota({
    required int cycleId,
    required String dateKey,
    required BiteType newBite,
    required List<HabitLog> allLogs,
  }) {
    if (newBite == BiteType.small || newBite == BiteType.missed) {
      return null;
    }
    final counts = countBitesInCycle(
      cycleId,
      allLogs,
      excludeDateKey: dateKey,
    );
    if (newBite == BiteType.special &&
        counts.special >= ChelleCycle.maxSpecialBites) {
      return 'سهمیه ۷ لقمه ویژه در این چله تمام شده است.';
    }
    if (newBite == BiteType.emergency &&
        counts.emergency >= ChelleCycle.maxEmergencyBites) {
      return 'سهمیه ۱ لقمه اضطراری در این چله تمام شده است.';
    }
    return null;
  }

  /// محاسبه تعداد روزهای انجام‌شده معتبر در یک چله
  static int completedDaysInCycle(int cycleId, List<HabitLog> allLogs) {
    final completedDates = <String>{};
    for (final log in allLogs) {
      if (log.cycleId == cycleId && log.biteType.isCompleted) {
        completedDates.add(log.dateKey);
      }
    }
    return completedDates.length;
  }

  /// آیا چله به ۴۰ روز کامل رسیده است؟
  /// چله وقتی کامل است که از روز شروع تا روز ۳۹ام (مجموعاً ۴۰ روز پیوسته) هر ۴۰ روز ثبت معتبر داشته باشند.
  static bool isCycleComplete40Days(ChelleCycle cycle, List<HabitLog> allLogs) {
    final logsByDate = <String, HabitLog>{};
    for (final log in allLogs) {
      if (log.cycleId == cycle.id) {
        logsByDate[log.dateKey] = log;
      }
    }
    for (var offset = 0; offset < ChelleCycle.totalDays; offset++) {
      final d = JalaliUtils.addDays(cycle.startDate, offset);
      final log = logsByDate[d];
      if (log == null || !log.biteType.isCompleted) {
        return false;
      }
    }
    return true;
  }

  /// استخراج روزهای ثبت‌نشده از گذشته (قبل از ساعت ۱۲ شب دیشب) برای هر چله فعال
  static List<PendingResetItem> findPendingResets({
    required List<Habit> habits,
    required List<ChelleCycle> cycles,
    required List<HabitLog> logs,
    required String todayKey,
  }) {
    final yesterdayKey = JalaliUtils.addDays(todayKey, -1);
    final habitById = {for (final h in habits) if (h.id != null) h.id!: h};
    final result = <PendingResetItem>[];

    for (final cycle in cycles) {
      if (cycle.status != CycleStatus.active || cycle.id == null) continue;
      final habit = habitById[cycle.habitId];
      if (habit == null) continue;

      if (cycle.startDate.compareTo(yesterdayKey) > 0) {
        continue; // این چله از امروز شروع شده است
      }

      final cycleLogsByDate = <String, HabitLog>{};
      for (final log in logs) {
        if (log.cycleId == cycle.id) {
          cycleLogsByDate[log.dateKey] = log;
        }
      }

      final missingDates = <String>[];
      final totalPastDays = JalaliUtils.daysBetween(cycle.startDate, yesterdayKey) + 1;
      final cappedDays = totalPastDays.clamp(0, ChelleCycle.totalDays);

      for (var i = 0; i < cappedDays; i++) {
        final d = JalaliUtils.addDays(cycle.startDate, i);
        final existing = cycleLogsByDate[d];
        if (existing == null || existing.biteType == BiteType.missed) {
          missingDates.add(d);
        }
      }

      if (missingDates.isNotEmpty) {
        result.add(PendingResetItem(
          habit: habit,
          cycle: cycle,
          missingDates: missingDates,
        ));
      }
    }

    return result;
  }

  /// پیدا کردن چله‌ای که در تاریخ مشخص برای یک عادت برقرار بوده است
  static ChelleCycle? findCycleForHabitOnDate({
    required int habitId,
    required String dateKey,
    required List<ChelleCycle> cycles,
    required String todayKey,
  }) {
    final habitCycles = cycles
        .where((c) => c.habitId == habitId)
        .toList()
      ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));

    for (final c in habitCycles) {
      if (dateKey.compareTo(c.startDate) < 0) continue;
      if (c.status == CycleStatus.active) {
        if (dateKey.compareTo(todayKey) <= 0) return c;
      } else if (c.endDate != null) {
        if (dateKey.compareTo(c.endDate!) <= 0) return c;
      }
    }
    return null;
  }

  /// محاسبه خلاصه پیشرفت چله فعلی برای هر عادت فعال
  static List<HabitCycleProgress> buildActiveProgressList({
    required List<Habit> habits,
    required List<ChelleCycle> cycles,
    required List<HabitLog> logs,
    required String todayKey,
  }) {
    final habitById = {for (final h in habits) if (h.id != null) h.id!: h};
    final list = <HabitCycleProgress>[];

    for (final cycle in cycles) {
      if (cycle.status != CycleStatus.active || cycle.id == null) continue;
      final habit = habitById[cycle.habitId];
      if (habit == null) continue;

      final counts = countBitesInCycle(cycle.id!, logs);
      final completedDays = completedDaysInCycle(cycle.id!, logs);
      final rawDay = JalaliUtils.daysBetween(cycle.startDate, todayKey) + 1;
      final currentDay = rawDay.clamp(1, ChelleCycle.totalDays);

      final failuresCount = cycles
              .where((c) =>
                  c.habitId == habit.id && c.status == CycleStatus.broken)
              .length +
          habit.initialFailures;
      final completedChellesCount = cycles
          .where((c) =>
              c.habitId == habit.id && c.status == CycleStatus.completed)
          .length;

      list.add(HabitCycleProgress(
        habit: habit,
        cycle: cycle,
        currentDayNumber: currentDay,
        completedDaysInCycle: completedDays,
        smallUsed: counts.small,
        specialUsed: counts.special,
        emergencyUsed: counts.emergency,
        failuresCount: failuresCount,
        completedChellesCount: completedChellesCount,
      ));
    }

    return list;
  }
}
