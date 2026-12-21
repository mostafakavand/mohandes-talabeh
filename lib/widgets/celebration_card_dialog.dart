import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import 'app_toast.dart';

/// نمایش کارنامه افتخار چله ۴۰ روزه با قابلیت ذخیره و اشتراک‌گذاری تصویر PNG
Future<void> showCycleCertificateDialog(
  BuildContext context, {
  required Habit habit,
  required ChelleCycle cycle,
  required int smallCount,
  required int specialCount,
  required int emergencyCount,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _CycleCertificateDialog(
      habit: habit,
      cycle: cycle,
      smallCount: smallCount,
      specialCount: specialCount,
      emergencyCount: emergencyCount,
    ),
  );
}

class _CycleCertificateDialog extends StatefulWidget {
  final Habit habit;
  final ChelleCycle cycle;
  final int smallCount;
  final int specialCount;
  final int emergencyCount;

  const _CycleCertificateDialog({
    required this.habit,
    required this.cycle,
    required this.smallCount,
    required this.specialCount,
    required this.emergencyCount,
  });

  @override
  State<_CycleCertificateDialog> createState() =>
      _CycleCertificateDialogState();
}

class _CycleCertificateDialogState extends State<_CycleCertificateDialog> {
  final GlobalKey _cardKey = GlobalKey();
  bool _exporting = false;

  Future<void> _exportAndSharePng() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final boundary = _cardKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final dir = await getTemporaryDirectory();
      final path = p.join(
        dir.path,
        'chelle_${widget.cycle.id ?? 0}_certificate.png',
      );
      final file = File(path);
      await file.writeAsBytes(byteData.buffer.asUint8List());

      await Share.shareXFiles(
        [XFile(path, mimeType: 'image/png')],
        subject: 'کارنامه چله موفق عادت ${widget.habit.title}',
        text: 'تکمیل چله ۴۰ روزه عادت «${widget.habit.title}» در اپلیکیشن مهندس طلبه',
      );
    } catch (e) {
      if (mounted) {
        showAppToast(context, 'خطا در ساخت تصویر کارنامه: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final endDisplay = widget.cycle.endDate != null
        ? JalaliUtils.formatShort(widget.cycle.endDate!)
        : '';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            key: _cardKey,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.turquoise, AppColors.lapis],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: AppColors.goldSoft.withValues(alpha: 0.7),
                  width: 1.5,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: CustomPaint(
                  painter: const ShamsehPatternPainter(
                    color: Color(0x22FFFFFF),
                    strokeWidth: 1.3,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.workspace_premium_rounded,
                              color: AppColors.goldSoft,
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              toPersianDigits(
                                'کارنامه افتخار چله ${widget.cycle.cycleNumber}',
                              ),
                              style: const TextStyle(
                                color: AppColors.goldSoft,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          widget.habit.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${JalaliUtils.formatShort(widget.cycle.startDate)} تا $endDisplay',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const PersianOrnamentDivider(color: AppColors.goldSoft),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _CertStatPill(
                              label: 'لقمه کوچک',
                              value: toPersianDigits(widget.smallCount),
                              color: const Color(0xFF7AE2DE),
                            ),
                            _CertStatPill(
                              label: 'لقمه ویژه',
                              value: toPersianDigits(widget.specialCount),
                              color: const Color(0xFFFFD384),
                            ),
                            _CertStatPill(
                              label: 'اضطراری',
                              value: toPersianDigits(widget.emergencyCount),
                              color: const Color(0xFFDAB6FC),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            '۴۰ روز پیوسته و استوار • اپلیکیشن مهندس طلبه',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _exporting ? null : _exportAndSharePng,
                  icon: _exporting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.share_rounded, size: 18),
                  label: Text(
                    _exporting ? 'در حال آماده‌سازی...' : 'ذخیره / ارسال تصویر',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.tonal(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('بستن'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CertStatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CertStatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
