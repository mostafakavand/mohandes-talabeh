import 'package:flutter/material.dart';
import '../data/preset_habits.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import 'app_toast.dart';
import 'habit_form_sheet.dart';

/// جریان یکپارچه ایجاد عادت جدید (هم از امروز و هم برای عادت‌های شروع‌شده از گذشته)
Future<void> handleCreateHabitFlow(
  BuildContext context,
  AppController controller, {
  PresetHabit? initialPreset,
}) async {
  final res = await showHabitFormSheet(
    context,
    initialPreset: initialPreset,
  );
  if (res == null || !context.mounted) return;

  if (res.activateImmediately &&
      res.pastStartDateKey != null &&
      res.pastStartDateKey!.compareTo(controller.todayKey) < 0) {
    await showPastChelleWizard(
      context,
      controller: controller,
      formResult: res,
    );
  } else {
    await controller.addHabitToTableA(
      title: res.title,
      category: res.category,
      smallBite: res.smallBite,
      specialBite: res.specialBite,
      emergencyBite: res.emergencyBite,
      finalBite: res.finalBite,
      activateImmediately: res.activateImmediately,
    );
  }
}

Future<void> showPastChelleWizard(
  BuildContext context, {
  required AppController controller,
  required HabitFormResult formResult,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _PastChelleWizardDialog(
      controller: controller,
      formResult: formResult,
    ),
  );
}

class _PastChelleWizardDialog extends StatefulWidget {
  final AppController controller;
  final HabitFormResult formResult;

  const _PastChelleWizardDialog({
    required this.controller,
    required this.formResult,
  });

  @override
  State<_PastChelleWizardDialog> createState() =>
      _PastChelleWizardDialogState();
}

class _PastChelleWizardDialogState extends State<_PastChelleWizardDialog> {
  int _step = 0; // 0: تعداد شکست + لقمه‌های چله‌ها | 1: ثبت روزهای چله فعلی
  int _initialFailures = 0;

  late final String _startDateKey;
  late final String _todayKey;
  late final int _totalElapsedDays;
  late final int _pastCompletedCount;
  late final String _activeStartDate;
  late final List<String> _activeDayKeys;

  late final List<
      ({
        TextEditingController small,
        TextEditingController special,
        TextEditingController emergency,
      })> _pastControllers;
  late final TextEditingController _activeSmallCtrl;
  late final TextEditingController _activeSpecialCtrl;
  late final TextEditingController _activeEmergencyCtrl;

  final Map<String, BiteType> _activeDayLogs = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _todayKey = widget.controller.todayKey;
    _startDateKey = widget.formResult.pastStartDateKey!;
    _totalElapsedDays =
        (JalaliUtils.daysBetween(_startDateKey, _todayKey) + 1).clamp(1, 3650);
    _pastCompletedCount = (_totalElapsedDays - 1) ~/ ChelleCycle.totalDays;
    _activeStartDate = JalaliUtils.addDays(
      _startDateKey,
      _pastCompletedCount * ChelleCycle.totalDays,
    );
    final activeLen = (JalaliUtils.daysBetween(_activeStartDate, _todayKey) + 1)
        .clamp(1, ChelleCycle.totalDays);
    _activeDayKeys = List.generate(
      activeLen,
      (i) => JalaliUtils.addDays(_activeStartDate, i),
    );

    _pastControllers = List.generate(_pastCompletedCount, (_) {
      return (
        small: TextEditingController(text: widget.formResult.smallBite),
        special: TextEditingController(text: widget.formResult.specialBite),
        emergency: TextEditingController(text: widget.formResult.emergencyBite),
      );
    });

