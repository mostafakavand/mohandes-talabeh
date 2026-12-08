import 'package:flutter_test/flutter_test.dart';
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
  });
}
