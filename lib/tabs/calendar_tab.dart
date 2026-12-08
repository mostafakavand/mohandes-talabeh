import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../models/models.dart';
import '../services/chelle_engine.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../widgets/modals.dart';

class CalendarTab extends StatefulWidget {
  final AppController controller;
  final GlobalKey? calendarGridKey;
  final GlobalKey? dayPanelKey;

  const CalendarTab({
    super.key,
    required this.controller,
    this.calendarGridKey,
    this.dayPanelKey,
  });

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  late Jalali _focusedMonth;
  late String _selectedDateKey;

  @override
  void initState() {
    super.initState();
    _selectedDateKey = widget.controller.todayKey;
    final j = JalaliUtils.toJalali(_selectedDateKey);
    _focusedMonth = Jalali(j.year, j.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final todayKey = controller.todayKey;

    final firstDay = Jalali(_focusedMonth.year, _focusedMonth.month, 1);
    final startOffset = JalaliUtils.persianWeekdayIndex(firstDay);
    final monthLen = firstDay.monthLength;
    final totalCells = startOffset + monthLen;
    final rowCount = (totalCells / 7).ceil();

    final dayEntries = controller.entriesForDate(_selectedDateKey);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        // تقویم ماهانه شمسی
        Container(
          key: widget.calendarGridKey,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() {
                      _focusedMonth = JalaliUtils.addMonths(_focusedMonth, -1);
                    }),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        JalaliUtils.formatMonthYear(_focusedMonth),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final j = JalaliUtils.toJalali(todayKey);
                      setState(() {
                        _selectedDateKey = todayKey;
                        _focusedMonth = Jalali(j.year, j.month, 1);
                      });
                    },
                    child: const Text('امروز'),
                  ),
                  IconButton(
                    onPressed: () => setState(() {
                      _focusedMonth = JalaliUtils.addMonths(_focusedMonth, 1);
                    }),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: JalaliUtils.weekdayShort
                    .map(
                      (w) => Expanded(
                        child: Center(
                          child: Text(
                            w,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              ...List.generate(rowCount, (row) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: List.generate(7, (col) {
                      final idx = row * 7 + col;
                      final dayNum = idx - startOffset + 1;
                      if (dayNum < 1 || dayNum > monthLen) {
                        return const Expanded(child: SizedBox(height: 46));
                      }
                      final cellJalali = Jalali(
                        _focusedMonth.year,
                        _focusedMonth.month,
                        dayNum,
                      );
                      final cellKey = JalaliUtils.jalaliToKey(cellJalali);
                      final isSelected = cellKey == _selectedDateKey;
                      final isToday = cellKey == todayKey;
                      final isFuture = cellKey.compareTo(todayKey) > 0;

                      final cellLogs = controller.logs
                          .where((l) => l.dateKey == cellKey)
                          .toList();

                      return Expanded(
                        child: GestureDetector(
                          onTap: isFuture
                              ? null
                              : () =>
                                  setState(() => _selectedDateKey = cellKey),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: 46,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.turquoise
                                  : isToday
                                      ? AppColors.turquoiseSoft
                                      : Colors.transparent,
                              borderRadius: BorderRadius.circular(13),
                              border: isToday && !isSelected
                                  ? Border.all(color: AppColors.turquoise)
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  toPersianDigits(dayNum),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected || isToday
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : isFuture
                                            ? AppColors.textMuted
                                            : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                if (cellLogs.isNotEmpty)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: cellLogs.take(4).map((l) {
                                      return Container(
                                        width: 5,
                                        height: 5,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 1),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isSelected
                                              ? AppColors.goldSoft
                                              : l.biteType.color,
                                        ),
                                      );
                                    }).toList(),
                                  )
                                else
                                  const SizedBox(height: 5),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: 18),

        Row(
          children: [
            Expanded(
              child: Text(
                'وضعیت ${JalaliUtils.formatFull(_selectedDateKey)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (_selectedDateKey != todayKey)
              const Text(
                'قابل ویرایش',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.turquoise,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),

        if (dayEntries.isEmpty)
          Container(
            key: widget.dayPanelKey,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'در این تاریخ عادتی در چله فعال نبوده است.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          )
        else
          Column(
            key: widget.dayPanelKey,
            children: dayEntries.map((entry) {
            final counts = ChelleEngine.countBitesInCycle(
              entry.cycle.id!,
              controller.logs,
              excludeDateKey: _selectedDateKey,
            );
            final specialAvail = counts.special < ChelleCycle.maxSpecialBites;
            final emergencyAvail =
                counts.emergency < ChelleCycle.maxEmergencyBites;
            final current = entry.log?.biteType;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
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
                      Expanded(
                        child: Text(
                          entry.habit.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: (current?.softColor ?? AppColors.surfaceWarm),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          current?.label ?? 'ثبت‌نشده',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: current?.color ?? AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _CalendarBiteChip(
                        label: 'کوچک',
                        color: AppColors.smallBite,
                        selected: current == BiteType.small,
                        enabled: true,
                        onTap: () => _handleCalendarEdit(
                          context,
                          entry.habit,
                          entry.cycle,
                          BiteType.small,
                        ),
                      ),
                      _CalendarBiteChip(
                        label: 'ویژه',
                        color: AppColors.specialBite,
                        selected: current == BiteType.special,
                        enabled: specialAvail || current == BiteType.special,
                        onTap: () => _handleCalendarEdit(
                          context,
                          entry.habit,
                          entry.cycle,
                          BiteType.special,
                        ),
                      ),
                      _CalendarBiteChip(
                        label: 'اضطراری',
                        color: AppColors.emergencyBite,
                        selected: current == BiteType.emergency,
                        enabled:
                            emergencyAvail || current == BiteType.emergency,
                        onTap: () => _handleCalendarEdit(
                          context,
                          entry.habit,
                          entry.cycle,
                          BiteType.emergency,
                        ),
                      ),
                      _CalendarBiteChip(
                        label: 'انجام نشده',
                        color: AppColors.danger,
                        selected: current == BiteType.missed,
                        enabled: true,
                        onTap: () => _handleCalendarEdit(
                          context,
                          entry.habit,
                          entry.cycle,
                          BiteType.missed,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
          ),
      ],
    );
  }

  Future<void> _handleCalendarEdit(
    BuildContext context,
    Habit habit,
    ChelleCycle cycle,
    BiteType newType,
  ) async {
    final controller = widget.controller;
    if (newType == BiteType.missed && cycle.status == CycleStatus.active) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('ثبت انجام‌نشده و ریست چله'),
          content: Text(
            'با ثبت «انجام نشده» برای عادت «${habit.title}»، چله فعلی این عادت می‌شکند و از امروز دوباره از روز ۱ شروع می‌شود. مطمئن هستید؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('بله، ریست شود'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    final res = await controller.recordBite(
      cycle: cycle,
      dateKey: _selectedDateKey,
      biteType: newType,
    );
    if (!context.mounted) return;
    if (!res.ok && res.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.error!)),
      );
    } else if (res.completedCycle != null) {
      await showNextChelleSetupDialog(
        context,
        controller,
        PendingNextChelleItem(
          habit: habit,
          completedCycle: res.completedCycle!,
        ),
      );
    }
  }
}

class _CalendarBiteChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _CalendarBiteChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? color
              : enabled
                  ? color.withValues(alpha: 0.1)
                  : AppColors.surfaceWarm.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? color
                : enabled
                    ? color.withValues(alpha: 0.4)
                    : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : enabled
                    ? color
                    : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
