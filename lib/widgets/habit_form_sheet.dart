import 'package:flutter/material.dart';
import '../data/preset_habits.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import 'jalali_date_picker.dart';
import 'preset_habits_dialog.dart';

class HabitFormResult {
  final String title;
  final String category;
  final String smallBite;
  final String specialBite;
  final String emergencyBite;
  final String finalBite;
  final bool activateImmediately;
  final String? pastStartDateKey;

  const HabitFormResult({
    required this.title,
    required this.category,
    required this.smallBite,
    required this.specialBite,
    required this.emergencyBite,
    this.finalBite = '',
    required this.activateImmediately,
    this.pastStartDateKey,
  });
}

Future<HabitFormResult?> showHabitFormSheet(
  BuildContext context, {
  Habit? existing,
  PresetHabit? initialPreset,
}) {
  return showModalBottomSheet<HabitFormResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _HabitFormSheet(
      existing: existing,
      initialPreset: initialPreset,
    ),
  );
}

class _HabitFormSheet extends StatefulWidget {
  final Habit? existing;
  final PresetHabit? initialPreset;

  const _HabitFormSheet({this.existing, this.initialPreset});

  @override
  State<_HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<_HabitFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _smallCtrl;
  late final TextEditingController _specialCtrl;
  late final TextEditingController _emergencyCtrl;
  late final TextEditingController _finalCtrl;
  late final TextEditingController _customCatCtrl;
  late String _category;
  bool _activateNow = true;
  bool _startedInPast = false;
  late String _pastStartKey;

