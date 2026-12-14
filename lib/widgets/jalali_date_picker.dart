import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';

Future<String?> showJalaliDatePickerDialog(
  BuildContext context, {
  required String initialDateKey,
  required String maxDateKey,
  String? minDateKey,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _JalaliDatePickerDialog(
      initialDateKey: initialDateKey,
      maxDateKey: maxDateKey,
      minDateKey: minDateKey,
    ),
  );
}

class _JalaliDatePickerDialog extends StatefulWidget {
  final String initialDateKey;
  final String maxDateKey;
  final String? minDateKey;

  const _JalaliDatePickerDialog({
    required this.initialDateKey,
    required this.maxDateKey,
    this.minDateKey,
  });

  @override
  State<_JalaliDatePickerDialog> createState() =>
      _JalaliDatePickerDialogState();
}

class _JalaliDatePickerDialogState extends State<_JalaliDatePickerDialog> {
  late Jalali _focusedMonth;
  late String _selectedKey;

  @override
  void initState() {
    super.initState();
    _selectedKey = widget.initialDateKey;
    final j = JalaliUtils.toJalali(_selectedKey);
    _focusedMonth = Jalali(j.year, j.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final startOffset = JalaliUtils.persianWeekdayIndex(_focusedMonth);
    final monthLen = _focusedMonth.monthLength;
    final rowCount = ((startOffset + monthLen) / 7).ceil();

    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'سال قبل',
                  onPressed: () => setState(() {
                    _focusedMonth = JalaliUtils.addMonths(_focusedMonth, -12);
                  }),
                  icon: const Icon(Icons.keyboard_double_arrow_right_rounded),
                ),
                IconButton(
                  tooltip: 'ماه قبل',
                  onPressed: () => setState(() {
                    _focusedMonth = JalaliUtils.addMonths(_focusedMonth, -1);
                  }),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
                Expanded(
                  child: Text(
                    JalaliUtils.formatMonthYear(_focusedMonth),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'ماه بعد',
                  onPressed: () => setState(() {
                    _focusedMonth = JalaliUtils.addMonths(_focusedMonth, 1);
                  }),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                IconButton(
                  tooltip: 'سال بعد',
                  onPressed: () => setState(() {
                    _focusedMonth = JalaliUtils.addMonths(_focusedMonth, 12);
                  }),
                  icon: const Icon(Icons.keyboard_double_arrow_left_rounded),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: JalaliUtils.weekdayShort
                  .map((w) => Expanded(
                        child: Center(
                          child: Text(
                            w,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 6),
            ...List.generate(rowCount, (row) {
              return Row(
                children: List.generate(7, (col) {
                  final dayNum = (row * 7 + col) - startOffset + 1;
                  if (dayNum < 1 || dayNum > monthLen) {
                    return const Expanded(child: SizedBox(height: 38));
                  }
                  final j = Jalali(_focusedMonth.year, _focusedMonth.month, dayNum);
                  final key = JalaliUtils.jalaliToKey(j);
                  final isOutOfRange = key.compareTo(widget.maxDateKey) > 0 ||
                      (widget.minDateKey != null &&
                          key.compareTo(widget.minDateKey!) < 0);
                  final isSelected = key == _selectedKey;

                  return Expanded(
                    child: GestureDetector(
                      onTap: isOutOfRange
                          ? null
                          : () => setState(() => _selectedKey = key),
                      child: Container(
                        height: 38,
                        margin: const EdgeInsets.all(2),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.turquoise
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          toPersianDigits(dayNum),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : isOutOfRange
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              );
            }),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('انصراف'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(_selectedKey),
                  child: Text('انتخاب ${JalaliUtils.formatShort(_selectedKey)}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
