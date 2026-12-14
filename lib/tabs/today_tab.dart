import 'package:flutter/material.dart';
import '../models/models.dart';
import '../screens/motivation_checklist_screen.dart';
import '../services/chelle_engine.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/app_toast.dart';
import '../widgets/modals.dart';
import '../widgets/past_chelle_wizard_dialog.dart';

class TodayTab extends StatefulWidget {
  final AppController controller;
  final VoidCallback onGoToTableA;
  final GlobalKey? summaryKey;
  final GlobalKey? habitsAreaKey;

  const TodayTab({
    super.key,
    required this.controller,
    required this.onGoToTableA,
    this.summaryKey,
    this.habitsAreaKey,
  });

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  late String _selectedDateKey;

  @override
  void initState() {
    super.initState();
    _selectedDateKey = widget.controller.todayKey;
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final todayKey = controller.todayKey;
    final entries = controller.entriesForDate(_selectedDateKey);
    final activeList = controller.activeProgressList;
    final pendingNext = controller.pendingNextChelles;

    final completedCount =
        entries.where((e) => e.log?.biteType.isCompleted ?? false).length;
    final totalCount = entries.length;
    final progressRatio = totalCount == 0 ? 0.0 : completedCount / totalCount;

    final stripDates = List.generate(
      7,
      (i) => JalaliUtils.addDays(todayKey, -(6 - i)),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        // کارت شمسه‌دار بالای صفحه امروز
        Container(
          key: widget.summaryKey,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [AppColors.turquoise, AppColors.lapis],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.turquoise.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: CustomPaint(
              painter: const ShamsehPatternPainter(
                color: Color(0x1EFFFFFF),
                strokeWidth: 1.2,
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _selectedDateKey == todayKey
                                      ? 'امروز • ${JalaliUtils.formatFull(_selectedDateKey)}'
                                      : JalaliUtils.formatFull(_selectedDateKey),
                                  style: const TextStyle(
                                    color: AppColors.goldSoft,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                totalCount == 0
                                    ? 'چله‌ای برای این روز فعال نیست'
                                    : toPersianDigits(
                                        '$completedCount از $totalCount عادت ثبت شد',
                                      ),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                toPersianDigits(
                                  'تعداد عادت‌های فعال در چله: ${activeList.length}',
                                ),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: progressRatio),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          builder: (context, val, _) {
                            return SizedBox(
                              width: 64,
                              height: 64,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CircularProgressIndicator(
                                    value: val,
                                    strokeWidth: 6.5,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.2),
                                    valueColor: const AlwaysStoppedAnimation(
                                      AppColors.goldSoft,
                                    ),
                                  ),
                                  Center(
                                    child: Text(
                                      toPersianDigits('${(val * 100).round()}٪'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // نوار جابجایی سریع بین ۷ روز اخیر شمسی
                    Row(
                      children: stripDates.map((dKey) {
                        final j = JalaliUtils.toJalali(dKey);
                        final wd = JalaliUtils
                            .weekdayShort[JalaliUtils.persianWeekdayIndex(j)];
                        final isSelected = dKey == _selectedDateKey;
                        final isToday = dKey == todayKey;

                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedDateKey = dKey),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 2.5),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                                border: isToday && !isSelected
                                    ? Border.all(
                                        color: AppColors.goldSoft
                                            .withValues(alpha: 0.7),
                                      )
                                    : null,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    wd,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? AppColors.textSecondary
                                          : Colors.white.withValues(alpha: 0.78),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    toPersianDigits(j.day),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? AppColors.turquoise
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // پیشنهاد چک‌لیست انگیزه پس از شکست‌های پی‌درپی
        if (controller.consecutiveFailureMotivationBanner) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.goldSoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.gold,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'از انجام عادت هات عقب موندی؟ چک لیست انگیزه رو یه نگاهی بنداز',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: controller.dismissMotivationBanner,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonal(
                    onPressed: () {
                      controller.dismissMotivationBanner();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MotivationChecklistScreen(
                            controller: controller,
                          ),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('باز کردن چک لیست انگیزه'),
                  ),
                ),
              ],
            ),
          ),
        ],

        // اعلان عادت‌هایی که چله ۴۰ روزه‌شان کامل شده و منتظر تنظیم چله بعدی هستند
        if (pendingNext.isNotEmpty) ...[
          const SizedBox(height: 14),
          ...pendingNext.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.gold),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.gold,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'چله عادت «${item.habit.title}» کامل شد! لقمه‌های چله بعدی را تنظیم کنید.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: () =>
                        showNextChelleSetupDialog(context, controller, item),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: const Text('تنظیم'),
                  ),
                ],
              ),
            ),
          ),
        ],

