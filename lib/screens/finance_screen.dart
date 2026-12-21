import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/extended_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../widgets/app_toast.dart';
import '../widgets/jalali_date_picker.dart';
import '../widgets/motion.dart';

class FinanceScreen extends StatefulWidget {
  final AppController controller;

  const FinanceScreen({super.key, required this.controller});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  FinanceDecision? _filterDecision;

  String _formatToman(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final revIdx = s.length - 1 - i;
      buf.write(s[i]);
      if (revIdx > 0 && revIdx % 3 == 0) {
        buf.write('،');
      }
    }
    return toPersianDigits('${buf.toString()} تومان');
  }

  int _parseAmountDigits(String raw) {
    const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var out = raw.trim();
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i');
    }
    out = out.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(out) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final pal = context.pal;
        final items = widget.controller.financeExpenses;

        var totalKeep = 0;
        var totalChange = 0;
        var totalDelete = 0;
        for (final item in items) {
          switch (item.decision) {
            case FinanceDecision.keep:
              totalKeep += item.amountToman;
            case FinanceDecision.change:
              totalChange += item.amountToman;
            case FinanceDecision.delete:
              totalDelete += item.amountToman;
          }
        }
        final grandTotal = totalKeep + totalChange + totalDelete;
        final optimizableTotal = totalChange + totalDelete;

        final filtered = _filterDecision == null
            ? items
            : items.where((i) => i.decision == _filterDecision).toList();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: pal.background,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'جدول مدیریت مالی',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            actions: [
              IconButton(
                tooltip: 'ثبت هزینه جدید',
                onPressed: () => _openExpenseSheet(context),
                icon: Icon(
                  Icons.add_circle_outline_rounded,
                  color: pal.turquoise,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openExpenseSheet(context),
            backgroundColor: AppColors.lapis,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.account_balance_wallet_rounded),
            label: const Text(
              'ثبت هزینه جدید',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              // بنر معرفی و جمع مالی
              StaggeredEntrance(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.lapis, Color(0xFF1F5D63)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.savings_rounded,
                            color: AppColors.goldSoft,
                            size: 24,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'مدیریت مخارج و تصمیم‌گیری (جلسه ۲۶۲)',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'هر خرج را بنویسید و تصمیم بگیرید کدام هزینه «تثبیت» بماند، کدام «تغییر» یابد و کدام به کلی «حذف» شود.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _FinanceHeroBox(
                              label: 'جمع کل مخارج',
                              value: _formatToman(grandTotal),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _FinanceHeroBox(
                              label: 'ظرفیت اصلاح (حذف + تغییر)',
                              value: _formatToman(optimizableTotal),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // نوار نسبت‌های مالی
              if (grandTotal > 0) ...[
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
                      Text(
                        'سهم تصمیم‌های مالی',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          height: 10,
                          child: Row(
                            children: [
                              if (totalKeep > 0)
                                Expanded(
                                  flex: totalKeep,
                                  child: Container(color: AppColors.smallBite),
                                ),
                              if (totalChange > 0)
                                Expanded(
                                  flex: totalChange,
                                  child: Container(color: AppColors.specialBite),
                                ),
                              if (totalDelete > 0)
                                Expanded(
                                  flex: totalDelete,
                                  child: Container(color: AppColors.danger),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          _LegendAmount(
                            label: 'تثبیت',
                            value: _formatToman(totalKeep),
                            color: AppColors.smallBite,
                          ),
                          _LegendAmount(
                            label: 'تغییر',
                            value: _formatToman(totalChange),
                            color: AppColors.specialBite,
                          ),
                          _LegendAmount(
                            label: 'حذف',
                            value: _formatToman(totalDelete),
                            color: AppColors.danger,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // فیلتر تصمیم‌ها
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(toPersianDigits('همه (${items.length})')),
                        selected: _filterDecision == null,
                        onSelected: (_) =>
                            setState(() => _filterDecision = null),
                        selectedColor: pal.turquoiseSoft,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: _filterDecision == null
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _filterDecision == null
                              ? pal.turquoise
                              : pal.textSecondary,
                        ),
                      ),
                    ),
                    ...FinanceDecision.values.map((d) {
                      final count = items.where((x) => x.decision == d).length;
                      final selected = _filterDecision == d;
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(toPersianDigits('${d.label} ($count)')),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _filterDecision = d),
                          selectedColor: d.color.withValues(alpha: 0.18),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? d.color : pal.textSecondary,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (filtered.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: pal.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: pal.border),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_rounded,
                        size: 46,
                        color: pal.lapis.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        items.isEmpty
                            ? 'هنوز مخارجی ثبت نشده است'
                            : 'موردی با این فیلتر یافت نشد',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        items.isEmpty
                            ? 'مخارج روزانه یا ماهانه خود را ثبت کنید تا سهم تثبیت، تغییر و حذف را تحلیل کنید.'
                            : 'فیلتر دیگری را انتخاب کنید.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: pal.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...List.generate(filtered.length, (idx) {
                  final item = filtered[idx];
                  return StaggeredEntrance(
                    index: idx + 1,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: pal.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: item.decision.color.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: pal.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      JalaliUtils.formatShort(item.dateKey),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: pal.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _formatToman(item.amountToman),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: item.decision.color,
                                ),
                              ),
                            ],
                          ),
                          if (item.note.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              item.note,
                              style: TextStyle(
                                fontSize: 12,
                                color: pal.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              ...FinanceDecision.values.map((dec) {
                                final isCurrent = item.decision == dec;
                                return Padding(
                                  padding: const EdgeInsetsDirectional.only(end: 6),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: isCurrent
                                        ? null
                                        : () async {
                                            HapticFeedback.selectionClick();
                                            await widget.controller
                                                .saveFinanceExpense(
                                              item.copyWith(decision: dec),
                                            );
                                          },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isCurrent
                                            ? dec.color.withValues(alpha: 0.16)
                                            : pal.surfaceWarm,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isCurrent ? dec.color : pal.border,
                                        ),
                                      ),
                                      child: Text(
                                        dec.label,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: isCurrent
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                          color: isCurrent
                                              ? dec.color
                                              : pal.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              const Spacer(),
                              IconButton(
                                tooltip: 'ویرایش',
                                onPressed: () =>
                                    _openExpenseSheet(context, existing: item),
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: pal.lapis,
                                ),
                              ),
                              IconButton(
                                tooltip: 'حذف',
                                onPressed: () => _confirmDelete(item),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 19,
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(FinanceExpenseItem item) async {
    if (item.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف هزینه'),
        content: Text('مورد «${item.title}» حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.deleteFinanceExpense(item.id!);
      if (mounted) showAppToast(context, 'مورد حذف شد.');
    }
  }

  Future<void> _openExpenseSheet(
    BuildContext context, {
    FinanceExpenseItem? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final amountCtrl = TextEditingController(
      text: existing != null ? '${existing.amountToman}' : '',
    );
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    var dateKey = existing?.dateKey ?? widget.controller.todayKey;
    var decision = existing?.decision ?? FinanceDecision.keep;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final pal = ctx.pal;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                color: pal.background,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: pal.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        existing == null ? 'ثبت مخارج جدید' : 'ویرایش هزینه',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'عنوان مخارج',
                          hintText: 'مثلاً: خرید خوراکی اضافه، اشتراک، رفت‌وآمد',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'عنوان هزینه را بنویسید'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'هزینه به تومان',
                          hintText: 'مثلاً: ۲۵۰۰۰۰',
                        ),
                        validator: (v) {
                          if (v == null || _parseAmountDigits(v) <= 0) {
                            return 'مبلغ معتبر به تومان وارد کنید';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          final picked = await showJalaliDatePickerDialog(
                            ctx,
                            initialDateKey: dateKey,
                            maxDateKey: widget.controller.todayKey,
                          );
                          if (picked != null) {
                            setSheetState(() => dateKey = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: pal.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: pal.border),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today_rounded,
                                  size: 18, color: pal.turquoise),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'تاریخ: ${JalaliUtils.formatFull(dateKey)}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                'تغییر',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: pal.turquoise,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'تصمیم برای این هزینه:',
                        style: Theme.of(ctx).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: FinanceDecision.values.map((d) {
                          final selected = decision == d;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: ChoiceChip(
                                label: Center(child: Text(d.label)),
                                selected: selected,
                                onSelected: (_) =>
                                    setSheetState(() => decision = d),
                                selectedColor: d.color.withValues(alpha: 0.18),
                                labelStyle: TextStyle(
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: selected ? d.color : pal.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: noteCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'توضیح یا راهکار تغییر (اختیاری)',
                          hintText: 'مثلاً: جایگزینی با گزینه اقتصادی‌تر',
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final amount = _parseAmountDigits(amountCtrl.text);
                          await widget.controller.saveFinanceExpense(
                            FinanceExpenseItem(
                              id: existing?.id,
                              title: titleCtrl.text.trim(),
                              amountToman: amount,
                              dateKey: dateKey,
                              decision: decision,
                              note: noteCtrl.text.trim(),
                              createdAt: existing?.createdAt ??
                                  DateTime.now().toIso8601String(),
                            ),
                          );
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          showAppToast(ctx, 'مورد مالی ذخیره شد.');
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('ذخیره'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    amountCtrl.dispose();
    noteCtrl.dispose();
  }
}

class _FinanceHeroBox extends StatelessWidget {
  final String label;
  final String value;

  const _FinanceHeroBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendAmount extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _LegendAmount({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          '$label: $value',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
