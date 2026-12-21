import 'package:flutter/material.dart';
import '../models/models.dart';
import '../screens/pin_lock_screen.dart';
import '../services/chelle_engine.dart';
import '../services/notification_service.dart';
import '../services/update_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import 'app_toast.dart';
import 'jalali_date_picker.dart';

/// ۱. پنجره شناور تنظیمات (باز شدن از چرخ‌دنده گوشه بالا)
Future<void> showFloatingSettingsDialog(
  BuildContext context,
  AppController controller, {
  VoidCallback? onStartInteractiveTour,
  VoidCallback? onOpenComprehensiveGuide,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => _FloatingSettingsDialog(
      controller: controller,
      onStartInteractiveTour: onStartInteractiveTour,
      onOpenComprehensiveGuide: onOpenComprehensiveGuide,
    ),
  );
}

class _FloatingSettingsDialog extends StatefulWidget {
  final AppController controller;
  final VoidCallback? onStartInteractiveTour;
  final VoidCallback? onOpenComprehensiveGuide;

  const _FloatingSettingsDialog({
    required this.controller,
    this.onStartInteractiveTour,
    this.onOpenComprehensiveGuide,
  });

  @override
  State<_FloatingSettingsDialog> createState() =>
      _FloatingSettingsDialogState();
}

class _FloatingSettingsDialogState extends State<_FloatingSettingsDialog> {
  bool _busy = false;
  bool _checkingUpdate = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final pal = context.pal;
        final s = widget.controller.settings;
        final perms = widget.controller.permissionStatus;
        final reminders = widget.controller.reminders;

