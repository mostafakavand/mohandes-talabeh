import '../models/extended_models.dart';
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
    ChelleCycle? cycle,
  }) {
    if (newBite == BiteType.small || newBite == BiteType.missed) {
      return null;
    }
    if (newBite == BiteType.emergency &&
        cycle != null &&
        !cycle.hasEmergencyBite) {
      return 'این عادت لقمه اضطراری ندارد.';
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

  /// تحلیل هوشمند الگوهای استمرار، بازه‌های چالش‌برانگیز و تاکتیک‌های پرتکرار شیطان
  static SmartHabitInsights computeSmartInsights({
    required List<ChelleCycle> cycles,
    required List<HabitLog> logs,
    required List<SatanTacticEntry> satanTactics,
  }) {
    final cycleById = {for (final c in cycles) if (c.id != null) c.id!: c};

    // ۱. محاسبه بیشترین استمرار پیوسته (Longest Streak)
    final logsByCycle = <int, Set<String>>{};
    var totalNotes = 0;
    for (final l in logs) {
      if ((l.note ?? '').trim().isNotEmpty) {
        totalNotes++;
      }
      if (l.biteType.isCompleted) {
        logsByCycle.putIfAbsent(l.cycleId, () => <String>{}).add(l.dateKey);
      }
    }

    var longestStreak = 0;
    for (final dateSet in logsByCycle.values) {
      final sorted = dateSet.toList()..sort();
      var currentRun = 0;
      String? prev;
      for (final d in sorted) {
        if (prev != null && JalaliUtils.daysBetween(prev, d) == 1) {
          currentRun++;
        } else {
          currentRun = 1;
        }
        if (currentRun > longestStreak) longestStreak = currentRun;
        prev = d;
      }
    }

    // ۲. تحلیل روزهای چالش (شکست‌ها و روزهای پرفشار ویژه/اضطراری) بر اساس روز هفته و دهه چله
    final weekdayChallenge = List<int>.filled(7, 0);
    final quarterChallenge = List<int>.filled(4, 0);

    void recordChallengeDate(String dateKey, String? cycleStart) {
      try {
        final j = JalaliUtils.toJalali(dateKey);
        final wIdx = JalaliUtils.persianWeekdayIndex(j);
        weekdayChallenge[wIdx]++;
        if (cycleStart != null) {
          final dayInCycle =
              (JalaliUtils.daysBetween(cycleStart, dateKey) + 1).clamp(1, 40);
          final qIdx = ((dayInCycle - 1) ~/ 10).clamp(0, 3);
          quarterChallenge[qIdx]++;
        }
      } catch (_) {}
    }

    for (final c in cycles) {
      if (c.status == CycleStatus.broken && c.endDate != null) {
        recordChallengeDate(c.endDate!, c.startDate);
      }
    }
    for (final l in logs) {
      if (l.biteType == BiteType.missed ||
          l.biteType == BiteType.special ||
          l.biteType == BiteType.emergency) {
        recordChallengeDate(l.dateKey, cycleById[l.cycleId]?.startDate);
      }
    }

    String? weakestWeekday;
    var weakestWeekdayCount = 0;
    for (var i = 0; i < 7; i++) {
      if (weekdayChallenge[i] > weakestWeekdayCount) {
        weakestWeekdayCount = weekdayChallenge[i];
        weakestWeekday = '${JalaliUtils.weekdayNames[i]}‌ها';
      }
    }

    const quarterLabels = [
      'دهه اول چله (روز ۱ تا ۱۰)',
      'دهه دوم چله (روز ۱۱ تا ۲۰)',
      'دهه سوم چله (روز ۲۱ تا ۳۰)',
      'دهه چهارم چله (روز ۳۱ تا ۴۰)',
    ];
    String? weakestQuarter;
    var weakestQuarterCount = 0;
    for (var i = 0; i < 4; i++) {
      if (quarterChallenge[i] > weakestQuarterCount) {
        weakestQuarterCount = quarterChallenge[i];
        weakestQuarter = quarterLabels[i];
      }
    }

    // ۳. پرتکرارترین تاکتیک شیطان
    final tacticFreq = <String, int>{};
    for (final t in satanTactics) {
      tacticFreq[t.tacticName] = (tacticFreq[t.tacticName] ?? 0) + 1;
    }
    String? topTactic;
    var topTacticCount = 0;
    for (final entry in tacticFreq.entries) {
      if (entry.value > topTacticCount) {
        topTacticCount = entry.value;
        topTactic = entry.key;
      }
    }

    return SmartHabitInsights(
      longestStreakDays: longestStreak,
      weakestWeekdayLabel: weakestWeekday,
      weakestWeekdayCount: weakestWeekdayCount,
      weakestQuarterLabel: weakestQuarter,
      weakestQuarterCount: weakestQuarterCount,
      topSatanTactic: topTactic,
      topSatanTacticCount: topTacticCount,
      totalNotesCount: totalNotes,
    );
  }

  /// محاسبه خودکار هشدارهای جدول تحلیل‌ها (ویژه/اضطراری زودهنگام و بیش از حد)
  static ({
    bool earlySpecial,
    bool earlyEmergency,
    bool excessiveSpecial,
    bool excessiveEmergency,
  }) computeCycleWarningFlags({
    required ChelleCycle cycle,
    required List<HabitLog> logs,
    required String todayKey,
  }) {
    final cycleLogs = logs.where((l) => l.cycleId == cycle.id).toList();
    var earlySpecial = false;
    var earlyEmergency = false;
    var specialCount = 0;
    var emergencyCount = 0;

    for (final l in cycleLogs) {
      final day = JalaliUtils.daysBetween(cycle.startDate, l.dateKey) + 1;
      if (l.biteType == BiteType.special) {
        specialCount++;
        if (day <= 10) earlySpecial = true;
      } else if (l.biteType == BiteType.emergency) {
        emergencyCount++;
        if (day <= 15) earlyEmergency = true;
      }
    }

    final elapsed =
        (JalaliUtils.daysBetween(cycle.startDate, todayKey) + 1).clamp(1, 40);
    final excessiveSpecial = specialCount >= ChelleCycle.maxSpecialBites ||
        (elapsed <= 20 && specialCount >= 5) ||
        (elapsed <= 10 && specialCount >= 3);
    final excessiveEmergency =
        emergencyCount >= ChelleCycle.maxEmergencyBites && elapsed <= 20;

    return (
      earlySpecial: earlySpecial,
      earlyEmergency: earlyEmergency,
      excessiveSpecial: excessiveSpecial,
      excessiveEmergency: excessiveEmergency,
    );
  }

  /// شنبه آغازین هفته شمسی برای یک تاریخ مشخص (برای جدول مشارطه و محاسبه)
  static String weekStartSaturdayKey(String dateKey) {
    final j = JalaliUtils.toJalali(dateKey);
    final wd = JalaliUtils.persianWeekdayIndex(j); // 0 = شنبه .. 6 = جمعه
    return JalaliUtils.addDays(dateKey, -wd);
  }

  /// بررسی تعداد لقمه ویژه و اضطراری مصرف‌شده در یک چله مشخص (۱ تا ۹) از مسیر ملکه‌سازی/تثبیت
  static ({int small, int special, int emergency}) countMasteryBitesInSubChelle({
    required int trackId,
    required int chelleIndexZeroBased, // 0..8
    required List<MasteryDayLog> logs,
    int? excludeDayNumber,
  }) {
    final minDay = chelleIndexZeroBased * 40 + 1;
    final maxDay = (chelleIndexZeroBased + 1) * 40;
    var small = 0;
    var special = 0;
    var emergency = 0;

    for (final l in logs) {
      if (l.trackId != trackId) continue;
      if (excludeDayNumber != null && l.dayNumber == excludeDayNumber) continue;
      if (l.dayNumber < minDay || l.dayNumber > maxDay) continue;
      switch (l.biteType) {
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
}
