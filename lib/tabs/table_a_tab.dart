import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/modals.dart';
import '../widgets/past_chelle_wizard_dialog.dart';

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

  static const _categories = ['همه', ...AppConstants.tableACategories];

  @override
  Widget build(BuildContext context) {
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
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.gold,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'جدول الف (مخزن عادت‌ها)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'عادت‌ها و لقمه‌هایشان را اینجا تعریف کنید و چله به چله از میان آن‌ها انتخاب کنید.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // فیلتر دسته‌بندی
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  final selected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                      selectedColor: AppColors.turquoise,
                      backgroundColor: AppColors.surface,
                      labelStyle: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : AppColors.textSecondary,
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
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    const Text(
                      'جدول الف شما هنوز خالی است',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'می‌توانید عادت‌های دلخواه خود را اضافه کنید یا ۳ عادت پیشنهادی نمونه را برای شروع بارگذاری کنید.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await controller.addHabitToTableA(
                          title: 'تلاوت و تدبر قرآن',
                          category: 'مستحب',
                          smallBite: 'یک صفحه تلاوت همراه با ترجمه',
                          specialBite: 'نصف صفحه تلاوت',
                          emergencyBite: 'پنج آیه با حضور قلب',
                          activateImmediately: true,
                        );
                        await controller.addHabitToTableA(
                          title: 'مطالعه روزانه',
                          category: 'علمی',
                          smallBite: 'خواندن ۱۰ صفحه کتاب',
                          specialBite: 'خواندن ۴ صفحه کتاب',
                          emergencyBite: 'خواندن ۱ صفحه کتاب',
                          activateImmediately: false,
                        );
                        await controller.addHabitToTableA(
                          title: 'تحرک و تندرستی',
                          category: 'سلامتی',
                          smallBite: '۲۰ دقیقه پیاده‌روی یا ورزش',
                          specialBite: '۱۰ دقیقه نرمش در منزل',
                          emergencyBite: '۳ دقیقه کشش و تنفس عمیق',
                          activateImmediately: false,
                        );
                      },
                      icon: const Icon(Icons.auto_fix_high_rounded),
                      label: const Text('افزودن ۳ عادت پیشنهادی نمونه'),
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
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: activeCycle != null
                          ? AppColors.turquoise.withValues(alpha: 0.45)
                          : AppColors.border,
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
                          const Spacer(),
                          if (activeCycle != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.smallBiteSoft,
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
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            toPersianDigits(
                              '$completedCount چله موفق • $brokenCount شکست',
                            ),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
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
                                  ? AppColors.goldSoft
                                  : AppColors.turquoiseSoft,
                              foregroundColor: isPendingNext
                                  ? AppColors.gold
                                  : AppColors.turquoise,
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
            style: const TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
