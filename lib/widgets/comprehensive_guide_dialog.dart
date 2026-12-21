import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

/// راهنمای جامع و دسته‌بندی‌شده برای معرفی کامل منطق چله و عملکرد هر بخش برنامه
Future<void> showComprehensiveGuideDialog(
  BuildContext context, {
  bool isFirstLaunch = false,
  VoidCallback? onStartInteractiveTour,
  VoidCallback? onCompleteOnboarding,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !isFirstLaunch,
    builder: (ctx) => _ComprehensiveGuideDialog(
      isFirstLaunch: isFirstLaunch,
      onStartInteractiveTour: onStartInteractiveTour,
      onCompleteOnboarding: onCompleteOnboarding,
    ),
  );
}

class _GuideSectionData {
  final String shortTitle;
  final String title;
  final IconData icon;
  final List<_GuideItemCard> items;

  const _GuideSectionData({
    required this.shortTitle,
    required this.title,
    required this.icon,
    required this.items,
  });
}

class _GuideItemCard {
  final String title;
  final String body;
  final IconData icon;
  final Color color;

  const _GuideItemCard({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
  });
}

class _ComprehensiveGuideDialog extends StatefulWidget {
  final bool isFirstLaunch;
  final VoidCallback? onStartInteractiveTour;
  final VoidCallback? onCompleteOnboarding;

  const _ComprehensiveGuideDialog({
    required this.isFirstLaunch,
    this.onStartInteractiveTour,
    this.onCompleteOnboarding,
  });

  @override
  State<_ComprehensiveGuideDialog> createState() =>
      _ComprehensiveGuideDialogState();
}