        const SizedBox(height: 18),

        if (entries.isEmpty)
          KeyedSubtree(
            key: widget.habitsAreaKey,
            child: _EmptyTodayState(
              onAddHabit: () => handleCreateHabitFlow(context, controller),
              onGoToTableA: widget.onGoToTableA,
            ),
          )
        else
          Column(
            key: widget.habitsAreaKey,
            children: entries.map((entry) {
            final counts = ChelleEngine.countBitesInCycle(
              entry.cycle.id!,
              controller.logs,
            );
            final specialRem = (ChelleCycle.maxSpecialBites - counts.special)
                .clamp(0, ChelleCycle.maxSpecialBites);
            final emergencyRem =
                (ChelleCycle.maxEmergencyBites - counts.emergency).clamp(0, 1);
            final dayInCycle = JalaliUtils.daysBetween(
                  entry.cycle.startDate,
                  _selectedDateKey,
                ) +
                1;
            final failures = controller.cycles
                    .where((c) =>
                        c.habitId == entry.habit.id &&
                        c.status == CycleStatus.broken)
                    .length +
                entry.habit.initialFailures;
            final progressItem = controller.activeProgressList
                .firstWhereOrNull((p) => p.cycle.id == entry.cycle.id);
            final pendingMilestone = progressItem != null
                ? controller.pendingMilestoneForProgress(progressItem)
                : null;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _HabitTodayCard(
                habit: entry.habit,
                cycle: entry.cycle,
                log: entry.log,
                dayInCycle: dayInCycle,
                specialRemaining: specialRem,
                emergencyRemaining: emergencyRem,
                failuresCount: failures,
                pendingMilestoneDay: pendingMilestone,
                onChangeStartDate: () => showChangeCycleStartDateDialog(
                  context,
                  controller,
                  habit: entry.habit,
                  cycle: entry.cycle,
                ),
                onOpenMilestoneAnalysis: pendingMilestone == null
                    ? null
                    : () => showCycleAnalysisDialog(
                          context,
                          controller,
                          habit: entry.habit,
                          cycle: entry.cycle,
                          milestoneDay: pendingMilestone,
                        ),
                onSelectBite: (biteType) async {
                  if (entry.log?.biteType == biteType) {
                    await controller.clearLogForDate(
                      entry.cycle,
                      _selectedDateKey,
                    );
                    return;
                  }
                  final res = await controller.recordBite(
                    cycle: entry.cycle,
                    dateKey: _selectedDateKey,
                    biteType: biteType,
                  );
                  if (!context.mounted) return;
                  if (!res.ok && res.error != null) {
                    showAppToast(context, res.error!, isError: true);
                  } else if (res.completedCycle != null) {
                    await showNextChelleSetupDialog(
                      context,
                      controller,
                      PendingNextChelleItem(
                        habit: entry.habit,
                        completedCycle: res.completedCycle!,
                      ),
                    );
                  }
                },
              ),
            );
          }).toList(),
          ),
      ],
    );
  }
}

class _HabitTodayCard extends StatelessWidget {
  final Habit habit;
  final ChelleCycle cycle;
  final HabitLog? log;
  final int dayInCycle;
  final int specialRemaining;
  final int emergencyRemaining;
  final int failuresCount;
  final int? pendingMilestoneDay;
  final VoidCallback? onChangeStartDate;
  final VoidCallback? onOpenMilestoneAnalysis;
  final ValueChanged<BiteType> onSelectBite;

  const _HabitTodayCard({
    required this.habit,
    required this.cycle,
    required this.log,
    required this.dayInCycle,
    required this.specialRemaining,
    required this.emergencyRemaining,
    required this.failuresCount,
    this.pendingMilestoneDay,
    this.onChangeStartDate,
    this.onOpenMilestoneAnalysis,
    required this.onSelectBite,
  });

