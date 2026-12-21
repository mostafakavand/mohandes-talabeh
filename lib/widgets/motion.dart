import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';

/// افکت فشرده‌شدن لطیف به همراه بازخورد حسی (Haptic) برای تعامل زنده و سبک
class ScaleTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final bool haptic;

  const ScaleTap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.965,
    this.haptic = true,
  });

  @override
  State<ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<ScaleTap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) {
                HapticFeedback.selectionClick();
              }
              widget.onTap!();
            },
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              if (widget.haptic) {
                HapticFeedback.mediumImpact();
              }
              widget.onLongPress!();
            },
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// انیمیشن ورود نرم و پلکانی بدون سربار کنترلی
class StaggeredEntrance extends StatelessWidget {
  final int index;
  final Widget child;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final delayMs = (index.clamp(0, 8) * 35);
    final totalMs = 260 + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(
        delayMs / totalMs,
        1.0,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, t, builtChild) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 12),
            child: builtChild,
          ),
        );
      },
      child: child,
    );
  }
}

/// نوار پیشرفت خطی با انیمیشن روان و گرادیانت فیروزه‌ای-طلایی
class AnimatedGradientProgress extends StatelessWidget {
  final double value;
  final double height;
  final List<Color>? colors;

  const AnimatedGradientProgress({
    super.key,
    required this.value,
    this.height = 7,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final clamped = value.clamp(0.0, 1.0);
    final gradColors = colors ?? [pal.turquoise, AppColors.turquoiseLight, pal.gold];

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        width: double.infinity,
        color: pal.surfaceWarm,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                width: constraints.maxWidth * clamped,
                height: height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(height),
                  gradient: LinearGradient(
                    colors: gradColors,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// چله‌نگار ماتریسی ۴۰ خانه‌ای برای نمایش بصری کل مسیر یک چله
class Chelle40Matrix extends StatefulWidget {
  final ChelleCycle cycle;
  final List<HabitLog> allLogs;
  final String todayKey;
  final bool compact;

  const Chelle40Matrix({
    super.key,
    required this.cycle,
    required this.allLogs,
    required this.todayKey,
    this.compact = false,
  });

  @override
  State<Chelle40Matrix> createState() => _Chelle40MatrixState();
}

class _Chelle40MatrixState extends State<Chelle40Matrix> {
  int? _inspectedDay;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final logsByDate = <String, HabitLog>{};
    for (final l in widget.allLogs) {
      if (l.cycleId == widget.cycle.id) {
        logsByDate[l.dateKey] = l;
      }
    }

    final currentDayIndex =
        JalaliUtils.daysBetween(widget.cycle.startDate, widget.todayKey) + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 10,
            crossAxisSpacing: 4.5,
            mainAxisSpacing: 4.5,
            childAspectRatio: 1.0,
          ),
          itemCount: ChelleCycle.totalDays,
          itemBuilder: (context, idx) {
            final dayNum = idx + 1;
            final dateKey = JalaliUtils.addDays(widget.cycle.startDate, idx);
            final log = logsByDate[dateKey];
            final isToday = dateKey == widget.todayKey;
            final isPast = dateKey.compareTo(widget.todayKey) < 0;
            final isInspected = _inspectedDay == dayNum;

            Color bg;
            Color fg;
            Color? borderColor;

            if (log != null && log.biteType.isCompleted) {
              bg = log.biteType.color;
              fg = Colors.white;
              borderColor = isInspected ? pal.textPrimary : null;
            } else if (log?.biteType == BiteType.missed) {
              bg = pal.dangerSoft;
              fg = AppColors.danger;
              borderColor = AppColors.danger;
            } else if (isToday) {
              bg = pal.turquoiseSoft;
              fg = pal.turquoise;
              borderColor = pal.turquoise;
            } else if (isPast && dayNum < currentDayIndex) {
              bg = pal.dangerSoft.withValues(alpha: 0.65);
              fg = AppColors.danger;
              borderColor = AppColors.danger.withValues(alpha: 0.45);
            } else {
              bg = pal.surfaceWarm.withValues(alpha: pal.isDark ? 0.65 : 0.75);
              fg = pal.textMuted;
              borderColor = isInspected ? pal.turquoise : pal.border;
            }

            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _inspectedDay = _inspectedDay == dayNum ? null : dayNum;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(widget.compact ? 5.5 : 7),
                  border: borderColor != null
                      ? Border.all(
                          color: borderColor,
                          width: isToday || isInspected ? 1.5 : 0.9,
                        )
                      : null,
                ),
                child: Text(
                  toPersianDigits(dayNum),
                  style: TextStyle(
                    fontSize: widget.compact ? 9 : 10,
                    fontWeight: (log != null && log.biteType.isCompleted) || isToday
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
            );
          },
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: _inspectedDay == null
              ? const SizedBox.shrink()
              : Builder(builder: (context) {
                  final dKey = JalaliUtils.addDays(
                    widget.cycle.startDate,
                    _inspectedDay! - 1,
                  );
                  final log = logsByDate[dKey];
                  final statusLabel = log != null
                      ? log.biteType.label
                      : (dKey == widget.todayKey
                          ? 'امروز (در انتظار ثبت)'
                          : (dKey.compareTo(widget.todayKey) < 0
                              ? 'ثبت‌نشده'
                              : 'آینده'));
                  final notePart =
                      (log?.note != null && log!.note!.trim().isNotEmpty)
                          ? ' • یادداشت: ${log.note}'
                          : '';
                  return Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: pal.surfaceWarm,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: pal.border),
                    ),
                    child: Text(
                      toPersianDigits(
                        'روز $_inspectedDay (${JalaliUtils.formatShort(dKey)}): $statusLabel$notePart',
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: pal.textPrimary,
                      ),
                    ),
                  );
                }),
        ),
      ],
    );
  }
}
