import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/chelle_engine.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/list_ext.dart';
import '../widgets/charts.dart';

class StatsTab extends StatelessWidget {
  final AppController controller;
  final GlobalKey? overviewKey;
  final GlobalKey? chartsKey;

  const StatsTab({
    super.key,
    required this.controller,
    this.overviewKey,
    this.chartsKey,
  });

  @override
  Widget build(BuildContext context) {
    final completedChellesTotal = controller.cycles
        .where((c) => c.status == CycleStatus.completed)
        .length;
    final brokenTotal = controller.cycles
            .where((c) => c.status == CycleStatus.broken)
            .length +
        controller.habits.fold<int>(0, (sum, h) => sum + h.initialFailures);

    var smallCount = 0;
    var specialCount = 0;
    var emergencyCount = 0;
    for (final log in controller.logs) {
      switch (log.biteType) {
        case BiteType.small:
          smallCount++;
        case BiteType.special:
          specialCount++;
        case BiteType.emergency:
          emergencyCount++;
        case BiteType.missed:
          break;
      }
    }
    final successfulDaysTotal = smallCount + specialCount + emergencyCount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        GridView.count(
          key: overviewKey,
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            _MetricCard(
              title: 'چله‌های موفق',
              value: toPersianDigits(completedChellesTotal),
              icon: Icons.workspace_premium_rounded,
              color: AppColors.gold,
            ),
            _MetricCard(
              title: 'کل شکست‌ها (ریست)',
              value: toPersianDigits(brokenTotal),
              icon: Icons.restart_alt_rounded,
              color: AppColors.danger,
            ),
            _MetricCard(
              title: 'روزهای ثبت‌شده موفق',
              value: toPersianDigits(successfulDaysTotal),
              icon: Icons.check_circle_rounded,
              color: AppColors.smallBite,
            ),
            _MetricCard(
              title: 'عادت‌های جدول الف',
              value: toPersianDigits(controller.habits.length),
              icon: Icons.menu_book_rounded,
              color: AppColors.lapis,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Column(
          key: chartsKey,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BiteDistributionChart(
              smallCount: smallCount,
              specialCount: specialCount,
              emergencyCount: emergencyCount,
            ),
            const SizedBox(height: 14),
            DailyActivityChart(
              logs: controller.logs,
              todayKey: controller.todayKey,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'کارنامه و تعداد شکست‌ها به تفکیک هر عادت',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        if (controller.habits.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'پس از افزودن عادت در جدول الف، آمار دقیق هر عادت اینجا نمایش داده می‌شود.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          )
        else
          ...controller.habits.map((habit) {
            final habitCycles =
                controller.cycles.where((c) => c.habitId == habit.id).toList();
            final active = habitCycles.firstWhereOrNull(
              (c) => c.status == CycleStatus.active,
            );
            final completedChelles = habitCycles
                .where((c) => c.status == CycleStatus.completed)
                .length;
            final failures = habitCycles
                    .where((c) => c.status == CycleStatus.broken)
                    .length +
                habit.initialFailures;

            final completedDaysInActive = active?.id == null
                ? 0
                : ChelleEngine.completedDaysInCycle(
                    active!.id!,
                    controller.logs,
                  );
            final activeCounts = active?.id == null
                ? (small: 0, special: 0, emergency: 0)
                : ChelleEngine.countBitesInCycle(active!.id!, controller.logs);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          habit.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: failures > 0
                              ? AppColors.dangerSoft
                              : AppColors.smallBiteSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          toPersianDigits('$failures بار شکست و شروع مجدد'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: failures > 0
                                ? AppColors.danger
                                : AppColors.smallBite,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (active != null) ...[
                    Row(
                      children: [
                        Text(
                          toPersianDigits(
                            'چله ${active.cycleNumber} (تلاش ${active.attemptNumber}): $completedDaysInActive از ۴۰ روز',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.turquoise,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          toPersianDigits(
                            'ویژه ${activeCounts.special}/۷ • اضطراری ${activeCounts.emergency}/۱',
                          ),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (completedDaysInActive / ChelleCycle.totalDays)
                            .clamp(0.0, 1.0),
                        minHeight: 7,
                        backgroundColor: AppColors.surfaceWarm,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.turquoise,
                        ),
                      ),
                    ),
                  ] else
                    const Text(
                      'در حال حاضر در چله فعال نیست',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    toPersianDigits('تعداد چله‌های کامل‌شده: $completedChelles'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.gold,
                    ),
                  ),
                  if (controller.analyses.any((a) => a.habitId == habit.id)) ...[
                    const SizedBox(height: 10),
                    ...controller.analyses
                        .where((a) => a.habitId == habit.id)
                        .map((a) => Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceWarm.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    toPersianDigits(
                                      'تحلیل روز ${a.milestoneDay}ام چله:',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.lapis,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'قوت: ${a.strengths}',
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                  Text(
                                    'ضعف: ${a.weaknesses}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                  ],
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
