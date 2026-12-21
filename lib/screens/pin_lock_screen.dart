import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_toast.dart';

/// صفحه قفل تمام‌صفحه هنگام فعال بودن پین امنیتی ۴ رقمی
class PinLockScreen extends StatefulWidget {
  final AppController controller;
  final VoidCallback onUnlocked;

  const PinLockScreen({
    super.key,
    required this.controller,
    required this.onUnlocked,
  });

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _entered = '';
  bool _hasError = false;

  void _onDigitTap(String digit) {
    if (_entered.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() {
      _hasError = false;
      _entered += digit;
    });

    if (_entered.length == 4) {
      if (widget.controller.verifyPin(_entered)) {
        HapticFeedback.mediumImpact();
        widget.onUnlocked();
      } else {
        HapticFeedback.heavyImpact();
        Future<void>.delayed(const Duration(milliseconds: 220), () {
          if (!mounted) return;
          setState(() {
            _hasError = true;
            _entered = '';
          });
        });
      }
    }
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _hasError = false;
      _entered = _entered.substring(0, _entered.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Scaffold(
      backgroundColor: pal.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ChelleLogoMark(size: 62),
              const SizedBox(height: 16),
              Text(
                'مهندس طلبه',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                _hasError
                    ? 'رمز واردشده نادرست است؛ دوباره تلاش کنید'
                    : 'برای ورود رمز ۴ رقمی خود را وارد کنید',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _hasError ? AppColors.danger : pal.textSecondary,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _entered.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 18,
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled
                          ? (_hasError ? AppColors.danger : pal.turquoise)
                          : Colors.transparent,
                      border: Border.all(
                        color: _hasError
                            ? AppColors.danger
                            : (filled ? pal.turquoise : pal.border),
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 36),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    _PinKeypadRow(
                      digits: const ['1', '2', '3'],
                      onDigit: _onDigitTap,
                    ),
                    const SizedBox(height: 14),
                    _PinKeypadRow(
                      digits: const ['4', '5', '6'],
                      onDigit: _onDigitTap,
                    ),
                    const SizedBox(height: 14),
                    _PinKeypadRow(
                      digits: const ['7', '8', '9'],
                      onDigit: _onDigitTap,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(width: 74, height: 64),
                        const SizedBox(width: 18),
                        _PinKeyButton(
                          label: toPersianDigits('0'),
                          onTap: () => _onDigitTap('0'),
                        ),
                        const SizedBox(width: 18),
                        SizedBox(
                          width: 74,
                          height: 64,
                          child: IconButton(
                            onPressed: _onBackspace,
                            icon: Icon(
                              Icons.backspace_outlined,
                              color: pal.textSecondary,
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
      ),
    );
  }
}

class _PinKeypadRow extends StatelessWidget {
  final List<String> digits;
  final ValueChanged<String> onDigit;

  const _PinKeypadRow({required this.digits, required this.onDigit});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _PinKeyButton(
          label: toPersianDigits(digits[0]),
          onTap: () => onDigit(digits[0]),
        ),
        const SizedBox(width: 18),
        _PinKeyButton(
          label: toPersianDigits(digits[1]),
          onTap: () => onDigit(digits[1]),
        ),
        const SizedBox(width: 18),
        _PinKeyButton(
          label: toPersianDigits(digits[2]),
          onTap: () => onDigit(digits[2]),
        ),
      ],
    );
  }
}

class _PinKeyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PinKeyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Material(
      color: pal.surface,
      shape: CircleBorder(side: BorderSide(color: pal.border)),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 74,
          height: 64,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: pal.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// پنجره تنظیم یا غیرفعال‌سازی رمز ۴ رقمی از داخل تنظیمات
Future<void> showConfigurePinDialog(
  BuildContext context,
  AppController controller,
) async {
  final pinCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  final alreadyEnabled = controller.isPinEnabled;

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(alreadyEnabled ? 'مدیریت قفل برنامه' : 'تنظیم رمز ۴ رقمی'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            alreadyEnabled
                ? 'می‌توانید رمز ۴ رقمی جدید تعیین کنید یا قفل برنامه را بردارید.'
                : 'برای محافظت از جدول الف، یادداشت‌ها و تحلیل‌ها یک رمز ۴ رقمی عددی وارد کنید.',
            style: const TextStyle(fontSize: 12.5, height: 1.55),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: pinCtrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'رمز ۴ رقمی جدید',
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: confirmCtrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'تکرار رمز ۴ رقمی',
              counterText: '',
            ),
          ),
        ],
      ),
      actions: [
        if (alreadyEnabled)
          TextButton(
            onPressed: () async {
              await controller.setAppPin(null);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                showAppToast(ctx, 'قفل برنامه غیرفعال شد.');
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('حذف رمز'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: () async {
            final p1 = pinCtrl.text.trim();
            final p2 = confirmCtrl.text.trim();
            if (p1.length != 4) {
              showAppToast(ctx, 'رمز باید دقیقاً ۴ رقم عددی باشد.', isError: true);
              return;
            }
            if (p1 != p2) {
              showAppToast(ctx, 'رمز و تکرار آن یکسان نیستند.', isError: true);
              return;
            }
            await controller.setAppPin(p1);
            if (ctx.mounted) {
              Navigator.pop(ctx);
              showAppToast(ctx, 'قفل امنیتی ۴ رقمی فعال شد.');
            }
          },
          child: const Text('ذخیره رمز'),
        ),
      ],
    ),
  );
  pinCtrl.dispose();
  confirmCtrl.dispose();
}