  @override
  Widget build(BuildContext context) {
    final currentBite = log?.biteType;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: currentBite != null && currentBite.isCompleted
              ? currentBite.color.withValues(alpha: 0.45)
              : AppColors.border,
          width: currentBite != null && currentBite.isCompleted ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.turquoiseSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            habit.category,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.turquoise,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          toPersianDigits(
                            'چله ${cycle.cycleNumber} • روز $dayInCycle از ۴۰',
                          ),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.lapis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      habit.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              if (onChangeStartDate != null)
                IconButton(
                  tooltip: 'تغییر تاریخ شروع چله',
                  onPressed: onChangeStartDate,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.date_range_rounded,
                    size: 19,
                    color: AppColors.turquoise,
                  ),
                ),
              if (failuresCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.dangerSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    toPersianDigits('$failuresCount شکست'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // نوار پیشرفت چله
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (dayInCycle / ChelleCycle.totalDays).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.surfaceWarm,
              valueColor: const AlwaysStoppedAnimation(AppColors.turquoise),
            ),
          ),
          const SizedBox(height: 10),
          // نمایش سهمیه باقی‌مانده لقمه‌های ویژه و اضطراری
          Row(
            children: [
              _QuotaPill(
                label: toPersianDigits('سهمیه ویژه: $specialRemaining از ۷'),
                color: AppColors.specialBite,
              ),
              const SizedBox(width: 8),
              _QuotaPill(
                label: toPersianDigits(
                  'سهمیه اضطراری: $emergencyRemaining از ۱',
                ),
                color: AppColors.emergencyBite,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // دکمه‌های انتخاب لقمه‌ها
          _BiteOptionTile(
            title: 'لقمه کوچک',
            subtitle: cycle.smallBite,
            type: BiteType.small,
            selected: currentBite == BiteType.small,
            enabled: true,
            onTap: () => onSelectBite(BiteType.small),
          ),
          const SizedBox(height: 8),
          _BiteOptionTile(
            title: 'لقمه ویژه',
            subtitle: cycle.specialBite,
            type: BiteType.special,
            selected: currentBite == BiteType.special,
            enabled: specialRemaining > 0 || currentBite == BiteType.special,
            onTap: () => onSelectBite(BiteType.special),
          ),
          const SizedBox(height: 8),
          _BiteOptionTile(
            title: 'لقمه اضطراری',
            subtitle: cycle.emergencyBite,
            type: BiteType.emergency,
            selected: currentBite == BiteType.emergency,
            enabled:
                emergencyRemaining > 0 || currentBite == BiteType.emergency,
            onTap: () => onSelectBite(BiteType.emergency),
          ),
          if (pendingMilestoneDay != null && onOpenMilestoneAnalysis != null) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: onOpenMilestoneAnalysis,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.analytics_rounded,
                      color: AppColors.gold,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        toPersianDigits(
                          'تحلیل روز ${pendingMilestoneDay!}ام چله: بررسی نقاط ضعف و قوت',
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 14,
                      color: AppColors.gold,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuotaPill extends StatelessWidget {
  final String label;
  final Color color;

  const _QuotaPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _BiteOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final BiteType type;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _BiteOptionTile({
    required this.title,
    required this.subtitle,
    required this.type,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? type.color.withValues(alpha: 0.14)
              : enabled
                  ? AppColors.surfaceWarm.withValues(alpha: 0.45)
                  : AppColors.surfaceWarm.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? type.color
                : enabled
                    ? AppColors.border
                    : AppColors.border.withValues(alpha: 0.5),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? type.icon : Icons.radio_button_unchecked_rounded,
              color: selected
                  ? type.color
                  : enabled
                      ? AppColors.textMuted
                      : AppColors.textMuted.withValues(alpha: 0.45),
              size: 21,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: enabled ? type.color : AppColors.textMuted,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: enabled
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: type.color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'ثبت شد',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTodayState extends StatelessWidget {
  final VoidCallback onAddHabit;
  final VoidCallback onGoToTableA;

  const _EmptyTodayState({
    required this.onAddHabit,
    required this.onGoToTableA,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.turquoiseSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.spa_rounded,
              color: AppColors.turquoise,
              size: 36,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'هنوز عادتی در چله فعال نیست',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          const Text(
            'ابتدا عادت‌های خود را در «جدول الف» با سه سطح لقمه کوچک، ویژه و اضطراری تعریف کنید و چله را شروع کنید.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAddHabit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('افزودن اولین عادت چله'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onGoToTableA,
            child: const Text('مشاهده جدول الف'),
          ),
        ],
      ),
    );
  }
}