    _activeSmallCtrl = TextEditingController(text: widget.formResult.smallBite);
    _activeSpecialCtrl =
        TextEditingController(text: widget.formResult.specialBite);
    _activeEmergencyCtrl =
        TextEditingController(text: widget.formResult.emergencyBite);
  }

  @override
  void dispose() {
    for (final group in _pastControllers) {
      group.small.dispose();
      group.special.dispose();
      group.emergency.dispose();
    }
    _activeSmallCtrl.dispose();
    _activeSpecialCtrl.dispose();
    _activeEmergencyCtrl.dispose();
    super.dispose();
  }

  int get _specialUsedCount =>
      _activeDayLogs.values.where((b) => b == BiteType.special).length;

  int get _emergencyUsedCount =>
      _activeDayLogs.values.where((b) => b == BiteType.emergency).length;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final activeDayNum = _activeDayKeys.length;

    return Dialog(
      backgroundColor: pal.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: pal.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 650),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // هدر ویزارد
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.history_edu_rounded,
                        color: AppColors.goldSoft,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'تکمیل سابقه عادت «${widget.formResult.title}»',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _saving ? null : () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _pastCompletedCount > 0
                        ? toPersianDigits(
                            'از ${JalaliUtils.formatShort(_startDateKey)} تا امروز ($_totalElapsedDays روز): $_pastCompletedCount چله کامل گذشته و الان روز $activeDayNum از چله ${_pastCompletedCount + 1} هستید.',
                          )
                        : toPersianDigits(
                            'از ${JalaliUtils.formatShort(_startDateKey)} تا امروز: روز $activeDayNum از چله اول هستید.',
                          ),
                    style: const TextStyle(
                      color: AppColors.goldSoft,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: _step == 0 ? _buildStep1(context) : _buildStep2(context),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  if (_step == 1) ...[
                    OutlinedButton(
                      onPressed: _saving ? null : () => setState(() => _step = 0),
                      child: const Text('مرحله قبل'),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving
                          ? null
                          : () {
                              if (_step == 0) {
                                if (!_validateStep1()) return;
                                setState(() => _step = 1);
                              } else {
                                _submitAll();
                              }
                            },
                      child: Text(
                        _step == 0
                            ? 'مرحله بعد: ثبت روزهای چله فعلی'
                            : (_saving ? 'در حال ذخیره...' : 'ثبت نهایی و شروع'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1(BuildContext context) {
    final pal = context.pal;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // تعداد شکست‌های قبلی
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: pal.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تعداد شکست‌های قبلی این عادت',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: pal.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'اگر قبل از شروع این مسیر شکست داشته‌اید وارد کنید',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: pal.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _initialFailures > 0
                    ? () => setState(() => _initialFailures--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              Text(
                toPersianDigits(_initialFailures),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.danger,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _initialFailures++),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // لقمه‌های چله‌های کامل‌شده گذشته (در صورت وجود)
        ...List.generate(_pastCompletedCount, (idx) {
          final cStart = JalaliUtils.addDays(
            _startDateKey,
            idx * ChelleCycle.totalDays,
          );
          final cEnd = JalaliUtils.addDays(cStart, ChelleCycle.totalDays - 1);
          final ctrls = _pastControllers[idx];

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: pal.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pal.gold.withValues(alpha: 0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  toPersianDigits(
                    'لقمه‌های چله ${idx + 1} (${JalaliUtils.formatShort(cStart)} تا ${JalaliUtils.formatShort(cEnd)})',
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ctrls.small,
                  decoration: const InputDecoration(labelText: 'لقمه کوچک'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ctrls.special,
                  decoration: const InputDecoration(labelText: 'لقمه ویژه'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ctrls.emergency,
                  decoration: const InputDecoration(labelText: 'لقمه اضطراری'),
                ),
              ],
            ),
          );
        }),

        // لقمه‌های چله فعلی
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: pal.turquoise.withValues(alpha: 0.55)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                toPersianDigits(
                  'لقمه‌های چله فعلی (چله ${_pastCompletedCount + 1} از ${JalaliUtils.formatShort(_activeStartDate)})',
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: AppColors.turquoise,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _activeSmallCtrl,
                decoration: const InputDecoration(labelText: 'لقمه کوچک'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _activeSpecialCtrl,
                decoration: const InputDecoration(labelText: 'لقمه ویژه'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _activeEmergencyCtrl,
                decoration: const InputDecoration(labelText: 'لقمه اضطراری'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2(BuildContext context) {
    final pal = context.pal;
    final specialRem =
        (ChelleCycle.maxSpecialBites - _specialUsedCount).clamp(0, 7);
    final emergencyRem =
        (ChelleCycle.maxEmergencyBites - _emergencyUsedCount).clamp(0, 1);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      toPersianDigits(
                        'سهمیه باقی‌مانده: $specialRem ویژه • $emergencyRem اضطراری',
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lapis,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        for (final dKey in _activeDayKeys) {
                          if (dKey == _todayKey) continue;
                          _activeDayLogs.putIfAbsent(dKey, () => BiteType.small);
                        }
                      });
                    },
                    icon: const Icon(Icons.done_all_rounded, size: 17),
                    label: const Text(
                      'بقیه روزهای قبل کوچک',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'وضعیت روزهای سپری‌شده این چله را تا امروز ثبت کنید (وضعیت امروز اختیاری است):',
                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            itemCount: _activeDayKeys.length,
            itemBuilder: (context, i) {
              final dKey = _activeDayKeys[i];
              final isToday = dKey == _todayKey;
              final current = _activeDayLogs[dKey];

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isToday ? pal.turquoise : pal.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      toPersianDigits(
                        'روز ${i + 1} • ${JalaliUtils.formatFull(dKey)}${isToday ? ' (امروز)' : ''}',
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isToday
                            ? AppColors.turquoise
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _MiniBiteChip(
                          label: 'کوچک',
                          color: AppColors.smallBite,
                          selected: current == BiteType.small,
                          onTap: () => _setDayBite(dKey, BiteType.small),
                        ),
                        const SizedBox(width: 6),
                        _MiniBiteChip(
                          label: 'ویژه',
                          color: AppColors.specialBite,
                          selected: current == BiteType.special,
                          onTap: () => _setDayBite(dKey, BiteType.special),
                        ),
                        const SizedBox(width: 6),
                        _MiniBiteChip(
                          label: _activeHasEmergency ? 'اضطراری' : 'ندارد',
                          color: AppColors.emergencyBite,
                          enabled: _activeHasEmergency,
                          selected: current == BiteType.emergency,
                          onTap: () => _setDayBite(dKey, BiteType.emergency),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  bool get _activeHasEmergency {
    final t = _activeEmergencyCtrl.text.trim();
    return t.isNotEmpty && t != 'ندارد';
  }

  void _setDayBite(String dateKey, BiteType bite) {
    final prev = _activeDayLogs[dateKey];
    if (prev == bite) {
      setState(() => _activeDayLogs.remove(dateKey));
      return;
    }
    if (bite == BiteType.special) {
      final used = _activeDayLogs.entries
          .where((e) => e.key != dateKey && e.value == BiteType.special)
          .length;
      if (used >= ChelleCycle.maxSpecialBites) {
        showAppToast(context, 'حداکثر ۷ لقمه ویژه در یک چله مجاز است.', isError: true);
        return;
      }
    }
    if (bite == BiteType.emergency) {
      if (!_activeHasEmergency) {
        showAppToast(context, 'این عادت لقمه اضطراری ندارد.', isError: true);
        return;
      }
      final used = _activeDayLogs.entries
          .where((e) => e.key != dateKey && e.value == BiteType.emergency)
          .length;
      if (used >= ChelleCycle.maxEmergencyBites) {
        showAppToast(context, 'حداکثر ۱ لقمه اضطراری در یک چله مجاز است.', isError: true);
        return;
      }
    }
    setState(() => _activeDayLogs[dateKey] = bite);
  }

  bool _validateStep1() {
    for (final c in _pastControllers) {
      if (c.small.text.trim().isEmpty || c.special.text.trim().isEmpty) {
        showAppToast(
          context,
          'لطفاً لقمه کوچک و ویژه همه چله‌های گذشته را تکمیل کنید.',
          isError: true,
        );
        return false;
      }
    }
    if (_activeSmallCtrl.text.trim().isEmpty ||
        _activeSpecialCtrl.text.trim().isEmpty) {
      showAppToast(
        context,
        'لطفاً لقمه کوچک و ویژه چله فعلی را وارد کنید.',
        isError: true,
      );
      return false;
    }
    return true;
  }

  Future<void> _submitAll() async {
    for (final dKey in _activeDayKeys) {
      if (dKey == _todayKey) continue;
      if (!_activeDayLogs.containsKey(dKey)) {
        showAppToast(
          context,
          'لطفاً وضعیت همه روزهای گذشته تا دیروز را ثبت کنید.',
          isError: true,
        );
        return;
      }
    }

    setState(() => _saving = true);
    final pastBites = _pastControllers
        .map((c) => (
              smallBite: c.small.text.trim(),
              specialBite: c.special.text.trim(),
              emergencyBite: c.emergency.text.trim().isEmpty
                  ? 'ندارد'
                  : c.emergency.text.trim(),
            ))
        .toList();

    await widget.controller.addPastStartedHabitWithBackfill(
      title: widget.formResult.title,
      category: widget.formResult.category,
      startDateKey: _startDateKey,
      initialFailures: _initialFailures,
      pastCompletedBites: pastBites,
      activeSmallBite: _activeSmallCtrl.text.trim(),
      activeSpecialBite: _activeSpecialCtrl.text.trim(),
      activeEmergencyBite: _activeEmergencyCtrl.text.trim().isEmpty
          ? 'ندارد'
          : _activeEmergencyCtrl.text.trim(),
      finalBite: widget.formResult.finalBite,
      activeDayLogs: _activeDayLogs,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    showAppToast(context, 'عادت و سابقه چله آن با موفقیت ثبت شد.');
  }
}

class _MiniBiteChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _MiniBiteChip({
    required this.label,
    required this.color,
    required this.selected,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Expanded(
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? color
                : enabled
                    ? color.withValues(alpha: 0.08)
                    : pal.surfaceWarm.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? color
                  : enabled
                      ? color.withValues(alpha: 0.35)
                      : pal.border,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected
                  ? Colors.white
                  : enabled
                      ? color
                      : pal.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
