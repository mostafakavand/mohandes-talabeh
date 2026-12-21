import 'package:flutter_test/flutter_test.dart';
import 'package:chelle_habits/data/preset_habits.dart';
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
}
