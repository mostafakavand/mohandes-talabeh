import 'package:flutter/material.dart';
import '../models/models.dart';
import '../screens/motivation_checklist_screen.dart';
import '../screens/satan_tactics_screen.dart';
import '../screens/table_a_screen.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class TablesTab extends StatelessWidget {
  final AppController controller;
  final GlobalKey? headerKey;
  final GlobalKey? tableACardKey;

  const TablesTab({
    super.key,
    required this.controller,
    this.headerKey,
    this.tableACardKey,
  });

  @override
  Widget build(BuildContext context) {
    final todayMotivationCount = AppConstants.motivationItems
        .where(controller.isMotivationCheckedToday)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        Container(
          key: headerKey,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.turquoiseSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.grid_view_rounded,
                  color: AppColors.turquoise,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'جداول سلوکی و خودسازی',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'ابزارهای مدیریت عادت، تقویت انگیزه و مقابله با وسوسه‌ها',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
            _TableSquareCard(
              cardKey: tableACardKey,
              title: 'جدول الف',
              subtitle: 'نقشه راه عادت‌های خوب و ترک عادت‌های بد',
              badgeText: toPersianDigits('${controller.habits.length} عادت'),
              icon: Icons.menu_book_rounded,
              color: AppColors.turquoise,
              softColor: AppColors.turquoiseSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TableAScreen(controller: controller),
                ),
              ),
            ),
            _TableSquareCard(
              title: 'چک لیست انگیزه',
              subtitle: 'کارهایی برای افزایش انگیزه در هنگام افت یا خستگی',
              badgeText: toPersianDigits('$todayMotivationCount از ۱۶ امروز'),
              icon: Icons.local_fire_department_rounded,
              color: AppColors.gold,
              softColor: AppColors.goldSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      MotivationChecklistScreen(controller: controller),
                ),
              ),
            ),
            _TableSquareCard(
              title: 'تاکتیک‌های شیطان',
              subtitle: 'شناخت دلایل تکرار شکست و ثبت راهکار مقابله',
              badgeText:
                  toPersianDigits('${controller.satanTactics.length} مورد'),
              icon: Icons.shield_rounded,
              color: AppColors.lapis,
              softColor: AppColors.lapisSoft,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SatanTacticsScreen(controller: controller),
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
    return Material(
      key: cardKey,
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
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
                    color: color.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.2,
                  color: AppColors.textSecondary,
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
      ),
    );
  }
}
