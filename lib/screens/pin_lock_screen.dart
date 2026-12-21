import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_toast.dart';

/// صفحه قفل تمام‌صفحه هنگام فعال بودن پین امنیتی ۴ رقمی (همراه با بازیابی رمز)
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

  Future<void> _openForgotPinDialog() async {
    final s = widget.controller.settings;
    final answerCtrl = TextEditingController();
    final newPinCtrl = TextEditingController();
    final confirmPinCtrl = TextEditingController();
    var verified = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final pal = ctx.pal;
          return AlertDialog(
            title: const Text('بازیابی رمز ورود'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!s.hasRecoveryQuestion)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: pal.goldSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: pal.gold),
                      ),
                      child: Text(
                        'برای این رمز سؤال امنیتی ثبت نشده است.\nاگر رمز را به یاد نمی‌آورید، برای حفظ امنیت داده‌ها باید از تنظیمات گوشی اطلاعات برنامه (Clear Data) را پاک کرده و سپس فایل بکاپ JSON خود را دوباره بازیابی کنید.',
                        style: TextStyle(
                          fontSize: 12.2,
                          height: 1.6,
                          color: pal.textPrimary,
                        ),
                      ),
                    )
                  else if (!verified) ...[
                    Text(
                      'به سؤال امنیتی که هنگام ساخت رمز تعیین کردید پاسخ دهید:',
                      style: TextStyle(
                        fontSize: 12,
                        color: pal.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: pal.turquoiseSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        s.recoveryQuestion!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: pal.turquoise,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: answerCtrl,
                      decoration: const InputDecoration(
                        labelText: 'پاسخ امنیتی شما',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'در صورت فراموشی پاسخ امنیتی نیز فقط با پاک‌کردن داده برنامه در تنظیمات گوشی و بازگردانی فایل بکاپ JSON امکان دسترسی مجدد وجود دارد.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.5,
                        color: pal.textMuted,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'هویت شما تأیید شد! می‌توانید رمز جدید بگذارید یا قفل را غیرفعال کنید:',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: pal.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: newPinCtrl,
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
                      controller: confirmPinCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      obscureText: true,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'تکرار رمز جدید',
                        counterText: '',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('بستن'),
              ),
              if (s.hasRecoveryQuestion && !verified)
                FilledButton(
                  onPressed: () {
                    if (widget.controller.verifyRecoveryAnswer(answerCtrl.text)) {
                      setS(() => verified = true);
                    } else {
                      showAppToast(
                        ctx,
                        'پاسخ واردشده صحیح نیست.',
                        isError: true,
                      );
                    }
                  },
                  child: const Text('تأیید پاسخ'),
                ),
              if (verified) ...[
                TextButton(
                  onPressed: () async {
                    await widget.controller.setAppPin(null);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      showAppToast(context, 'قفل برنامه برداشته شد.');
                      widget.onUnlocked();
                    }
                  },
                  style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                  child: const Text('حذف قفل'),
                ),
                FilledButton(
                  onPressed: () async {
                    final p1 = newPinCtrl.text.trim();
                    final p2 = confirmPinCtrl.text.trim();
                    if (p1.length != 4 || p1 != p2) {
                      showAppToast(
                        ctx,
                        'رمز جدید باید ۴ رقمی و یکسان با تکرار باشد.',
                        isError: true,
                      );
                      return;
                    }
                    await widget.controller.setAppPin(
                      p1,
                      recoveryQuestion: s.recoveryQuestion,
                      recoveryAnswer: s.recoveryAnswer,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      showAppToast(context, 'رمز جدید ثبت شد و برنامه باز شد.');
                      widget.onUnlocked();
                    }
                  },
                  child: const Text('ثبت رمز جدید و ورود'),
                ),
              ],
            ],
          );
        },
      ),
    );

    answerCtrl.dispose();
    newPinCtrl.dispose();
    confirmPinCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Scaffold(
      backgroundColor: pal.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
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
              const SizedBox(height: 26),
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
              const SizedBox(height: 32),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    _PinKeypadRow(
                      digits: const ['1', '2', '3'],
                      onDigit: _onDigitTap,
                    ),
                    const SizedBox(height: 12),
                    _PinKeypadRow(
                      digits: const ['4', '5', '6'],
                      onDigit: _onDigitTap,
                    ),
                    const SizedBox(height: 12),
                    _PinKeypadRow(
                      digits: const ['7', '8', '9'],
                      onDigit: _onDigitTap,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(width: 74, height: 62),
                        const SizedBox(width: 18),
                        _PinKeyButton(
                          label: toPersianDigits('0'),
                          onTap: () => _onDigitTap('0'),
                        ),
                        const SizedBox(width: 18),
                        SizedBox(
                          width: 74,
                          height: 62,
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
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _openForgotPinDialog,
                icon: const Icon(Icons.help_outline_rounded, size: 17),
                label: const Text(
                  'فراموشی رمز ورود؟',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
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
          height: 62,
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

/// پنجره تنظیم یا غیرفعال‌سازی رمز ۴ رقمی و سؤال امنیتی بازیابی از داخل تنظیمات
Future<void> showConfigurePinDialog(
  BuildContext context,
  AppController controller,
) async {
  const presetQuestions = [
    'نام شهر محل تولد شما چیست؟',
    'نام اولین مدرسه شما چه بود؟',
    'نام معلم یا استاد محبوب شما؟',
    'نام اولین عادت مهمی که انتخاب کردید؟',
    'سؤال دلخواه...',
  ];

  final existingQ = controller.settings.recoveryQuestion;
  var selectedPreset = (existingQ != null && presetQuestions.contains(existingQ))
      ? existingQ
      : presetQuestions.first;
  if (existingQ != null && !presetQuestions.contains(existingQ)) {
    selectedPreset = 'سؤال دلخواه...';
  }

  final customQCtrl = TextEditingController(
    text: selectedPreset == 'سؤال دلخواه...' ? (existingQ ?? '') : '',
  );
  final answerCtrl = TextEditingController();
  final pinCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  final alreadyEnabled = controller.isPinEnabled;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        final pal = ctx.pal;
        return AlertDialog(
          title: Text(alreadyEnabled ? 'مدیریت قفل و بازیابی' : 'تنظیم رمز ۴ رقمی'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  alreadyEnabled
                      ? 'می‌توانید رمز ۴ رقمی جدید و سؤال بازیابی تعیین کنید یا قفل را بردارید.'
                      : 'یک رمز ۴ رقمی و یک سؤال امنیتی تعیین کنید تا در صورت فراموشی رمز بتوانید قفل را بازیابی کنید.',
                  style: TextStyle(
                    fontSize: 12.2,
                    height: 1.55,
                    color: pal.textSecondary,
                  ),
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
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedPreset,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'سؤال امنیتی بازیابی در زمان فراموشی',
                  ),
                  items: presetQuestions
                      .map((q) => DropdownMenuItem(
                            value: q,
                            child: Text(q, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => selectedPreset = v);
                  },
                ),
                if (selectedPreset == 'سؤال دلخواه...') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: customQCtrl,
                    decoration: const InputDecoration(
                      labelText: 'متن سؤال دلخواه شما',
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: answerCtrl,
                  decoration: const InputDecoration(
                    labelText: 'پاسخ سؤال امنیتی',
                    hintText: 'پاسخی کوتاه که همیشه به یاد دارید',
                  ),
                ),
              ],
            ),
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
                final q = selectedPreset == 'سؤال دلخواه...'
                    ? customQCtrl.text.trim()
                    : selectedPreset;
                final ans = answerCtrl.text.trim();

                if (p1.length != 4) {
                  showAppToast(
                    ctx,
                    'رمز باید دقیقاً ۴ رقم عددی باشد.',
                    isError: true,
                  );
                  return;
                }
                if (p1 != p2) {
                  showAppToast(
                    ctx,
                    'رمز و تکرار آن یکسان نیستند.',
                    isError: true,
                  );
                  return;
                }
                if (q.isEmpty || ans.isEmpty) {
                  showAppToast(
                    ctx,
                    'سؤال و پاسخ امنیتی را برای بازیابی در زمان فراموشی وارد کنید.',
                    isError: true,
                  );
                  return;
                }
                await controller.setAppPin(
                  p1,
                  recoveryQuestion: q,
                  recoveryAnswer: ans,
                );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  showAppToast(
                    ctx,
                    'قفل امنیتی ۴ رقمی همراه با سؤال بازیابی ذخیره شد.',
                  );
                }
              },
              child: const Text('ذخیره رمز'),
            ),
          ],
        );
      },
    ),
  );
  customQCtrl.dispose();
  answerCtrl.dispose();
  pinCtrl.dispose();
  confirmCtrl.dispose();
}
