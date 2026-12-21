import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';

/// همگام‌سازی خلاصه پیشرفت امروز با ویجت صفحه اصلی اندروید
class WidgetSyncService {
  WidgetSyncService._();
  static final WidgetSyncService instance = WidgetSyncService._();

  static const MethodChannel _channel = MethodChannel('ir.chelle.app/widget');

  Future<void> updateTodayWidget({
    required String todayKey,
    required List<({Habit habit, ChelleCycle cycle, HabitLog? log})> entries,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;

    final total = entries.length;
    final completed =
        entries.where((e) => e.log?.biteType.isCompleted ?? false).length;
    final percent = total == 0 ? 0 : ((completed / total) * 100).round();

    final dateLabel = JalaliUtils.formatShort(todayKey);
    final countText = total == 0
        ? 'بدون عادت فعال'
        : toPersianDigits('$completed از $total ثبت شد');

    final summaryLines = total == 0
        ? 'برای شروع چله، از جدول الف یک عادت انتخاب کنید.'
        : entries.take(3).map((e) {
            final done = e.log?.biteType.isCompleted ?? false;
            final mark = done ? '✓' : '○';
            final biteTag = done ? ' (${e.log!.biteType.shortLabel})' : '';
            return '$mark ${e.habit.title}$biteTag';
          }).join('   •   ');

    try {
      await _channel.invokeMethod('updateWidget', {
        'dateLabel': dateLabel,
        'countText': countText,
        'progressPercent': percent,
        'summaryLines': summaryLines,
      });
    } on MissingPluginException {
      // محیط تست یا دسکتاپ
    } catch (e) {
      debugPrint('Widget sync skipped: $e');
    }
  }
}
