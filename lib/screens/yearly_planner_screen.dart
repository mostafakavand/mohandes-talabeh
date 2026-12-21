import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/extended_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/app_toast.dart';
import '../widgets/motion.dart';

class YearlyPlannerScreen extends StatefulWidget {
  final AppController controller;
  final int initialTabIndex; // 0 = شمسی، 1 = قمری، 2 = محاسبه سالیانه

  const YearlyPlannerScreen({
    super.key,
    required this.controller,
    this.initialTabIndex = 0,
  });

  @override
  State<YearlyPlannerScreen> createState() => _YearlyPlannerScreenState();
}

class _YearlyPlannerScreenState extends State<YearlyPlannerScreen> {
  late int _tabIndex;
  late String _selectedYearLabel;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTabIndex.clamp(0, 2);
    final jYear = JalaliUtils.toJalali(widget.controller.todayKey).year;
    _selectedYearLabel = _tabIndex == 1
        ? '۱۴۴۸'
        : toPersianDigits('$jYear');
  }

  List<String> _availableYears(AppController controller) {
    final jYear = toPersianDigits(JalaliUtils.toJalali(controller.todayKey).year);
    final years = <String>{
      if (_tabIndex == 1) '۱۴۴۸' else jYear,
    };
    if (_tabIndex == 2) {
      for (final r in controller.yearlyReviews) {
        years.add(r.yearLabel);
      }
      for (final row in controller.yearlyPlanRows) {
        years.add(row.yearLabel);
      }
    } else {
      final type = _tabIndex == 1
          ? YearlyCalendarType.hijri
          : YearlyCalendarType.jalali;
      for (final row in controller.yearlyPlanRows) {
        if (row.calendarType == type) years.add(row.yearLabel);
      }
    }
    return years.toList();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final pal = context.pal;
        final controller = widget.controller;
        final years = _availableYears(controller);
        if (!years.contains(_selectedYearLabel) && years.isNotEmpty) {
          _selectedYearLabel = years.first;
        }

        final isReviewTab = _tabIndex == 2;
        final activeCalType = _tabIndex == 1
            ? YearlyCalendarType.hijri
            : YearlyCalendarType.jalali;
        final monthNames = _tabIndex == 1
            ? YearlyPlannerConstants.hijriMonths
            : YearlyPlannerConstants.jalaliMonths;

        final filteredRows = controller.yearlyPlanRows
            .where((r) =>
                r.calendarType == activeCalType &&
                r.yearLabel == _selectedYearLabel)
            .toList();

        final activeReview = controller.yearlyReviews.firstWhereOrNull(
              (r) => r.yearLabel == _selectedYearLabel,
            ) ??
            YearlyReview(
              yearLabel: _selectedYearLabel,
              updatedAt: DateTime.now().toIso8601String(),
            );

        return Scaffold(
          appBar: AppBar(
            backgroundColor: pal.background,
            surfaceTintColor: Colors.transparent,
            title: Text(
              isReviewTab
                  ? 'محاسبه سالیانه'
                  : 'برنامه‌ریزی سالیانه (${_tabIndex == 1 ? 'قمری' : 'شمسی'})',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            actions: [
              if (!isReviewTab)
                IconButton(
                  tooltip: 'افزودن ردیف هدف سالیانه',
                  onPressed: () => _openAddRowDialog(context, activeCalType),
                  icon: Icon(
                    Icons.add_circle_outline_rounded,
                    color: pal.turquoise,
                  ),
                ),
            ],
          ),
          floatingActionButton: isReviewTab
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _openAddRowDialog(context, activeCalType),
                  backgroundColor: _tabIndex == 1
                      ? AppColors.gold
                      : AppColors.turquoise,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.playlist_add_rounded),
                  label: const Text(
                    'هدف سالیانه جدید',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              // سوییچر ۳ بخش: شمسی، قمری (رمضان تا شعبان)، محاسبه سالیانه
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: pal.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _YearlyTabBtn(
                        label: 'شمسی',
                        selected: _tabIndex == 0,
                        color: AppColors.turquoise,
                        pal: pal,
                        onTap: () => _switchTab(0),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _YearlyTabBtn(
                        label: 'قمری',
                        selected: _tabIndex == 1,
                        color: AppColors.gold,
                        pal: pal,
                        onTap: () => _switchTab(1),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _YearlyTabBtn(
                        label: 'محاسبه سال',
                        selected: _tabIndex == 2,
                        color: AppColors.lapis,
                        pal: pal,
                        onTap: () => _switchTab(2),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // بنر معرفی
              StaggeredEntrance(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _tabIndex == 1
                          ? [AppColors.gold, const Color(0xFF9A681E)]
                          : (_tabIndex == 2
                              ? [AppColors.lapis, AppColors.turquoise]
                              : [AppColors.turquoise, AppColors.lapis]),
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isReviewTab
                                ? Icons.balance_rounded
                                : Icons.calendar_month_rounded,
                            color: Colors.white,
                            size: 23,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isReviewTab
                                  ? 'محاسبه سالیانه (جلسه ۳۴۵)'
                                  : (_tabIndex == 1
                                      ? 'تقویم قمری — از رمضان تا شعبان (جلسه ۳۴۱)'
                                      : 'تقویم شمسی — از فروردین تا اسفند (جلسه ۳۴۱)'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        isReviewTab
                            ? 'جمع‌بندی پیروزی‌ها و شکست‌های یک سال در سه ساحت ارتباط با خداوند، امرار معاش و حلال خداوند.'
                            : 'اهداف کلان سال را به ردیف‌های ماهانه تقسیم کنید و با لمس هر ماه برنامه و وضعیت انجام آن را ثبت کنید.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // انتخابگر سال + افزودن سال جدید
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ...years.map((y) {
                      final selected = y == _selectedYearLabel;
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text('سال $y'),
                          selected: selected,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedYearLabel = y);
                          },
                          selectedColor: pal.turquoiseSoft,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? pal.turquoise
                                : pal.textSecondary,
                          ),
                        ),
                      );
                    }),
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('سال دلخواه', style: TextStyle(fontSize: 12)),
                      onPressed: () => _openAddYearDialog(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (isReviewTab)
                _buildYearlyReviewBody(context, activeReview, pal)
              else if (filteredRows.isEmpty)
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
                        Icons.event_available_rounded,
                        size: 46,
                        color: pal.turquoise.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'هنوز هدف سالیانه‌ای برای سال $_selectedYearLabel ثبت نشده است',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'یک عنوان برنامه سالیانه بسازید تا جدول ۱۲ ماهه برایتان باز شود.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: pal.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () =>
                            _openAddRowDialog(context, activeCalType),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('افزودن ردیف سالیانه'),
                      ),
                    ],
                  ),
                )
              else
                ...List.generate(filteredRows.length, (idx) {
                  final row = filteredRows[idx];
                  final doneCount =
                      row.months.values.where((c) => c.done).length;
                  return StaggeredEntrance(
                    index: idx + 1,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: pal.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: pal.border),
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
                                      row.title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: pal.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      toPersianDigits(
                                        '$doneCount از ۱۲ ماه تکمیل‌شده',
                                      ),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: pal.turquoise,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'ویرایش عنوان',
                                onPressed: () => _openRenameRowDialog(row),
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: pal.lapis,
                                ),
                              ),
                              IconButton(
                                tooltip: 'حذف ردیف',
                                onPressed: () => _confirmDeleteRow(row),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 19,
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 1.45,
                            ),
                            itemCount: 12,
                            itemBuilder: (_, mIdx) {
                              final monthNum = mIdx + 1;
                              final monthName = monthNames[mIdx];
                              final cell = row.months[monthNum] ??
                                  const MonthPlanCell();
                              return GestureDetector(
                                onTap: () => _openMonthCellDialog(
                                  row: row,
                                  monthNum: monthNum,
                                  monthName: monthName,
                                  cell: cell,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: cell.done
                                        ? pal.smallBiteSoft
                                        : pal.surfaceWarm,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: cell.done
                                          ? AppColors.smallBite
                                          : pal.border,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              monthName,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800,
                                                color: cell.done
                                                    ? AppColors.smallBite
                                                    : pal.textPrimary,
                                              ),
                                            ),
                                          ),
                                          if (cell.done)
                                            const Icon(
                                              Icons.check_circle_rounded,
                                              size: 13,
                                              color: AppColors.smallBite,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Expanded(
                                        child: Text(
                                          cell.text.trim().isEmpty
                                              ? '—'
                                              : cell.text,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: cell.text.trim().isEmpty
                                                ? pal.textMuted
                                                : pal.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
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

  void _switchTab(int idx) {
    HapticFeedback.selectionClick();
    setState(() {
      _tabIndex = idx;
      final jYear = toPersianDigits(
        JalaliUtils.toJalali(widget.controller.todayKey).year,
      );
      _selectedYearLabel = idx == 1 ? '۱۴۴۸' : jYear;
    });
  }

  Widget _buildYearlyReviewBody(
    BuildContext context,
    YearlyReview review,
    AppPalette pal,
  ) {
    return Column(
      children: [
        _ReviewDomainCard(
          title: 'ارتباط با خداوند',
          icon: Icons.mosque_rounded,
          accent: AppColors.turquoise,
          victories: review.godVictories,
          defeats: review.godDefeats,
          pal: pal,
          onEdit: () => _openEditReviewDomain(
            title: 'ارتباط با خداوند',
            initialVictories: review.godVictories,
            initialDefeats: review.godDefeats,
            onSave: (v, d) => widget.controller.saveYearlyReview(
              review.copyWith(
                godVictories: v,
                godDefeats: d,
                updatedAt: DateTime.now().toIso8601String(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _ReviewDomainCard(
          title: 'امرار معاش',
          icon: Icons.work_rounded,
          accent: AppColors.lapis,
          victories: review.livelihoodVictories,
          defeats: review.livelihoodDefeats,
          pal: pal,
          onEdit: () => _openEditReviewDomain(
            title: 'امرار معاش',
            initialVictories: review.livelihoodVictories,
            initialDefeats: review.livelihoodDefeats,
            onSave: (v, d) => widget.controller.saveYearlyReview(
              review.copyWith(
                livelihoodVictories: v,
                livelihoodDefeats: d,
                updatedAt: DateTime.now().toIso8601String(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _ReviewDomainCard(
          title: 'حلال خداوند',
          icon: Icons.verified_rounded,
          accent: AppColors.gold,
          victories: review.halalVictories,
          defeats: review.halalDefeats,
          pal: pal,
          onEdit: () => _openEditReviewDomain(
            title: 'حلال خداوند',
            initialVictories: review.halalVictories,
            initialDefeats: review.halalDefeats,
            onSave: (v, d) => widget.controller.saveYearlyReview(
              review.copyWith(
                halalVictories: v,
                halalDefeats: d,
                updatedAt: DateTime.now().toIso8601String(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openAddYearDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('انتخاب سال دلخواه'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            decoration: const InputDecoration(
              labelText: 'برچسب سال',
              hintText: 'مثلاً: ۱۴۰۵ یا ۱۴۴۸',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'سال را بنویسید' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.of(ctx).pop(ctrl.text.trim());
            },
            child: const Text('تایید'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (res != null && mounted) {
      setState(() => _selectedYearLabel = toPersianDigits(res));
    }
  }

  Future<void> _openAddRowDialog(
    BuildContext context,
    YearlyCalendarType calType,
  ) async {
    final ctrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          calType == YearlyCalendarType.hijri
              ? 'هدف سالیانه قمری ($_selectedYearLabel)'
              : 'هدف سالیانه شمسی ($_selectedYearLabel)',
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            decoration: const InputDecoration(
              labelText: 'عنوان سرفصل / هدف سالیانه',
              hintText: 'مثلاً: ختم قرآن و تفسیر، مطالعه مهارتی، پس‌انداز',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'عنوان را بنویسید' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.of(ctx).pop(ctrl.text.trim());
            },
            child: const Text('ایجاد'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (title == null) return;
    await widget.controller.saveYearlyPlanRow(
      YearlyPlanRow(
        calendarType: calType,
        yearLabel: _selectedYearLabel,
        title: title,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    if (context.mounted) showAppToast(context, 'ردیف سالیانه اضافه شد.');
  }

  Future<void> _openRenameRowDialog(YearlyPlanRow row) async {
    final ctrl = TextEditingController(text: row.title);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ویرایش عنوان هدف'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'عنوان جدید'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (res != null && res.isNotEmpty) {
      await widget.controller.saveYearlyPlanRow(row.copyWith(title: res));
    }
  }

  Future<void> _confirmDeleteRow(YearlyPlanRow row) async {
    if (row.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف ردیف'),
        content: Text('هدف «${row.title}» حذف شود؟'),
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
      await widget.controller.deleteYearlyPlanRow(row.id!);
      if (mounted) showAppToast(context, 'ردیف حذف شد.');
    }
  }

  Future<void> _openMonthCellDialog({
    required YearlyPlanRow row,
    required int monthNum,
    required String monthName,
    required MonthPlanCell cell,
  }) async {
    final ctrl = TextEditingController(text: cell.text);
    var done = cell.done;

    final saved = await showDialog<MonthPlanCell>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: Text('$monthName — ${row.title}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'برنامه / هدف این ماه',
                  hintText: 'مثلاً: مطالعه ۳ کتاب، رعایت مستمر عادت...',
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('برنامه این ماه تکمیل شد'),
                value: done,
                onChanged: (v) => setDState(() => done = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(
                MonthPlanCell(text: ctrl.text.trim(), done: done),
              ),
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (saved == null) return;

    final nextMonths = Map<int, MonthPlanCell>.from(row.months);
    nextMonths[monthNum] = saved;
    await widget.controller.saveYearlyPlanRow(
      row.copyWith(months: nextMonths),
    );
  }

  Future<void> _openEditReviewDomain({
    required String title,
    required String initialVictories,
    required String initialDefeats,
    required Future<void> Function(String victories, String defeats) onSave,
  }) async {
    final vCtrl = TextEditingController(text: initialVictories);
    final dCtrl = TextEditingController(text: initialDefeats);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final pal = ctx.pal;
        return Container(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color: pal.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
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
                  'محاسبه سال $_selectedYearLabel — $title',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: vCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'پیروزی‌ها و دستاوردهای امسال',
                    hintText: 'در چه زمینه‌هایی موفق بودید؟',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: dCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'شکست‌ها و نقاط نیازمند جبران',
                    hintText: 'چه ضعف‌هایی رخ داد که باید سال آینده جبران شود؟',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    await onSave(vCtrl.text.trim(), dCtrl.text.trim());
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    showAppToast(ctx, 'محاسبه «$title» ذخیره شد.');
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('ذخیره محاسبه'),
                ),
              ],
            ),
          ),
        );
      },
    );

    vCtrl.dispose();
    dCtrl.dispose();
  }
}

class _YearlyTabBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final AppPalette pal;
  final VoidCallback onTap;

  const _YearlyTabBtn({
    required this.label,
    required this.selected,
    required this.color,
    required this.pal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : pal.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ReviewDomainCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final String victories;
  final String defeats;
  final AppPalette pal;
  final VoidCallback onEdit;

  const _ReviewDomainCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.victories,
    required this.defeats,
    required this.pal,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: pal.textPrimary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onEdit,
                icon: Icon(Icons.edit_rounded, size: 16, color: accent),
                label: Text(
                  'ویرایش',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: pal.smallBiteSoft.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'پیروزی‌ها:',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.smallBite,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  victories.trim().isEmpty ? 'ثبت نشده' : victories,
                  style: TextStyle(
                    fontSize: 12.2,
                    color: victories.trim().isEmpty
                        ? pal.textMuted
                        : pal.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: pal.dangerSoft.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'شکست‌ها:',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  defeats.trim().isEmpty ? 'ثبت نشده' : defeats,
                  style: TextStyle(
                    fontSize: 12.2,
                    color: defeats.trim().isEmpty
                        ? pal.textMuted
                        : pal.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
