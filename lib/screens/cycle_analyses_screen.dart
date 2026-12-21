import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../services/chelle_engine.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/app_toast.dart';
import '../widgets/motion.dart';

class CycleAnalysesScreen extends StatefulWidget {
  final AppController controller;

  const CycleAnalysesScreen({super.key, required this.controller});

  @override
  State<CycleAnalysesScreen> createState() => _CycleAnalysesScreenState();
}

class _CycleAnalysesScreenState extends State<CycleAnalysesScreen> {
  int? _filterHabitId;
  bool _onlyWithWarnings = false;

  int _calculatedDaysForCycle(ChelleCycle cycle, String todayKey) {
    if (cycle.status == CycleStatus.completed) {
      return ChelleCycle.totalDays;
    }
    final endKey = cycle.status == CycleStatus.broken
        ? (cycle.endDate ?? todayKey)
        : todayKey;
    return (JalaliUtils.daysBetween(cycle.startDate, endKey) + 1)
        .clamp(1, ChelleCycle.totalDays);
  }

  ({
    bool earlySpecial,
    bool earlyEmergency,
    bool excessiveSpecial,
    bool excessiveEmergency,
  }) _effectiveFlags(
    ChelleCycle cycle,
    List<CycleAnalysis> cycleAnalyses,
    String todayKey,
  ) {
    final live = ChelleEngine.computeCycleWarningFlags(
      cycle: cycle,
      logs: widget.controller.logs,
      todayKey: todayKey,
    );
    return (
      earlySpecial:
          live.earlySpecial || cycleAnalyses.any((a) => a.earlySpecial),
      earlyEmergency:
          live.earlyEmergency || cycleAnalyses.any((a) => a.earlyEmergency),
      excessiveSpecial:
          live.excessiveSpecial || cycleAnalyses.any((a) => a.excessiveSpecial),
      excessiveEmergency: live.excessiveEmergency ||
          cycleAnalyses.any((a) => a.excessiveEmergency),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final pal = context.pal;
        final controller = widget.controller;
        final todayKey = controller.todayKey;
        final habitById = {
          for (final h in controller.habits)
            if (h.id != null) h.id!: h,
        };

        // مرتب‌سازی چله‌ها: فعال‌ها در صدر، سپس جدیدترین‌ها
        final allCycles = [...controller.cycles]..sort((a, b) {
            final aActive = a.status == CycleStatus.active ? 0 : 1;
            final bActive = b.status == CycleStatus.active ? 0 : 1;
            if (aActive != bActive) return aActive.compareTo(bActive);
            return (b.id ?? 0).compareTo(a.id ?? 0);
          });

        final totalWarningsCount = allCycles.where((c) {
          final ca =
              controller.analyses.where((a) => a.cycleId == c.id).toList();
          final f = _effectiveFlags(c, ca, todayKey);
          return f.earlySpecial ||
              f.earlyEmergency ||
              f.excessiveSpecial ||
              f.excessiveEmergency;
        }).length;

        final filteredCycles = allCycles.where((c) {
          if (_filterHabitId != null && c.habitId != _filterHabitId) {
            return false;
          }
          if (_onlyWithWarnings) {
            final ca =
                controller.analyses.where((a) => a.cycleId == c.id).toList();
            final f = _effectiveFlags(c, ca, todayKey);
            return f.earlySpecial ||
                f.earlyEmergency ||
                f.excessiveSpecial ||
                f.excessiveEmergency;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: pal.background,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'جدول تحلیل‌های دوره',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            actions: [
              if (allCycles.isNotEmpty)
                IconButton(
                  tooltip: 'ثبت تحلیل جدید',
                  onPressed: () => _openAnalysisPickerDialog(context),
                  icon: Icon(
                    Icons.add_chart_rounded,
                    color: pal.turquoise,
                  ),
                ),
            ],
          ),
          floatingActionButton: allCycles.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _openAnalysisPickerDialog(context),
                  backgroundColor: AppColors.turquoise,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.edit_note_rounded),
                  label: const Text(
                    'ثبت تحلیل جدید',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              StaggeredEntrance(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.lapis, AppColors.turquoise],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.analytics_rounded,
                            color: AppColors.goldSoft,
                            size: 24,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'جدول تحلیل‌ها (جلسه ۳۷ دوره)',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'تحلیل تعداد روزهای محاسبه، سهم لقمه‌های کوچک، ویژه و اضطراری، تعداد شکست‌ها و پایش ۴ هشدار زودهنگامی و مصرف بیش از حد.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _HeroStatPill(
                            label: 'تعداد چله‌ها',
                            value: toPersianDigits(allCycles.length),
                          ),
                          const SizedBox(width: 8),
                          _HeroStatPill(
                            label: 'تحلیل‌های ثبت‌شده',
                            value: toPersianDigits(controller.analyses.length),
                          ),
                          const SizedBox(width: 8),
                          _HeroStatPill(
                            label: 'دارای هشدار',
                            value: toPersianDigits(totalWarningsCount),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (controller.habits.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: FilterChip(
                          label: const Text('فقط دارای هشدار'),
                          selected: _onlyWithWarnings,
                          onSelected: (v) {
                            HapticFeedback.selectionClick();
                            setState(() => _onlyWithWarnings = v);
                          },
                          selectedColor: pal.dangerSoft,
                          checkmarkColor: AppColors.danger,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: _onlyWithWarnings
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _onlyWithWarnings
                                ? AppColors.danger
                                : pal.textSecondary,
                          ),
                          side: BorderSide(
                            color: _onlyWithWarnings
                                ? AppColors.danger
                                : pal.border,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: const Text('همه عادت‌ها'),
                          selected: _filterHabitId == null,
                          onSelected: (_) =>
                              setState(() => _filterHabitId = null),
                          selectedColor: pal.turquoiseSoft,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: _filterHabitId == null
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _filterHabitId == null
                                ? pal.turquoise
                                : pal.textSecondary,
                          ),
                        ),
                      ),
                      ...controller.habits
                          .where((h) => h.id != null)
                          .map((h) {
                        final selected = _filterHabitId == h.id;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(h.title),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _filterHabitId = h.id),
                            selectedColor: pal.turquoiseSoft,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? pal.turquoise
                                  : pal.textSecondary,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (filteredCycles.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: pal.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: pal.border),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.query_stats_rounded,
                        size: 46,
                        color: pal.turquoise.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        allCycles.isEmpty
                            ? 'هنوز چله‌ای برای تحلیل آغاز نشده است'
                            : 'موردی با فیلتر انتخاب‌شده یافت نشد',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        allCycles.isEmpty
                            ? 'ابتدا یک عادت را در جدول الف ثبت و چله‌اش را فعال کنید.'
                            : 'فیلتر عادت یا هشدار را تغییر دهید.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: pal.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...List.generate(filteredCycles.length, (idx) {
                  final cycle = filteredCycles[idx];
                  final habit = habitById[cycle.habitId];
                  if (habit == null || cycle.id == null) {
                    return const SizedBox.shrink();
                  }

                  final counts = ChelleEngine.countBitesInCycle(
                    cycle.id!,
                    controller.logs,
                  );
                  final calcDays = _calculatedDaysForCycle(cycle, todayKey);
                  final brokenCyclesForHabit = controller.cycles
                      .where((c) =>
                          c.habitId == habit.id &&
                          c.status == CycleStatus.broken)
                      .length;
                  final totalFailures =
                      habit.initialFailures + brokenCyclesForHabit;

                  final cycleAnalyses = controller.analyses
                      .where((a) => a.cycleId == cycle.id)
                      .toList()
                    ..sort((a, b) => a.milestoneDay.compareTo(b.milestoneDay));
                  final flags =
                      _effectiveFlags(cycle, cycleAnalyses, todayKey);
                  final hasAnyWarning = flags.earlySpecial ||
                      flags.earlyEmergency ||
                      flags.excessiveSpecial ||
                      flags.excessiveEmergency;

                  return StaggeredEntrance(
                    index: idx + 1,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: pal.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: hasAnyWarning
                              ? AppColors.danger.withValues(alpha: 0.45)
                              : pal.border,
                          width: hasAnyWarning ? 1.3 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      habit.title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: pal.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      toPersianDigits(
                                        '${habit.category} • چله ${cycle.cycleNumber} (تلاش ${cycle.attemptNumber}) • شروع ${JalaliUtils.formatShort(cycle.startDate)}',
                                      ),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: pal.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _StatusBadge(status: cycle.status, pal: pal),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // ردیف ستون‌های عددی جدول تحلیل‌ها
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _MetricBadge(
                                label: 'روز محاسبه',
                                value: toPersianDigits('$calcDays'),
                                bg: pal.lapisSoft,
                                fg: pal.lapis,
                              ),
                              _MetricBadge(
                                label: 'کوچک',
                                value: toPersianDigits('${counts.small}'),
                                bg: pal.smallBiteSoft,
                                fg: AppColors.smallBite,
                              ),
                              _MetricBadge(
                                label: 'ویژه',
                                value: toPersianDigits(
                                  '${counts.special}/${ChelleCycle.maxSpecialBites}',
                                ),
                                bg: pal.specialBiteSoft,
                                fg: AppColors.specialBite,
                              ),
                              _MetricBadge(
                                label: 'اضطراری',
                                value: toPersianDigits(
                                  '${counts.emergency}/${ChelleCycle.maxEmergencyBites}',
                                ),
                                bg: pal.emergencyBiteSoft,
                                fg: AppColors.emergencyBite,
                              ),
                              _MetricBadge(
                                label: 'کل شکست‌ها',
                                value: toPersianDigits('$totalFailures'),
                                bg: totalFailures > 0
                                    ? pal.dangerSoft
                                    : pal.surfaceWarm,
                                fg: totalFailures > 0
                                    ? AppColors.danger
                                    : pal.textSecondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // ۴ شاخص هشدار دوره
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: hasAnyWarning
                                  ? pal.dangerSoft.withValues(alpha: 0.45)
                                  : pal.smallBiteSoft.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: hasAnyWarning
                                    ? AppColors.danger.withValues(alpha: 0.35)
                                    : AppColors.smallBite
                                        .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      hasAnyWarning
                                          ? Icons.warning_amber_rounded
                                          : Icons.verified_rounded,
                                      size: 16,
                                      color: hasAnyWarning
                                          ? AppColors.danger
                                          : AppColors.smallBite,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      hasAnyWarning
                                          ? 'هشدارهای تشخیص‌داده‌شده در مصرف لقمه‌ها:'
                                          : 'وضعیت استاندارد: بدون هشدار زودهنگامی یا مصرف بیش از حد',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: hasAnyWarning
                                            ? AppColors.danger
                                            : AppColors.smallBite,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    _WarningIndicatorPill(
                                      label: 'ویژه زود هنگام',
                                      active: flags.earlySpecial,
                                      pal: pal,
                                    ),
                                    _WarningIndicatorPill(
                                      label: 'اضطراری زود هنگام',
                                      active: flags.earlyEmergency,
                                      pal: pal,
                                    ),
                                    _WarningIndicatorPill(
                                      label: 'ویژه بیش از حد',
                                      active: flags.excessiveSpecial,
                                      pal: pal,
                                    ),
                                    _WarningIndicatorPill(
                                      label: 'اضطراری بیش از حد',
                                      active: flags.excessiveEmergency,
                                      pal: pal,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (cycleAnalyses.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            ...cycleAnalyses.map((analysis) => Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: pal.surfaceWarm,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: pal.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            toPersianDigits(
                                              'تحلیل روز ${analysis.milestoneDay}م چله',
                                            ),
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                              color: pal.turquoise,
                                            ),
                                          ),
                                          const Spacer(),
                                          InkWell(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            onTap: () => _openEditAnalysisSheet(
                                              context,
                                              habit: habit,
                                              cycle: cycle,
                                              initialMilestone:
                                                  analysis.milestoneDay,
                                              existing: analysis,
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.edit_rounded,
                                                    size: 14,
                                                    color: pal.lapis,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    'ویرایش',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: pal.lapis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'نقاط قوت: ${analysis.strengths}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: pal.textPrimary,
                                          height: 1.45,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'نقاط ضعف و راهکار: ${analysis.weaknesses}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: pal.textSecondary,
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
                          const SizedBox(height: 6),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton.icon(
                              onPressed: () => _openEditAnalysisSheet(
                                context,
                                habit: habit,
                                cycle: cycle,
                                initialMilestone:
                                    calcDays >= 40 ? 40 : ((calcDays ~/ 10) * 10).clamp(10, 40),
                              ),
                              icon: const Icon(Icons.add_comment_rounded,
                                  size: 18),
                              label: const Text('ثبت / بروزرسانی تحلیل'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openAnalysisPickerDialog(BuildContext context) async {
    final controller = widget.controller;
    final cycles = [...controller.cycles]..sort((a, b) {
        final aActive = a.status == CycleStatus.active ? 0 : 1;
        final bActive = b.status == CycleStatus.active ? 0 : 1;
        if (aActive != bActive) return aActive.compareTo(bActive);
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
    if (cycles.isEmpty) return;

    var selectedCycle = cycles.first;
    final chosen = await showDialog<ChelleCycle>(
      context: context,
      builder: (ctx) {
        final pal = ctx.pal;
        return StatefulBuilder(
          builder: (ctx, setDState) => AlertDialog(
            backgroundColor: pal.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: const Text('انتخاب چله برای تحلیل'),
            content: SizedBox(
              width: double.maxFinite,
              child: DropdownButtonFormField<int>(
                value: selectedCycle.id,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'عادت و شماره چله',
                ),
                items: cycles
                    .where((c) => c.id != null)
                    .map((c) {
                      final h = controller.habits
                          .firstWhereOrNull((x) => x.id == c.habitId);
                      final name = h?.title ?? 'عادت';
                      final st = switch (c.status) {
                        CycleStatus.active => 'فعال',
                        CycleStatus.completed => 'تکمیل',
                        CycleStatus.broken => 'شکست',
                      };
                      return DropdownMenuItem<int>(
                        value: c.id!,
                        child: Text(
                          toPersianDigits(
                            '$name — چله ${c.cycleNumber} ($st)',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    })
                    .toList(),
                onChanged: (val) {
                  final match = cycles.firstWhereOrNull((c) => c.id == val);
                  if (match != null) setDState(() => selectedCycle = match);
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(selectedCycle),
                child: const Text('ادامه'),
              ),
            ],
          ),
        );
      },
    );

    if (chosen == null || !context.mounted) return;
    final habit =
        controller.habits.firstWhereOrNull((h) => h.id == chosen.habitId);
    if (habit == null) return;
    final days = _calculatedDaysForCycle(chosen, controller.todayKey);
    final milestone = days >= 40 ? 40 : ((days ~/ 10) * 10).clamp(10, 40);
    await _openEditAnalysisSheet(
      context,
      habit: habit,
      cycle: chosen,
      initialMilestone: milestone,
    );
  }

  Future<void> _openEditAnalysisSheet(
    BuildContext context, {
    required Habit habit,
    required ChelleCycle cycle,
    required int initialMilestone,
    CycleAnalysis? existing,
  }) async {
    if (habit.id == null || cycle.id == null) return;
    final controller = widget.controller;
    final existingForMilestone = existing ??
        controller.analyses.firstWhereOrNull(
          (a) => a.cycleId == cycle.id && a.milestoneDay == initialMilestone,
        );
    final autoFlags = ChelleEngine.computeCycleWarningFlags(
      cycle: cycle,
      logs: controller.logs,
      todayKey: controller.todayKey,
    );

    var milestone = existingForMilestone?.milestoneDay ?? initialMilestone;
    var earlySpecial =
        existingForMilestone?.earlySpecial ?? autoFlags.earlySpecial;
    var earlyEmergency =
        existingForMilestone?.earlyEmergency ?? autoFlags.earlyEmergency;
    var excessiveSpecial =
        existingForMilestone?.excessiveSpecial ?? autoFlags.excessiveSpecial;
    var excessiveEmergency = existingForMilestone?.excessiveEmergency ??
        autoFlags.excessiveEmergency;

    final formKey = GlobalKey<FormState>();
    final strengthsCtrl =
        TextEditingController(text: existingForMilestone?.strengths ?? '');
    final weaknessesCtrl =
        TextEditingController(text: existingForMilestone?.weaknesses ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final pal = ctx.pal;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                color: pal.background,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: pal.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'ثبت تحلیل — ${habit.title}',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        toPersianDigits('چله ${cycle.cycleNumber} (تلاش ${cycle.attemptNumber})'),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: pal.turquoise,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'روز بازه تحلیل:',
                        style: Theme.of(ctx).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [10, 20, 30, 40].map((d) {
                          final selected = milestone == d;
                          return ChoiceChip(
                            label: Text(toPersianDigits('روز $d')),
                            selected: selected,
                            onSelected: (_) {
                              final match =
                                  controller.analyses.firstWhereOrNull(
                                (a) =>
                                    a.cycleId == cycle.id &&
                                    a.milestoneDay == d,
                              );
                              setSheetState(() {
                                milestone = d;
                                if (match != null) {
                                  strengthsCtrl.text = match.strengths;
                                  weaknessesCtrl.text = match.weaknesses;
                                  earlySpecial = match.earlySpecial;
                                  earlyEmergency = match.earlyEmergency;
                                  excessiveSpecial = match.excessiveSpecial;
                                  excessiveEmergency = match.excessiveEmergency;
                                }
                              });
                            },
                            selectedColor: pal.turquoiseSoft,
                            labelStyle: TextStyle(
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? pal.turquoise
                                  : pal.textSecondary,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'شاخص‌های هشدار دوره:',
                        style: Theme.of(ctx).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          FilterChip(
                            label: const Text('ویژه زود هنگام'),
                            selected: earlySpecial,
                            onSelected: (v) =>
                                setSheetState(() => earlySpecial = v),
                            selectedColor: pal.dangerSoft,
                            checkmarkColor: AppColors.danger,
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: earlySpecial
                                  ? AppColors.danger
                                  : pal.textSecondary,
                            ),
                          ),
                          FilterChip(
                            label: const Text('اضطراری زود هنگام'),
                            selected: earlyEmergency,
                            onSelected: (v) =>
                                setSheetState(() => earlyEmergency = v),
                            selectedColor: pal.dangerSoft,
                            checkmarkColor: AppColors.danger,
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: earlyEmergency
                                  ? AppColors.danger
                                  : pal.textSecondary,
                            ),
                          ),
                          FilterChip(
                            label: const Text('ویژه بیش از حد'),
                            selected: excessiveSpecial,
                            onSelected: (v) =>
                                setSheetState(() => excessiveSpecial = v),
                            selectedColor: pal.dangerSoft,
                            checkmarkColor: AppColors.danger,
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: excessiveSpecial
                                  ? AppColors.danger
                                  : pal.textSecondary,
                            ),
                          ),
                          FilterChip(
                            label: const Text('اضطراری بیش از حد'),
                            selected: excessiveEmergency,
                            onSelected: (v) =>
                                setSheetState(() => excessiveEmergency = v),
                            selectedColor: pal.dangerSoft,
                            checkmarkColor: AppColors.danger,
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              color: excessiveEmergency
                                  ? AppColors.danger
                                  : pal.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: strengthsCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'نقاط قوت',
                          hintText: 'چه عواملی باعث موفقیت در این بازه شد؟',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'نقاط قوت را بنویسید'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: weaknessesCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'نقاط ضعف و راهکار اصلاحی',
                          hintText: 'دلایل استفاده از لقمه‌های فرعی یا شکست چه بود؟',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'نقاط ضعف را بنویسید'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          await controller.saveCycleAnalysis(
                            habitId: habit.id!,
                            cycleId: cycle.id!,
                            milestoneDay: milestone,
                            strengths: strengthsCtrl.text.trim(),
                            weaknesses: weaknessesCtrl.text.trim(),
                            earlySpecial: earlySpecial,
                            earlyEmergency: earlyEmergency,
                            excessiveSpecial: excessiveSpecial,
                            excessiveEmergency: excessiveEmergency,
                          );
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          if (context.mounted) {
                            showAppToast(
                              context,
                              toPersianDigits('تحلیل روز $milestoneم ذخیره شد.'),
                            );
                          }
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('ذخیره تحلیل'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    strengthsCtrl.dispose();
    weaknessesCtrl.dispose();
  }
}

class _HeroStatPill extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final CycleStatus status;
  final AppPalette pal;

  const _StatusBadge({required this.status, required this.pal});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      CycleStatus.active => ('فعال', pal.smallBiteSoft, AppColors.smallBite),
      CycleStatus.completed => ('تکمیل‌شده', pal.goldSoft, pal.gold),
      CycleStatus.broken => ('شکست', pal.dangerSoft, AppColors.danger),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final Color fg;

  const _MetricBadge({
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _WarningIndicatorPill extends StatelessWidget {
  final String label;
  final bool active;
  final AppPalette pal;

  const _WarningIndicatorPill({
    required this.label,
    required this.active,
    required this.pal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active ? pal.dangerSoft : pal.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: active ? AppColors.danger : pal.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? Icons.error_rounded : Icons.check_circle_outline_rounded,
            size: 13,
            color: active ? AppColors.danger : AppColors.smallBite,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppColors.danger : pal.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
