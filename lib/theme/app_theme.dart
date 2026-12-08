import 'dart:math' as math;
import 'package:flutter/material.dart';

/// پالت رنگی ایرانی-اسلامی مدرن (فیروزه‌ای نیشابوری، لاجوردی، طلایی ملایم و کرم کاغذی)
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFFBF8F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFF5EFE3);
  static const Color border = Color(0xFFE7DEC9);

  // فیروزه ایرانی (رنگ اصلی)
  static const Color turquoise = Color(0xFF0D7377);
  static const Color turquoiseLight = Color(0xFF14919B);
  static const Color turquoiseSoft = Color(0xFFE5F4F4);

  // لاجوردی ایرانی (مکمل اصیل)
  static const Color lapis = Color(0xFF1B365D);
  static const Color lapisSoft = Color(0xFFE9EEF5);

  // طلایی تذهیب ملایم
  static const Color gold = Color(0xFFC8963E);
  static const Color goldSoft = Color(0xFFF9F1DF);

  // رنگ‌های وضعیت و لقمه‌ها
  static const Color smallBite = Color(0xFF0E7C7B);
  static const Color smallBiteSoft = Color(0xFFE4F4F3);

  static const Color specialBite = Color(0xFFD48C2A);
  static const Color specialBiteSoft = Color(0xFFFCF2E1);

  static const Color emergencyBite = Color(0xFF7B4B94);
  static const Color emergencyBiteSoft = Color(0xFFF3ECF7);

  static const Color danger = Color(0xFFB84A4A);
  static const Color dangerSoft = Color(0xFFFAECEC);

  static const Color textPrimary = Color(0xFF1E242B);
  static const Color textSecondary = Color(0xFF5F6B76);
  static const Color textMuted = Color(0xFF949CA4);
}

String toPersianDigits(Object input) {
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  var text = input.toString();
  for (var i = 0; i < en.length; i++) {
    text = text.replaceAll(en[i], fa[i]);
  }
  return text;
}

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    const baseTextStyle = TextStyle(
      fontFamily: 'Vazirmatn',
      color: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.turquoise,
        onPrimary: Colors.white,
        secondary: AppColors.gold,
        onSecondary: Colors.white,
        tertiary: AppColors.lapis,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.danger,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
        labelMedium: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceWarm.withValues(alpha: 0.55),
        hintStyle: baseTextStyle.copyWith(
          color: AppColors.textMuted,
          fontSize: 13,
        ),
        labelStyle: baseTextStyle.copyWith(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.turquoise, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.turquoise,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.turquoise,
          side: const BorderSide(color: AppColors.turquoise, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.lapis,
        contentTextStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 13,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

/// نقاش شمسه هشت‌پر ایرانی برای پس‌زمینه ظریف کارت‌ها و هدر
class ShamsehPatternPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const ShamsehPatternPainter({
    this.color = const Color(0x14FFFFFF),
    this.strokeWidth = 1.2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final center = Offset(size.width * 0.16, size.height * 0.5);
    final radii = [size.height * 0.34, size.height * 0.56, size.height * 0.78];

    for (final r in radii) {
      _drawEightPointStar(canvas, center, r, paint);
      canvas.drawCircle(center, r * 0.72, paint);
    }

    final rightCenter = Offset(size.width * 0.92, size.height * 0.18);
    _drawEightPointStar(canvas, rightCenter, size.height * 0.28, paint);
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    for (var rot = 0; rot < 2; rot++) {
      final path = Path();
      final angleOffset = rot * (math.pi / 4);
      for (var i = 0; i < 4; i++) {
        final angle = angleOffset + i * (math.pi / 2);
        final pt = Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ShamsehPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// لوگوی هندسی اختصاصی «چله» (شمسه هشت‌پر و هلال ماه)
class ChelleLogoMark extends StatelessWidget {
  final double size;

  const ChelleLogoMark({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.turquoise, AppColors.lapis],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: AppColors.turquoise.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CustomPaint(
        painter: const _LogoMarkPainter(),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final starR = size.width * 0.34;
    final strokeW = (size.width * 0.042).clamp(1.3, 3.0);

    void drawSquare(double angleRad, Color color) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW;
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = angleRad + i * (math.pi / 2);
        final pt = Offset(
          center.dx + starR * math.cos(a),
          center.dy + starR * math.sin(a),
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }

    drawSquare(math.pi / 4, AppColors.background);
    drawSquare(0, const Color(0xFFE2B25C));

    final innerR = starR * 0.46;
    canvas.drawCircle(
      center,
      innerR,
      Paint()..color = AppColors.turquoiseLight,
    );
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..color = const Color(0xFFE2B25C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW * 0.65,
    );

    final moonR = innerR * 0.6;
    canvas.drawCircle(center, moonR, Paint()..color = AppColors.background);
    canvas.drawCircle(
      Offset(center.dx + moonR * 0.36, center.dy - moonR * 0.14),
      moonR * 0.8,
      Paint()..color = AppColors.turquoiseLight,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// جداکننده ظریف گره‌چینی برای زیرعنوان‌ها
class PersianOrnamentDivider extends StatelessWidget {
  final Color color;

  const PersianOrnamentDivider({
    super.key,
    this.color = AppColors.gold,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.0),
                  color.withValues(alpha: 0.45),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.45),
                  color.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
