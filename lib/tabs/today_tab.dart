import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../models/models.dart';
import '../screens/motivation_checklist_screen.dart';
import '../services/chelle_engine.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/app_toast.dart';
import '../widgets/modals.dart';
import '../widgets/motion.dart';
import '../widgets/past_chelle_wizard_dialog.dart';
import '../widgets/preset_habits_dialog.dart';

class TodayTab extends StatefulWidget {
  final AppController controller;
  final VoidCallback onGoToTableA;
  final GlobalKey? summaryKey;
  final GlobalKey? calendarButtonKey;
  final GlobalKey? habitsAreaKey;

  const TodayTab({
    super.key,
    required this.controller,
    required this.onGoToTableA,
    this.summaryKey,
    this.calendarButtonKey,
    this.habitsAreaKey,
  });

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  late String _selectedDateKey;
  late Jalali _focusedMonth;
  bool _showMonthlyCalendar = false;

  @override
  void initState() {
    super.initState();
    _selectedDateKey = widget.controller.todayKey;
    final j = JalaliUtils.toJalali(_selectedDateKey);
    _focusedMonth = Jalali(j.year, j.month, 1);
  }

  void _selectDate(String key) {
    final j = JalaliUtils.toJalali(key);
    HapticFeedback.selectionClick();
    setState(() {
      _selectedDateKey = key;
      _focusedMonth = Jalali(j.year, j.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final controller = widget.controller;
    final todayKey = controller.todayKey;
    final entries = controller.entriesForDate(_selectedDateKey);
    final activeList = controller.activeProgressList;
    final pendingNext = controller.pendingNextChelles;

    final completedCount =
        entries.where((e) => e.log?.biteType.isCompleted ?? false).length;
    final totalCount = entries.length;
    final progressRatio = totalCount == 0 ? 0.0 : completedCount / totalCount;
    final isAllDoneForDay = totalCount > 0 && completedCount == totalCount;
    final isPastDay = _selectedDateKey.compareTo(todayKey) < 0;

    final stripDates = List.generate(
      7,
      (i) => JalaliUtils.addDays(todayKey, -(6 - i)),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 118),
      children: [
        // کارت شمسه‌دار بالای صفحه + سوییچ تقویم ماهانه + نوار ۷ روز اخیر
        StaggeredEntrance(
          index: 0,
          child: Container(
            key: widget.summaryKey,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                colors: [AppColors.turquoise, AppColors.lapis],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.turquoise.withValues(alpha: 0.24),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _selectedDateKey == todayKey
                                            ? 'امروز • ${JalaliUtils.formatFull(_selectedDateKey)}'
                                            : JalaliUtils.formatFull(
                                                _selectedDateKey),
                                        style: const TextStyle(
                                          color: AppColors.goldSoft,
                                          fontSize: 11.2,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    if (_selectedDateKey != todayKey)
                                      ScaleTap(
                                        onTap: () => _selectDate(todayKey),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.goldSoft,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: const Text(
                                            'بازگشت به امروز',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.lapis,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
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
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  toPersianDigits(
                                    'عادت‌های فعال در چله: ${activeList.length}',
                                  ),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: progressRatio),
                                duration: const Duration(milliseconds: 520),
                                curve: Curves.easeOutCubic,
                                builder: (context, val, _) {
                                  return SizedBox(
                                    width: 60,
                                    height: 60,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        CircularProgressIndicator(
                                          value: val,
                                          strokeWidth: 6,
                                          backgroundColor: Colors.white
                                              .withValues(alpha: 0.2),
                                          valueColor:
                                              const AlwaysStoppedAnimation(
                                            AppColors.goldSoft,
                                          ),
                                        ),
                                        Center(
                                          child: Text(
                                            toPersianDigits(
                                              '${(val * 100).round()}٪',
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              ScaleTap(
                                key: widget.calendarButtonKey,
                                onTap: () => setState(() =>
                                    _showMonthlyCalendar = !_showMonthlyCalendar),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _showMonthlyCalendar
                                        ? AppColors.goldSoft
                                        : Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _showMonthlyCalendar
                                            ? Icons.keyboard_arrow_up_rounded
                                            : Icons.calendar_month_rounded,
                                        size: 14,
                                        color: _showMonthlyCalendar
                                            ? AppColors.lapis
                                            : Colors.white,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _showMonthlyCalendar ? 'بستن' : 'تقویم',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: _showMonthlyCalendar
                                              ? AppColors.lapis
                                              : Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // نوار جابجایی سریع بین ۷ روز اخیر شمسی همراه با نقاط وضعیت
                      Row(
                        children: stripDates.map((dKey) {
                          final j = JalaliUtils.toJalali(dKey);
                          final wd = JalaliUtils
                              .weekdayShort[JalaliUtils.persianWeekdayIndex(j)];
                          final isSelected = dKey == _selectedDateKey;
                          final isToday = dKey == todayKey;
                          final dayLogs = controller.logs
                              .where((l) =>
                                  l.dateKey == dKey && l.biteType.isCompleted)
                              .toList();

                          return Expanded(
                            child: ScaleTap(
                              onTap: () => _selectDate(dKey),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 2.5),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 7),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                  border: isToday && !isSelected
                                      ? Border.all(
                                          color: AppColors.goldSoft
                                              .withValues(alpha: 0.75),
                                        )
                                      : null,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      wd,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? AppColors.textSecondary
                                            : Colors.white
                                                .withValues(alpha: 0.78),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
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
                                    const SizedBox(height: 3),
                                    if (dayLogs.isNotEmpty)
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: dayLogs.take(3).map((l) {
                                          return Container(
                                            width: 4.5,
                                            height: 4.5,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isSelected
                                                  ? l.biteType.color
                                                  : AppColors.goldSoft,
                                            ),
                                          );
                                        }).toList(),
                                      )
                                    else
                                      const SizedBox(height: 4.5),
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
        ),

        // تقویم ماهانه کامل شمسی (بازشونده با انیمیشن نرم)
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: !_showMonthlyCalendar
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _InlineMonthlyCalendar(
                    controller: controller,
                    focusedMonth: _focusedMonth,
                    selectedDateKey: _selectedDateKey,
                    todayKey: todayKey,
                    onChangeMonth: (delta) => setState(() {
                      _focusedMonth =
                          JalaliUtils.addMonths(_focusedMonth, delta);
                    }),
                    onSelectDay: _selectDate,
                    onJumpToday: () => _selectDate(todayKey),
                  ),
                ),
        ),

        // بنر تبریک تکمیل ۱۰۰٪ عادت‌های روز انتخاب‌شده
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          child: !isAllDoneForDay
              ? const SizedBox.shrink()
              : Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: pal.smallBiteSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.smallBite.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        color: AppColors.smallBite,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedDateKey == todayKey
                              ? 'تبارک‌الله! تمام عادت‌های امروز شما با موفقیت ثبت شدند.'
                              : 'تمام عادت‌های این تاریخ کامل ثبت شده‌اند.',
                          style: TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w700,
                            color: pal.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),

        // یادآور ماهانه پشتیبان‌گیری آفلاین
        if (controller.shouldShowBackupReminder) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: pal.lapisSoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pal.lapis.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Icon(Icons.backup_rounded, color: pal.lapis, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'مدتی است فایل پشتیبان نگرفته‌اید؛ برای حفظ تاریخچه عادت‌ها یک بکاپ JSON تهیه کنید.',
                    style: TextStyle(
                      fontSize: 11.8,
                      fontWeight: FontWeight.w600,
                      color: pal.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                TextButton(
                  onPressed: controller.dismissBackupReminder,
                  style: TextButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: const Text('بعداً', style: TextStyle(fontSize: 11.5)),
                ),
                FilledButton(
                  onPressed: () => controller.exportBackupAndShare(),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                  child: const Text('بکاپ', style: TextStyle(fontSize: 11.5)),
                ),
              ],
            ),
          ),
        ],

        // پیشنهاد چک‌لیست انگیزه پس از شکست‌های پی‌درپی
        if (controller.consecutiveFailureMotivationBanner) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: pal.goldSoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pal.gold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      color: pal.gold,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'از انجام عادت هات عقب موندی؟ چک لیست انگیزه رو یه نگاهی بنداز',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: pal.textPrimary,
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
                color: pal.goldSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: pal.gold),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium_rounded,
                    color: pal.gold,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'چله عادت «${item.habit.title}» کامل شد! لقمه‌های چله بعدی را تنظیم کنید.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: pal.textPrimary,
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

        const SizedBox(height: 16),

        if (isPastDay && entries.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(Icons.history_rounded, size: 16, color: pal.turquoise),
                const SizedBox(width: 6),
                Text(
                  'در حال مشاهده و ویرایش ${JalaliUtils.formatFull(_selectedDateKey)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: pal.turquoise,
                  ),
                ),
              ],
            ),
          ),

        if (entries.isEmpty)
          KeyedSubtree(
            key: widget.habitsAreaKey,
            child: _EmptyTodayState(
              isToday: _selectedDateKey == todayKey,
              onPickPresets: () =>
                  showBulkPresetHabitsDialog(context, controller),
              onAddHabit: () => handleCreateHabitFlow(context, controller),
              onGoToTableA: widget.onGoToTableA,
            ),
          )
        else
          Column(
            key: widget.habitsAreaKey,
            children: List.generate(entries.length, (idx) {
              final entry = entries[idx];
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

              return StaggeredEntrance(
                index: idx + 1,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _HabitTodayCard(
                    habit: entry.habit,
                    cycle: entry.cycle,
                    log: entry.log,
                    allLogs: controller.logs,
                    todayKey: todayKey,
                    isPastDay: isPastDay,
                    dayInCycle: dayInCycle,
                    specialRemaining: specialRem,
                    emergencyRemaining: emergencyRem,
                    failuresCount: failures,
                    pendingMilestoneDay: pendingMilestone,
                    onChangeStartDate: entry.cycle.status == CycleStatus.active
                        ? () => showChangeCycleStartDateDialog(
                              context,
                              controller,
                              habit: entry.habit,
                              cycle: entry.cycle,
                            )
                        : null,
                    onEditNote: () => _openNoteEditor(
                      context,
                      entry.habit,
                      entry.cycle,
                      entry.log?.note,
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
                    onSelectBite: (biteType) => _handleSelectBite(
                      context,
                      entry.habit,
                      entry.cycle,
                      entry.log,
                      biteType,
                    ),
                  ),
                ),
              );
            }),
          ),
      ],
    );
  }

  Future<void> _handleSelectBite(
    BuildContext context,
    Habit habit,
    ChelleCycle cycle,
    HabitLog? currentLog,
    BiteType biteType,
  ) async {
    final controller = widget.controller;
    if (currentLog?.biteType == biteType && biteType != BiteType.missed) {
      await controller.clearLogForDate(cycle, _selectedDateKey);
      return;
    }

    if (biteType == BiteType.missed && cycle.status == CycleStatus.active) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('ثبت انجام‌نشده و ریست چله'),
          content: Text(
            'با ثبت «انجام‌نشده» برای عادت «${habit.title}»، چله فعلی این عادت می‌شکند و از امروز دوباره از روز ۱ شروع می‌شود. مطمئن هستید؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('بله، ریست شود'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    final res = await controller.recordBite(
      cycle: cycle,
      dateKey: _selectedDateKey,
      biteType: biteType,
    );
    if (!context.mounted) return;
    if (!res.ok && res.error != null) {
      showAppToast(context, res.error!, isError: true);
    } else {
      HapticFeedback.lightImpact();
      if (res.completedCycle != null) {
        await showNextChelleSetupDialog(
          context,
          controller,
          PendingNextChelleItem(
            habit: habit,
            completedCycle: res.completedCycle!,
          ),
        );
      }
    }
  }

  Future<void> _openNoteEditor(
    BuildContext context,
    Habit habit,
    ChelleCycle cycle,
    String? currentNote,
  ) async {
    final noteCtrl = TextEditingController(text: currentNote ?? '');
    final hasLog =
        widget.controller.getLogForCycleOnDate(cycle.id!, _selectedDateKey) !=
            null;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('یادداشت روزانه «${habit.title}»'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              JalaliUtils.formatFull(_selectedDateKey),
              style: TextStyle(
                fontSize: 12,
                color: ctx.pal.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'یادداشت کوتاه (حس، مانع یا نکته امروز)',
                hintText: 'مثلاً: به خاطر سفر، لقمه ویژه انجام دادم...',
              ),
            ),
            if (!hasLog) ...[
              const SizedBox(height: 8),
              Text(
                'در صورت خالی بودن وضعیت امروز، با ذخیره یادداشت «لقمه کوچک» نیز ثبت می‌شود.',
                style: TextStyle(
                  fontSize: 11,
                  color: ctx.pal.textMuted,
                ),
              ),
            ],
          ],
        ),
        actions: [
          if ((currentNote ?? '').trim().isNotEmpty)
            TextButton(
              onPressed: () async {
                await widget.controller.saveLogNote(
                  cycle: cycle,
                  dateKey: _selectedDateKey,
                  note: '',
                );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  showAppToast(ctx, 'یادداشت پاک شد.');
                }
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('حذف یادداشت'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () async {
              await widget.controller.saveLogNote(
                cycle: cycle,
                dateKey: _selectedDateKey,
                note: noteCtrl.text,
              );
              if (ctx.mounted) {
                Navigator.pop(ctx);
                showAppToast(ctx, 'یادداشت ذخیره شد.');
              }
            },
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
    noteCtrl.dispose();
  }
}

class _InlineMonthlyCalendar extends StatelessWidget {
  final AppController controller;
  final Jalali focusedMonth;
  final String selectedDateKey;
  final String todayKey;
  final ValueChanged<int> onChangeMonth;
  final ValueChanged<String> onSelectDay;
  final VoidCallback onJumpToday;

  const _InlineMonthlyCalendar({
    required this.controller,
    required this.focusedMonth,
    required this.selectedDateKey,
    required this.todayKey,
    required this.onChangeMonth,
    required this.onSelectDay,
    required this.onJumpToday,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final firstDay = Jalali(focusedMonth.year, focusedMonth.month, 1);
    final startOffset = JalaliUtils.persianWeekdayIndex(firstDay);
    final monthLen = firstDay.monthLength;
    final rowCount = ((startOffset + monthLen) / 7).ceil();

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => onChangeMonth(-1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    JalaliUtils.formatMonthYear(focusedMonth),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              TextButton(
                onPressed: onJumpToday,
                child: const Text('امروز'),
              ),
              IconButton(
                onPressed: () => onChangeMonth(1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: JalaliUtils.weekdayShort
                .map(
                  (w) => Expanded(
                    child: Center(
                      child: Text(
                        w,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: pal.textSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          ...List.generate(rowCount, (row) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: List.generate(7, (col) {
                  final idx = row * 7 + col;
                  final dayNum = idx - startOffset + 1;
                  if (dayNum < 1 || dayNum > monthLen) {
                    return const Expanded(child: SizedBox(height: 44));
                  }
                  final cellJalali = Jalali(
                    focusedMonth.year,
                    focusedMonth.month,
                    dayNum,
                  );
                  final cellKey = JalaliUtils.jalaliToKey(cellJalali);
                  final isSelected = cellKey == selectedDateKey;
                  final isToday = cellKey == todayKey;
                  final isFuture = cellKey.compareTo(todayKey) > 0;
                  final cellLogs = controller.logs
                      .where((l) => l.dateKey == cellKey)
                      .toList();

                  return Expanded(
                    child: ScaleTap(
                      onTap: isFuture ? null : () => onSelectDay(cellKey),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: 44,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? pal.turquoise
                              : isToday
                                  ? pal.turquoiseSoft
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(13),
                          border: isToday && !isSelected
                              ? Border.all(color: pal.turquoise)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              toPersianDigits(dayNum),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected || isToday
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : isFuture
                                        ? pal.textMuted
                                        : pal.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            if (cellLogs.isNotEmpty)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: cellLogs.take(4).map((l) {
                                  return Container(
                                    width: 4.8,
                                    height: 4.8,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? AppColors.goldSoft
                                          : l.biteType.color,
                                    ),
                                  );
                                }).toList(),
                              )
                            else
                              const SizedBox(height: 5),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _HabitTodayCard extends StatefulWidget {
  final Habit habit;
  final ChelleCycle cycle;
  final HabitLog? log;
  final List<HabitLog> allLogs;
  final String todayKey;
  final bool isPastDay;
  final int dayInCycle;
  final int specialRemaining;
  final int emergencyRemaining;
  final int failuresCount;
  final int? pendingMilestoneDay;
  final VoidCallback? onChangeStartDate;
  final VoidCallback onEditNote;
  final VoidCallback? onOpenMilestoneAnalysis;
  final ValueChanged<BiteType> onSelectBite;

  const _HabitTodayCard({
    required this.habit,
    required this.cycle,
    required this.log,
    required this.allLogs,
    required this.todayKey,
    required this.isPastDay,
    required this.dayInCycle,
    required this.specialRemaining,
    required this.emergencyRemaining,
    required this.failuresCount,
    this.pendingMilestoneDay,
    this.onChangeStartDate,
    required this.onEditNote,
    this.onOpenMilestoneAnalysis,
    required this.onSelectBite,
  });

  @override
  State<_HabitTodayCard> createState() => _HabitTodayCardState();
}

class _HabitTodayCardState extends State<_HabitTodayCard> {
  bool _showMatrix = false;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final currentBite = widget.log?.biteType;
    final noteText = widget.log?.note?.trim() ?? '';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: currentBite != null && currentBite.isCompleted
              ? currentBite.color.withValues(alpha: 0.55)
              : pal.border,
          width: currentBite != null && currentBite.isCompleted ? 1.45 : 1,
        ),
        boxShadow: currentBite != null && currentBite.isCompleted
            ? [
                BoxShadow(
                  color: currentBite.color.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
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
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: pal.turquoiseSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            widget.habit.category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: pal.turquoise,
                            ),
                          ),
                        ),
                        Text(
                          toPersianDigits(
                            'چله ${widget.cycle.cycleNumber} • روز ${widget.dayInCycle} از ۴۰',
                          ),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: pal.lapis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.habit.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'یادداشت روزانه',
                onPressed: widget.onEditNote,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  noteText.isNotEmpty
                      ? Icons.sticky_note_2_rounded
                      : Icons.edit_note_rounded,
                  size: 21,
                  color: noteText.isNotEmpty ? pal.gold : pal.textSecondary,
                ),
              ),
              IconButton(
                tooltip: 'نقشه ۴۰ روزه',
                onPressed: () => setState(() => _showMatrix = !_showMatrix),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.grid_on_rounded,
                  size: 19,
                  color: _showMatrix ? pal.turquoise : pal.textSecondary,
                ),
              ),
              if (widget.onChangeStartDate != null)
                IconButton(
                  tooltip: 'تغییر تاریخ شروع چله',
                  onPressed: widget.onChangeStartDate,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.date_range_rounded,
                    size: 19,
                    color: pal.turquoise,
                  ),
                ),
            ],
          ),
          if (widget.failuresCount > 0) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: pal.dangerSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                toPersianDigits('${widget.failuresCount} بار شکست ثبت‌شده'),
                style: const TextStyle(
                  fontSize: 10.8,
                  fontWeight: FontWeight.w700,
                  color: AppColors.danger,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          // نوار پیشرفت چله با گرادیانت و انیمیشن نرم
          AnimatedGradientProgress(
            value: (widget.dayInCycle / ChelleCycle.totalDays).clamp(0.0, 1.0),
            height: 7,
          ),

          // ماتریس ۴۰ روزه بازشونده درون کارت
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: !_showMatrix
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'نقشه ۴۰ روزه این چله (برای جزئیات هر روز لمس کنید):',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: pal.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Chelle40Matrix(
                          cycle: widget.cycle,
                          allLogs: widget.allLogs,
                          todayKey: widget.todayKey,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
          ),

          const SizedBox(height: 10),
          // نمایش سهمیه باقی‌مانده لقمه‌های ویژه و اضطراری
          Row(
            children: [
              _QuotaPill(
                label: toPersianDigits(
                  'سهمیه ویژه: ${widget.specialRemaining} از ۷',
                ),
                color: AppColors.specialBite,
              ),
              const SizedBox(width: 8),
              _QuotaPill(
                label: widget.cycle.hasEmergencyBite
                    ? toPersianDigits(
                        'سهمیه اضطراری: ${widget.emergencyRemaining} از ۱',
                      )
                    : 'اضطراری: ندارد',
                color: widget.cycle.hasEmergencyBite
                    ? AppColors.emergencyBite
                    : pal.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // دکمه‌های انتخاب لقمه‌ها با افکت ScaleTap + Haptic
          _BiteOptionTile(
            title: 'لقمه کوچک',
            subtitle: widget.cycle.smallBite,
            type: BiteType.small,
            selected: currentBite == BiteType.small,
            enabled: true,
            onTap: () => widget.onSelectBite(BiteType.small),
          ),
          const SizedBox(height: 8),
          _BiteOptionTile(
            title: 'لقمه ویژه',
            subtitle: widget.cycle.specialBite,
            type: BiteType.special,
            selected: currentBite == BiteType.special,
            enabled: widget.specialRemaining > 0 ||
                currentBite == BiteType.special,
            onTap: () => widget.onSelectBite(BiteType.special),
          ),
          const SizedBox(height: 8),
          _BiteOptionTile(
            title: 'لقمه اضطراری',
            subtitle: widget.cycle.hasEmergencyBite
                ? widget.cycle.emergencyBite
                : 'ندارد (برای این عادت مجاز نیست)',
            type: BiteType.emergency,
            selected: currentBite == BiteType.emergency,
            enabled: widget.cycle.hasEmergencyBite &&
                (widget.emergencyRemaining > 0 ||
                    currentBite == BiteType.emergency),
            onTap: () => widget.onSelectBite(BiteType.emergency),
          ),

          if (widget.isPastDay || currentBite == BiteType.missed) ...[
            const SizedBox(height: 8),
            ScaleTap(
              onTap: () => widget.onSelectBite(BiteType.missed),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: currentBite == BiteType.missed
                      ? AppColors.danger
                      : pal.dangerSoft.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cancel_outlined,
                      size: 16,
                      color: currentBite == BiteType.missed
                          ? Colors.white
                          : AppColors.danger,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      currentBite == BiteType.missed
                          ? 'ثبت شده به عنوان انجام‌نشده'
                          : 'ثبت به عنوان انجام‌نشده (ریست چله)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: currentBite == BiteType.missed
                            ? Colors.white
                            : AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (noteText.isNotEmpty) ...[
            const SizedBox(height: 10),
            ScaleTap(
              onTap: widget.onEditNote,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: pal.goldSoft.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pal.gold.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.sticky_note_2_rounded, size: 15, color: pal.gold),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'یادداشت: $noteText',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: pal.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (widget.pendingMilestoneDay != null &&
              widget.onOpenMilestoneAnalysis != null) ...[
            const SizedBox(height: 10),
            ScaleTap(
              onTap: widget.onOpenMilestoneAnalysis,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: pal.goldSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: pal.gold),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.analytics_rounded,
                      color: pal.gold,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        toPersianDigits(
                          'تحلیل روز ${widget.pendingMilestoneDay!}ام چله: بررسی نقاط ضعف و قوت',
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: pal.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 14,
                      color: pal.gold,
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
        color: color.withValues(alpha: 0.13),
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
    final pal = context.pal;
    return ScaleTap(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? type.color.withValues(alpha: pal.isDark ? 0.22 : 0.14)
              : enabled
                  ? pal.surfaceWarm.withValues(alpha: pal.isDark ? 0.6 : 0.45)
                  : pal.surfaceWarm.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? type.color
                : enabled
                    ? pal.border
                    : pal.border.withValues(alpha: 0.5),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                selected ? type.icon : Icons.radio_button_unchecked_rounded,
                key: ValueKey(selected),
                color: selected
                    ? type.color
                    : enabled
                        ? pal.textMuted
                        : pal.textMuted.withValues(alpha: 0.45),
                size: 21,
              ),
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
                      color: enabled ? type.color : pal.textMuted,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: enabled ? pal.textPrimary : pal.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
  final bool isToday;
  final VoidCallback onPickPresets;
  final VoidCallback onAddHabit;
  final VoidCallback onGoToTableA;

  const _EmptyTodayState({
    required this.isToday,
    required this.onPickPresets,
    required this.onAddHabit,
    required this.onGoToTableA,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pal.turquoiseSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isToday ? Icons.spa_rounded : Icons.event_busy_rounded,
              color: pal.turquoise,
              size: 36,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isToday
                ? 'هنوز عادتی در چله فعال نیست'
                : 'در این تاریخ عادتی در چله فعال نبوده است',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            isToday
                ? 'ابتدا عادت‌های خود را در «جدول الف» با سه سطح لقمه کوچک، ویژه و اضطراری تعریف کنید و چله را شروع کنید.'
                : 'برای ثبت سابقه روزهای گذشته می‌توانید تاریخ شروع چله را ویرایش کنید یا از نوار بالا به امروز برگردید.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: pal.textSecondary,
              height: 1.6,
            ),
          ),
          if (isToday) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onPickPresets,
              icon: const Icon(Icons.auto_stories_rounded),
              label: const Text('انتخاب از عادت‌های آماده دوره'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onAddHabit,
              icon: const Icon(Icons.add_rounded),
              label: const Text('افزودن عادت جدید به صورت دستی'),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: onGoToTableA,
              child: const Text('مشاهده جدول الف'),
            ),
          ],
        ],
      ),
    );
  }
}
