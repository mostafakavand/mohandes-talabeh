import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TourTargetKeys {
  final GlobalKey settingsGear = GlobalKey();
  final GlobalKey tabToday = GlobalKey();
  final GlobalKey tabCalendar = GlobalKey();
  final GlobalKey tabTableA = GlobalKey();
  final GlobalKey tabStats = GlobalKey();

  final GlobalKey todaySummary = GlobalKey();
  final GlobalKey todayHabitsArea = GlobalKey();

  final GlobalKey calendarGrid = GlobalKey();
  final GlobalKey calendarDayPanel = GlobalKey();

  final GlobalKey tableAHeader = GlobalKey();
  final GlobalKey tableAFab = GlobalKey();

  final GlobalKey statsOverview = GlobalKey();
  final GlobalKey statsCharts = GlobalKey();
}

class CoachTourStep {
  final int tabIndex;
  final GlobalKey targetKey;
  final String title;
  final String description;
  final bool isCircular;
  final bool requireTabTap;
  final int? targetTabToOpen;

  const CoachTourStep({
    required this.tabIndex,
    required this.targetKey,
    required this.title,
    required this.description,
    this.isCircular = false,
    this.requireTabTap = false,
    this.targetTabToOpen,
  });
}

List<CoachTourStep> buildManhajTourSteps(TourTargetKeys keys) {
  return [
    CoachTourStep(
      tabIndex: 0,
      targetKey: keys.todaySummary,
      title: 'خوش آمدید به مَنْهَج | داشبورد امروز',
      description:
          'اینجا وضعیت عادت‌های امروز و پیشرفت شما را می‌بینید. با نوار ۷ روزه داخل این کارت می‌توانید بین روزهای اخیر سریع جابجا شوید.',
    ),
    CoachTourStep(
      tabIndex: 0,
      targetKey: keys.todayHabitsArea,
      title: 'ثبت لقمه‌های عادت در چله',
      description:
          'عادت‌های فعال شما در چله اینجا قرار می‌گیرند. اصل بر انجام «لقمه کوچک» است و در کل هر چله (۴۰ روز) برای هر عادت فقط ۳ «لقمه ویژه» و ۱ «لقمه اضطراری» سهمیه دارید.',
    ),
    CoachTourStep(
      tabIndex: 0,
      targetKey: keys.tabTableA,
      title: 'تب جدول الف (مخزن عادت‌ها)',
      description:
          'روی تب «جدول الف» که با دایره روشن شده کلیک کنید تا بخش‌های داخل آن را ببینیم.',
      isCircular: true,
      requireTabTap: true,
      targetTabToOpen: 2,
    ),
    CoachTourStep(
      tabIndex: 2,
      targetKey: keys.tableAHeader,
      title: 'آشنایی با جدول الف',
      description:
          'در جدول الف تمام عادت‌هایی که قصد ساختنشان را دارید ذخیره می‌شوند و می‌توانید چله به چله عادت‌ها را انتخاب یا پس از اتمام ۴۰ روز لقمه‌هایشان را ارتقا دهید.',
    ),
    CoachTourStep(
      tabIndex: 2,
      targetKey: keys.tableAFab,
      title: 'افزودن عادت جدید',
      description:
          'با این دکمه عادت جدیدی تعریف می‌کنید و برایش سه سطح لقمه کوچک، ویژه و اضطراری مشخص می‌کنید.',
      isCircular: true,
    ),
    CoachTourStep(
      tabIndex: 2,
      targetKey: keys.tabCalendar,
      title: 'تب تقویم شمسی',
      description:
          'حالا روی تب «تقویم» که با دایره مشخص شده کلیک کنید تا امکانات تقویم را ببینید.',
      isCircular: true,
      requireTabTap: true,
      targetTabToOpen: 1,
    ),
    CoachTourStep(
      tabIndex: 1,
      targetKey: keys.calendarGrid,
      title: 'تقویم ماهانه شمسی',
      description:
          'نقاط رنگی زیر هر روز وضعیت لقمه‌های ثبت‌شده شما را نشان می‌دهند. با لمس هر روز می‌توانید تاریخچه آن روز را ببینید.',
    ),
    CoachTourStep(
      tabIndex: 1,
      targetKey: keys.calendarDayPanel,
      title: 'ویرایش روزهای گذشته',
      description:
          'در این قسمت می‌توانید وضعیت انجام عادت در روزهای قبل را تغییر دهید. اگر بعد از ساعت ۱۲ شب یادتان رفته بود ثبت کنید هم برنامه قبل از ریست از شما سؤال می‌پرسد.',
    ),
    CoachTourStep(
      tabIndex: 1,
      targetKey: keys.tabStats,
      title: 'تب آمار و نمودارها',
      description:
          'روی تب «آمار» کلیک کنید تا گزارش پیشرفت و تعداد شکست‌ها را ببینید.',
      isCircular: true,
      requireTabTap: true,
      targetTabToOpen: 3,
    ),
    CoachTourStep(
      tabIndex: 3,
      targetKey: keys.statsOverview,
      title: 'خلاصه چله‌ها و شکست‌ها',
      description:
          'تعداد چله‌های موفق، روزهای ثبت‌شده و کل شکست‌ها (شروع مجدد از روز ۱ برای عادت‌های انجام‌نشده) اینجا نمایش داده می‌شود.',
    ),
    CoachTourStep(
      tabIndex: 3,
      targetKey: keys.statsCharts,
      title: 'نمودارها و کارنامه هر عادت',
      description:
          'نمودار توزیع لقمه‌ها، روند ۱۴ روز اخیر و تعداد شکست‌های هر عادت به تفکیک اینجا قرار دارد.',
    ),
    CoachTourStep(
      tabIndex: 3,
      targetKey: keys.settingsGear,
      title: 'تنظیمات، اعلان شبانه، بکاپ و بروزرسانی',
      description:
          'از چرخ‌دنده گوشه بالا می‌توانید ساعت یادآور شبانه (پیش‌فرض ۲۲:۰۰)، مجوزها، خروجی و بازیابی بکاپ JSON، راهنما و بررسی بروزرسانی گیت‌هاب را باز کنید.',
      isCircular: true,
    ),
  ];
}