        return Dialog(
          backgroundColor: pal.background,
          insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(color: pal.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: pal.turquoiseSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          color: pal.turquoise,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تنظیمات و امنیت',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              'تم، قفل برنامه، یادآورها و بکاپ آفلاین',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const PersianOrnamentDivider(),
                  const SizedBox(height: 16),

                  // بخش ظاهر برنامه (حالت روشن / تاریک / هماهنگ با گوشی)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: pal.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              pal.isDark
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                              color: pal.gold,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'تم و ظاهر برنامه',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: pal.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _ThemeChoicePill(
                              label: 'روشن',
                              icon: Icons.wb_sunny_rounded,
                              selected: s.themeMode == 'light',
                              onTap: () =>
                                  widget.controller.updateThemeMode('light'),
                            ),
                            const SizedBox(width: 6),
                            _ThemeChoicePill(
                              label: 'تاریک (شب)',
                              icon: Icons.nights_stay_rounded,
                              selected: s.themeMode == 'dark',
                              onTap: () =>
                                  widget.controller.updateThemeMode('dark'),
                            ),
                            const SizedBox(width: 6),
                            _ThemeChoicePill(
                              label: 'سیستم',
                              icon: Icons.phone_android_rounded,
                              selected: s.themeMode == 'system',
                              onTap: () =>
                                  widget.controller.updateThemeMode('system'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // بخش قفل امنیتی برنامه (پین ۴ رقمی)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: pal.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          s.isLockEnabled
                              ? Icons.lock_rounded
                              : Icons.lock_open_rounded,
                          color: s.isLockEnabled ? pal.turquoise : pal.lapis,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'قفل امنیتی برنامه',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: pal.textPrimary,
                                ),
                              ),
                              Text(
                                s.isLockEnabled
                                    ? (s.hasRecoveryQuestion
                                        ? 'فعال (رمز ۴ رقمی + سؤال بازیابی)'
                                        : 'فعال (بدون سؤال بازیابی — «مدیریت» را بزنید)')
                                    : 'غیرفعال (محافظت از جدول الف و یادداشت‌ها)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: s.isLockEnabled && !s.hasRecoveryQuestion
                                      ? AppColors.specialBite
                                      : pal.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => showConfigurePinDialog(
                            context,
                            widget.controller,
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                          ),
                          child: Text(
                            s.isLockEnabled ? 'مدیریت' : 'تنظیم رمز',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // بخش یادآوری‌های متعدد با ساعت و متن دلخواه
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: pal.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.notifications_active_rounded,
                              color: AppColors.gold,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'یادآوری‌های روزانه',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  _openReminderEditor(context, existing: null),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('افزودن'),
                              style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (reminders.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'یادآوری فعالی ثبت نشده است. با دکمه «افزودن» یادآور دلخواه بسازید.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        else
                          ...reminders.map((r) {
                            final rTime = toPersianDigits(
                              '${r.hour.toString().padLeft(2, '0')}:${r.minute.toString().padLeft(2, '0')}',
                            );
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: pal.surfaceWarm.withValues(
                                  alpha: 0.65,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: r.enabled
                                      ? pal.turquoise.withValues(alpha: 0.45)
                                      : pal.border,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: pal.turquoiseSoft,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          rTime,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: pal.turquoise,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          r.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Switch(
                                        value: r.enabled,
                                        activeColor: AppColors.turquoise,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        onChanged: (v) async {
                                          await widget.controller
                                              .updateCustomReminder(
                                            r.copyWith(enabled: v),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 2,
                                      bottom: 2,
                                    ),
                                    child: Text(
                                      r.body,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                        onPressed: () => _openReminderEditor(
                                          context,
                                          existing: r,
                                        ),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: const Text(
                                          'ویرایش',
                                          style: TextStyle(fontSize: 11.5),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          if (r.id != null) {
                                            await widget.controller
                                                .deleteCustomReminder(r.id!);
                                          }
                                        },
                                        style: TextButton.styleFrom(
                                          foregroundColor: AppColors.danger,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: const Text(
                                          'حذف',
                                          style: TextStyle(fontSize: 11.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final res = await NotificationService.instance
                                  .showTestNotification();
                              await widget.controller.refreshPermissions();
                              if (res.ok) {
                                await widget.controller.rescheduleNotifications();
                              }
                              if (!context.mounted) return;
                              showAppToast(
                                context,
                                res.message,
                                isError: !res.ok,
                              );
                            },
                            icon: const Icon(Icons.send_rounded, size: 17),
                            label: const Text('ارسال اعلان آزمایشی همین الان'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // بخش فاصله تحلیل‌های دوره‌ای چله
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: pal.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.analytics_outlined,
                              color: AppColors.turquoise,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'فاصله تحلیل‌های دوره‌ای چله',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: s.analysisIntervalDays > 2
                                  ? () => widget.controller
                                      .updateAnalysisInterval(
                                          s.analysisIntervalDays - 1)
                                  : null,
                              icon: const Icon(
                                  Icons.remove_circle_outline_rounded),
                              visualDensity: VisualDensity.compact,
                            ),
                            Text(
                              toPersianDigits('${s.analysisIntervalDays} روز'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.turquoise,
                              ),
                            ),
                            IconButton(
                              onPressed: s.analysisIntervalDays < 40
                                  ? () => widget.controller
                                      .updateAnalysisInterval(
                                          s.analysisIntervalDays + 1)
                                  : null,
                              icon:
                                  const Icon(Icons.add_circle_outline_rounded),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          toPersianDigits(
                            'اعلان بررسی نقاط ضعف و قوت در روزهای: ${ChelleEngine.milestoneDaysForInterval(s.analysisIntervalDays).join('، ')} (بر اساس روزهای سپری‌شده هر چله)',
                          ),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // بخش وضعیت دسترسی‌های اندروید
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: pal.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'دسترسی‌های اجرای دقیق اعلان',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _PermissionStatusRow(
                          title: 'مجوز نمایش اعلان',
                          granted: perms.notificationGranted,
                          onFix: () async {
                            await NotificationService.instance
                                .requestNotificationPermission();
                            await widget.controller.refreshPermissions();
                            await widget.controller.rescheduleNotifications();
                          },
                        ),
                        const SizedBox(height: 8),
                        _PermissionStatusRow(
                          title: 'آلارم دقیق (سر ساعت)',
                          granted: perms.exactAlarmGranted,
                          onFix: () async {
                            await NotificationService.instance
                                .requestExactAlarmPermission();
                            await widget.controller.refreshPermissions();
                            await widget.controller.rescheduleNotifications();
                          },
                        ),
                        const SizedBox(height: 8),
                        _PermissionStatusRow(
                          title: 'معافیت باتری (عدم توقف در پس‌زمینه)',
                          granted: perms.batteryOptimizationIgnored,
                          onFix: () async {
                            await NotificationService.instance
                                .requestIgnoreBatteryOptimizations();
                            await widget.controller.refreshPermissions();
                            await widget.controller.rescheduleNotifications();
                          },
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: () => NotificationService.instance
                                .openSystemAppSettings(),
                            icon: const Icon(Icons.settings_applications_rounded, size: 18),
                            label: const Text('باز کردن صفحه تنظیمات برنامه در گوشی'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // بخش بکاپ و بازیابی JSON
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: pal.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.cloud_off_rounded,
                              color: AppColors.lapis,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'پشتیبان‌گیری آفلاین (فایل JSON)',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.lastBackupAt != null
                              ? 'آخرین بکاپ ثبت‌شده: ${JalaliUtils.formatShort(s.lastBackupAt!.substring(0, 10))}'
                              : 'هنوز بکاپ گرفته نشده است.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _busy
                                    ? null
                                    : () async {
                                        setState(() => _busy = true);
                                        try {
                                          await widget.controller
                                              .exportBackupAndShare();
                                        } finally {
                                          if (mounted) {
                                            setState(() => _busy = false);
                                          }
                                        }
                                      },
                                icon: const Icon(Icons.upload_file_rounded,
                                    size: 18),
                                label: const Text('دریافت بکاپ'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _busy
                                    ? null
                                    : () async {
                                        final confirmed =
                                            await showDialog<bool>(
                                          context: context,
                                          builder: (c) => AlertDialog(
                                            title: const Text('بازیابی بکاپ'),
                                            content: const Text(
                                              'با بارگذاری فایل بکاپ، داده‌های فعلی جایگزین اطلاعات داخل فایل می‌شوند. ادامه می‌دهید؟',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(c, false),
                                                child: const Text('انصراف'),
                                              ),
                                              FilledButton(
                                                onPressed: () =>
                                                    Navigator.pop(c, true),
                                                child: const Text('بله، بازیابی کن'),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirmed != true) return;
                                        setState(() => _busy = true);
                                        final res = await widget.controller
                                            .pickAndRestoreBackup();
                                        if (!mounted) return;
                                        setState(() => _busy = false);
                                        if (context.mounted) {
                                          showAppToast(
                                            context,
                                            res.message,
                                            isError: !res.ok,
                                          );
                                        }
                                      },
                                icon: const Icon(Icons.download_rounded,
                                    size: 18),
                                label: const Text('بارگذاری بکاپ'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // بخش بررسی بروزرسانی از گیت‌هاب
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: pal.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.system_update_rounded,
                              color: AppColors.turquoise,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'بروزرسانی برنامه',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Text(
                              toPersianDigits('نسخه ${AppVersionInfo.version}'),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _checkingUpdate
                                ? null
                                : () => _handleCheckUpdate(context),
                            icon: _checkingUpdate
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded, size: 18),
                            label: Text(
                              _checkingUpdate
                                  ? 'در حال بررسی گیت‌هاب...'
                                  : 'بررسی بروزرسانی',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  if (widget.onOpenComprehensiveGuide != null) ...[
                    FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onOpenComprehensiveGuide!();
                      },
                      icon: const Icon(Icons.menu_book_rounded, size: 19),
                      label: const Text('راهنمای جامع بخش‌های برنامه'),
                    ),
                    const SizedBox(height: 8),
                  ],

                  if (widget.onStartInteractiveTour != null)
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onStartInteractiveTour!();
                      },
                      icon: const Icon(Icons.touch_app_rounded, size: 19),
                      label: const Text('شروع تور تعاملی روی بخش‌های صفحه'),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleCheckUpdate(BuildContext context) async {
    setState(() => _checkingUpdate = true);
    final result = await UpdateService.instance.checkForUpdates();
    if (!mounted) return;
    setState(() => _checkingUpdate = false);
    if (!context.mounted) return;

    if (!result.success) {
      showAppToast(
        context,
        result.errorMessage ?? 'خطا در بررسی بروزرسانی',
        isError: true,
      );
      return;
    }

    if (!result.hasUpdate || result.downloadUrl == null) {
      showAppToast(
        context,
        toPersianDigits(
          'شما از آخرین نسخه مهندس طلبه (${result.currentVersion}) استفاده می‌کنید.',
        ),
      );
      return;
    }

    final sizeMb = result.assetSizeBytes != null
        ? (result.assetSizeBytes! / (1024 * 1024)).toStringAsFixed(1)
        : '';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          toPersianDigits('نسخه جدید مهندس طلبه (${result.latestVersion}) آماده است'),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                toPersianDigits(
                  'نسخه فعلی شما: ${result.currentVersion}\nنسخه جدید: ${result.latestVersion}${sizeMb.isNotEmpty ? '\nحجم فایل: $sizeMb مگابایت' : ''}',
                ),
                style: const TextStyle(fontSize: 13, height: 1.6),
              ),
              if (result.releaseNotes != null &&
                  result.releaseNotes!.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text(
                  'تغییرات این نسخه:',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
                const SizedBox(height: 4),
                Text(
                  result.releaseNotes!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'آیا می‌خواهید فایل بروزرسانی دانلود و نصب شود؟',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('بعداً'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('بله، دانلود کن'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    final rootNav = Navigator.of(context, rootNavigator: true);
    var progress = 0.0;
    StateSetter? setDialogState;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          setDialogState = setS;
          return AlertDialog(
            title: const Text('در حال دانلود بروزرسانی...'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(
                  value: progress > 0 ? progress : null,
                  color: AppColors.turquoise,
                ),
                const SizedBox(height: 10),
                Text(
                  toPersianDigits('${(progress * 100).round()}٪'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          );
        },
      ),
    );

    final dlRes = await UpdateService.instance.downloadAndInstallApk(
      url: result.downloadUrl!,
      fileName: result.assetName ?? 'mohandes-talabeh-update.apk',
      onProgress: (p) {
        progress = p;
        setDialogState?.call(() {});
      },
    );

    if (mounted) {
      rootNav.pop();
      if (context.mounted) {
        showAppToast(context, dlRes.message, isError: !dlRes.ok);
      }
    }
  }

  Future<void> _openReminderEditor(
    BuildContext context, {
    CustomReminder? existing,
  }) async {
    final titleCtrl = TextEditingController(
      text: existing?.title ?? 'یادآور مهندس طلبه',
    );
    final bodyCtrl = TextEditingController(
      text: existing?.body ?? '',
    );
    var hour = existing?.hour ?? 22;
    var minute = existing?.minute ?? 0;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final tLabel = toPersianDigits(
            '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
          );
          return AlertDialog(
            title: Text(existing == null ? 'افزودن یادآور جدید' : 'ویرایش یادآور'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay(hour: hour, minute: minute),
                      );
                      if (picked != null) {
                        setS(() {
                          hour = picked.hour;
                          minute = picked.minute;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.turquoiseSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'ساعت یادآوری:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          Text(
                            tLabel,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.turquoise,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'عنوان یادآور',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: bodyCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'متن پیام یادآور',
                      hintText: 'مثلاً: یادآوری انجام لقمه کوچک امروز...',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty ||
                      bodyCtrl.text.trim().isEmpty) {
                    showAppToast(
                      ctx,
                      'عنوان و متن یادآور را وارد کنید.',
                      isError: true,
                    );
                    return;
                  }
                  if (existing == null) {
                    await widget.controller.addCustomReminder(
                      title: titleCtrl.text.trim(),
                      body: bodyCtrl.text.trim(),
                      hour: hour,
                      minute: minute,
                    );
                  } else {
                    await widget.controller.updateCustomReminder(
                      existing.copyWith(
                        title: titleCtrl.text.trim(),
                        body: bodyCtrl.text.trim(),
                        hour: hour,
                        minute: minute,
                      ),
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('ذخیره'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ThemeChoicePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeChoicePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? pal.turquoiseSoft : pal.surfaceWarm,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? pal.turquoise : pal.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? pal.turquoise : pal.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.2,
                  fontWeight: FontWeight.w700,
                  color: selected ? pal.turquoise : pal.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionStatusRow extends StatelessWidget {
  final String title;
  final bool granted;
  final VoidCallback onFix;

  const _PermissionStatusRow({
    required this.title,
    required this.granted,
    required this.onFix,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          granted ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
          color: granted ? AppColors.smallBite : AppColors.specialBite,
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
          ),
        ),
        if (granted)
          const Text(
            'فعال',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.smallBite,
            ),
          )
        else
          TextButton(
            onPressed: onFix,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'فعال‌سازی',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}

/// ۲. پنجره راهنمای دسترسی اعلان در ابتدای ورود به برنامه
Future<void> showPermissionGuideDialog(
  BuildContext context,
  AppController controller,
) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => _PermissionGuideDialog(controller: controller),
  );
}

class _PermissionGuideDialog extends StatelessWidget {
  final AppController controller;

  const _PermissionGuideDialog({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final pal = context.pal;
        final perms = controller.permissionStatus;
        return Dialog(
          backgroundColor: pal.background,
          insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(color: pal.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.goldSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.notifications_active_rounded,
                          color: AppColors.gold,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'تنظیم دسترسی یادآور شبانه',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'برای اینکه اعلان یادآوری هر شب سر ساعت دقیق اجرا شود و سیستم گوشی آن را متوقف نکند، لطفاً دسترسی‌های زیر را فعال کنید:',
                    style: TextStyle(fontSize: 13, height: 1.6),
                  ),
                  const SizedBox(height: 14),
                  _StepInstructionCard(
                    stepNumber: '۱',
                    title: 'اجازه نمایش اعلان‌ها (Notifications)',
                    description:
                        'روی دکمه زیر بزنید و گزینه Allow / مجاز را انتخاب کنید.',
                    granted: perms.notificationGranted,
                    buttonLabel: 'دادن مجوز اعلان',
                    onTap: () async {
                      await NotificationService.instance
                          .requestNotificationPermission();
                      await controller.refreshPermissions();
                      await controller.rescheduleNotifications();
                    },
                  ),
                  const SizedBox(height: 10),
                  _StepInstructionCard(
                    stepNumber: '۲',
                    title: 'اجازه آلارم دقیق (Alarms & reminders)',
                    description:
                        'در صفحه تنظیماتی که باز می‌شود، کلید «Allow setting alarms and reminders» را روشن کنید تا یادآور دقیقاً سر ساعت ۲۲ زنگ بخورد.',
                    granted: perms.exactAlarmGranted,
                    buttonLabel: 'رفتن به تنظیمات آلارم دقیق',
                    onTap: () async {
                      await NotificationService.instance
                          .requestExactAlarmPermission();
                      await controller.refreshPermissions();
                      await controller.rescheduleNotifications();
                    },
                  ),
                  const SizedBox(height: 10),
                  _StepInstructionCard(
                    stepNumber: '۳',
                    title: 'حذف محدودیت باتری (اختیاری ولی بسیار مؤثر)',
                    description:
                        'در گوشی‌های شیائومی، سامسونگ و هوآوی برای بسته نشدن اعلان در شب، به برنامه اجازه دهید در پس‌زمینه فعال بماند.',
                    granted: perms.batteryOptimizationIgnored,
                    buttonLabel: 'تنظیم بهینه‌سازی باتری',
                    onTap: () async {
                      await NotificationService.instance
                          .requestIgnoreBatteryOptimizations();
                      await controller.refreshPermissions();
                      await controller.rescheduleNotifications();
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => NotificationService.instance
                              .openSystemAppSettings(),
                          child: const Text('تنظیمات کامل برنامه'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () async {
                            await controller.updateNotificationSettings(
                              enabled: controller.settings.notificationEnabled,
                              hour: controller.settings.notificationHour,
                              minute: controller.settings.notificationMinute,
                            );
                            if (context.mounted) Navigator.of(context).pop();
                          },
                          child: Text(
                            perms.isEssentialReady ? 'عالی، ادامه' : 'متوجه شدم',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StepInstructionCard extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String description;
  final bool granted;
  final String buttonLabel;
  final VoidCallback onTap;

  const _StepInstructionCard({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.granted,
    required this.buttonLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: granted ? pal.smallBiteSoft : pal.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: granted
              ? AppColors.smallBite.withValues(alpha: 0.4)
              : pal.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor:
                    granted ? AppColors.smallBite : AppColors.turquoise,
                child: granted
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : Text(
                        stepNumber,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (!granted) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.tonal(
                onPressed: onTap,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.turquoiseSoft,
                  foregroundColor: AppColors.turquoise,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                child: Text(
                  buttonLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// ۳. پنجره پرسش ریست شدن عادت پس از گذشتن از ساعت ۱۲ شب
Future<void> showPendingResetDialog(
  BuildContext context,
  AppController controller,
  PendingResetItem item,
) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _PendingResetDialog(
      controller: controller,
      item: item,
    ),
  );
}

class _PendingResetDialog extends StatefulWidget {
  final AppController controller;
  final PendingResetItem item;

  const _PendingResetDialog({
    required this.controller,
    required this.item,
  });

  @override
  State<_PendingResetDialog> createState() => _PendingResetDialogState();
}

class _PendingResetDialogState extends State<_PendingResetDialog> {
  bool _retroMode = false;
  late List<String> _remainingDates;

  @override
  void initState() {
    super.initState();
    _remainingDates = List<String>.from(widget.item.missingDates);
  }

  @override
  Widget build(BuildContext context) {
    final formattedDates = _remainingDates
        .map((d) => JalaliUtils.formatShort(d))
        .join('، ');

    final counts = ChelleEngine.countBitesInCycle(
      widget.item.cycle.id!,
      widget.controller.logs,
    );
    final specialRem = (ChelleCycle.maxSpecialBites - counts.special)
        .clamp(0, ChelleCycle.maxSpecialBites);
    final emergencyRem =
        (ChelleCycle.maxEmergencyBites - counts.emergency).clamp(0, 1);

    final pal = context.pal;
    return Dialog(
      backgroundColor: pal.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: pal.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.dangerSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.nights_stay_rounded,
                      color: AppColors.danger,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'وضعیت عادت ثبت نشده است',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          widget.item.habit.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.turquoise,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: pal.border),
                ),
                child: Text(
                  'ساعت ۱۲ شب گذشته و وضعیت عادت «${widget.item.habit.title}» برای تاریخ $formattedDates ثبت نشده است.\nآیا این عادت انجام نشده و می‌خواهید چله فقط برای همین عادت از روز اول ریست شود؟',
                  style: const TextStyle(fontSize: 13, height: 1.65),
                ),
              ),
              const SizedBox(height: 14),
              if (!_retroMode) ...[
                FilledButton.icon(
                  onPressed: () async {
                    await widget.controller.resetCycleAsBroken(
                      widget.item.cycle,
                      breakDateKey: widget.item.missingDates.first,
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.danger,
                  ),
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('بله، انجام نشده — ریست شود (شروع از روز ۱)'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _retroMode = true),
                  icon: const Icon(Icons.edit_calendar_rounded),
                  label: const Text('نه، انجام داده بودم (ثبت وضعیت)'),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () {
                    if (widget.item.cycle.id != null) {
                      widget.controller.snoozeResetPrompt(widget.item.cycle.id!);
                    }
                    Navigator.of(context).pop();
                  },
                  child: const Text('فعلاً بعداً یادآوری کن'),
                ),
              ] else ...[
                Text(
                  'ثبت وضعیت برای ${JalaliUtils.formatFull(_remainingDates.first)}:',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  toPersianDigits(
                    'سهمیه باقی‌مانده در این چله: $specialRem ویژه • $emergencyRem اضطراری',
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                _RetroBiteButton(
                  label: 'لقمه کوچک: ${widget.item.cycle.smallBite}',
                  color: AppColors.smallBite,
                  enabled: true,
                  onTap: () => _logMissingDate(BiteType.small),
                ),
                const SizedBox(height: 8),
                _RetroBiteButton(
                  label: 'لقمه ویژه (${toPersianDigits(specialRem)} باقی‌مانده): ${widget.item.cycle.specialBite}',
                  color: AppColors.specialBite,
                  enabled: specialRem > 0,
                  onTap: () => _logMissingDate(BiteType.special),
                ),
                const SizedBox(height: 8),
                _RetroBiteButton(
                  label: widget.item.cycle.hasEmergencyBite
                      ? 'لقمه اضطراری (${toPersianDigits(emergencyRem)} باقی‌مانده): ${widget.item.cycle.emergencyBite}'
                      : 'لقمه اضطراری: ندارد',
                  color: AppColors.emergencyBite,
                  enabled: widget.item.cycle.hasEmergencyBite && emergencyRem > 0,
                  onTap: () => _logMissingDate(BiteType.emergency),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() => _retroMode = false),
                  child: const Text('بازگشت'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _logMissingDate(BiteType type) async {
    final targetDate = _remainingDates.first;
    final res = await widget.controller.recordBite(
      cycle: widget.item.cycle,
      dateKey: targetDate,
      biteType: type,
    );
    if (!mounted) return;
    if (!res.ok) {
      if (res.error != null) {
        showAppToast(context, res.error!, isError: true);
      }
      return;
    }

    setState(() {
      _remainingDates.removeAt(0);
    });

    if (_remainingDates.isEmpty) {
      Navigator.of(context).pop();
    }
  }
}

class _RetroBiteButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _RetroBiteButton({
    required this.label,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: enabled
              ? color.withValues(alpha: 0.12)
              : pal.surfaceWarm.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: enabled ? color.withValues(alpha: 0.5) : pal.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: enabled ? color : pal.textMuted,
          ),
        ),
      ),
    );
  }
}

/// ۴. پنجره تبریک اتمام چله + انتخاب/ارتقای لقمه‌ها برای چله بعدی
Future<void> showNextChelleSetupDialog(
  BuildContext context,
  AppController controller,
  PendingNextChelleItem item,
) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _NextChelleSetupDialog(
      controller: controller,
      item: item,
    ),
  );
}

class _NextChelleSetupDialog extends StatefulWidget {
  final AppController controller;
  final PendingNextChelleItem item;

  const _NextChelleSetupDialog({
    required this.controller,
    required this.item,
  });

  @override
  State<_NextChelleSetupDialog> createState() => _NextChelleSetupDialogState();
}

class _NextChelleSetupDialogState extends State<_NextChelleSetupDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _smallCtrl;
  late final TextEditingController _specialCtrl;
  late final TextEditingController _emergencyCtrl;

  @override
  void initState() {
    super.initState();
    _smallCtrl = TextEditingController(text: widget.item.completedCycle.smallBite);
    _specialCtrl =
        TextEditingController(text: widget.item.completedCycle.specialBite);
    _emergencyCtrl =
        TextEditingController(text: widget.item.completedCycle.emergencyBite);
  }

  @override
  void dispose() {
    _smallCtrl.dispose();
    _specialCtrl.dispose();
    _emergencyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final nextCycleNum = widget.item.completedCycle.cycleNumber + 1;

    return Dialog(
      backgroundColor: pal.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: pal.gold, width: 1.4),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.turquoise, AppColors.lapis],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      color: AppColors.goldSoft,
                      size: 38,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      toPersianDigits(
                        'تبریک! چله ${widget.item.completedCycle.cycleNumber} کامل شد',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'عادت «${widget.item.habit.title}» با موفقیت به روز ۴۰ رسید.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.goldSoft,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                toPersianDigits('تنظیم لقمه‌های چله $nextCycleNum'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              const Text(
                'برای چله بعدی این عادت می‌توانید لقمه‌ها را ارتقا دهید یا با همین لقمه‌ها ادامه دهید:',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _smallCtrl,
                decoration: const InputDecoration(
                  labelText: 'لقمه کوچک چله بعدی',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'مقدار را بنویسید' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _specialCtrl,
                decoration: const InputDecoration(
                  labelText: 'لقمه ویژه چله بعدی (سقف ۷ بار)',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'مقدار را بنویسید' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emergencyCtrl,
                decoration: const InputDecoration(
                  labelText: 'لقمه اضطراری چله بعدی (سقف ۱ بار یا «ندارد»)',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  if (widget.item.habit.id != null) {
                    final emText = _emergencyCtrl.text.trim();
                    await widget.controller.startNewChelleForHabit(
                      habitId: widget.item.habit.id!,
                      smallBite: _smallCtrl.text.trim(),
                      specialBite: _specialCtrl.text.trim(),
                      emergencyBite: emText.isEmpty ? 'ندارد' : emText,
                    );
                  }
                  if (context.mounted) Navigator.of(context).pop();
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(toPersianDigits('شروع چله $nextCycleNum از امروز')),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  if (widget.item.habit.id != null) {
                    await widget.controller
                        .dismissNextChellePending(widget.item.habit.id!);
                  }
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: const Text('فعلاً توقف (بعداً از جدول الف شروع می‌کنم)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ۵. پنجره تحلیل نقاط ضعف و قوت در روز دهم، بیستم و سی‌ام چله
Future<void> showCycleAnalysisDialog(
  BuildContext context,
  AppController controller, {
  required Habit habit,
  required ChelleCycle cycle,
  required int milestoneDay,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _CycleAnalysisDialog(
      controller: controller,
      habit: habit,
      cycle: cycle,
      milestoneDay: milestoneDay,
    ),
  );
}

class _CycleAnalysisDialog extends StatefulWidget {
  final AppController controller;
  final Habit habit;
  final ChelleCycle cycle;
  final int milestoneDay;

  const _CycleAnalysisDialog({
    required this.controller,
    required this.habit,
    required this.cycle,
    required this.milestoneDay,
  });

  @override
  State<_CycleAnalysisDialog> createState() => _CycleAnalysisDialogState();
}

class _CycleAnalysisDialogState extends State<_CycleAnalysisDialog> {
  final _formKey = GlobalKey<FormState>();
  final _strengthsCtrl = TextEditingController();
  final _weaknessesCtrl = TextEditingController();
  late bool _earlySpecial;
  late bool _earlyEmergency;
  late bool _excessiveSpecial;
  late bool _excessiveEmergency;

  @override
  void initState() {
    super.initState();
    final flags = ChelleEngine.computeCycleWarningFlags(
      cycle: widget.cycle,
      logs: widget.controller.logs,
      todayKey: widget.controller.todayKey,
    );
    _earlySpecial = flags.earlySpecial;
    _earlyEmergency = flags.earlyEmergency;
    _excessiveSpecial = flags.excessiveSpecial;
    _excessiveEmergency = flags.excessiveEmergency;
  }

  @override
  void dispose() {
    _strengthsCtrl.dispose();
    _weaknessesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final counts = ChelleEngine.countBitesInCycle(
      widget.cycle.id!,
      widget.controller.logs,
    );
    final cycleNotes = widget.controller.logs
        .where((l) =>
            l.cycleId == widget.cycle.id &&
            (l.note ?? '').trim().isNotEmpty)
        .toList()
      ..sort((a, b) => b.dateKey.compareTo(a.dateKey));
    final milestoneFa = toPersianDigits(widget.milestoneDay);

    return Dialog(
      backgroundColor: pal.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: pal.turquoise, width: 1.4),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: pal.turquoiseSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.analytics_rounded,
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
                          'تحلیل روز $milestoneFaام چله',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          widget.habit.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: pal.turquoise,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: pal.border),
                ),
                child: Text(
                  toPersianDigits(
                    'عملکرد تا اینجا: ${counts.small} لقمه کوچک • ${counts.special} لقمه ویژه • ${counts.emergency} لقمه اضطراری',
                  ),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: pal.lapis,
                  ),
                ),
              ),
              if (cycleNotes.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: pal.goldSoft.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: pal.gold.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'یادداشت‌های ثبت‌شده در این چله:',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: pal.gold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...cycleNotes.take(4).map((l) => Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              '• ${JalaliUtils.formatShort(l.dateKey)}: ${l.note}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: pal.textPrimary,
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: pal.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'شاخص‌های هشدار دوره (جدول تحلیل‌ها):',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: pal.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _warningFlagChip(
                          pal: pal,
                          label: 'ویژه زود هنگام',
                          selected: _earlySpecial,
                          onSelected: (v) => setState(() => _earlySpecial = v),
                        ),
                        _warningFlagChip(
                          pal: pal,
                          label: 'اضطراری زود هنگام',
                          selected: _earlyEmergency,
                          onSelected: (v) =>
                              setState(() => _earlyEmergency = v),
                        ),
                        _warningFlagChip(
                          pal: pal,
                          label: 'ویژه بیش از حد',
                          selected: _excessiveSpecial,
                          onSelected: (v) =>
                              setState(() => _excessiveSpecial = v),
                        ),
                        _warningFlagChip(
                          pal: pal,
                          label: 'اضطراری بیش از حد',
                          selected: _excessiveEmergency,
                          onSelected: (v) =>
                              setState(() => _excessiveEmergency = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _strengthsCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'نقاط قوت من در این روزها',
                  hintText: 'چه عواملی باعث شد این عادت را خوب انجام دهم؟',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'نقاط قوت را بنویسید' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _weaknessesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'نقاط ضعف و موانع پیش‌آمده',
                  hintText: 'چه زمان‌هایی به لقمه ویژه یا سختی برخوردم و چطور بهبود دهم؟',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'نقاط ضعف را بنویسید' : null,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  await widget.controller.saveCycleAnalysis(
                    habitId: widget.habit.id!,
                    cycleId: widget.cycle.id!,
                    milestoneDay: widget.milestoneDay,
                    strengths: _strengthsCtrl.text.trim(),
                    weaknesses: _weaknessesCtrl.text.trim(),
                    earlySpecial: _earlySpecial,
                    earlyEmergency: _earlyEmergency,
                    excessiveSpecial: _excessiveSpecial,
                    excessiveEmergency: _excessiveEmergency,
                  );
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                  showAppToast(context, 'تحلیل روز $milestoneFaام ذخیره شد.');
                },
                icon: const Icon(Icons.check_rounded),
                label: const Text('ثبت تحلیل'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _warningFlagChip({
    required AppPalette pal,
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: pal.dangerSoft,
      checkmarkColor: AppColors.danger,
      labelStyle: TextStyle(
        fontSize: 11,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? AppColors.danger : pal.textSecondary,
      ),
      side: BorderSide(
        color: selected ? AppColors.danger : pal.border,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

/// ۶. پنجره جابجایی تاریخ شروع چله فعلی یک عادت پس از ایجاد
Future<void> showChangeCycleStartDateDialog(
  BuildContext context,
  AppController controller, {
  required Habit habit,
  required ChelleCycle cycle,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _ChangeCycleStartDateDialog(
      controller: controller,
      habit: habit,
      cycle: cycle,
    ),
  );
}

class _ChangeCycleStartDateDialog extends StatefulWidget {
  final AppController controller;
  final Habit habit;
  final ChelleCycle cycle;

  const _ChangeCycleStartDateDialog({
    required this.controller,
    required this.habit,
    required this.cycle,
  });

  @override
  State<_ChangeCycleStartDateDialog> createState() =>
      _ChangeCycleStartDateDialogState();
}

class _ChangeCycleStartDateDialogState
    extends State<_ChangeCycleStartDateDialog> {
  late String _selectedDateKey;
  int _step = 0;
  List<String> _dayKeys = [];
  final Map<String, BiteType> _dayLogs = {};

  @override
  void initState() {
    super.initState();
    _selectedDateKey = widget.cycle.startDate;
  }

  int get _specialUsedCount =>
      _dayLogs.values.where((b) => b == BiteType.special).length;

  int get _emergencyUsedCount =>
      _dayLogs.values.where((b) => b == BiteType.emergency).length;

  void _prepareStep2() {
    final todayKey = widget.controller.todayKey;
    final total =
        (JalaliUtils.daysBetween(_selectedDateKey, todayKey) + 1)
            .clamp(1, ChelleCycle.totalDays);
    final keys = List<String>.generate(
      total,
      (i) => JalaliUtils.addDays(_selectedDateKey, i),
    );
    final keySet = keys.toSet();
    final existingLogs = widget.controller.logs
        .where((l) => l.cycleId == widget.cycle.id && keySet.contains(l.dateKey))
        .toList();

    _dayKeys = keys;
    _dayLogs.clear();
    for (final l in existingLogs) {
      if (l.biteType != BiteType.missed) {
        _dayLogs[l.dateKey] = l.biteType;
      }
    }
    setState(() => _step = 1);
  }

  void _setDayBite(String dateKey, BiteType bite) {
    final prev = _dayLogs[dateKey];
    if (prev == bite) {
      setState(() => _dayLogs.remove(dateKey));
      return;
    }
    if (bite == BiteType.special) {
      final used = _dayLogs.entries
          .where((e) => e.key != dateKey && e.value == BiteType.special)
          .length;
      if (used >= ChelleCycle.maxSpecialBites) {
        showAppToast(
          context,
          'حداکثر ۷ لقمه ویژه در یک چله مجاز است.',
          isError: true,
        );
        return;
      }
    }
    if (bite == BiteType.emergency) {
      if (!widget.cycle.hasEmergencyBite) {
        showAppToast(
          context,
          'این عادت لقمه اضطراری ندارد.',
          isError: true,
        );
        return;
      }
      final used = _dayLogs.entries
          .where((e) => e.key != dateKey && e.value == BiteType.emergency)
          .length;
      if (used >= ChelleCycle.maxEmergencyBites) {
        showAppToast(
          context,
          'حداکثر ۱ لقمه اضطراری در یک چله مجاز است.',
          isError: true,
        );
        return;
      }
    }
    setState(() => _dayLogs[dateKey] = bite);
  }

  @override
  Widget build(BuildContext context) {
    final todayKey = widget.controller.todayKey;
    final minDateKey = JalaliUtils.addDays(todayKey, -(ChelleCycle.totalDays - 1));
    final newDayNum =
        (JalaliUtils.daysBetween(_selectedDateKey, todayKey) + 1)
            .clamp(1, ChelleCycle.totalDays);

    if (_step == 1) {
      final specialRem =
          (ChelleCycle.maxSpecialBites - _specialUsedCount).clamp(0, 7);
      final emergencyRem =
          (ChelleCycle.maxEmergencyBites - _emergencyUsedCount).clamp(0, 1);

      return AlertDialog(
        title: Text('وضعیت روزهای چله «${widget.habit.title}»'),
        content: SizedBox(
          width: double.maxFinite,
          height: 390,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      toPersianDigits(
                        'سهمیه باقی‌مانده: $specialRem ویژه • $emergencyRem اضطراری',
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lapis,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        for (final dKey in _dayKeys) {
                          if (dKey == todayKey) continue;
                          _dayLogs.putIfAbsent(dKey, () => BiteType.small);
                        }
                      });
                    },
                    icon: const Icon(Icons.done_all_rounded, size: 17),
                    label: const Text(
                      'بقیه روزهای قبل کوچک',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const Text(
                'وضعیت انجام عادت را برای روزهای چله جدید مشخص کنید (ثبت امروز اختیاری است):',
                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _dayKeys.length,
                  itemBuilder: (context, i) {
                    final dKey = _dayKeys[i];
                    final isToday = dKey == todayKey;
                    final current = _dayLogs[dKey];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isToday ? AppColors.turquoise : AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            toPersianDigits(
                              'روز ${i + 1} • ${JalaliUtils.formatFull(dKey)}${isToday ? ' (امروز)' : ''}',
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isToday
                                  ? AppColors.turquoise
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _StartDateBiteChip(
                                label: 'کوچک',
                                color: AppColors.smallBite,
                                selected: current == BiteType.small,
                                onTap: () => _setDayBite(dKey, BiteType.small),
                              ),
                              const SizedBox(width: 6),
                              _StartDateBiteChip(
                                label: 'ویژه',
                                color: AppColors.specialBite,
                                selected: current == BiteType.special,
                                onTap: () => _setDayBite(dKey, BiteType.special),
                              ),
                              const SizedBox(width: 6),
                              _StartDateBiteChip(
                                label: widget.cycle.hasEmergencyBite
                                    ? 'اضطراری'
                                    : 'ندارد',
                                color: AppColors.emergencyBite,
                                enabled: widget.cycle.hasEmergencyBite,
                                selected: current == BiteType.emergency,
                                onTap: () =>
                                    _setDayBite(dKey, BiteType.emergency),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _step = 0),
            child: const Text('بازگشت'),
          ),
          FilledButton(
            onPressed: () async {
              final res = await widget.controller.changeActiveCycleStartDate(
                cycle: widget.cycle,
                newStartDateKey: _selectedDateKey,
                dayLogs: _dayLogs,
              );
              if (!context.mounted) return;
              Navigator.pop(context);
              if (res.ok) {
                showAppToast(
                  context,
                  'تاریخ شروع و وضعیت روزهای چله با موفقیت ذخیره شد.',
                );
                if (res.completedCycle != null) {
                  await showNextChelleSetupDialog(
                    context,
                    widget.controller,
                    PendingNextChelleItem(
                      habit: widget.habit,
                      completedCycle: res.completedCycle!,
                    ),
                  );
                }
              }
            },
            child: const Text('ذخیره تغییرات'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: Text('تغییر تاریخ شروع چله «${widget.habit.title}»'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تاریخ شروع فعلی: ${JalaliUtils.formatFull(widget.cycle.startDate)}',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                final picked = await showJalaliDatePickerDialog(
                  context,
                  initialDateKey: _selectedDateKey.compareTo(minDateKey) < 0
                      ? minDateKey
                      : _selectedDateKey,
                  minDateKey: minDateKey,
                  maxDateKey: todayKey,
                );
                if (picked != null) {
                  setState(() => _selectedDateKey = picked);
                }
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.turquoiseSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.turquoise),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.date_range_rounded,
                      color: AppColors.turquoise,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        JalaliUtils.formatFull(_selectedDateKey),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Text(
                      'انتخاب',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.turquoise,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              toPersianDigits('با این تاریخ، امروز روز $newDayNum از ۴۰ خواهد بود.'),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.lapis,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'در مرحله بعد می‌توانید وضعیت انجام عادت را برای روزهای این چله وارد یا ویرایش کنید.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: _prepareStep2,
          child: const Text('مرحله بعد: وضعیت روزها'),
        ),
      ],
    );
  }
}

class _StartDateBiteChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _StartDateBiteChip({
    required this.label,
    required this.color,
    required this.selected,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? color
                : enabled
                    ? color.withValues(alpha: 0.1)
                    : pal.surfaceWarm.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: enabled ? color : pal.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected
                  ? Colors.white
                  : enabled
                      ? color
                      : pal.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
