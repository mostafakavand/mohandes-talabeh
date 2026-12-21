import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/chelle_engine.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/list_ext.dart';
import '../widgets/celebration_card_dialog.dart';
import '../widgets/charts.dart';
import '../widgets/motion.dart';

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
    final pal = context.pal;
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

    final insights = ChelleEngine.computeSmartInsights(
      cycles: controller.cycles,
      logs: controller.logs,
      satanTactics: controller.satanTactics,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 118),
      children: [
        StaggeredEntrance(
          index: 0,
          child: GridView.count(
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
                color: pal.gold,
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
                color: pal.lapis,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // تحلیل هوشمند الگوهای استمرار و شکست
        StaggeredEntrance(
          index: 1,
          child: _SmartInsightsCard(insights: insights),
        ),

        const SizedBox(height: 14),
        StaggeredEntrance(
          index: 2,
          child: Column(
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
        ),
        const SizedBox(height: 18),
        Text(
          'کارنامه، ماتریس ۴۰ روزه و شکست‌های هر عادت',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        if (controller.habits.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: pal.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pal.border),
            ),
            child: Text(
              'پس از افزودن عادت در جدول الف، آمار دقیق و نقشه ۴۰ روزه هر عادت اینجا نمایش داده می‌شود.',
              textAlign: TextAlign.center,
              style: TextStyle(color: pal.textSecondary),
            ),
          )
        else
          ...List.generate(controller.habits.length, (i) {
            final habit = controller.habits[i];
            final habitCycles =
                controller.cycles.where((c) => c.habitId == habit.id).toList();
            final active = habitCycles.firstWhereOrNull(
              (c) => c.status == CycleStatus.active,
            );
            final completedCycles = habitCycles
                .where((c) => c.status == CycleStatus.completed)
                .toList()
              ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
            final completedChelles = completedCycles.length;
            final latestCompleted =
                completedCycles.isNotEmpty ? completedCycles.first : null;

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

            final latestDoneCounts = latestCompleted?.id == null
                ? (small: 0, special: 0, emergency: 0)
                : ChelleEngine.countBitesInCycle(
                    latestCompleted!.id!,
                    controller.logs,
                  );

            return StaggeredEntrance(
              index: i + 3,
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: pal.border),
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
                                ? pal.dangerSoft
                                : pal.smallBiteSoft,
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
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: pal.turquoise,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            toPersianDigits(
                              'ویژه ${activeCounts.special}/۷ • اضطراری ${activeCounts.emergency}/۱',
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color: pal.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AnimatedGradientProgress(
                        value: (completedDaysInActive / ChelleCycle.totalDays)
                            .clamp(0.0, 1.0),
                        height: 7,
                      ),
                      const SizedBox(height: 12),
                      Chelle40Matrix(
                        cycle: active,
                        allLogs: controller.logs,
                        todayKey: controller.todayKey,
                      ),
                    ] else
                      Text(
                        'در حال حاضر در چله فعال نیست',
                        style: TextStyle(
                          fontSize: 12,
                          color: pal.textSecondary,
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          toPersianDigits(
                            'تعداد چله‌های کامل‌شده: $completedChelles',
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: pal.gold,
                          ),
                        ),
                        const Spacer(),
                        if (latestCompleted != null)
                          TextButton.icon(
                            onPressed: () => showCycleCertificateDialog(
                              context,
                              habit: habit,
                              cycle: latestCompleted,
                              smallCount: latestDoneCounts.small,
                              specialCount: latestDoneCounts.special,
                              emergencyCount: latestDoneCounts.emergency,
                            ),
                            icon: Icon(
                              Icons.workspace_premium_rounded,
                              size: 16,
                              color: pal.gold,
                            ),
                            label: Text(
                              'کارنامه افتخار چله',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: pal.gold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (controller.analyses
                        .any((a) => a.habitId == habit.id)) ...[
                      const SizedBox(height: 8),
                      ...controller.analyses
                          .where((a) => a.habitId == habit.id)
                          .map((a) => Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color:
                                      pal.surfaceWarm.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      toPersianDigits(
                                        'تحلیل روز ${a.milestoneDay}ام چله:',
                                      ),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: pal.lapis,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'قوت: ${a.strengths}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: pal.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'ضعف: ${a.weaknesses}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: pal.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                    ],
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _SmartInsightsCard extends StatelessWidget {
  final SmartHabitInsights insights;

  const _SmartInsightsCard({required this.insights});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: pal.turquoiseSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.insights_rounded,
                  color: pal.turquoise,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'تحلیل هوشمند الگوهای چله',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InsightRow(
            icon: Icons.local_fire_department_rounded,
            color: AppColors.smallBite,
            label: 'رکورد طولانی‌ترین پیوستگی:',
            value: insights.longestStreakDays == 0
                ? 'هنوز ثبت نشده'
                : toPersianDigits('${insights.longestStreakDays} روز پیاپی'),
          ),
          const SizedBox(height: 8),
          _InsightRow(
            icon: Icons.calendar_today_rounded,
            color: AppColors.specialBite,
            label: 'پُرچالش‌ترین روز هفته:',
            value: insights.weakestWeekdayCount == 0
                ? 'داده‌ای ثبت نشده'
                : toPersianDigits(
                    '${insights.weakestWeekdayLabel} (${insights.weakestWeekdayCount} مورد چالش)',
                  ),
          ),
          const SizedBox(height: 8),
          _InsightRow(
            icon: Icons.timeline_rounded,
            color: pal.lapis,
            label: 'بازه حساس‌تر چله:',
            value: insights.weakestQuarterCount == 0
                ? 'هنوز مشخص نیست'
                : insights.weakestQuarterLabel!,
          ),
          const SizedBox(height: 8),
          _InsightRow(
            icon: Icons.shield_rounded,
            color: AppColors.danger,
            label: 'پرتکرارترین تاکتیک شیطان:',
            value: insights.topSatanTactic == null
                ? 'موردی ثبت نشده'
                : toPersianDigits(
                    '${insights.topSatanTactic} (${insights.topSatanTacticCount} بار)',
                  ),
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _InsightRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: pal.textSecondary),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: pal.textPrimary,
            ),
          ),
        ),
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
    final pal = context.pal;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: pal.border),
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
                  color: color.withValues(alpha: 0.14),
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
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: pal.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
