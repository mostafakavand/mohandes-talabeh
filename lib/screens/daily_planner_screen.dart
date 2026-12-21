import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/extended_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/app_toast.dart';
import '../widgets/jalali_date_picker.dart';
import '../widgets/motion.dart';

class DailyPlannerScreen extends StatefulWidget {
  final AppController controller;

  const DailyPlannerScreen({super.key, required this.controller});

  @override
  State<DailyPlannerScreen> createState() => _DailyPlannerScreenState();
}

class _DailyPlannerScreenState extends State<DailyPlannerScreen> {
  late String _selectedDateKey;

  @override
  void initState() {
    super.initState();
    _selectedDateKey = widget.controller.todayKey;
  }

  void _shiftDay(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedDateKey = JalaliUtils.addDays(_selectedDateKey, delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final pal = context.pal;
        final controller = widget.controller;
        final todayKey = controller.todayKey;
        final isToday = _selectedDateKey == todayKey;

        final dayTasks = controller.dailyPlanTasks
            .where((t) => t.dateKey == _selectedDateKey)
            .toList();
        final doneCount =
            dayTasks.where((t) => t.status == DailyTaskStatus.done).length;
        final deletedCount =
            dayTasks.where((t) => t.status == DailyTaskStatus.deleted).length;
        final laterCount =
            dayTasks.where((t) => t.status == DailyTaskStatus.later).length;
        final pendingCount =
            dayTasks.where((t) => t.status == DailyTaskStatus.pending).length;

        final reflection = controller.dailyPlanReflections.firstWhereOrNull(
              (r) => r.dateKey == _selectedDateKey,
            ) ??
            DailyPlanReflection(
              dateKey: _selectedDateKey,
              updatedAt: DateTime.now().toIso8601String(),
            );

        return Scaffold(
          appBar: AppBar(
            backgroundColor: pal.background,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'برنامه‌ریزی روزانه',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            actions: [
              IconButton(
                tooltip: 'افزودن کار جدید',
                onPressed: () => _openTaskSheet(context),
                icon: Icon(
                  Icons.add_circle_outline_rounded,
                  color: pal.turquoise,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openTaskSheet(context),
            backgroundColor: AppColors.turquoise,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_task_rounded),
            label: const Text(
              'کار جدید',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              // ناوبری تاریخ روز
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: pal.border),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'روز قبل',
                      onPressed: () => _shiftDay(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          final picked = await showJalaliDatePickerDialog(
                            context,
                            initialDateKey: _selectedDateKey,
                            maxDateKey: JalaliUtils.addDays(todayKey, 90),
                          );
                          if (picked != null && mounted) {
                            setState(() => _selectedDateKey = picked);
                          }
                        },
                        child: Column(
                          children: [
                            Text(
                              JalaliUtils.formatFull(_selectedDateKey),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: pal.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isToday ? 'امروز (جلسه ۳۶۴)' : 'تاریخ انتخابی (برای تغییر لمس کنید)',
                              style: TextStyle(
                                fontSize: 11,
                                color: isToday
                                    ? pal.turquoise
                                    : pal.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isToday)
                      TextButton(
                        onPressed: () =>
                            setState(() => _selectedDateKey = todayKey),
                        child: const Text('امروز'),
                      ),
                    IconButton(
                      tooltip: 'روز بعد',
                      onPressed: () => _shiftDay(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // خلاصه آماری ۴ وضعیتی انتهای جدول پی‌دی‌اف
              StaggeredEntrance(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.turquoise, AppColors.lapis],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      _CounterChip(
                        label: 'انجام شد ✓',
                        value: toPersianDigits(doneCount),
                      ),
                      const SizedBox(width: 6),
                      _CounterChip(
                        label: 'حذف شد ✕',
                        value: toPersianDigits(deletedCount),
                      ),
                      const SizedBox(width: 6),
                      _CounterChip(
                        label: 'بعداً ←',
                        value: toPersianDigits(laterCount),
                      ),
                      const SizedBox(width: 6),
                      _CounterChip(
                        label: 'در انتظار',
                        value: toPersianDigits(pendingCount),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ۳ بازه زمانی بر اساس اذان
              ...DailyTimeSlot.values.map((slot) {
                final slotTasks =
                    dayTasks.where((t) => t.slot == slot).toList();
                return _TimeSlotSection(
                  slot: slot,
                  tasks: slotTasks,
                  pal: pal,
                  onAddTask: () => _openTaskSheet(context, initialSlot: slot),
                  onChangeStatus: (task, status) async {
                    HapticFeedback.selectionClick();
                    await controller.saveDailyPlanTask(
                      task.copyWith(status: status),
                    );
                  },
                  onEditTask: (task) =>
                      _openTaskSheet(context, existing: task),
                  onMoveToTomorrow: (task) async {
                    final tomorrow = JalaliUtils.addDays(_selectedDateKey, 1);
                    await controller.moveDailyTaskToDate(task, tomorrow);
                    if (context.mounted) {
                      showAppToast(
                        context,
                        'کار «${task.title}» برای فردا هم ثبت شد.',
                      );
                    }
                  },
                  onDeleteTask: (task) => _confirmDeleteTask(task),
                );
              }),

              const SizedBox(height: 6),

              // بخش پایانی تحلیل کارهای انجام‌شده / حذف‌شده / بعداً و تحلیل روز
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: pal.gold.withValues(alpha: 0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.psychology_alt_rounded,
                          color: pal.gold,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'تحلیل عملکرد و جمع‌بندی روز',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: pal.textPrimary,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              _openReflectionSheet(context, reflection),
                          icon: Icon(Icons.edit_rounded, size: 16, color: pal.gold),
                          label: Text(
                            'نوشتن تحلیل',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: pal.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _ReflectionLine(
                      label: 'تحلیل کارهای انجام‌شده (✓)',
                      value: reflection.doneAnalysis,
                      color: AppColors.smallBite,
                      pal: pal,
                    ),
                    const SizedBox(height: 6),
                    _ReflectionLine(
                      label: 'تحلیل کارهای حذف‌شده (✕)',
                      value: reflection.deletedAnalysis,
                      color: AppColors.danger,
                      pal: pal,
                    ),
                    const SizedBox(height: 6),
                    _ReflectionLine(
                      label: 'تحلیل کارهای بعداً (←)',
                      value: reflection.laterAnalysis,
                      color: AppColors.lapis,
                      pal: pal,
                    ),
                    const SizedBox(height: 6),
                    _ReflectionLine(
                      label: 'تحلیل کلی روز',
                      value: reflection.daySummary,
                      color: AppColors.gold,
                      pal: pal,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteTask(DailyPlanTask task) async {
    if (task.id == null) return;
    await widget.controller.deleteDailyPlanTask(task.id!);
    if (mounted) showAppToast(context, 'کار حذف شد.');
  }

  Future<void> _openTaskSheet(
    BuildContext context, {
    DailyTimeSlot initialSlot = DailyTimeSlot.morning,
    DailyPlanTask? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final predCtrl = TextEditingController(text: existing?.predictedTime ?? '');
    final actualCtrl = TextEditingController(text: existing?.actualTime ?? '');
    var slot = existing?.slot ?? initialSlot;
    var status = existing?.status ?? DailyTaskStatus.pending;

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
                        existing == null ? 'افزودن کار روزانه' : 'ویرایش کار',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'بازه زمانی:',
                        style: Theme.of(ctx).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: DailyTimeSlot.values.map((s) {
                          final selected = slot == s;
                          return ChoiceChip(
                            label: Text(s.label, style: const TextStyle(fontSize: 11.5)),
                            selected: selected,
                            onSelected: (_) => setSheetState(() => slot = s),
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
                      TextFormField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'عنوان کار',
                          hintText: 'مثلاً: مطالعه درس، تماس کاری، خرید منزل',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'عنوان کار را بنویسید'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: predCtrl,
                              decoration: const InputDecoration(
                                labelText: 'ساعت / مدت پیش‌بینی',
                                hintText: 'مثلاً: ۱۰:۰۰ یا ۴۵ دقیقه',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: actualCtrl,
                              decoration: const InputDecoration(
                                labelText: 'ساعت / مدت نهایی',
                                hintText: 'مثلاً: ۱۰:۳۰ یا ۵۰ دقیقه',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'وضعیت فعلی:',
                        style: Theme.of(ctx).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: DailyTaskStatus.values.map((st) {
                          final selected = status == st;
                          return ChoiceChip(
                            label: Text(st.label, style: const TextStyle(fontSize: 11.5)),
                            selected: selected,
                            onSelected: (_) => setSheetState(() => status = st),
                            selectedColor: st.color.withValues(alpha: 0.16),
                            labelStyle: TextStyle(
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected ? st.color : pal.textSecondary,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          await widget.controller.saveDailyPlanTask(
                            DailyPlanTask(
                              id: existing?.id,
                              dateKey: _selectedDateKey,
                              slot: slot,
                              title: titleCtrl.text.trim(),
                              predictedTime: predCtrl.text.trim(),
                              actualTime: actualCtrl.text.trim(),
                              status: status,
                              createdAt: existing?.createdAt ??
                                  DateTime.now().toIso8601String(),
                            ),
                          );
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          showAppToast(ctx, 'کار در برنامه روز ثبت شد.');
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('ذخیره کار'),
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

    titleCtrl.dispose();
    predCtrl.dispose();
    actualCtrl.dispose();
  }

  Future<void> _openReflectionSheet(
    BuildContext context,
    DailyPlanReflection current,
  ) async {
    final doneCtrl = TextEditingController(text: current.doneAnalysis);
    final delCtrl = TextEditingController(text: current.deletedAnalysis);
    final latCtrl = TextEditingController(text: current.laterAnalysis);
    final sumCtrl = TextEditingController(text: current.daySummary);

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
                  'تحلیل روز ${JalaliUtils.formatShort(_selectedDateKey)}',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: doneCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'تحلیل کارهای انجام‌شده (✓)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: delCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'تحلیل کارهای حذف‌شده (✕)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: latCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'تحلیل کارهای موکول‌شده به بعد (←)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: sumCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'تحلیل کلی و جمع‌بندی روز',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    await widget.controller.saveDailyPlanReflection(
                      DailyPlanReflection(
                        dateKey: _selectedDateKey,
                        doneAnalysis: doneCtrl.text.trim(),
                        deletedAnalysis: delCtrl.text.trim(),
                        laterAnalysis: latCtrl.text.trim(),
                        daySummary: sumCtrl.text.trim(),
                        updatedAt: DateTime.now().toIso8601String(),
                      ),
                    );
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    showAppToast(ctx, 'تحلیل روز ذخیره شد.');
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('ذخیره تحلیل روز'),
                ),
              ],
            ),
          ),
        );
      },
    );

    doneCtrl.dispose();
    delCtrl.dispose();
    latCtrl.dispose();
    sumCtrl.dispose();
  }
}

class _CounterChip extends StatelessWidget {
  final String label;
  final String value;

  const _CounterChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeSlotSection extends StatelessWidget {
  final DailyTimeSlot slot;
  final List<DailyPlanTask> tasks;
  final AppPalette pal;
  final VoidCallback onAddTask;
  final Future<void> Function(DailyPlanTask, DailyTaskStatus) onChangeStatus;
  final void Function(DailyPlanTask) onEditTask;
  final Future<void> Function(DailyPlanTask) onMoveToTomorrow;
  final Future<void> Function(DailyPlanTask) onDeleteTask;

  const _TimeSlotSection({
    required this.slot,
    required this.tasks,
    required this.pal,
    required this.onAddTask,
    required this.onChangeStatus,
    required this.onEditTask,
    required this.onMoveToTomorrow,
    required this.onDeleteTask,
  });

  @override
  Widget build(BuildContext context) {
    final slotIcon = switch (slot) {
      DailyTimeSlot.morning => Icons.wb_sunny_rounded,
      DailyTimeSlot.afternoon => Icons.wb_twilight_rounded,
      DailyTimeSlot.evening => Icons.nights_stay_rounded,
    };
    final slotColor = switch (slot) {
      DailyTimeSlot.morning => AppColors.gold,
      DailyTimeSlot.afternoon => AppColors.turquoise,
      DailyTimeSlot.evening => AppColors.lapis,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(slotIcon, size: 19, color: slotColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  slot.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: slotColor,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onAddTask,
                icon: Icon(Icons.add_rounded, size: 16, color: slotColor),
                label: Text(
                  'افزودن',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: slotColor,
                  ),
                ),
              ),
            ],
          ),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'کاری در این بازه ثبت نشده است.',
                style: TextStyle(fontSize: 11.5, color: pal.textMuted),
              ),
            )
          else
            ...tasks.map((task) {
              return Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: pal.surfaceWarm,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: task.status.color.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => onEditTask(task),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    decoration: task.status ==
                                            DailyTaskStatus.deleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: pal.textPrimary,
                                  ),
                                ),
                                if (task.predictedTime.isNotEmpty ||
                                    task.actualTime.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    toPersianDigits(
                                      'پیش‌بینی: ${task.predictedTime.isEmpty ? '—' : task.predictedTime}  •  نهایی: ${task.actualTime.isEmpty ? '—' : task.actualTime}',
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: pal.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          onPressed: () => onDeleteTask(task),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _TaskActionChip(
                          label: 'انجام شد ✓',
                          active: task.status == DailyTaskStatus.done,
                          color: AppColors.smallBite,
                          pal: pal,
                          onTap: () => onChangeStatus(
                            task,
                            task.status == DailyTaskStatus.done
                                ? DailyTaskStatus.pending
                                : DailyTaskStatus.done,
                          ),
                        ),
                        _TaskActionChip(
                          label: 'حذف شد ✕',
                          active: task.status == DailyTaskStatus.deleted,
                          color: AppColors.danger,
                          pal: pal,
                          onTap: () => onChangeStatus(
                            task,
                            task.status == DailyTaskStatus.deleted
                                ? DailyTaskStatus.pending
                                : DailyTaskStatus.deleted,
                          ),
                        ),
                        _TaskActionChip(
                          label: 'بعداً ←',
                          active: task.status == DailyTaskStatus.later,
                          color: AppColors.lapis,
                          pal: pal,
                          onTap: () => onChangeStatus(
                            task,
                            task.status == DailyTaskStatus.later
                                ? DailyTaskStatus.pending
                                : DailyTaskStatus.later,
                          ),
                        ),
                        if (task.status == DailyTaskStatus.later)
                          ActionChip(
                            label: const Text(
                              'انتقال به فردا',
                              style: TextStyle(fontSize: 10.5),
                            ),
                            avatar: const Icon(
                              Icons.next_plan_outlined,
                              size: 14,
                            ),
                            onPressed: () => onMoveToTomorrow(task),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _TaskActionChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;
  final AppPalette pal;
  final VoidCallback onTap;

  const _TaskActionChip({
    required this.label,
    required this.active,
    required this.color,
    required this.pal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.16) : pal.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: active ? color : pal.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w800 : FontWeight.w500,
            color: active ? color : pal.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ReflectionLine extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final AppPalette pal;

  const _ReflectionLine({
    required this.label,
    required this.value,
    required this.color,
    required this.pal,
  });

  @override
  Widget build(BuildContext context) {
    final empty = value.trim().isEmpty;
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
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            empty ? 'هنوز ثبت نشده' : value,
            style: TextStyle(
              fontSize: 12,
              color: empty ? pal.textMuted : pal.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
