import 'package:flutter_test/flutter_test.dart';
import 'package:chelle_habits/data/preset_habits.dart';
import 'package:chelle_habits/models/extended_models.dart';
import 'package:chelle_habits/models/models.dart';
import 'package:chelle_habits/services/chelle_engine.dart';
import 'package:chelle_habits/services/update_service.dart';
import 'package:chelle_habits/utils/jalali_utils.dart';

void main() {
  group('ChelleEngine business rules', () {
    const habitA = Habit(
      id: 1,
      title: 'تلاوت قرآن',
      category: 'معنوی',
      smallBite: 'یک صفحه',
      specialBite: 'نصف صفحه',
      emergencyBite: 'پنج آیه',
      createdAt: '2026-01-01T00:00:00Z',
    );

    const habitB = Habit(
      id: 2,
      title: 'پیاده‌روی',
      category: 'سلامت',
      smallBite: '۲۰ دقیقه',
      specialBite: '۱۰ دقیقه',
      emergencyBite: '۳ دقیقه',
      createdAt: '2026-01-01T00:00:00Z',
    );

    const cycleA = ChelleCycle(
      id: 10,
      habitId: 1,
      cycleNumber: 1,
      attemptNumber: 1,
      startDate: '2026-03-21',
      status: CycleStatus.active,
      smallBite: 'یک صفحه',
      specialBite: 'نصف صفحه',
      emergencyBite: 'پنج آیه',
      createdAt: '2026-03-21T00:00:00Z',
    );

    const cycleB = ChelleCycle(
      id: 20,
      habitId: 2,
      cycleNumber: 1,
      attemptNumber: 1,
      startDate: '2026-03-21',
      status: CycleStatus.active,
      smallBite: '۲۰ دقیقه',
      specialBite: '۱۰ دقیقه',
      emergencyBite: '۳ دقیقه',
      createdAt: '2026-03-21T00:00:00Z',
    );

    test('enforces max 7 special and max 1 emergency bite per habit cycle', () {
      final logs = [
        for (var i = 1; i <= 7; i++)
          HabitLog(
            id: i,
            habitId: 1,
            cycleId: 10,
            dateKey: JalaliUtils.addDays('2026-03-21', i - 1),
            biteType: BiteType.special,
            updatedAt: '',
          ),
        const HabitLog(
          id: 8,
          habitId: 1,
          cycleId: 10,
          dateKey: '2026-03-28',
          biteType: BiteType.emergency,
          updatedAt: '',
        ),
      ];

      expect(
        ChelleEngine.validateBiteQuota(
          cycleId: 10,
          dateKey: '2026-03-29',
          newBite: BiteType.special,
          allLogs: logs,
        ),
        isNotNull,
      );
      expect(
        ChelleEngine.validateBiteQuota(
          cycleId: 10,
          dateKey: '2026-03-29',
          newBite: BiteType.emergency,
          allLogs: logs,
        ),
        isNotNull,
      );
      expect(
        ChelleEngine.validateBiteQuota(
          cycleId: 10,
          dateKey: '2026-03-29',
          newBite: BiteType.small,
          allLogs: logs,
        ),
        isNull,
      );
      // Up to 7 special bites is valid when fewer than 7 are used
      expect(
        ChelleEngine.validateBiteQuota(
          cycleId: 10,
          dateKey: '2026-03-29',
          newBite: BiteType.special,
          allLogs: logs.sublist(0, 6),
        ),
        isNull,
      );
      // Habit B has its own separate quota!
      expect(
        ChelleEngine.validateBiteQuota(
          cycleId: 20,
          dateKey: '2026-03-29',
          newBite: BiteType.special,
          allLogs: logs,
        ),
        isNull,
      );
    });

    test('contains required Table A categories, motivation items, and satan tactics', () {
      expect(AppConstants.tableACategories.length, 10);
      expect(AppConstants.motivationItems.length, 16);
      expect(AppConstants.satanTactics.length, 9);
    });

    test('calculates milestone days based on interval and skips baselineDay', () {
      expect(ChelleEngine.milestoneDaysForInterval(10), [10, 20, 30, 40]);
      expect(ChelleEngine.milestoneDaysForInterval(14), [14, 28]);
      expect(ChelleEngine.milestoneDaysForInterval(20), [20, 40]);
    });

    test('detects unlogged yesterday independently per habit', () {
      final logs = [
        // Habit A logged yesterday, Habit B missed yesterday
        const HabitLog(
          id: 1,
          habitId: 1,
          cycleId: 10,
          dateKey: '2026-03-21',
          biteType: BiteType.small,
          updatedAt: '',
        ),
      ];

      final pending = ChelleEngine.findPendingResets(
        habits: const [habitA, habitB],
        cycles: const [cycleA, cycleB],
        logs: logs,
        todayKey: '2026-03-22',
      );

      expect(pending.length, 1);
      expect(pending.first.habit.id, 2);
      expect(pending.first.missingDates, ['2026-03-21']);
    });

    test('detects 40-day completion accurately', () {
      final logs = List.generate(
        40,
        (i) => HabitLog(
          id: i + 1,
          habitId: 1,
          cycleId: 10,
          dateKey: JalaliUtils.addDays('2026-03-21', i),
          biteType: i == 5 ? BiteType.special : BiteType.small,
          updatedAt: '',
        ),
      );

      expect(ChelleEngine.isCycleComplete40Days(cycleA, logs), isTrue);

      final incompleteLogs = logs.sublist(0, 39);
      expect(ChelleEngine.isCycleComplete40Days(cycleA, incompleteLogs), isFalse);
    });

    test('compares semantic versions accurately for updater', () {
      expect(UpdateService.isNewerVersion('v1.1.1', '1.1.0'), isTrue);
      expect(UpdateService.isNewerVersion('1.2.0', '1.1.0'), isTrue);
      expect(UpdateService.isNewerVersion('2.0.0', '1.9.9'), isTrue);
      expect(UpdateService.isNewerVersion('v1.1.0', '1.1.0'), isFalse);
      expect(UpdateService.isNewerVersion('1.0.9', '1.1.0'), isFalse);
    });

    test('computes smart insights for streak, weekday, quarter, and satan tactics', () {
      final logs = [
        for (var i = 0; i < 12; i++)
          HabitLog(
            id: i + 1,
            habitId: 1,
            cycleId: 10,
            dateKey: JalaliUtils.addDays('2026-03-21', i),
            biteType: i == 11 ? BiteType.special : BiteType.small,
            note: i == 11 ? 'روز پرکار' : null,
            updatedAt: '',
          ),
      ];
      final tactics = [
        const SatanTacticEntry(
          id: 1,
          habitId: 1,
          tacticName: 'تسویف',
          solutionText: 'شروع فوری',
          dateKey: '2026-03-25',
          createdAt: '',
        ),
        const SatanTacticEntry(
          id: 2,
          habitId: 1,
          tacticName: 'تسویف',
          solutionText: 'یادآوری هدف',
          dateKey: '2026-03-28',
          createdAt: '',
        ),
      ];

      final insights = ChelleEngine.computeSmartInsights(
        cycles: const [cycleA],
        logs: logs,
        satanTactics: tactics,
      );

      expect(insights.longestStreakDays, 12);
      expect(insights.weakestQuarterLabel, 'دهه دوم چله (روز ۱۱ تا ۲۰)');
      expect(insights.topSatanTactic, 'تسویف');
      expect(insights.topSatanTacticCount, 2);
      expect(insights.totalNotesCount, 1);
    });

    test('preserves note and v1.6 settings fields in serialization', () {
      const log = HabitLog(
        id: 5,
        habitId: 1,
        cycleId: 10,
        dateKey: '2026-03-25',
        biteType: BiteType.special,
        updatedAt: '2026-03-25T21:00:00Z',
        note: 'سفر کاری',
      );
      final roundTripLog = HabitLog.fromMap(log.toMap());
      expect(roundTripLog.note, 'سفر کاری');

      const settings = AppSettings(
        themeMode: 'dark',
        appPin: '1405',
        recoveryQuestion: 'نام شهر محل تولد شما چیست؟',
        recoveryAnswer: 'تهران',
        lastBackupReminderDismissedAt: '2026-03-25',
      );
      final roundTripSettings = AppSettings.fromJson(settings.toJson());
      expect(roundTripSettings.themeMode, 'dark');
      expect(roundTripSettings.appPin, '1405');
      expect(roundTripSettings.isLockEnabled, isTrue);
      expect(roundTripSettings.hasRecoveryQuestion, isTrue);
      expect(roundTripSettings.recoveryQuestion, 'نام شهر محل تولد شما چیست؟');
      expect(
        AppSettings.normalizeRecoveryAnswer('  كليد ١٢ يار '),
        'کلید 12 یار',
      );
      expect(roundTripSettings.lastBackupReminderDismissedAt, '2026-03-25');
    });

    test('includes all 24 preset course habits with valid categories and emergency rules', () {
      expect(PresetHabitsCatalog.all.length, 24);
      for (final preset in PresetHabitsCatalog.all) {
        expect(AppConstants.tableACategories.contains(preset.category), isTrue);
        expect(preset.title.trim().isNotEmpty, isTrue);
        expect(preset.smallBite.trim().isNotEmpty, isTrue);
        expect(preset.specialBite.trim().isNotEmpty, isTrue);
        expect(preset.emergencyBite.trim().isNotEmpty, isTrue);
      }

      const noEmergencyCycle = ChelleCycle(
        id: 50,
        habitId: 5,
        cycleNumber: 1,
        attemptNumber: 1,
        startDate: '2026-03-21',
        status: CycleStatus.active,
        smallBite: 'به همگام دروغ نگوید',
        specialBite: 'اگر دروغ گفت راست آن را بگوید',
        emergencyBite: 'ندارد',
        createdAt: '2026-03-21T00:00:00Z',
      );

      expect(noEmergencyCycle.hasEmergencyBite, isFalse);
      expect(
        ChelleEngine.validateBiteQuota(
          cycleId: 50,
          dateKey: '2026-03-22',
          newBite: BiteType.emergency,
          allLogs: const [],
          cycle: noEmergencyCycle,
        ),
        isNotNull,
      );
      expect(
        ChelleEngine.validateBiteQuota(
          cycleId: 50,
          dateKey: '2026-03-22',
          newBite: BiteType.special,
          allLogs: const [],
          cycle: noEmergencyCycle,
        ),
        isNull,
      );
    });
  });

  group('v2.0.0 extended models and ChelleEngine helpers', () {
    test('detects early and excessive bite warnings in computeCycleWarningFlags', () {
      const cycle = ChelleCycle(
        id: 100,
        habitId: 9,
        cycleNumber: 1,
        attemptNumber: 1,
        startDate: '2026-03-21',
        status: CycleStatus.active,
        smallBite: 'کوچک',
        specialBite: 'ویژه',
        emergencyBite: 'اضطراری',
        createdAt: '2026-03-21T00:00:00Z',
      );

      final warningLogs = [
        for (var i = 0; i < 7; i++)
          HabitLog(
            id: i + 1,
            habitId: 9,
            cycleId: 100,
            dateKey: JalaliUtils.addDays('2026-03-21', i + 2),
            biteType: BiteType.special,
            updatedAt: '',
          ),
        HabitLog(
          id: 99,
          habitId: 9,
          cycleId: 100,
          dateKey: JalaliUtils.addDays('2026-03-21', 10),
          biteType: BiteType.emergency,
          updatedAt: '',
        ),
      ];

      final flags = ChelleEngine.computeCycleWarningFlags(
        cycle: cycle,
        logs: warningLogs,
        todayKey: JalaliUtils.addDays('2026-03-21', 14),
      );
      expect(flags.earlySpecial, isTrue);
      expect(flags.earlyEmergency, isTrue);
      expect(flags.excessiveSpecial, isTrue);
      expect(flags.excessiveEmergency, isTrue);

      const cleanLogs = [
        HabitLog(
          id: 1,
          habitId: 9,
          cycleId: 100,
          dateKey: '2026-03-21',
          biteType: BiteType.small,
          updatedAt: '',
        ),
      ];
      final cleanFlags = ChelleEngine.computeCycleWarningFlags(
        cycle: cycle,
        logs: cleanLogs,
        todayKey: '2026-03-25',
      );
      expect(cleanFlags.earlySpecial, isFalse);
      expect(cleanFlags.earlyEmergency, isFalse);
      expect(cleanFlags.excessiveSpecial, isFalse);
      expect(cleanFlags.excessiveEmergency, isFalse);
    });

    test('computes Saturday week start and mastery sub-chelle counts', () {
      // 2026-03-21 برابر ۱ فروردین ۱۴۰۵ (شنبه)
      expect(ChelleEngine.weekStartSaturdayKey('2026-03-21'), '2026-03-21');
      expect(ChelleEngine.weekStartSaturdayKey('2026-03-25'), '2026-03-21');
      expect(ChelleEngine.weekStartSaturdayKey('2026-03-27'), '2026-03-21');

      final masteryLogs = [
        const MasteryDayLog(
          trackId: 7,
          dayNumber: 1,
          dateKey: '2026-03-21',
          biteType: BiteType.small,
          updatedAt: '',
        ),
        const MasteryDayLog(
          trackId: 7,
          dayNumber: 20,
          dateKey: '2026-04-09',
          biteType: BiteType.special,
          updatedAt: '',
        ),
        const MasteryDayLog(
          trackId: 7,
          dayNumber: 40,
          dateKey: '2026-04-29',
          biteType: BiteType.emergency,
          updatedAt: '',
        ),
        const MasteryDayLog(
          trackId: 7,
          dayNumber: 41,
          dateKey: '2026-04-30',
          biteType: BiteType.special,
          updatedAt: '',
        ),
      ];

      final sub1 = ChelleEngine.countMasteryBitesInSubChelle(
        trackId: 7,
        chelleIndexZeroBased: 0,
        logs: masteryLogs,
      );
      expect(sub1.small, 1);
      expect(sub1.special, 1);
      expect(sub1.emergency, 1);

      final sub2 = ChelleEngine.countMasteryBitesInSubChelle(
        trackId: 7,
        chelleIndexZeroBased: 1,
        logs: masteryLogs,
      );
      expect(sub2.small, 0);
      expect(sub2.special, 1);
      expect(sub2.emergency, 0);
    });

    test('uses PDF page 15 order for hijri months starting at Ramadan', () {
      expect(YearlyPlannerConstants.jalaliMonths.length, 12);
      expect(YearlyPlannerConstants.jalaliMonths.first, 'فروردین');
      expect(YearlyPlannerConstants.jalaliMonths.last, 'اسفند');
      expect(YearlyPlannerConstants.hijriMonths.length, 12);
      expect(YearlyPlannerConstants.hijriMonths.first, 'رمضان');
      expect(YearlyPlannerConstants.hijriMonths.last, 'شعبان');
    });

    test('serializes Habit finalBite, CycleAnalysis flags, and all extended models', () {
      const habit = Habit(
        id: 11,
        title: 'حفظ زبان',
        category: 'روابط اجتماعی',
        smallBite: 'سکوت',
        specialBite: 'استغفار',
        emergencyBite: 'ندارد',
        finalBite: 'تسلط کامل بر گفتار',
        createdAt: '2026-03-21T00:00:00Z',
      );
      expect(Habit.fromMap(habit.toMap()).finalBite, 'تسلط کامل بر گفتار');

      const analysis = CycleAnalysis(
        id: 3,
        habitId: 11,
        cycleId: 2,
        milestoneDay: 20,
        strengths: 'انگیزه بالا',
        weaknesses: 'کمبود خواب',
        earlySpecial: true,
        earlyEmergency: false,
        excessiveSpecial: true,
        excessiveEmergency: false,
        createdAt: '2026-04-09T00:00:00Z',
      );
      final rtAnalysis = CycleAnalysis.fromMap(analysis.toMap());
      expect(rtAnalysis.earlySpecial, isTrue);
      expect(rtAnalysis.earlyEmergency, isFalse);
      expect(rtAnalysis.excessiveSpecial, isTrue);
      expect(rtAnalysis.excessiveEmergency, isFalse);

      const mush = MusharatahEntry(
        weekStartDateKey: '2026-03-21',
        topicTitle: 'ترک غیبت',
        smallBite: 'صلوات هنگام شروع',
        dayIndex: 2,
        condFajr: true,
        calcZuhrDone: true,
        calcZuhrNote: 'خوب بود',
        updatedAt: '2026-03-23T12:00:00Z',
      );
      final rtMush = MusharatahEntry.fromMap(mush.toMap());
      expect(rtMush.topicTitle, 'ترک غیبت');
      expect(rtMush.condFajr, isTrue);
      expect(rtMush.calcZuhrNote, 'خوب بود');

      const track = MasteryTrack(
        habitId: 11,
        trackType: MasteryTrackType.stabilization,
        title: 'نماز اول وقت',
        finalBite: 'اقامه در اول وقت',
        startDate: '2026-03-21',
        attemptNumber: 2,
        createdAt: '2026-03-21T00:00:00Z',
      );
      final rtTrack = MasteryTrack.fromMap(track.toMap());
      expect(rtTrack.trackType, MasteryTrackType.stabilization);
      expect(rtTrack.attemptNumber, 2);

      const finance = FinanceExpenseItem(
        title: 'اشتراک اضافی',
        amountToman: 450000,
        dateKey: '2026-03-21',
        decision: FinanceDecision.delete,
        note: 'قابل حذف',
        createdAt: '2026-03-21T00:00:00Z',
      );
      final rtFinance = FinanceExpenseItem.fromMap(finance.toMap());
      expect(rtFinance.amountToman, 450000);
      expect(rtFinance.decision, FinanceDecision.delete);

      const quarterly = QuarterlyPlan(
        quarterTitle: 'بهار ۱۴۰۵',
        dateKey: '2026-03-21',
        godRelation: DomainQuarterGoals(
          goalM1: 'خواندن نماز شب',
          calcM1: '۲۰ شب موفق',
          finalConclusion: 'پیشرفت خوب',
        ),
        createdAt: '2026-03-21T00:00:00Z',
      );
      final rtQuarter = QuarterlyPlan.fromMap(quarterly.toMap());
      expect(rtQuarter.godRelation.goalM1, 'خواندن نماز شب');
      expect(rtQuarter.godRelation.finalConclusion, 'پیشرفت خوب');

      const yearlyRow = YearlyPlanRow(
        calendarType: YearlyCalendarType.hijri,
        yearLabel: '۱۴۴۸',
        title: 'تلاوت قرآن',
        months: {1: MonthPlanCell(text: 'ختم رمضان', done: true)},
        createdAt: '2026-03-21T00:00:00Z',
      );
      final rtYearlyRow = YearlyPlanRow.fromMap(yearlyRow.toMap());
      expect(rtYearlyRow.calendarType, YearlyCalendarType.hijri);
      expect(rtYearlyRow.months[1]?.done, isTrue);

      const yearlyRev = YearlyReview(
        yearLabel: '۱۴۰۵',
        godVictories: 'ثبات نماز',
        halalDefeats: 'احتیاط بیشتر',
        updatedAt: '2026-03-21T00:00:00Z',
      );
      final rtRev = YearlyReview.fromMap(yearlyRev.toMap());
      expect(rtRev.godVictories, 'ثبات نماز');
      expect(rtRev.halalDefeats, 'احتیاط بیشتر');

      const task = DailyPlanTask(
        dateKey: '2026-03-21',
        slot: DailyTimeSlot.afternoon,
        title: 'مطالعه فقه',
        predictedTime: '۱۶:۰۰',
        actualTime: '۱۶:۱۵',
        status: DailyTaskStatus.done,
        createdAt: '2026-03-21T00:00:00Z',
      );
      final rtTask = DailyPlanTask.fromMap(task.toMap());
      expect(rtTask.slot, DailyTimeSlot.afternoon);
      expect(rtTask.status, DailyTaskStatus.done);

      const refl = DailyPlanReflection(
        dateKey: '2026-03-21',
        doneAnalysis: 'تمرکز عالی',
        daySummary: 'روز پربرکت',
        updatedAt: '2026-03-21T22:00:00Z',
      );
      final rtRefl = DailyPlanReflection.fromMap(refl.toMap());
      expect(rtRefl.daySummary, 'روز پربرکت');
    });
  });
}
