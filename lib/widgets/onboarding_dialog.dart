import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

Future<void> showOnboardingGuideDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => const _OnboardingGuideDialog(),
  );
}

class _OnboardingStepData {
  final String title;
  final String subtitle;
  final List<String> bullets;
  final IconData icon;
  final Color accent;

  const _OnboardingStepData({
    required this.title,
    required this.subtitle,
    required this.bullets,
    required this.icon,
    required this.accent,
  });
}

class _OnboardingGuideDialog extends StatefulWidget {
  const _OnboardingGuideDialog();

  @override
  State<_OnboardingGuideDialog> createState() => _OnboardingGuideDialogState();
}

class _OnboardingGuideDialogState extends State<_OnboardingGuideDialog> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _steps = [
    _OnboardingStepData(
      title: 'به «چله» خوش آمدید',
      subtitle: 'عادت‌سازی آرام، پیوسته و کاملاً آفلاین در دوره‌های چهل‌روزه',
      bullets: [
        'در این برنامه به جای فشارهای لحظه‌ای، عادت‌ها را در چله‌های ۴۰ روزه می‌سازید.',
        'همه داده‌ها و فونت‌های فارسی به صورت ۱۰۰٪ آفلاین روی گوشی شما نگهداری می‌شوند.',
      ],
      icon: Icons.auto_awesome_mosaic_rounded,
      accent: AppColors.turquoise,
    ),
    _OnboardingStepData(
      title: 'جدول الف و سه سطح لقمه',
      subtitle: 'قلب تپنده برنامه: تعریف عادت با سه لقمه هوشمند',
      bullets: [
        'ابتدا عادت‌های مدنظرتان را در «جدول الف» ثبت می‌کنید و چله به چله انتخاب می‌کنید.',
        '«لقمه کوچک»: هدف اصلی هر روز که باید به صورت عادی انجام شود.',
        '«لقمه ویژه»: جایگزین روزهای سخت (حداکثر ۳ بار در هر چله برای هر عادت).',
        '«لقمه اضطراری»: حداقل‌ترین حالت انجام در شرایط خاص (حداکثر ۱ بار در هر چله).',
      ],
      icon: Icons.menu_book_rounded,
      accent: AppColors.gold,
    ),
    _OnboardingStepData(
      title: 'قانون شکست، تقویم و چله بعدی',
      subtitle: 'مسئولیت‌پذیری دقیق ولی منصفانه برای هر عادت',
      bullets: [
        'اگر عادتی در روزی انجام نشود، فقط همان عادت از روز ۱ شروع مجدد می‌شود و بقیه عادت‌ها ادامه می‌دهند.',
        'اگر از ۱۲ شب گذشت و ثبت یادتان رفته بود، برنامه بدون ریست خودسرانه از شما می‌پرسد.',
        'در «تقویم» می‌توانید روزهای گذشته را ویرایش کنید و در «آمار» تعداد شکست‌ها را ببینید.',
        'پس از اتمام ۴۰ روز، می‌توانید لقمه‌های همان عادت را برای چله بعدی ارتقا دهید یا حفظ کنید.',
      ],
      icon: Icons.calendar_month_rounded,
      accent: AppColors.lapis,
    ),
    _OnboardingStepData(
      title: 'یادآور شبانه و بکاپ آفلاین',
      subtitle: 'همیشه سر ساعت و با خیال راحت از اطلاعات',
      bullets: [
        'هر شب ساعت ۲۲ یادآور برایتان ارسال می‌شود تا ثبت روزانه را فراموش نکنید.',
        'از آیکون چرخ‌دنده گوشه بالا می‌توانید ساعت یادآور را تغییر دهید، مجوزهای اعلان را بررسی کنید و فایل پشتیبان (JSON) بگیرید یا بازیابی کنید.',
      ],
      icon: Icons.notifications_active_rounded,
      accent: AppColors.smallBite,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _steps.length - 1;

    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // هدر ایرانی-اسلامی بالای راهنما
            Container(
              height: 112,
              width: double.infinity,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                gradient: LinearGradient(
                  colors: [AppColors.turquoise, AppColors.lapis],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                child: CustomPaint(
                  painter: const ShamsehPatternPainter(
                    color: Color(0x24FFFFFF),
                    strokeWidth: 1.2,
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          child: Container(
                            key: ValueKey(_pageIndex),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.goldSoft.withValues(alpha: 0.65),
                              ),
                            ),
                            child: Icon(
                              _steps[_pageIndex].icon,
                              color: AppColors.goldSoft,
                              size: 36,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 10,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(
                            'رد کردن',
                            style: TextStyle(
                              color: AppColors.goldSoft,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // محتوای اسلایدها
            Flexible(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                itemBuilder: (context, idx) {
                  final step = _steps[idx];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          step.subtitle,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: step.accent,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...step.bullets.map(
                          (b) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: step.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    b,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      height: 1.6,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // نشانگر صفحات و دکمه‌های ناوبری
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_steps.length, (i) {
                      final active = i == _pageIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.turquoise
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (_pageIndex > 0) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOut,
                              );
                            },
                            child: const Text('قبلی'),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () {
                            if (isLast) {
                              Navigator.of(context).pop();
                            } else {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOut,
                              );
                            }
                          },
                          child: Text(
                            isLast ? 'شروع استفاده از چله' : 'بعدی',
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
}