  static const _categories = AppConstants.tableACategories;
  static const _customCategoryKey = 'سایر (دلخواه)';

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final p = widget.initialPreset;
    _titleCtrl = TextEditingController(text: e?.title ?? p?.title ?? '');
    _smallCtrl = TextEditingController(text: e?.smallBite ?? p?.smallBite ?? '');
    _specialCtrl =
        TextEditingController(text: e?.specialBite ?? p?.specialBite ?? '');
    _emergencyCtrl = TextEditingController(
      text: e?.emergencyBite ?? p?.emergencyBite ?? '',
    );
    _finalCtrl = TextEditingController(text: e?.finalBite ?? '');
    final initCat = (e?.category ?? p?.category ?? '').trim();
    if (initCat.isNotEmpty && !_categories.contains(initCat)) {
      _category = _customCategoryKey;
      _customCatCtrl = TextEditingController(text: initCat);
    } else {
      _category = (initCat.isNotEmpty && _categories.contains(initCat))
          ? initCat
          : _categories.first;
      _customCatCtrl = TextEditingController();
    }
    _pastStartKey = JalaliUtils.addDays(JalaliUtils.todayKey(), -1);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _smallCtrl.dispose();
    _specialCtrl.dispose();
    _emergencyCtrl.dispose();
    _finalCtrl.dispose();
    _customCatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEdit = widget.existing != null;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: pal.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEdit ? 'ویرایش عادت جدول الف' : 'افزودن عادت به جدول الف',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'برای هر عادت، سه سطح «لقمه کوچک»، «ویژه» و «اضطراری» تعیین کنید (در صورت نبودن لقمه اضطراری، «ندارد» بنویسید).',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (!isEdit) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final chosen = await showPresetHabitSelectorForForm(context);
                    if (chosen == null || !mounted) return;
                    setState(() {
                      _titleCtrl.text = chosen.title;
                      if (_categories.contains(chosen.category)) {
                        _category = chosen.category;
                      }
                      _smallCtrl.text = chosen.smallBite;
                      _specialCtrl.text = chosen.specialBite;
                      _emergencyCtrl.text = chosen.emergencyBite;
                    });
                  },
                  icon: const Icon(Icons.auto_stories_rounded, size: 18),
                  label: const Text('انتخاب از عادت‌های آماده دوره'),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'عنوان عادت',
                  hintText: 'مثلاً: تلاوت قرآن، پیاده‌روی، مطالعه روزانه',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'عنوان عادت را بنویسید' : null,
              ),
              const SizedBox(height: 14),
              Text(
                'دسته‌بندی',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [..._categories, _customCategoryKey].map((cat) {
                  final selected = _category == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = cat),
                    selectedColor: pal.turquoiseSoft,
                    backgroundColor: pal.surface,
                    side: BorderSide(
                      color: selected ? pal.turquoise : pal.border,
                    ),
                    labelStyle: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? pal.turquoise
                          : pal.textSecondary,
                    ),
                  );
                }).toList(),
              ),
              if (_category == _customCategoryKey) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _customCatCtrl,
                  decoration: const InputDecoration(
                    labelText: 'نام دسته‌بندی دلخواه (خانه یازدهم جدول الف)',
                    hintText: 'مثلاً: مدیریت زمان، روابط اجتماعی، پژوهش',
                  ),
                  validator: (v) {
                    if (_category != _customCategoryKey) return null;
                    return (v == null || v.trim().isEmpty)
                        ? 'نام دسته‌بندی دلخواه را بنویسید'
                        : null;
                  },
                ),
              ],
              const SizedBox(height: 14),
              _BiteInputField(
                controller: _smallCtrl,
                label: 'لقمه کوچک (اصل روزانه)',
                hint: 'مثلاً: خواندن ۵ صفحه کتاب / ۲۰ دقیقه پیاده‌روی',
                color: AppColors.smallBite,
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: 12),
              _BiteInputField(
                controller: _specialCtrl,
                label: 'لقمه ویژه (حداکثر ۷ بار در چله)',
                hint: 'مثلاً: خواندن ۲ صفحه / ۱۰ دقیقه پیاده‌روی',
                color: AppColors.specialBite,
                icon: Icons.auto_awesome_outlined,
              ),
              const SizedBox(height: 12),
              _BiteInputField(
                controller: _emergencyCtrl,
                label: 'لقمه اضطراری (سقف ۱ بار در چله یا «ندارد»)',
                hint: 'مثلاً: خواندن ۱ خط / یا «ندارد»',
                color: AppColors.emergencyBite,
                icon: Icons.bolt_rounded,
                isOptionalNone: true,
              ),
              const SizedBox(height: 12),
              _BiteInputField(
                controller: _finalCtrl,
                label: 'لقمه نهایی (اختیاری - مقصد ملکه‌سازی و تثبیت)',
                hint: 'مثلاً: تلاوت روزانه ۱ حزب کامل / ۳۰ دقیقه پیاده‌روی',
                color: AppColors.turquoise,
                icon: Icons.flag_rounded,
                isOptionalNone: true,
                showNoneShortcut: false,
              ),
              if (!isEdit) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: pal.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: pal.border),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text(
                          'فعال‌سازی چله برای این عادت',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'اگر غیرفعال باشد، فقط در جدول الف ذخیره می‌شود.',
                          style: TextStyle(fontSize: 12),
                        ),
                        activeColor: AppColors.turquoise,
                        value: _activateNow,
                        onChanged: (v) => setState(() => _activateNow = v),
                      ),
                      if (_activateNow) ...[
                        const Divider(height: 1, color: AppColors.border),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: ChoiceChip(
                                      label: const Center(
                                        child: Text('شروع از امروز'),
                                      ),
                                      selected: !_startedInPast,
                                      onSelected: (_) => setState(
                                        () => _startedInPast = false,
                                      ),
                                      selectedColor: pal.turquoiseSoft,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ChoiceChip(
                                      label: const Center(
                                        child: Text('قبلاً شروع کرده‌ام'),
                                      ),
                                      selected: _startedInPast,
                                      onSelected: (_) => setState(
                                        () => _startedInPast = true,
                                      ),
                                      selectedColor: pal.goldSoft,
                                    ),
                                  ),
                                ],
                              ),
                              if (_startedInPast) ...[
                                const SizedBox(height: 10),
                                InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () async {
                                    final picked =
                                        await showJalaliDatePickerDialog(
                                      context,
                                      initialDateKey: _pastStartKey,
                                      maxDateKey: JalaliUtils.todayKey(),
                                    );
                                    if (picked != null) {
                                      setState(() => _pastStartKey = picked);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                      decoration: BoxDecoration(
                                        color: pal.goldSoft.withValues(
                                          alpha: 0.65,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: pal.gold),
                                      ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_rounded,
                                          size: 17,
                                          color: AppColors.gold,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'تاریخ شروع: ${JalaliUtils.formatFull(_pastStartKey)}',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const Text(
                                          'تغییر',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.turquoise,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  final emRaw = _emergencyCtrl.text.trim();
                  final resolvedCategory = _category == _customCategoryKey
                      ? _customCatCtrl.text.trim()
                      : _category;
                  Navigator.of(context).pop(HabitFormResult(
                    title: _titleCtrl.text.trim(),
                    category: resolvedCategory,
                    smallBite: _smallCtrl.text.trim(),
                    specialBite: _specialCtrl.text.trim(),
                    emergencyBite: emRaw.isEmpty ? 'ندارد' : emRaw,
                    finalBite: _finalCtrl.text.trim(),
                    activateImmediately: _activateNow,
                    pastStartDateKey:
                        (_activateNow && _startedInPast) ? _pastStartKey : null,
                  ));
                },
                child: Text(isEdit
                    ? 'ذخیره تغییرات'
                    : (_activateNow && _startedInPast
                        ? 'ادامه و ثبت سابقه گذشته'
                        : 'ثبت در جدول الف')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BiteInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final Color color;
  final IconData icon;
  final bool isOptionalNone;
  final bool showNoneShortcut;

  const _BiteInputField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.color,
    required this.icon,
    this.isOptionalNone = false,
    this.showNoneShortcut = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: color, size: 20),
        suffixIcon: (isOptionalNone && showNoneShortcut)
            ? TextButton(
                onPressed: () => controller.text = 'ندارد',
                child: Text(
                  'ندارد',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              )
            : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color.withValues(alpha: 0.35)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: 1.6),
        ),
      ),
      validator: (v) {
        if (isOptionalNone) return null;
        return (v == null || v.trim().isEmpty) ? 'این مورد را وارد کنید' : null;
      },
    );
  }
}
