import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/modals.dart';
import '../widgets/past_chelle_wizard_dialog.dart';
import '../widgets/preset_habits_dialog.dart';

class TableATab extends StatefulWidget {
  final AppController controller;
  final GlobalKey? headerKey;
  final GlobalKey? fabKey;

  const TableATab({
    super.key,
    required this.controller,
    this.headerKey,
    this.fabKey,
  });

  @override
  State<TableATab> createState() => _TableATabState();
}

class _TableATabState extends State<TableATab> {
  String _selectedCategory = 'همه';

  static List<String> _buildCategories(List<Habit> habits) {
    final set = <String>{'همه', ...AppConstants.tableACategories};
    for (final h in habits) {
      final c = h.category.trim();
      if (c.isNotEmpty) set.add(c);
    }
    return set.toList();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final controller = widget.controller;
    final filtered = controller.habits.where((h) {
      if (_selectedCategory == 'همه') return true;
      return h.category == _selectedCategory;
    }).toList();

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
          children: [
            // توضیح جدول الف
            Container(
              key: widget.headerKey,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: pal.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: pal.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: pal.goldSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: pal.gold,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'جدول الف (مخزن عادت‌ها)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: pal.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'عادت‌ها و لقمه‌هایشان را اینجا تعریف کنید و چله به چله از میان آن‌ها انتخاب کنید.',
                          style: TextStyle(
                            fontSize: 12,
                            color: pal.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // دکمه دسترسی سریع به ۲۴ عادت آماده دوره
            FilledButton.tonalIcon(
              onPressed: () => showBulkPresetHabitsDialog(context, controller),
              style: FilledButton.styleFrom(
                backgroundColor: pal.goldSoft,
                foregroundColor: pal.gold,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              icon: const Icon(Icons.auto_stories_rounded, size: 20),
              label: const Text(
                'افزودن از عادت‌ها و لقمه‌های آماده دوره (۲۴ عادت)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),

            const SizedBox(height: 12),

            // فیلتر دسته‌بندی
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _buildCategories(controller.habits).map((cat) {
                  final selected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                      selectedColor: AppColors.turquoise,
                      backgroundColor: pal.surface,
                      labelStyle: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : pal.textSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 14),

            if (controller.habits.isEmpty)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: pal.border),
                ),
                child: Column(
                  children: [
                    Text(
                      'جدول الف شما هنوز خالی است',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: pal.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'می‌توانید عادت‌های دلخواه خود را بسازید یا مستقیماً از فهرست عادت‌ها و لقمه‌های آماده دوره انتخاب کنید.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: pal.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () =>
                          showBulkPresetHabitsDialog(context, controller),
                      icon: const Icon(Icons.auto_stories_rounded),
                      label: const Text('انتخاب از عادت‌های آماده دوره'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => handleCreateHabitFlow(context, controller),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('ساخت عادت جدید به صورت دستی'),
                    ),
                  ],
                ),
              )
            else
              ...filtered.map((habit) {
                final activeCycle = controller.cycles.firstWhereOrNull(
                  (c) =>
                      c.habitId == habit.id &&
                      c.status == CycleStatus.active,
                );
                final completedCount = controller.cycles
                    .where((c) =>
                        c.habitId == habit.id &&
                        c.status == CycleStatus.completed)
                    .length;
                final brokenCount = controller.cycles
                        .where((c) =>
                            c.habitId == habit.id &&
                            c.status == CycleStatus.broken)
                        .length +
                    habit.initialFailures;
                final isPendingNext =
                    controller.pendingNextChelleHabitIds.contains(habit.id);

                final activeDay = activeCycle == null
                    ? 0
                    : (JalaliUtils.daysBetween(
                                activeCycle.startDate, controller.todayKey) +
                            1)
                        .clamp(1, ChelleCycle.totalDays);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: pal.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: activeCycle != null
                          ? pal.turquoise.withValues(alpha: 0.45)
                          : pal.border,
                    ),
                  ),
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
                              color: pal.turquoiseSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              habit.category,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: pal.turquoise,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (activeCycle != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: pal.smallBiteSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                toPersianDigits(
                                  'فعال در چله ${activeCycle.cycleNumber} (روز $activeDay)',
                                ),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.smallBite,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        habit.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      _BiteSummaryLine(
                        label: 'کوچک',
                        text: habit.smallBite,
                        color: AppColors.smallBite,
                      ),
                      const SizedBox(height: 5),
                      _BiteSummaryLine(
                        label: 'ویژه',
                        text: habit.specialBite,
                        color: AppColors.specialBite,
                      ),
                      const SizedBox(height: 5),
                      _BiteSummaryLine(
                        label: 'اضطراری',
                        text: habit.emergencyBite,
                        color: AppColors.emergencyBite,
                      ),
                      if (habit.finalBite.trim().isNotEmpty) ...[
                        const SizedBox(height: 5),
                        _BiteSummaryLine(
                          label: 'نهایی',
                          text: habit.finalBite,
                          color: AppColors.turquoise,
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            toPersianDigits(
                              '$completedCount چله موفق • $brokenCount شکست',
                            ),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: pal.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          if (activeCycle != null)
                            IconButton(
                              tooltip: 'تغییر تاریخ شروع چله',
                              onPressed: () => showChangeCycleStartDateDialog(
                                context,
                                controller,
                                habit: habit,
                                cycle: activeCycle,
                              ),
                              icon: const Icon(
                                Icons.date_range_rounded,
                                size: 20,
                                color: AppColors.turquoise,
                              ),
                            ),
                          IconButton(
                            tooltip: 'ویرایش',
                            onPressed: () async {
                              final res = await showHabitFormSheet(
                                context,
                                existing: habit,
                              );
                              if (res != null) {
                                await controller.updateHabitInTableA(
                                  habit.copyWith(
                                    title: res.title,
                                    category: res.category,
                                    smallBite: res.smallBite,
                                    specialBite: res.specialBite,
                                    emergencyBite: res.emergencyBite,
                                    finalBite: res.finalBite,
                                  ),
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          IconButton(
                            tooltip: 'حذف',
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (c) => AlertDialog(
                                  title: const Text('حذف از جدول الف'),
                                  content: Text(
                                    'آیا عادت «${habit.title}» و تاریخچه آن حذف شود؟',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(c, false),
                                      child: const Text('انصراف'),
                                    ),
                                    FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.danger,
                                      ),
                                      onPressed: () => Navigator.pop(c, true),
                                      child: const Text('حذف'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true && habit.id != null) {
                                await controller
                                    .deleteHabitFromTableA(habit.id!);
                              }
                            },
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                      if (activeCycle == null && habit.id != null) ...[
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.tonalIcon(
                            onPressed: () async {
                              if (isPendingNext) {
                                final item = controller.pendingNextChelles
                                    .firstWhereOrNull(
                                        (p) => p.habit.id == habit.id);
                                if (item != null) {
                                  await showNextChelleSetupDialog(
                                    context,
                                    controller,
                                    item,
                                  );
                                  return;
                                }
                              }
                              await controller.startNewChelleForHabit(
                                habitId: habit.id!,
                                smallBite: habit.smallBite,
                                specialBite: habit.specialBite,
                                emergencyBite: habit.emergencyBite,
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: isPendingNext
                                  ? pal.goldSoft
                                  : pal.turquoiseSoft,
                              foregroundColor: isPendingNext
                                  ? pal.gold
                                  : pal.turquoise,
                            ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(
                              completedCount > 0
                                  ? toPersianDigits(
                                      'شروع چله ${completedCount + 1} (انتخاب لقمه‌ها)',
                                    )
                                  : 'شروع چله برای این عادت',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ],
        ),
        Positioned(
          bottom: 18,
          left: 18,
          child: FloatingActionButton.extended(
            key: widget.fabKey,
            onPressed: () => handleCreateHabitFlow(context, controller),
            backgroundColor: AppColors.turquoise,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'عادت جدید',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _BiteSummaryLine extends StatelessWidget {
  final String label;
  final String text;
  final Color color;

  const _BiteSummaryLine({
    required this.label,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 62,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 12.5, color: context.pal.textPrimary),
          ),
        ),
      ],
    );
  }
}
