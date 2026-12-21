import 'package:flutter/material.dart';
import '../models/extended_models.dart';
import '../screens/cycle_analyses_screen.dart';
import '../screens/daily_planner_screen.dart';
import '../screens/finance_screen.dart';
import '../screens/mastery_stabilization_screen.dart';
import '../screens/musharatah_screen.dart';
import '../screens/quarterly_goals_screen.dart';
import '../screens/yearly_planner_screen.dart';
import '../models/models.dart';
import '../screens/motivation_checklist_screen.dart';
import '../screens/satan_tactics_screen.dart';
import '../screens/table_a_screen.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/motion.dart';

class TablesTab extends StatelessWidget {
  final AppController controller;
  final GlobalKey? headerKey;
  final GlobalKey? tableACardKey;
  final GlobalKey? motivationCardKey;
  final GlobalKey? tacticsCardKey;

  const TablesTab({
    super.key,
    required this.controller,
    this.headerKey,
    this.tableACardKey,
    this.motivationCardKey,
    this.tacticsCardKey,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final todayMotivationCount = AppConstants.motivationItems
        .where(controller.isMotivationCheckedToday)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 118),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Container(
            key: headerKey,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pal.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: pal.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: pal.turquoiseSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.grid_view_rounded,
                    color: pal.turquoise,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'جداول سلوکی و خودسازی',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'ابزارهای مدیریت عادت، تقویت انگیزه و مقابله با وسوسه‌ها',
                        style: TextStyle(
                          fontSize: 12,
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
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.92,
          children: [
            StaggeredEntrance(
              index: 1,
              child: _TableSquareCard(
                cardKey: tableACardKey,
                title: 'جدول الف',
                subtitle: 'نقشه راه عادت‌های خوب و ترک عادت‌های بد',
                badgeText: toPersianDigits('${controller.habits.length} عادت'),
                icon: Icons.menu_book_rounded,
                color: pal.turquoise,
                softColor: pal.turquoiseSoft,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TableAScreen(controller: controller),
                  ),
                ),
              ),
            ),
            StaggeredEntrance(
              index: 2,
              child: _TableSquareCard(
                cardKey: motivationCardKey,
                title: 'چک لیست انگیزه',
                subtitle: 'کارهایی برای افزایش انگیزه در هنگام افت یا خستگی',
                badgeText: toPersianDigits('$todayMotivationCount از ۱۶ امروز'),
                icon: Icons.local_fire_department_rounded,
                color: pal.gold,
                softColor: pal.goldSoft,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        MotivationChecklistScreen(controller: controller),
                  ),
                ),
              ),
            ),
            StaggeredEntrance(
              index: 3,
              child: _TableSquareCard(
                cardKey: tacticsCardKey,
                title: 'تاکتیک‌های شیطان',
                subtitle: 'شناخت دلایل تکرار شکست و ثبت راهکار مقابله',
                badgeText:
                    toPersianDigits('${controller.satanTactics.length} مورد'),
                icon: Icons.shield_rounded,
                color: pal.lapis,
                softColor: pal.lapisSoft,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SatanTacticsScreen(controller: controller),
                  ),
                ),
              ),
            ),
            StaggeredEntrance(
              index: 4,
              child: _TableSquareCard(
                title: 'جدول تحلیل‌ها',
                subtitle: 'تحلیل عملکرد چله‌ها، لقمه‌ها و ۴ هشدار دوره',
                badgeText: toPersianDigits('${controller.analyses.length} تحلیل'),
                icon: Icons.analytics_rounded,
                color: AppColors.lapis,
                softColor: pal.lapisSoft,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CycleAnalysesScreen(controller: controller),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _SectionHeading(
          title: 'مشارطه، ملکه‌سازی و مدیریت مالی',
          subtitle: 'جدول‌های میانی و پیشرفت بلندمدت دوره',
          pal: pal,
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.94,
          children: [
            _TableSquareCard(
              title: 'مشارطه و محاسبه',
              subtitle: 'پایش هفتگی ۳ نماز و ۳ نوبت محاسبه برای ترک عادت سخت',
              badgeText: toPersianDigits(
                '${controller.musharatahEntries.map((e) => e.topicTitle).toSet().length} موضوع',
              ),
              icon: Icons.handshake_rounded,
              color: AppColors.turquoise,
              softColor: pal.turquoiseSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MusharatahScreen(controller: controller),
                ),
              ),
            ),
            _TableSquareCard(
              title: 'جدول ملکه‌سازی',
              subtitle: '۹ چله پی‌درپی (۳۶۰ روز) پس از رسیدن به لقمه نهایی',
              badgeText: toPersianDigits(
                '${controller.masteryTracks.where((t) => t.trackType == MasteryTrackType.mastery).length} مسیر',
              ),
              icon: Icons.workspace_premium_rounded,
              color: AppColors.gold,
              softColor: pal.goldSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MasteryStabilizationScreen(
                    controller: controller,
                    initialType: MasteryTrackType.mastery,
                  ),
                ),
              ),
            ),
            _TableSquareCard(
              title: 'جدول تثبیت',
              subtitle: 'حفظ مادام‌العمر ملکه‌های ساخته‌شده با لقمه نهایی',
              badgeText: toPersianDigits(
                '${controller.masteryTracks.where((t) => t.trackType == MasteryTrackType.stabilization).length} ملکه',
              ),
              icon: Icons.verified_user_rounded,
              color: AppColors.smallBite,
              softColor: pal.smallBiteSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MasteryStabilizationScreen(
                    controller: controller,
                    initialType: MasteryTrackType.stabilization,
                  ),
                ),
              ),
            ),
            _TableSquareCard(
              title: 'مدیریت مالی',
              subtitle: 'ثبت مخارج و تصمیم‌گیری تثبیت، تغییر یا حذف هزینه',
              badgeText: toPersianDigits(
                '${controller.financeExpenses.length} مورد',
              ),
              icon: Icons.savings_rounded,
              color: AppColors.lapis,
              softColor: pal.lapisSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FinanceScreen(controller: controller),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _SectionHeading(
          title: 'برنامه‌ریزی اهداف و زمان‌بندی',
          subtitle: 'هدف‌نویسی فصلی، سالیانه (شمسی/قمری) و برنامه روزانه',
          pal: pal,
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.94,
          children: [
            _TableSquareCard(
              title: 'هدف و محاسبه ۳ماهه',
              subtitle: 'تنظیم و ارزیابی سه‌ماهه در ۳ ساحت کلیدی زندگی',
              badgeText: toPersianDigits(
                '${controller.quarterlyPlans.length} فصل',
              ),
              icon: Icons.track_changes_rounded,
              color: AppColors.turquoise,
              softColor: pal.turquoiseSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QuarterlyGoalsScreen(controller: controller),
                ),
              ),
            ),
            _TableSquareCard(
              title: 'برنامه‌ریزی شمسی',
              subtitle: 'نقشه ۱۲ ماهه سال از فروردین تا اسفند',
              badgeText: toPersianDigits(
                '${controller.yearlyPlanRows.where((r) => r.calendarType == YearlyCalendarType.jalali).length} ردیف',
              ),
              icon: Icons.calendar_today_rounded,
              color: AppColors.lapis,
              softColor: pal.lapisSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => YearlyPlannerScreen(
                    controller: controller,
                    initialTabIndex: 0,
                  ),
                ),
              ),
            ),
            _TableSquareCard(
              title: 'برنامه‌ریزی قمری',
              subtitle: 'نقشه ۱۲ ماهه سال قمری از رمضان تا شعبان',
              badgeText: toPersianDigits(
                '${controller.yearlyPlanRows.where((r) => r.calendarType == YearlyCalendarType.hijri).length} ردیف',
              ),
              icon: Icons.nights_stay_rounded,
              color: AppColors.gold,
              softColor: pal.goldSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => YearlyPlannerScreen(
                    controller: controller,
                    initialTabIndex: 1,
                  ),
                ),
              ),
            ),
            _TableSquareCard(
              title: 'محاسبه سالیانه',
              subtitle: 'ثبت پیروزی‌ها و شکست‌های سال در ۳ عرصه اصلی',
              badgeText: toPersianDigits(
                '${controller.yearlyReviews.length} سال',
              ),
              icon: Icons.balance_rounded,
              color: AppColors.specialBite,
              softColor: pal.specialBiteSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => YearlyPlannerScreen(
                    controller: controller,
                    initialTabIndex: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ScaleTap(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DailyPlannerScreen(controller: controller),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.turquoise, AppColors.lapis],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.schedule_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'جدول برنامه‌ریزی روزانه (جلسه ۳۶۴)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'برنامه‌ریزی ۳ بازه اذان، ثبت زمان پیش‌بینی/نهایی، انتقال به فردا و تحلیل روز',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 11.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  final AppPalette pal;

  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.pal,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: pal.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 11.5,
            color: pal.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _TableSquareCard extends StatelessWidget {
  final Key? cardKey;
  final String title;
  final String subtitle;
  final String badgeText;
  final IconData icon;
  final Color color;
  final Color softColor;
  final VoidCallback onTap;

  const _TableSquareCard({
    this.cardKey,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.icon,
    required this.color,
    required this.softColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return ScaleTap(
      key: cardKey,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: pal.border),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: pal.isDark ? 0.14 : 0.06),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: softColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 15,
                  color: color.withValues(alpha: 0.75),
                ),
              ],
            ),
            const Spacer(),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: pal.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.2,
                color: pal.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: softColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
