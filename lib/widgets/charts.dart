import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';

class BiteDistributionChart extends StatelessWidget {
  final int smallCount;
  final int specialCount;
  final int emergencyCount;

  const BiteDistributionChart({
    super.key,
    required this.smallCount,
    required this.specialCount,
    required this.emergencyCount,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final total = smallCount + specialCount + emergencyCount;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'توزیع لقمه‌های ثبت‌شده',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 126,
                height: 126,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (context, anim, _) {
                    return CustomPaint(
                      painter: _DonutChartPainter(
                        small: smallCount,
                        special: specialCount,
                        emergency: emergencyCount,
                        progress: anim,
                        emptyTrackColor: pal.surfaceWarm,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              toPersianDigits(total),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: pal.textPrimary,
                              ),
                            ),
                            Text(
                              'کل ثبت‌ها',
                              style: TextStyle(
                                fontSize: 11,
                                color: pal.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    _LegendItem(
                      label: 'لقمه کوچک',
                      count: smallCount,
                      total: total,
                      color: AppColors.smallBite,
                    ),
                    const SizedBox(height: 10),
                    _LegendItem(
                      label: 'لقمه ویژه',
                      count: specialCount,
                      total: total,
                      color: AppColors.specialBite,
                    ),
                    const SizedBox(height: 10),
                    _LegendItem(
                      label: 'لقمه اضطراری',
                      count: emergencyCount,
                      total: total,
                      color: AppColors.emergencyBite,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _LegendItem({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final pct = total == 0 ? 0 : ((count / total) * 100).round();
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: pal.textPrimary,
            ),
          ),
        ),
        Text(
          toPersianDigits('$count ($pct٪)'),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: pal.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final int small;
  final int special;
  final int emergency;
  final double progress;
  final Color emptyTrackColor;

  _DonutChartPainter({
    required this.small,
    required this.special,
    required this.emergency,
    required this.progress,
    required this.emptyTrackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = small + special + emergency;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2 - 10,
    );
    const strokeWidth = 16.0;

    if (total == 0) {
      final emptyPaint = Paint()
        ..color = emptyTrackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawArc(rect, 0, math.pi * 2, false, emptyPaint);
      return;
    }

    final segments = [
      (count: small, color: AppColors.smallBite),
      (count: special, color: AppColors.specialBite),
      (count: emergency, color: AppColors.emergencyBite),
    ];

    var startAngle = -math.pi / 2;
    for (final seg in segments) {
      if (seg.count <= 0) continue;
      final sweep = (seg.count / total) * math.pi * 2 * progress;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.small != small ||
      oldDelegate.special != special ||
      oldDelegate.emergency != emergency ||
      oldDelegate.progress != progress;
}

class DailyActivityChart extends StatelessWidget {
  final List<HabitLog> logs;
  final String todayKey;

  const DailyActivityChart({
    super.key,
    required this.logs,
    required this.todayKey,
  });

  @override
  Widget build(BuildContext context) {
    const days = 14;
    final dayKeys = List.generate(
      days,
      (i) => JalaliUtils.addDays(todayKey, -(days - 1 - i)),
    );

    final countsByDay = <String, ({int small, int special, int emergency})>{};
    var maxCount = 1;
    for (final k in dayKeys) {
      var s = 0, sp = 0, em = 0;
      for (final log in logs) {
        if (log.dateKey != k) continue;
        switch (log.biteType) {
          case BiteType.small:
            s++;
          case BiteType.special:
            sp++;
          case BiteType.emergency:
            em++;
          case BiteType.missed:
            break;
        }
      }
      final sum = s + sp + em;
      if (sum > maxCount) maxCount = sum;
      countsByDay[k] = (small: s, special: sp, emergency: em);
    }

    final pal = context.pal;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'روند ۱۴ روز اخیر',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                'تعداد عادت‌های انجام‌شده در هر روز',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 138,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, anim, _) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: dayKeys.map((k) {
                    final c = countsByDay[k]!;
                    final j = JalaliUtils.toJalali(k);
                    final total = c.small + c.special + c.emergency;
                    final barMaxH = 92.0;
                    final smallH = (c.small / maxCount) * barMaxH * anim;
                    final specialH = (c.special / maxCount) * barMaxH * anim;
                    final emergencyH =
                        (c.emergency / maxCount) * barMaxH * anim;
                    final isToday = k == todayKey;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2.5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (total > 0)
                              Text(
                                toPersianDigits(total),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: pal.textSecondary,
                                ),
                              ),
                            const SizedBox(height: 4),
                            Container(
                              height: barMaxH,
                              alignment: Alignment.bottomCenter,
                              decoration: BoxDecoration(
                                color: pal.surfaceWarm.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (emergencyH > 0)
                                      Container(
                                        height: emergencyH,
                                        color: AppColors.emergencyBite,
                                      ),
                                    if (specialH > 0)
                                      Container(
                                        height: specialH,
                                        color: AppColors.specialBite,
                                      ),
                                    if (smallH > 0)
                                      Container(
                                        height: smallH,
                                        color: AppColors.smallBite,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              toPersianDigits(j.day),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight:
                                    isToday ? FontWeight.w800 : FontWeight.w500,
                                color: isToday
                                    ? pal.turquoise
                                    : pal.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
