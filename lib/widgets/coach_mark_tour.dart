import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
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
      title: 'خوش آمدید به مهندس طلبه | داشبورد امروز',
      description:
          'اینجا وضعیت عادت‌های امروز و پیشرفت شما را می‌بینید. با نوار ۷ روزه داخل این کارت می‌توانید بین روزهای اخیر سریع جابجا شوید.',
    ),
    CoachTourStep(
      tabIndex: 0,
      targetKey: keys.todayHabitsArea,
      title: 'ثبت لقمه‌های عادت در چله',
      description:
          'عادت‌های فعال شما در چله اینجا قرار می‌گیرند. اصل بر انجام «لقمه کوچک» است و در کل هر چله (۴۰ روز) برای هر عادت فقط ۷ «لقمه ویژه» و ۱ «لقمه اضطراری» سهمیه دارید. در روزهای تحلیل (پیش‌فرض ۱۰، ۲۰، ۳۰ و ۴۰ چله) اعلان بررسی نقاط ضعف و قوت هم نمایش داده می‌شود.',
    ),
    CoachTourStep(
      tabIndex: 0,
      targetKey: keys.tabTableA,
      title: 'تب جداول (جدول الف، انگیزه و تاکتیک‌ها)',
      description:
          'روی تب «جداول» که با دایره روشن شده کلیک کنید تا جداول سلوکی داخل آن را ببینیم.',
      isCircular: true,
      requireTabTap: true,
      targetTabToOpen: 2,
    ),
    CoachTourStep(
      tabIndex: 2,
      targetKey: keys.tableAHeader,
      title: 'آشنایی با بخش جداول',
      description:
          'در این بخش سه ابزار مهم دارید: «جدول الف» (تعریف عادت‌های جدید یا عادت‌هایی که قبلاً شروع کرده‌اید با لقمه‌ها و شکست‌های قبلی)، «چک لیست انگیزه» (۱۶ کار انگیزشی با ثبت روزانه و لاگ) و «تاکتیک‌های شیطان» (ثبت حربه و راهکار شخصی).',
    ),
    CoachTourStep(
      tabIndex: 2,
      targetKey: keys.tableAFab,
      title: 'ورود به جدول الف و افزودن عادت',
      description:
          'با لمس کارت جدول الف وارد مخزن عادت‌ها می‌شوید. هنگام افزودن عادت می‌توانید انتخاب کنید چله از امروز شروع شود یا از تاریخی در گذشته (تا چله‌های قبلی و روزهای سپری‌شده را کامل ثبت کنید).',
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
      title: 'تنظیمات، بازه تحلیل، بکاپ و بروزرسانی',
      description:
          'از چرخ‌دنده گوشه بالا می‌توانید ساعت یادآور شبانه (پیش‌فرض ۲۲:۰۰)، فاصله بین تحلیل‌های دوره‌ای چله (پیش‌فرض ۱۰ روز = ۴ بار در چله)، مجوزها، بکاپ JSON، راهنما و بررسی بروزرسانی گیت‌هاب را باز کنید.',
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
    extends State<InteractiveCoachTourOverlay> with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AnimationController _glideCtrl;
  late final Animation<double> _glideCurve;

  int _stepIndex = 0;
  Rect? _fromRect;
  Rect? _toRect;
  double _fromCircle = 0.0;
  double _toCircle = 0.0;
  bool _measuring = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _glideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _glideCurve = CurvedAnimation(
      parent: _glideCtrl,
      curve: Curves.easeInOutCubic,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareCurrentStep());
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _glideCtrl.dispose();
    super.dispose();
  }

  CoachTourStep get _step => widget.steps[_stepIndex];

  Rect? get _currentAnimatedRect {
    if (_toRect == null) return _fromRect;
    if (_fromRect == null) return _toRect;
    return Rect.lerp(_fromRect, _toRect, _glideCurve.value);
  }

  double get _currentCircleFactor {
    return lerpDouble(_fromCircle, _toCircle, _glideCurve.value) ?? _toCircle;
  }

  Future<void> _prepareCurrentStep() async {
    if (!mounted || _measuring) return;
    _measuring = true;
    try {
      final targetTab = _step.tabIndex;
      if (widget.currentTabIndex != targetTab) {
        widget.onSwitchTab(targetTab);
        await Future<void>.delayed(const Duration(milliseconds: 280));
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }
      if (!mounted) return;

      final ctx = _step.targetKey.currentContext;
      if (ctx != null && ctx.mounted) {
        try {
          await Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 340),
            alignment: 0.35,
            curve: Curves.easeInOutCubic,
          );
          await Future<void>.delayed(const Duration(milliseconds: 60));
        } catch (_) {}
      }
      if (!mounted) return;
      _animateToTargetRect();
    } finally {
      _measuring = false;
    }
  }

  Rect? _readTargetRect() {
    final ctx = _step.targetKey.currentContext;
    if (ctx == null) return null;
    final renderObj = ctx.findRenderObject();
    if (renderObj is! RenderBox || !renderObj.hasSize) return null;
    final offset = renderObj.localToGlobal(Offset.zero);
    return (offset & renderObj.size).inflate(8);
  }

  void _animateToTargetRect() {
    final nextRect = _readTargetRect();
    final nextCircle = _step.isCircular ? 1.0 : 0.0;
    final prevRect = _currentAnimatedRect ?? nextRect;
    final prevCircle = _currentCircleFactor;

    setState(() {
      _fromRect = prevRect;
      _toRect = nextRect;
      _fromCircle = prevCircle;
      _toCircle = nextCircle;
    });
    _glideCtrl.forward(from: 0);
  }

  void _nextStep() {
    if (_stepIndex >= widget.steps.length - 1) {
      widget.onSwitchTab(0);
      widget.onFinish();
      return;
    }
    setState(() {
      _fromRect = _currentAnimatedRect;
      _fromCircle = _currentCircleFactor;
      _stepIndex++;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareCurrentStep());
  }

  void _prevStep() {
    if (_stepIndex <= 0) return;
    setState(() {
      _fromRect = _currentAnimatedRect;
      _fromCircle = _currentCircleFactor;
      _stepIndex--;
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
    final targetRect = _toRect ?? _fromRect;
    final showTooltipBelow =
        targetRect == null ? true : (targetRect.center.dy < size.height * 0.52);

    final double? tooltipTop;
    final double? tooltipBottom;
    if (targetRect == null) {
      tooltipTop = size.height * 0.25;
      tooltipBottom = null;
    } else if (showTooltipBelow) {
      tooltipTop = (targetRect.bottom + 18).clamp(40.0, size.height - 255);
      tooltipBottom = null;
    } else {
      tooltipTop = null;
      tooltipBottom =
          (size.height - targetRect.top + 18).clamp(40.0, size.height - 255);
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // پس‌زمینه تیره همراه با سوراخ اسپات‌لایت و دایره‌های پویای روان
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_pulseCtrl, _glideCtrl]),
              builder: (context, _) {
                return CustomPaint(
                  painter: _SpotlightPainter(
                    targetRect: _currentAnimatedRect,
                    circleFactor: _currentCircleFactor,
                    pulseValue: _pulseCtrl.value,
                  ),
                );
              },
            ),
          ),

          // ناحیه قابل لمس روی بخش برجسته‌شده
          if (targetRect != null)
            Positioned.fromRect(
              rect: targetRect,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _handleTapOnSpotlight,
                child: const SizedBox.expand(),
              ),
            ),

          // کارت توضیح مرحله با جابجایی نرم
          AnimatedPositioned(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeInOutCubic,
            left: 16,
            right: 16,
            top: tooltipTop,
            bottom: tooltipBottom,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, anim) {
                return FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.04),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                );
              },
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
  final double circleFactor;
  final double pulseValue;

  _SpotlightPainter({
    required this.targetRect,
    required this.circleFactor,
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

    final raw = targetRect!;
    final squareSide = math.max(raw.width, raw.height) + 8;
    final circleRect = Rect.fromCenter(
      center: raw.center,
      width: squareSide,
      height: squareSide,
    );
    final morphedRect = Rect.lerp(raw, circleRect, circleFactor)!;
    final cornerRadius =
        lerpDouble(20.0, squareSide / 2, circleFactor) ?? 20.0;

    final holeRRect = RRect.fromRectAndRadius(
      morphedRect,
      Radius.circular(cornerRadius),
    );
    final holePath = Path()..addRRect(holeRRect);

    final scrim = Path.combine(PathOperation.difference, full, holePath);
    canvas.drawPath(scrim, overlayPaint);

    // هاله‌ها و دایره‌های پویای متناسب با شکل هدف
    final rrect1 = RRect.fromRectAndRadius(
      morphedRect.inflate(4 + pulseValue * 6),
      Radius.circular(cornerRadius + 4 + pulseValue * 6),
    );
    final rrect2 = RRect.fromRectAndRadius(
      morphedRect.inflate(10 + pulseValue * 11),
      Radius.circular(cornerRadius + 10 + pulseValue * 11),
    );

    canvas.drawRRect(
      holeRRect,
      Paint()
        ..color = AppColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawRRect(
      rrect1,
      Paint()
        ..color =
            AppColors.turquoiseLight.withValues(alpha: 0.85 - pulseValue * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1,
    );
    canvas.drawRRect(
      rrect2,
      Paint()
        ..color = AppColors.goldSoft.withValues(alpha: 0.65 - pulseValue * 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) =>
      oldDelegate.targetRect != targetRect ||
      oldDelegate.circleFactor != circleFactor ||
      oldDelegate.pulseValue != pulseValue;
}