class InteractiveCoachTourOverlay extends StatefulWidget {
  final List<CoachTourStep> steps;
  final int currentTabIndex;
  final ValueChanged<int> onSwitchTab;
  final VoidCallback onFinish;

  const InteractiveCoachTourOverlay({
    super.key,
    required this.steps,
    required this.currentTabIndex,
    required this.onSwitchTab,
    required this.onFinish,
  });

  @override
  State<InteractiveCoachTourOverlay> createState() =>
      _InteractiveCoachTourOverlayState();
}

class _InteractiveCoachTourOverlayState
    extends State<InteractiveCoachTourOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  int _stepIndex = 0;
  Rect? _targetRect;
  bool _measuring = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareCurrentStep());
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  CoachTourStep get _step => widget.steps[_stepIndex];

  Future<void> _prepareCurrentStep() async {
    if (!mounted || _measuring) return;
    _measuring = true;
    try {
      final targetTab = _step.tabIndex;
      if (widget.currentTabIndex != targetTab) {
        widget.onSwitchTab(targetTab);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 80));
      }
      if (!mounted) return;

      final ctx = _step.targetKey.currentContext;
      if (ctx != null && ctx.mounted) {
        try {
          await Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 260),
            alignment: 0.35,
            curve: Curves.easeOutCubic,
          );
          await Future<void>.delayed(const Duration(milliseconds: 80));
        } catch (_) {}
      }
      if (!mounted) return;
      _measureRect();
    } finally {
      _measuring = false;
    }
  }

  void _measureRect() {
    final ctx = _step.targetKey.currentContext;
    if (ctx == null) {
      setState(() => _targetRect = null);
      return;
    }
    final renderObj = ctx.findRenderObject();
    if (renderObj is! RenderBox || !renderObj.hasSize) {
      setState(() => _targetRect = null);
      return;
    }
    final offset = renderObj.localToGlobal(Offset.zero);
    final raw = offset & renderObj.size;
    final padded = raw.inflate(8);
    setState(() => _targetRect = padded);
  }

  void _nextStep() {
    if (_stepIndex >= widget.steps.length - 1) {
      widget.onSwitchTab(0);
      widget.onFinish();
      return;
    }
    setState(() {
      _stepIndex++;
      _targetRect = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareCurrentStep());
  }

  void _prevStep() {
    if (_stepIndex <= 0) return;
    setState(() {
      _stepIndex--;
      _targetRect = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareCurrentStep());
  }

  void _handleTapOnSpotlight() {
    if (_step.requireTabTap && _step.targetTabToOpen != null) {
      widget.onSwitchTab(_step.targetTabToOpen!);
    }
    _nextStep();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final rect = _targetRect;
    final showTooltipBelow =
        rect == null ? true : (rect.center.dy < size.height * 0.52);

    final double? tooltipTop;
    final double? tooltipBottom;
    if (rect == null) {
      tooltipTop = size.height * 0.25;
      tooltipBottom = null;
    } else if (showTooltipBelow) {
      tooltipTop = (rect.bottom + 18).clamp(40.0, size.height - 250);
      tooltipBottom = null;
    } else {
      tooltipTop = null;
      tooltipBottom = (size.height - rect.top + 18).clamp(40.0, size.height - 250);
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // پس‌زمینه تیره همراه با سوراخ اسپات‌لایت و دایره‌های پویای فیروزه‌ای/طلایی
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (context, _) {
                return CustomPaint(
                  painter: _SpotlightPainter(
                    targetRect: rect,
                    isCircular: _step.isCircular,
                    pulseValue: _pulseCtrl.value,
                  ),
                );
              },
            ),
          ),

          // ناحیه قابل لمس روی بخش برجسته‌شده (برای تب‌ها یا رفتن به مرحله بعد)
          if (rect != null)
            Positioned.fromRect(
              rect: rect,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _handleTapOnSpotlight,
                child: const SizedBox.expand(),
              ),
            ),

          // کارت توضیح مرحله
          Positioned(
            left: 16,
            right: 16,
            top: tooltipTop,
            bottom: tooltipBottom,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Container(
                key: ValueKey(_stepIndex),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.gold, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.turquoiseSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            toPersianDigits(
                              'مرحله ${_stepIndex + 1} از ${widget.steps.length}',
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.turquoise,
                            ),
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            widget.onSwitchTab(0);
                            widget.onFinish();
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'رد کردن راهنما',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _step.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.lapis,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _step.description,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        if (_stepIndex > 0) ...[
                          OutlinedButton(
                            onPressed: _prevStep,
                            child: const Text('قبلی'),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: FilledButton(
                            onPressed: _handleTapOnSpotlight,
                            child: Text(
                              _step.requireTabTap
                                  ? 'باز کردن و ادامه'
                                  : (_stepIndex == widget.steps.length - 1
                                      ? 'پایان راهنما و شروع'
                                      : 'بعدی'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final Rect? targetRect;
  final bool isCircular;
  final double pulseValue;

  _SpotlightPainter({
    required this.targetRect,
    required this.isCircular,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final overlayPaint = Paint()..color = const Color(0xBC102234);

    if (targetRect == null) {
      canvas.drawPath(full, overlayPaint);
      return;
    }

    final rect = targetRect!;
    final holePath = Path();
    if (isCircular) {
      final radius = math.max(rect.width, rect.height) / 2 + 4;
      holePath.addOval(Rect.fromCircle(center: rect.center, radius: radius));
    } else {
      holePath.addRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(20)),
      );
    }

    final scrim = Path.combine(PathOperation.difference, full, holePath);
    canvas.drawPath(scrim, overlayPaint);

    // رسم دایره‌ها/هاله‌های پویا دور بخش انتخاب‌شده
    if (isCircular) {
      final baseRadius = math.max(rect.width, rect.height) / 2 + 4;
      final r1 = baseRadius + 4 + (pulseValue * 8);
      final r2 = baseRadius + 11 + (pulseValue * 14);

      canvas.drawCircle(
        rect.center,
        baseRadius,
        Paint()
          ..color = AppColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
      canvas.drawCircle(
        rect.center,
        r1,
        Paint()
          ..color = AppColors.turquoiseLight.withValues(alpha: 0.85 - pulseValue * 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      canvas.drawCircle(
        rect.center,
        r2,
        Paint()
          ..color = AppColors.goldSoft.withValues(alpha: 0.65 - pulseValue * 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    } else {
      final rrectBase = RRect.fromRectAndRadius(rect, const Radius.circular(20));
      final rrect1 = RRect.fromRectAndRadius(
        rect.inflate(4 + pulseValue * 6),
        const Radius.circular(24),
      );
      final rrect2 = RRect.fromRectAndRadius(
        rect.inflate(10 + pulseValue * 10),
        const Radius.circular(28),
      );

      canvas.drawRRect(
        rrectBase,
        Paint()
          ..color = AppColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      canvas.drawRRect(
        rrect1,
        Paint()
          ..color = AppColors.turquoiseLight.withValues(alpha: 0.8 - pulseValue * 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.drawRRect(
        rrect2,
        Paint()
          ..color = AppColors.goldSoft.withValues(alpha: 0.6 - pulseValue * 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) =>
      oldDelegate.targetRect != targetRect ||
      oldDelegate.isCircular != isCircular ||
      oldDelegate.pulseValue != pulseValue;
}
