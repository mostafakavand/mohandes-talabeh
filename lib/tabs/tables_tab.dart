import 'package:flutter/material.dart';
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
          ],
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