class _ComprehensiveGuideDialogState extends State<_ComprehensiveGuideDialog> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const List<_GuideSectionData> _sections = [
    _GuideSectionData(
      shortTitle: 'قوانین چله',
      title: 'منطق سلوک ۴۰ روزه و قوانین لقمه‌ها',
      icon: Icons.mosque_rounded,
      items: [
        _GuideItemCard(
          title: 'چله ۴۰ روزه مستقل برای هر عادت',
          body:
              'هر عادت دوره ۴۰ روزه مخصوص خودش را دارد؛ شکست یا تأخیر در یک عادت روی سایر عادت‌های شما تأثیری نمی‌گذارد.',
          icon: Icons.timeline_rounded,
          color: AppColors.turquoise,
        ),
        _GuideItemCard(
          title: 'سه سطح لقمه (کوچک، ویژه، اضطراری)',
          body:
              'اصل بر «لقمه کوچک» (انجام روزانه بدون محدودیت) است. در طول یک چله ۴۰ روزه حداکثر ۷ بار «لقمه ویژه» و ۱ بار «لقمه اضطراری» مجاز است (برخی عادت‌ها مثل غیبت و نماز، لقمه اضطراری ندارند).',
          icon: Icons.layers_rounded,
          color: AppColors.gold,
        ),
        _GuideItemCard(
          title: 'قانون نیمه‌شب و بررسی ریست',
          body:
              'اگر از ساعت ۱۲ شب بگذرد و وضعیت روز قبل ثبت نشده باشد، برنامه در ورود بعدی از شما می‌پرسد آیا عادت انجام نشده (فقط همان عادت از روز ۱ شروع شود) یا می‌خواهید آن را ثبت کنید.',
          icon: Icons.nights_stay_rounded,
          color: AppColors.danger,
        ),
        _GuideItemCard(
          title: 'اتمام ۴۰ روز و ارتقای چله بعدی',
          body:
              'با ثبت پیوسته ۴۰ روز، چله کامل می‌شود و پنجره تنظیم چله بعدی باز می‌شود تا لقمه‌ها را ارتقا دهید یا تثبیت کنید.',
          icon: Icons.workspace_premium_rounded,
          color: AppColors.smallBite,
        ),
      ],
    ),
    _GuideSectionData(
      shortTitle: 'امروز و تقویم',
      title: 'داشبورد روزانه و تقویم یکپارچه',
      icon: Icons.wb_sunny_rounded,
      items: [
        _GuideItemCard(
          title: 'نوار سریع ۷ روز اخیر',
          body:
              'در کارت بالای تب «امروز»، ۷ روز اخیر شمسی همراه با نقاط رنگی روزهای ثبت‌شده دیده می‌شود و با یک لمس می‌توانید بین روزها جابجا شوید.',
          icon: Icons.view_week_rounded,
          color: AppColors.turquoise,
        ),
        _GuideItemCard(
          title: 'تقویم کامل شمسی درون تب اول',
          body:
              'با لمس دکمه «تقویم» در بالای صفحه، تقویم کامل ماهانه شمسی باز می‌شود تا تمام روزهای گذشته را ببینید، وضعیت‌ها را ویرایش کنید یا برای روزهای قبل گزینه «انجام‌نشده» را بزنید.',
          icon: Icons.calendar_month_rounded,
          color: AppColors.lapis,
        ),
        _GuideItemCard(
          title: 'ابزارهای روی هر کارت عادت',
          body:
              'بالای هر کارت عادت می‌توانید یادداشت کوتاه روزانه بنویسید، نقشه ۴۰ خانه‌ای چله را ببینید، یا تاریخ شروع چله را حتی پس از ایجاد تغییر دهید و وضعیت روزهایش را ثبت کنید.',
          icon: Icons.edit_note_rounded,
          color: AppColors.specialBite,
        ),
      ],
    ),
    _GuideSectionData(
      shortTitle: 'جداول دوره',
      title: 'تب جداول: الف، تحلیل‌ها، مشارطه، ملکه‌سازی و برنامه‌ریزی',
      icon: Icons.grid_view_rounded,
      items: [
        _GuideItemCard(
          title: 'جدول الف (۱۰ دسته + دسته دلخواه یازدهم و لقمه نهایی)',
          body:
              'مخزن دائمی عادت‌ها در ۱۰ دسته‌بندی اصلی و امکان ساخت دسته دلخواه یازدهم. علاوه بر ۳ لقمه کوچک، ویژه و اضطراری، می‌توانید «لقمه نهایی» عادت را نیز مشخص کرده و از ۲۴ عادت آماده دوره یا ثبت سابقه گذشته استفاده کنید.',
          icon: Icons.menu_book_rounded,
          color: AppColors.turquoise,
        ),
        _GuideItemCard(
          title: 'چک لیست انگیزه و تاکتیک‌های شیطان',
          body:
              'ثبت روزانه ۱۶ اقدام انگیزشی در لاگ تاریخچه و شناسایی ۹ حربه وسوسه شیطان همراه با ثبت راهکار شخصی برای ریشه‌کن کردن شکست‌ها.',
          icon: Icons.shield_rounded,
          color: AppColors.lapis,
        ),
        _GuideItemCard(
          title: 'جدول تحلیل‌ها و ۴ هشدار مصرف لقمه',
          body:
              'گزارش کامل چله‌های هر عادت شامل روزهای محاسبه، تعداد لقمه‌ها و شکست‌ها همراه با تشخیص خودکار ۴ هشدار: ویژه زودهنگام، اضطراری زودهنگام، ویژه بیش از حد و اضطراری بیش از حد.',
          icon: Icons.analytics_rounded,
          color: AppColors.specialBite,
        ),
        _GuideItemCard(
          title: 'مشارطه و محاسبه هفتگی (جلسه ۵۸)',
          body:
              'جدول هفتگی شنبه تا جمعه برای عادت‌های سخت و ترک گناه: در ۳ نوبت نماز (صبح، ظهر، مغرب) مشارطه کنید و در ۳ ایستگاه (ظهر، مغرب، قبل از خواب) محاسبه همراه با یادداشت ثبت نمایید.',
          icon: Icons.handshake_rounded,
          color: AppColors.turquoise,
        ),
        _GuideItemCard(
          title: 'جداول ملکه‌سازی (۹ چله / ۳۶۰ روز) و تثبیت دائمی',
          body:
              'پس از رسیدن به لقمه نهایی، ۹ چله پی‌درپی (۳۶۰ روز) را در جدول ملکه‌سازی بگذرانید و پس از تکمیل، تنها با ۱ لمس عادت را برای حفظ همیشگی به جدول تثبیت منتقل کنید.',
          icon: Icons.workspace_premium_rounded,
          color: AppColors.gold,
        ),
        _GuideItemCard(
          title: 'مدیریت مالی و برنامه‌ریزی روزانه، ۳ماهه و سالیانه',
          body:
              'تحلیل مخارج با تصمیم «تثبیت/تغییر/حذف»، هدف‌نویسی سه‌ماهه در ۳ ساحت، تقویم سالیانه شمسی (فروردین..اسفند) و قمری (رمضان..شعبان)، محاسبه سالیانه و جدول برنامه‌ریزی روزانه در ۳ بازه اذان.',
          icon: Icons.calendar_month_rounded,
          color: AppColors.smallBite,
        ),
      ],
    ),
    _GuideSectionData(
      shortTitle: 'آمار و کارنامه',
      title: 'تحلیل هوشمند، نمودارها و ماتریس ۴۰ روزه',
      icon: Icons.bar_chart_rounded,
      items: [
        _GuideItemCard(
          title: 'تحلیل هوشمند الگوهای عادت',
          body:
              'اپلیکیشن به صورت خودکار رکورد طولانی‌ترین پیوستگی، پُرچالش‌ترین روز هفته، دهه حساس‌تر چله (۱ تا ۴۰) و پرتکرارترین تاکتیک شیطان را برایتان محاسبه می‌کند.',
          icon: Icons.insights_rounded,
          color: AppColors.turquoise,
        ),
        _GuideItemCard(
          title: 'چله‌نگار ۴۰ خانه‌ای و تصویر کارنامه افتخار',
          body:
              'جدول ۴۰ روزه رنگی وضعیت تک‌تک روزها (کوچک، ویژه، اضطراری، امروز، آینده) را با لمس هر خانه نشان می‌دهد و پس از پایان چله می‌توانید کارنامه تصویری آن را ذخیره یا ارسال کنید.',
          icon: Icons.workspace_premium_rounded,
          color: AppColors.gold,
        ),
        _GuideItemCard(
          title: 'تحلیل‌های دوره‌ای ۱۰ روزه',
          body:
              'به‌صورت پیش‌فرض در روزهای ۱۰، ۲۰، ۳۰ و ۴۰ هر چله (قابل تنظیم در تنظیمات) اعلان بررسی نقاط قوت و ضعف می‌آید تا همراه با یادداشت‌های روزانه‌تان تحلیل بنویسید.',
          icon: Icons.analytics_rounded,
          color: AppColors.emergencyBite,
        ),
      ],
    ),
    _GuideSectionData(
      shortTitle: 'اعلان و امنیت',
      title: 'یادآورها، ویجت، تم شب و امنیت رمز',
      icon: Icons.settings_rounded,
      items: [
        _GuideItemCard(
          title: 'یادآورهای چندگانه و دکمه روی اعلان',
          body:
              'در تنظیمات می‌توانید هر تعداد یادآور با ساعت و متن دلخواه بسازید (پیش‌فرض ۲۲:۰۰). روی خود اعلان هم دکمه «تیک لقمه کوچک همه» هست تا بدون باز کردن برنامه ثبت شود.',
          icon: Icons.notifications_active_rounded,
          color: AppColors.gold,
        ),
        _GuideItemCard(
          title: 'ویجت صفحه اصلی و حالت شب (Dark Mode)',
          body:
              'ویجت «مهندس طلبه» را می‌توانید به صفحه اصلی گوشی اضافه کنید. با دکمه ماه/خورشید بالای صفحه هم تم شب یا روز را سریع تغییر دهید.',
          icon: Icons.dark_mode_rounded,
          color: AppColors.lapis,
        ),
        _GuideItemCard(
          title: 'قفل ۴ رقمی، بازیابی رمز و بکاپ JSON',
          body:
              'در تنظیمات می‌توانید رمز ۴ رقمی همراه با سؤال امنیتی بازیابی بگذارید تا در صورت فراموشی رمز، با پاسخ به سؤال قفل باز شود. با گرفتن بکاپ JSON به‌صورت دوره‌ای داده‌هایتان همیشه ایمن می‌ماند.',
          icon: Icons.lock_rounded,
          color: AppColors.smallBite,
        ),
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int idx) {
    _pageController.animateToPage(
      idx,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _closeAndComplete() {
    widget.onCompleteOnboarding?.call();
    Navigator.of(context).pop();
  }

  void _closeAndStartTour() {
    widget.onCompleteOnboarding?.call();
    Navigator.of(context).pop();
    widget.onStartInteractiveTour?.call();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final currentSection = _sections[_pageIndex];

    return Dialog(
      backgroundColor: pal.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: pal.gold.withValues(alpha: 0.55)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // هدر شمسه‌دار
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.turquoise, AppColors.lapis],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const ChelleLogoMark(size: 38),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.isFirstLaunch
                                  ? 'به مهندس طلبه خوش آمدید'
                                  : 'راهنمای جامع بخش‌های برنامه',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              toPersianDigits(
                                'بخش ${_pageIndex + 1} از ${_sections.length} • ${currentSection.shortTitle}',
                              ),
                              style: const TextStyle(
                                color: AppColors.goldSoft,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _closeAndComplete,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white.withValues(alpha: 0.88),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                        ),
                        child: Text(
                          widget.isFirstLaunch ? 'رد کردن' : 'بستن',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // تب‌های پرش سریع بین ۵ بخش راهنما
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_sections.length, (i) {
                    final sec = _sections[i];
                    final selected = _pageIndex == i;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ScaleTap(
                        onTap: () => _goToPage(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: selected ? pal.turquoise : pal.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? pal.turquoise : pal.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                sec.icon,
                                size: 14,
                                color: selected ? Colors.white : pal.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                sec.shortTitle,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : pal.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

            // محتوای قابل ورق زدن
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _sections.length,
                onPageChanged: (idx) => setState(() => _pageIndex = idx),
                itemBuilder: (context, idx) {
                  final sec = _sections[idx];
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                    children: [
                      Text(
                        sec.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: pal.lapis,
                            ),
                      ),
                      const SizedBox(height: 10),
                      ...sec.items.map(
                        (item) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: pal.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: pal.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: item.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.color,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: pal.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.body,
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1.55,
                                        color: pal.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // فوتر ناوبری و دکمه تور تعاملی
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: BoxDecoration(
                color: pal.surface,
                border: Border(top: BorderSide(color: pal.border)),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_sections.length, (i) {
                      final active = _pageIndex == i;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: active ? 20 : 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: active ? pal.turquoise : pal.border,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (_pageIndex > 0) ...[
                        OutlinedButton(
                          onPressed: () => _goToPage(_pageIndex - 1),
                          child: const Text('قبلی'),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: _pageIndex < _sections.length - 1
                            ? FilledButton(
                                onPressed: () => _goToPage(_pageIndex + 1),
                                child: const Text('صفحه بعد'),
                              )
                            : FilledButton.icon(
                                onPressed: widget.onStartInteractiveTour != null
                                    ? _closeAndStartTour
                                    : _closeAndComplete,
                                icon: Icon(
                                  widget.onStartInteractiveTour != null
                                      ? Icons.touch_app_rounded
                                      : Icons.check_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  widget.onStartInteractiveTour != null
                                      ? 'شروع تور تعاملی روی بخش‌ها'
                                      : 'متوجه شدم، شروع برنامه',
                                ),
                              ),
                      ),
                    ],
                  ),
                  if (_pageIndex == _sections.length - 1 &&
                      widget.onStartInteractiveTour != null) ...[
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: _closeAndComplete,
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                      ),
                      child: const Text(
                        'متوجه شدم، مستقیم وارد برنامه شو',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
