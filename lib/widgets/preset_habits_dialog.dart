import 'package:flutter/material.dart';
import '../data/preset_habits.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import 'app_toast.dart';
import 'motion.dart';
import 'past_chelle_wizard_dialog.dart';

/// انتخاب یک عادت آماده برای پر کردن خودکار فرم افزودن عادت
Future<PresetHabit?> showPresetHabitSelectorForForm(BuildContext context) {
  return showDialog<PresetHabit>(
    context: context,
    builder: (ctx) => const _PresetHabitsDialog(singleSelectMode: true),
  );
}

/// مرور و افزودن یک یا چند عادت آماده دوره مستقیم به جدول الف (یا سفارشی‌سازی)
Future<void> showBulkPresetHabitsDialog(
  BuildContext context,
  AppController controller,
) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _PresetHabitsDialog(
      singleSelectMode: false,
      controller: controller,
    ),
  );
}

class _PresetHabitsDialog extends StatefulWidget {
  final bool singleSelectMode;
  final AppController? controller;

  const _PresetHabitsDialog({
    required this.singleSelectMode,
    this.controller,
  });

  @override
  State<_PresetHabitsDialog> createState() => _PresetHabitsDialogState();
}

class _PresetHabitsDialogState extends State<_PresetHabitsDialog> {
  static const List<String> _categories = [
    'همه',
    'حرام',
    'واجب',
    'مستحب',
    'مکروه',
    'سلامتی',
    'خانواده',
    'علمی',
  ];

  String _selectedCategory = 'همه';
  final Set<int> _selectedIndices = {};
  bool _activateNow = true;
  bool _saving = false;

