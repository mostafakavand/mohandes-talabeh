import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/app_toast.dart';

class SatanTacticsScreen extends StatefulWidget {
  final AppController controller;

  const SatanTacticsScreen({super.key, required this.controller});

  @override
  State<SatanTacticsScreen> createState() => _SatanTacticsScreenState();
}

class _SatanTacticsScreenState extends State<SatanTacticsScreen> {
  int? _filterHabitId; // null = همه عادت‌ها

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final habits = controller.habits;
        final habitById = {for (final h in habits) if (h.id != null) h.id!: h};

        final filtered = controller.satanTactics.where((t) {
          if (_filterHabitId == null) return true;
          return t.habitId == _filterHabitId;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'تاکتیک‌های شیطان',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ),
          floatingActionButton: habits.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _openTacticSheet(context),
                  backgroundColor: AppColors.lapis,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add_moderator_rounded),
                  label: const Text(
                    'ثبت حربه و راهکار',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              // کارت معرفی
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.lapis, Color(0xFF2B4B7C)],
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
                          Icons.shield_rounded,
                          color: AppColors.goldSoft,
                          size: 24,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'شناخت ریشه تکرار شکست‌ها',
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
                      'هر زمان در عادتی دچار شکست تکراری شدید، اینجا حربه وسوسه را مشخص کنید و برایش راهکار عملی خودتان را بنویسید.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12.2,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),

              if (habits.isNotEmpty) ...[
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: const Text('همه عادت‌ها'),
                          selected: _filterHabitId == null,
                          onSelected: (_) =>
                              setState(() => _filterHabitId = null),
                          selectedColor: AppColors.lapis,
                          backgroundColor: AppColors.surface,
                          labelStyle: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _filterHabitId == null
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      ...habits.map((h) {
                        final selected = _filterHabitId == h.id;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(h.title),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _filterHabitId = h.id),
                            selectedColor: AppColors.lapis,
                            backgroundColor: AppColors.surface,
                            labelStyle: TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 14),

              if (habits.isEmpty)
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'ابتدا در «جدول الف» حداقل یک عادت ثبت کنید تا بتوانید حربه‌ها و راهکارهای مربوط به آن را اینجا یادداشت کنید.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, height: 1.6),
                  ),
                )
              else if (filtered.isEmpty)
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'هنوز موردی ثبت نشده است. با دکمه «ثبت حربه و راهکار» اولین تحلیل را بنویسید.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, height: 1.6),
                  ),
                )
              else
                ...filtered.map((entry) {
                  final habit = habitById[entry.habitId];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(15),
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.dangerSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                entry.tacticName,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.danger,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                habit?.title ?? 'عادت حذف‌شده',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.lapis,
                                ),
                              ),
                            ),
                            Text(
                              JalaliUtils.formatShort(entry.dateKey),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.turquoiseSoft.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'راهکار من:',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.turquoise,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                entry.solutionText,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.55,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () =>
                                  _openTacticSheet(context, existing: entry),
                              icon: const Icon(Icons.edit_outlined, size: 17),
                              label: const Text('ویرایش'),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                if (entry.id != null) {
                                  await controller.deleteSatanTactic(entry.id!);
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.danger,
                              ),
                              icon: const Icon(Icons.delete_outline, size: 17),
                              label: const Text('حذف'),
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
      },
    );
  }

  Future<void> _openTacticSheet(
    BuildContext context, {
    SatanTacticEntry? existing,
  }) async {
    final habits = widget.controller.habits;
    if (habits.isEmpty) return;

    var selectedHabitId =
        existing?.habitId ?? _filterHabitId ?? habits.first.id!;
    if (habits.firstWhereOrNull((h) => h.id == selectedHabitId) == null) {
      selectedHabitId = habits.first.id!;
    }
    var selectedTactic =
        existing?.tacticName ?? AppConstants.satanTactics.first;
    final solutionCtrl =
        TextEditingController(text: existing?.solutionText ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    existing == null
                        ? 'ثبت حربه شیطان و راهکار'
                        : 'ویرایش حربه و راهکار',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    value: selectedHabitId,
                    decoration: const InputDecoration(
                      labelText: 'عادت مربوطه',
                    ),
                    items: habits
                        .where((h) => h.id != null)
                        .map((h) => DropdownMenuItem(
                              value: h.id!,
                              child: Text(h.title),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setS(() => selectedHabitId = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'کدام تاکتیک در این عادت رخ داده است؟',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.satanTactics.map((tactic) {
                      final selected = selectedTactic == tactic;
                      return ChoiceChip(
                        label: Text(tactic),
                        selected: selected,
                        onSelected: (_) => setS(() => selectedTactic = tactic),
                        selectedColor: AppColors.dangerSoft,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: selected ? AppColors.danger : AppColors.border,
                        ),
                        labelStyle: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.danger
                              : AppColors.textPrimary,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: solutionCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'راهکار پیشنهادی خودتان در برابر این حربه',
                      hintText:
                          'مثلاً: قبل از ساعت ۲۱ موبایل را کنار بگذارم / با یادآوری هدف شروع کنم...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      if (solutionCtrl.text.trim().isEmpty) {
                        showAppToast(
                          ctx,
                          'لطفاً راهکار خودتان را هم بنویسید.',
                          isError: true,
                        );
                        return;
                      }
                      if (existing == null) {
                        await widget.controller.addSatanTactic(
                          habitId: selectedHabitId,
                          tacticName: selectedTactic,
                          solutionText: solutionCtrl.text.trim(),
                        );
                      } else {
                        await widget.controller.updateSatanTactic(
                          existing.copyWith(
                            habitId: selectedHabitId,
                            tacticName: selectedTactic,
                            solutionText: solutionCtrl.text.trim(),
                          ),
                        );
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('ذخیره'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
