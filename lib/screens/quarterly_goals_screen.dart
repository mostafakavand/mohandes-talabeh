import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/extended_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/app_toast.dart';
import '../widgets/motion.dart';

class QuarterlyGoalsScreen extends StatefulWidget {
  final AppController controller;

  const QuarterlyGoalsScreen({super.key, required this.controller});

  @override
  State<QuarterlyGoalsScreen> createState() => _QuarterlyGoalsScreenState();
}

class _QuarterlyGoalsScreenState extends State<QuarterlyGoalsScreen> {
  int? _selectedPlanId;
  bool _isCalculationMode = false; // false = هدف‌نویسی (۳۳۴), true = محاسبه (۳۳۸)

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final pal = context.pal;
        final plans = widget.controller.quarterlyPlans;
        if (_selectedPlanId == null ||
            !plans.any((p) => p.id == _selectedPlanId)) {
          _selectedPlanId = plans.isNotEmpty ? plans.first.id : null;
        }
        final activePlan =
            plans.firstWhereOrNull((p) => p.id == _selectedPlanId);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: pal.background,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'هدف‌نویسی و محاسبه ۳ماهه',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            actions: [
              IconButton(
                tooltip: 'افزودن دوره ۳ماهه جدید',
                onPressed: () => _openCreatePlanDialog(context),
                icon: Icon(
                  Icons.add_circle_outline_rounded,
                  color: pal.turquoise,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openCreatePlanDialog(context),
            backgroundColor: AppColors.turquoise,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.flag_circle_rounded),
            label: const Text(
              'فصل / ۳ماهه جدید',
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
                      colors: [AppColors.turquoise, AppColors.lapis],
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
                            Icons.track_changes_rounded,
                            color: AppColors.goldSoft,
                            size: 24,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'هدف‌نویسی و محاسبه ۳ماهه (جلسات ۳۳۴ و ۳۳۸)',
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
                        'اهداف ماه اول، دوم و سوم را در سه ساحت «ارتباط با خداوند»، «کسب و کار» و «تفریحات» تنظیم و سپس عملکرد و نتیجه‌گیری نهایی را ثبت کنید.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // سوییچ هدف‌نویسی / محاسبه
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: pal.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _QuarterModeBtn(
                        label: '۱. هدف‌نویسی سه‌ماهه',
                        selected: !_isCalculationMode,
                        color: AppColors.turquoise,
                        pal: pal,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _isCalculationMode = false);
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _QuarterModeBtn(
                        label: '۲. محاسبه و نتیجه‌گیری',
                        selected: _isCalculationMode,
                        color: AppColors.gold,
                        pal: pal,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _isCalculationMode = true);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (plans.isEmpty)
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
                        Icons.calendar_view_month_rounded,
                        size: 46,
                        color: pal.turquoise.withValues(alpha: 0.75),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'هنوز دوره سه‌ماهه‌ای ایجاد نشده است',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'مثلاً «پاییز ۱۴۰۵» یا «بهار ۱۴۰۶» را ایجاد کنید تا هدف‌نویسی ۳ ساحت باز شود.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: pal.textSecondary),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () => _openCreatePlanDialog(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('ساخت دوره ۳ماهه'),
                      ),
                    ],
                  ),
                )
              else ...[
                // انتخاب فصل
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: plans.map((p) {
                      final selected = p.id == activePlan?.id;
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(p.quarterTitle),
                          selected: selected,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedPlanId = p.id);
                          },
                          selectedColor: pal.turquoiseSoft,
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? pal.turquoise
                                : pal.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),

                if (activePlan != null) ...[
                  Row(
                    children: [
                      Text(
                        'بازه: ${activePlan.quarterTitle} (${JalaliUtils.formatShort(activePlan.dateKey)})',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: pal.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'حذف این فصل',
                        onPressed: () => _confirmDeletePlan(activePlan),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  _DomainPlanCard(
                    title: 'ارتباط با خداوند',
                    icon: Icons.mosque_rounded,
                    accent: AppColors.turquoise,
                    goals: activePlan.godRelation,
                    isCalculationMode: _isCalculationMode,
                    pal: pal,
                    onEdit: () => _openEditDomainSheet(
                      context,
                      plan: activePlan,
                      domainTitle: 'ارتباط با خداوند',
                      initial: activePlan.godRelation,
                      onSave: (updated) => widget.controller.saveQuarterlyPlan(
                        activePlan.copyWith(godRelation: updated),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DomainPlanCard(
                    title: 'کسب و کار و حرفه',
                    icon: Icons.work_rounded,
                    accent: AppColors.lapis,
                    goals: activePlan.business,
                    isCalculationMode: _isCalculationMode,
                    pal: pal,
                    onEdit: () => _openEditDomainSheet(
                      context,
                      plan: activePlan,
                      domainTitle: 'کسب و کار و حرفه',
                      initial: activePlan.business,
                      onSave: (updated) => widget.controller.saveQuarterlyPlan(
                        activePlan.copyWith(business: updated),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DomainPlanCard(
                    title: 'تفریحات سالم',
                    icon: Icons.park_rounded,
                    accent: AppColors.gold,
                    goals: activePlan.recreation,
                    isCalculationMode: _isCalculationMode,
                    pal: pal,
                    onEdit: () => _openEditDomainSheet(
                      context,
                      plan: activePlan,
                      domainTitle: 'تفریحات سالم',
                      initial: activePlan.recreation,
                      onSave: (updated) => widget.controller.saveQuarterlyPlan(
                        activePlan.copyWith(recreation: updated),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _openCreatePlanDialog(BuildContext context) async {
    final jNow = JalaliUtils.toJalali(widget.controller.todayKey);
    final season = switch ((jNow.month - 1) ~/ 3) {
      0 => 'بهار',
      1 => 'تابستان',
      2 => 'پاییز',
      _ => 'زمستان',
    };
    final ctrl = TextEditingController(
      text: toPersianDigits('$season ${jNow.year}'),
    );
    final formKey = GlobalKey<FormState>();

    final created = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final pal = ctx.pal;
        return AlertDialog(
          backgroundColor: pal.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text('ساخت دوره ۳ماهه جدید'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: ctrl,
              decoration: const InputDecoration(
                labelText: 'عنوان دوره ۳ماهه',
                hintText: 'مثلاً: پاییز ۱۴۰۵ / زمستان ۱۴۰۵',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'عنوان دوره را بنویسید'
                  : null,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(ctx).pop(ctrl.text.trim());
              },
              child: const Text('ایجاد'),
            ),
          ],
        );
      },
    );
    ctrl.dispose();
    if (created == null) return;

    final id = await widget.controller.saveQuarterlyPlan(
      QuarterlyPlan(
        quarterTitle: created,
        dateKey: widget.controller.todayKey,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    if (mounted) {
      setState(() => _selectedPlanId = id);
    }
    if (context.mounted) {
      showAppToast(context, 'دوره «$created» ساخته شد.');
    }
  }

  Future<void> _confirmDeletePlan(QuarterlyPlan plan) async {
    if (plan.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف دوره ۳ماهه'),
        content: Text('دوره «${plan.quarterTitle}» حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.deleteQuarterlyPlan(plan.id!);
      if (mounted) showAppToast(context, 'دوره حذف شد.');
    }
  }

  Future<void> _openEditDomainSheet(
    BuildContext context, {
    required QuarterlyPlan plan,
    required String domainTitle,
    required DomainQuarterGoals initial,
    required Future<void> Function(DomainQuarterGoals updated) onSave,
  }) async {
    final g1 = TextEditingController(text: initial.goalM1);
    final g2 = TextEditingController(text: initial.goalM2);
    final g3 = TextEditingController(text: initial.goalM3);
    final c1 = TextEditingController(text: initial.calcM1);
    final c2 = TextEditingController(text: initial.calcM2);
    final c3 = TextEditingController(text: initial.calcM3);
    final conc = TextEditingController(text: initial.finalConclusion);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final pal = ctx.pal;
        return Container(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color: pal.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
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
                  '${_isCalculationMode ? 'محاسبه' : 'هدف‌نویسی'} — $domainTitle',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  plan.quarterTitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: pal.turquoise,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                if (!_isCalculationMode) ...[
                  TextField(
                    controller: g1,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'هدف ماه اول',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: g2,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'هدف ماه دوم',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: g3,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'هدف ماه سوم',
                    ),
                  ),
                ] else ...[
                  if (initial.goalM1.isNotEmpty)
                    _GoalRefHint('هدف ماه ۱: ${initial.goalM1}', pal),
                  TextField(
                    controller: c1,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'محاسبه ماه اول',
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (initial.goalM2.isNotEmpty)
                    _GoalRefHint('هدف ماه ۲: ${initial.goalM2}', pal),
                  TextField(
                    controller: c2,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'محاسبه ماه دوم',
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (initial.goalM3.isNotEmpty)
                    _GoalRefHint('هدف ماه ۳: ${initial.goalM3}', pal),
                  TextField(
                    controller: c3,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'محاسبه ماه سوم',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: conc,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'نتیجه‌گیری نهایی سه‌ماهه',
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    await onSave(
                      initial.copyWith(
                        goalM1: g1.text.trim(),
                        goalM2: g2.text.trim(),
                        goalM3: g3.text.trim(),
                        calcM1: c1.text.trim(),
                        calcM2: c2.text.trim(),
                        calcM3: c3.text.trim(),
                        finalConclusion: conc.text.trim(),
                      ),
                    );
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    showAppToast(ctx, 'تغییرات ساحت «$domainTitle» ذخیره شد.');
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('ذخیره'),
                ),
              ],
            ),
          ),
        );
      },
    );

    g1.dispose();
    g2.dispose();
    g3.dispose();
    c1.dispose();
    c2.dispose();
    c3.dispose();
    conc.dispose();
  }
}

class _GoalRefHint extends StatelessWidget {
  final String text;
  final AppPalette pal;

  const _GoalRefHint(this.text, this.pal);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          color: pal.turquoise,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _QuarterModeBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final AppPalette pal;
  final VoidCallback onTap;

  const _QuarterModeBtn({
    required this.label,
    required this.selected,
    required this.color,
    required this.pal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : pal.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _DomainPlanCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final DomainQuarterGoals goals;
  final bool isCalculationMode;
  final AppPalette pal;
  final VoidCallback onEdit;

  const _DomainPlanCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.goals,
    required this.isCalculationMode,
    required this.pal,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.38)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: pal.textPrimary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onEdit,
                icon: Icon(Icons.edit_rounded, size: 16, color: accent),
                label: Text(
                  'تکمیل / ویرایش',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (!isCalculationMode) ...[
            _MonthLine(label: 'ماه اول', text: goals.goalM1, accent: accent, pal: pal),
            const SizedBox(height: 6),
            _MonthLine(label: 'ماه دوم', text: goals.goalM2, accent: accent, pal: pal),
            const SizedBox(height: 6),
            _MonthLine(label: 'ماه سوم', text: goals.goalM3, accent: accent, pal: pal),
          ] else ...[
            _MonthLine(
              label: 'محاسبه ماه اول',
              subRef: goals.goalM1,
              text: goals.calcM1,
              accent: AppColors.gold,
              pal: pal,
            ),
            const SizedBox(height: 6),
            _MonthLine(
              label: 'محاسبه ماه دوم',
              subRef: goals.goalM2,
              text: goals.calcM2,
              accent: AppColors.gold,
              pal: pal,
            ),
            const SizedBox(height: 6),
            _MonthLine(
              label: 'محاسبه ماه سوم',
              subRef: goals.goalM3,
              text: goals.calcM3,
              accent: AppColors.gold,
              pal: pal,
            ),
            if (goals.finalConclusion.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: pal.goldSoft.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pal.gold),
                ),
                child: Text(
                  'نتیجه‌گیری نهایی: ${goals.finalConclusion}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: pal.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _MonthLine extends StatelessWidget {
  final String label;
  final String text;
  final String subRef;
  final Color accent;
  final AppPalette pal;

  const _MonthLine({
    required this.label,
    required this.text,
    this.subRef = '',
    required this.accent,
    required this.pal,
  });

  @override
  Widget build(BuildContext context) {
    final empty = text.trim().isEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: pal.surfaceWarm,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          if (subRef.trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'هدف: $subRef',
              style: TextStyle(fontSize: 11, color: pal.textMuted),
            ),
          ],
          const SizedBox(height: 3),
          Text(
            empty ? 'هنوز ثبت نشده است' : text,
            style: TextStyle(
              fontSize: 12.2,
              color: empty ? pal.textMuted : pal.textPrimary,
              fontStyle: empty ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ],
      ),
    );
  }
}