  String _displayCategoryLabel(String cat) {
    switch (cat) {
      case 'حرام':
        return 'محرمات';
      case 'واجب':
        return 'واجبات';
      case 'مستحب':
        return 'مستحبات';
      case 'مکروه':
        return 'مکروهات';
      default:
        return cat;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final existingTitles = widget.controller?.habits
            .map((h) => h.title.trim())
            .toSet() ??
        const <String>{};

    final indexedPresets = <(int index, PresetHabit item)>[];
    for (var i = 0; i < PresetHabitsCatalog.all.length; i++) {
      final item = PresetHabitsCatalog.all[i];
      if (_selectedCategory == 'همه' || item.category == _selectedCategory) {
        indexedPresets.add((i, item));
      }
    }

    return Dialog(
      backgroundColor: pal.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: pal.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 670),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // هدر پنجره
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.turquoise, AppColors.lapis],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_stories_rounded,
                    color: AppColors.goldSoft,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.singleSelectMode
                              ? 'انتخاب عادت آماده دوره'
                              : 'عادت‌ها و لقمه‌های آماده دوره',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          toPersianDigits(
                            '${PresetHabitsCatalog.all.length} عادت با لقمه‌های پیشنهادی در ۷ دسته',
                          ),
                          style: const TextStyle(
                            color: AppColors.goldSoft,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),

            // فیلتر دسته‌ها
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
                    final selected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(_displayCategoryLabel(cat)),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                        selectedColor: pal.turquoise,
                        backgroundColor: pal.surface,
                        side: BorderSide(
                          color: selected ? pal.turquoise : pal.border,
                        ),
                        labelStyle: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : pal.textSecondary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // فهرست عادت‌های آماده
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
                itemCount: indexedPresets.length,
                itemBuilder: (context, pos) {
                  final (idx, item) = indexedPresets[pos];
                  final isSelected = _selectedIndices.contains(idx);
                  final alreadyAdded = existingTitles.contains(item.title);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ScaleTap(
                      onTap: () {
                        if (widget.singleSelectMode) {
                          Navigator.of(context).pop(item);
                        } else {
                          setState(() {
                            if (isSelected) {
                              _selectedIndices.remove(idx);
                            } else {
                              _selectedIndices.add(idx);
                            }
                          });
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: isSelected ? pal.turquoiseSoft : pal.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected ? pal.turquoise : pal.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (!widget.singleSelectMode) ...[
                                  Icon(
                                    isSelected
                                        ? Icons.check_box_rounded
                                        : Icons.check_box_outline_blank_rounded,
                                    color: isSelected
                                        ? pal.turquoise
                                        : pal.textMuted,
                                    size: 21,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: pal.textPrimary,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: pal.lapisSoft,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Text(
                                    _displayCategoryLabel(item.category),
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: pal.lapis,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (item.note != null || alreadyAdded) ...[
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  if (item.note != null)
                                    Text(
                                      item.note!,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: pal.gold,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  if (alreadyAdded)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: pal.smallBiteSoft,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'در جدول الف هست',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.smallBite,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 8),
                            _PresetBiteRow(
                              label: 'کوچک',
                              value: item.smallBite,
                              color: AppColors.smallBite,
                            ),
                            const SizedBox(height: 4),
                            _PresetBiteRow(
                              label: 'ویژه',
                              value: item.specialBite,
                              color: AppColors.specialBite,
                            ),
                            const SizedBox(height: 4),
                            _PresetBiteRow(
                              label: 'اضطراری',
                              value: item.emergencyBite,
                              color: item.hasEmergencyBite
                                  ? AppColors.emergencyBite
                                  : pal.textMuted,
                            ),
                            if (!widget.singleSelectMode &&
                                widget.controller != null) ...[
                              const SizedBox(height: 6),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    final ctrl = widget.controller!;
                                    Navigator.of(context).pop();
                                    await handleCreateHabitFlow(
                                      context,
                                      ctrl,
                                      initialPreset: item,
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: const Icon(
                                    Icons.edit_calendar_rounded,
                                    size: 15,
                                  ),
                                  label: const Text(
                                    'تغییر لقمه‌ها / تاریخ شروع گذشته',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // فوتر افزودن گروهی در حالت چندانتخابی
            if (!widget.singleSelectMode && widget.controller != null)
              Container(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                decoration: BoxDecoration(
                  color: pal.surface,
                  border: Border(top: BorderSide(color: pal.border)),
                  borderRadius:
                      const BorderRadius.vertical(bottom: Radius.circular(26)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: pal.turquoise,
                      value: _activateNow,
                      onChanged: (v) => setState(() => _activateNow = v),
                      title: Text(
                        'شروع چله از امروز برای موارد انتخابی',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: pal.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        TextButton(
                          onPressed:
                              _saving ? null : () => Navigator.pop(context),
                          child: const Text('بستن'),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _selectedIndices.isEmpty || _saving
                                ? null
                                : () => _addSelected(context),
                            icon: const Icon(Icons.playlist_add_check_rounded),
                            label: Text(
                              _selectedIndices.isEmpty
                                  ? 'حداقل یک عادت انتخاب کنید'
                                  : toPersianDigits(
                                      'افزودن (${_selectedIndices.length} عادت)',
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _addSelected(BuildContext context) async {
    final ctrl = widget.controller;
    if (ctrl == null || _selectedIndices.isEmpty) return;
    setState(() => _saving = true);

    final sorted = _selectedIndices.toList()..sort();
    for (final idx in sorted) {
      final preset = PresetHabitsCatalog.all[idx];
      await ctrl.addHabitToTableA(
        title: preset.title,
        category: preset.category,
        smallBite: preset.smallBite,
        specialBite: preset.specialBite,
        emergencyBite: preset.emergencyBite,
        activateImmediately: _activateNow,
      );
    }

    if (!context.mounted) return;
    Navigator.of(context).pop();
    showAppToast(
      context,
      toPersianDigits(
        '${sorted.length} عادت آماده به جدول الف اضافه شد.',
      ),
    );
  }
}

class _PresetBiteRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _PresetBiteRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 54,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 11.8,
              color: value == 'ندارد' ? pal.textMuted : pal.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
