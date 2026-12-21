import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/extended_models.dart';
import '../models/models.dart';
import '../services/chelle_engine.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/app_toast.dart';
import '../widgets/jalali_date_picker.dart';
import '../widgets/motion.dart';

class MasteryStabilizationScreen extends StatefulWidget {
  final AppController controller;
  final MasteryTrackType initialType;

  const MasteryStabilizationScreen({
    super.key,
    required this.controller,
    this.initialType = MasteryTrackType.mastery,
  });

  @override
  State<MasteryStabilizationScreen> createState() =>
      _MasteryStabilizationScreenState();
}

class _MasteryStabilizationScreenState
    extends State<MasteryStabilizationScreen> {
  late MasteryTrackType _activeType;
  int? _selectedTrackId;
  int _selectedSubChelle = 0; // 0..8

  @override
  void initState() {
    super.initState();
    _activeType = widget.initialType;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final pal = context.pal;
        final controller = widget.controller;
        final tracksOfType = controller.masteryTracks
            .where((t) => t.trackType == _activeType)
            .toList()
          ..sort((a, b) {
            final aAct = a.status == CycleStatus.active ? 0 : 1;
            final bAct = b.status == CycleStatus.active ? 0 : 1;
            if (aAct != bAct) return aAct.compareTo(bAct);
            return (b.id ?? 0).compareTo(a.id ?? 0);
          });

        if (_selectedTrackId == null ||
            !tracksOfType.any((t) => t.id == _selectedTrackId)) {
          _selectedTrackId =
              tracksOfType.isNotEmpty ? tracksOfType.first.id : null;
        }
        final activeTrack = tracksOfType.firstWhereOrNull(
          (t) => t.id == _selectedTrackId,
        );

        final isMastery = _activeType == MasteryTrackType.mastery;
        final heroColors = isMastery
            ? [AppColors.gold, const Color(0xFF9A681E)]
            : [AppColors.turquoise, AppColors.lapis];

        final completedTracksCount = tracksOfType
            .where((t) => t.status == CycleStatus.completed)
            .length;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: pal.background,
            surfaceTintColor: Colors.transparent,
            title: Text(
              isMastery ? 'جدول ملکه‌سازی (۹ چله)' : 'جدول تثبیت ملکه',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            actions: [
              IconButton(
                tooltip: 'شروع مسیر جدید',
                onPressed: () => _openCreateTrackSheet(context),
                icon: Icon(Icons.add_circle_outline_rounded, color: pal.turquoise),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openCreateTrackSheet(context),
            backgroundColor: isMastery ? AppColors.gold : AppColors.turquoise,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.workspace_premium_rounded),
            label: Text(
              isMastery ? 'شروع ملکه‌سازی جدید' : 'ثبت عادت برای تثبیت',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              // سوییچر ملکه‌سازی / تثبیت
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
                      child: _TypeSegmentButton(
                        label: 'ملکه‌سازی (۹ چله)',
                        icon: Icons.workspace_premium_rounded,
                        selected: isMastery,
                        activeColor: AppColors.gold,
                        pal: pal,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _activeType = MasteryTrackType.mastery;
                            _selectedTrackId = null;
                            _selectedSubChelle = 0;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _TypeSegmentButton(
                        label: 'جدول تثبیت (دائمی)',
                        icon: Icons.shield_moon_rounded,
                        selected: !isMastery,
                        activeColor: AppColors.turquoise,
                        pal: pal,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _activeType = MasteryTrackType.stabilization;
                            _selectedTrackId = null;
                            _selectedSubChelle = 0;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // بنر معرفی و قوانین دوره
              StaggeredEntrance(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: heroColors,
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
                            isMastery
                                ? Icons.auto_awesome_rounded
                                : Icons.verified_user_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isMastery
                                  ? 'جدول ملکه‌سازی — ۹ چله (جلسه ۷۷)'
                                  : 'جدول تثبیت دائمی — ۹ چله (جلسه ۷۹)',
                              style: const TextStyle(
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
                        isMastery
                            ? 'پس از رسیدن به «لقمه نهایی»، عادت را در ۹ چله پی‌درپی (۳۶۰ روز) با لقمه نهایی، حداکثر ۷ لقمه ویژه و ۱ لقمه اضطراری در هر چله تثبیت کنید تا به ملکه نفسانی تبدیل شود.'
                            : 'پس از اتمام ۳۶۰ روز ملکه‌سازی، در جدول تثبیت فقط انجام «لقمه نهایی» ثبت می‌شود تا عادت برای همیشه در وجودتان ماندگار شود.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _HeroBadge(
                            label: 'مسیرهای فعال',
                            value: toPersianDigits(
                              tracksOfType
                                  .where((t) => t.status == CycleStatus.active)
                                  .length,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _HeroBadge(
                            label: isMastery ? 'ملکه‌های تکمیل‌شده' : 'دوره‌های تثبیت‌شده',
                            value: toPersianDigits(completedTracksCount),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              if (tracksOfType.isEmpty)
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
                        isMastery
                            ? Icons.workspace_premium_outlined
                            : Icons.verified_outlined,
                        size: 46,
                        color: pal.gold,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isMastery
                            ? 'هنوز عادتی وارد جدول ملکه‌سازی نشده است'
                            : 'هنوز عادتی وارد جدول تثبیت نشده است',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isMastery
                            ? 'وقتی لقمه‌های عادتتان به لقمه نهایی رسید، مسیر ۳۶۰ روزه ملکه‌سازی را برای آن بسازید.'
                            : 'پس از اتمام ۳۶۰ روز ملکه‌سازی (یا از جدول الف برای عادت‌های ریشه‌دار)، یک مسیر تثبیت ایجاد کنید.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: pal.textSecondary),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () => _openCreateTrackSheet(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('ساخت مسیر ۳۶۰ روزه'),
                      ),
                    ],
                  ),
                )
              else ...[
                // انتخابگر مسیرها
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: tracksOfType.map((t) {
                      final selected = t.id == activeTrack?.id;
                      final stSuffix = switch (t.status) {
                        CycleStatus.active => '',
                        CycleStatus.completed => ' ✓',
                        CycleStatus.broken => ' (شکسته)',
                      };
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text('${t.title}$stSuffix'),
                          selected: selected,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            final dayNow = _computeTodayDayForTrack(
                              t,
                              controller.todayKey,
                            );
                            setState(() {
                              _selectedTrackId = t.id;
                              _selectedSubChelle = ((dayNow - 1) ~/ 40).clamp(0, 8);
                            });
                          },
                          selectedColor:
                              isMastery ? pal.goldSoft : pal.turquoiseSoft,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? (isMastery ? pal.gold : pal.turquoise)
                                : pal.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                if (activeTrack != null && activeTrack.id != null)
                  _buildTrackDetail(context, controller, activeTrack, pal),
              ],
            ],
          ),
        );
      },
    );
  }

  int _computeTodayDayForTrack(MasteryTrack track, String todayKey) {
    final diff = JalaliUtils.daysBetween(track.startDate, todayKey) + 1;
    return diff.clamp(1, MasteryTrack.totalDays);
  }

  Widget _buildTrackDetail(
    BuildContext context,
    AppController controller,
    MasteryTrack track,
    AppPalette pal,
  ) {
    final trackLogs = controller.masteryLogs
        .where((l) => l.trackId == track.id)
        .toList();
    final logByDay = {for (final l in trackLogs) l.dayNumber: l};
    final completedDays = trackLogs.where((l) => l.biteType.isCompleted).length;
    final ratio = (completedDays / MasteryTrack.totalDays).clamp(0.0, 1.0);
    final isMastery = track.trackType == MasteryTrackType.mastery;
    final todayDay = _computeTodayDayForTrack(track, controller.todayKey);
    final canPromote = isMastery &&
        track.status == CycleStatus.completed &&
        !controller.masteryTracks.any((t) =>
            t.trackType == MasteryTrackType.stabilization &&
            t.title == track.title &&
            t.status == CycleStatus.active);

    // اطلاعات چله انتخابی (۱..۹)
    final subMinDay = _selectedSubChelle * 40 + 1;
    final subCounts = ChelleEngine.countMasteryBitesInSubChelle(
      trackId: track.id!,
      chelleIndexZeroBased: _selectedSubChelle,
      logs: controller.masteryLogs,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // کارت خلاصه مسیر
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: track.status == CycleStatus.broken
                  ? AppColors.danger.withValues(alpha: 0.45)
                  : pal.border,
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
                          track.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: pal.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          toPersianDigits(
                            'تلاش ${track.attemptNumber} • شروع: ${JalaliUtils.formatShort(track.startDate)} • روز فعلی: $todayDay از ۳۶۰',
                          ),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: pal.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف مسیر',
                    onPressed: () => _confirmDeleteTrack(track),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: pal.surfaceWarm,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pal.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'لقمه نهایی: ${track.finalBite}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: pal.turquoise,
                      ),
                    ),
                    if (isMastery && track.hasSpecialBite) ...[
                      const SizedBox(height: 3),
                      Text(
                        'لقمه ویژه (سقف ۷ در هر چله): ${track.specialBite}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.specialBite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (isMastery && track.hasEmergencyBite) ...[
                      const SizedBox(height: 3),
                      Text(
                        'لقمه اضطراری (سقف ۱ در هر چله): ${track.emergencyBite}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.emergencyBite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    toPersianDigits('$completedDays از ۳۶۰ روز ثبت‌شده'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: pal.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    toPersianDigits('${(ratio * 100).round()}٪'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: isMastery ? pal.gold : pal.turquoise,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: ratio),
                  duration: const Duration(milliseconds: 500),
                  builder: (_, v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 8,
                    backgroundColor: pal.border.withValues(alpha: 0.4),
                    valueColor: AlwaysStoppedAnimation(
                      isMastery ? AppColors.gold : AppColors.turquoise,
                    ),
                  ),
                ),
              ),
              if (track.status == CycleStatus.active) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _openDayActionSheet(
                    context,
                    track: track,
                    dayNumber: todayDay,
                    existingLog: logByDay[todayDay],
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        isMastery ? AppColors.gold : AppColors.turquoise,
                  ),
                  icon: const Icon(Icons.today_rounded, size: 19),
                  label: Text(
                    toPersianDigits(
                      logByDay[todayDay] != null
                          ? 'تغییر وضعیت امروز (روز $todayDay)'
                          : 'ثبت عملکرد امروز (روز $todayDay از ۳۶۰)',
                    ),
                  ),
                ),
              ],
              if (canPromote) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: pal.goldSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: pal.gold),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'تبریک! ۹ چله ملکه‌سازی کامل شد.',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: pal.gold,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'این عادت به ملکه تبدیل شده است؛ اکنون برای حفظ همیشگی آن، وارد جدول تثبیت شوید.',
                        style: TextStyle(
                          fontSize: 12,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () => _promoteToStabilization(track),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.turquoise,
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text('انتقال به جدول تثبیت'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // نوار ۹ چله
        Text(
          'انتخاب چله از ۹ چله (هر چله ۴۰ روز):',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: pal.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(MasteryTrack.totalChelles, (idx) {
              final sc = ChelleEngine.countMasteryBitesInSubChelle(
                trackId: track.id!,
                chelleIndexZeroBased: idx,
                logs: controller.masteryLogs,
              );
              final doneInSub = sc.small + sc.special + sc.emergency;
              final selected = _selectedSubChelle == idx;
              final isFull = doneInSub >= 40;
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ScaleTap(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedSubChelle = idx);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? (isMastery ? pal.gold : pal.turquoise)
                          : (isFull ? pal.smallBiteSoft : pal.surface),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? (isMastery ? pal.gold : pal.turquoise)
                            : (isFull ? AppColors.smallBite : pal.border),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isFull)
                              Icon(
                                Icons.check_circle_rounded,
                                size: 13,
                                color: selected
                                    ? Colors.white
                                    : AppColors.smallBite,
                              ),
                            if (isFull) const SizedBox(width: 4),
                            Text(
                              toPersianDigits('چله ${idx + 1}'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: selected ? Colors.white : pal.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          toPersianDigits('$doneInSub / ۴۰'),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white.withValues(alpha: 0.9)
                                : pal.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),

        // ماتریس ۴۰ روزه چله انتخابی
        Container(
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
                    child: Text(
                      toPersianDigits(
                        'جدول ۴۰ روزه چله ${_selectedSubChelle + 1} (روز $subMinDay تا ${subMinDay + 39})',
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: pal.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _MiniStatChip(
                    label: toPersianDigits('نهایی: ${subCounts.small}'),
                    color: AppColors.smallBite,
                    pal: pal,
                  ),
                  if (isMastery) ...[
                    _MiniStatChip(
                      label: toPersianDigits('ویژه: ${subCounts.special}/۷'),
                      color: AppColors.specialBite,
                      pal: pal,
                    ),
                    _MiniStatChip(
                      label: toPersianDigits('اضطراری: ${subCounts.emergency}/۱'),
                      color: AppColors.emergencyBite,
                      pal: pal,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 1,
                ),
                itemCount: 40,
                itemBuilder: (context, index) {
                  final globalDay = subMinDay + index;
                  final log = logByDay[globalDay];
                  final isTodayCell =
                      track.status == CycleStatus.active && globalDay == todayDay;
                  Color bg = pal.surfaceWarm;
                  Color fg = pal.textSecondary;
                  Color border = isTodayCell ? pal.gold : pal.border;

                  if (log != null) {
                    switch (log.biteType) {
                      case BiteType.small:
                        bg = AppColors.smallBite;
                        fg = Colors.white;
                        border = AppColors.smallBite;
                      case BiteType.special:
                        bg = AppColors.specialBite;
                        fg = Colors.white;
                        border = AppColors.specialBite;
                      case BiteType.emergency:
                        bg = AppColors.emergencyBite;
                        fg = Colors.white;
                        border = AppColors.emergencyBite;
                      case BiteType.missed:
                        bg = AppColors.danger;
                        fg = Colors.white;
                        border = AppColors.danger;
                    }
                  }

                  return GestureDetector(
                    onTap: track.status == CycleStatus.broken
                        ? null
                        : () => _openDayActionSheet(
                              context,
                              track: track,
                              dayNumber: globalDay,
                              existingLog: log,
                            ),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: border,
                          width: isTodayCell ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        toPersianDigits('${index + 1}'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight:
                              log != null || isTodayCell ? FontWeight.w800 : FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                'برای ثبت یا ویرایش وضعیت هر روز، روی خانه شماره آن ضربه بزنید.',
                style: TextStyle(fontSize: 11, color: pal.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openDayActionSheet(
    BuildContext context, {
    required MasteryTrack track,
    required int dayNumber,
    required MasteryDayLog? existingLog,
  }) async {
    if (track.id == null) return;
    final subChelleNum = ((dayNumber - 1) ~/ 40) + 1;
    final dayInSub = ((dayNumber - 1) % 40) + 1;
    final dateKey = JalaliUtils.addDays(track.startDate, dayNumber - 1);
    final isMastery = track.trackType == MasteryTrackType.mastery;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final pal = ctx.pal;
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
          decoration: BoxDecoration(
            color: pal.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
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
              const SizedBox(height: 12),
              Text(
                toPersianDigits(
                  'ثبت روز $dayInSub از چله $subChelleNum (روز $dayNumber از ۳۶۰)',
                ),
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 2),
              Text(
                JalaliUtils.formatFull(dateKey),
                style: TextStyle(fontSize: 12, color: pal.textSecondary),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await _submitDayLog(track, dayNumber, BiteType.small);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.smallBite,
                ),
                icon: const Icon(Icons.check_circle_rounded),
                label: Text('لقمه نهایی انجام شد (${track.finalBite})'),
              ),
              if (isMastery && track.hasSpecialBite) ...[
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    await _submitDayLog(track, dayNumber, BiteType.special);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: pal.specialBiteSoft,
                    foregroundColor: AppColors.specialBite,
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text('لقمه ویژه (${track.specialBite})'),
                ),
              ],
              if (isMastery && track.hasEmergencyBite) ...[
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    await _submitDayLog(track, dayNumber, BiteType.emergency);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: pal.emergencyBiteSoft,
                    foregroundColor: AppColors.emergencyBite,
                  ),
                  icon: const Icon(Icons.bolt_rounded),
                  label: Text('لقمه اضطراری (${track.emergencyBite})'),
                ),
              ],
              if (existingLog != null) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    await widget.controller.clearMasteryDay(track.id!, dayNumber);
                    if (context.mounted) {
                      showAppToast(context, 'ثبت این روز پاک شد.');
                    }
                  },
                  icon: const Icon(Icons.backspace_outlined, size: 18),
                  label: const Text('پاک کردن ثبت این روز'),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                ),
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await _confirmAndBreakTrack(track, dayNumber);
                },
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('انجام نشد (شکست و شروع مجدد از روز ۱)'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitDayLog(
    MasteryTrack track,
    int dayNumber,
    BiteType biteType,
  ) async {
    HapticFeedback.mediumImpact();
    final res = await widget.controller.recordMasteryDay(
      track: track,
      dayNumber: dayNumber,
      biteType: biteType,
    );
    if (!mounted) return;
    if (!res.ok) {
      showAppToast(context, res.error ?? 'خطا در ثبت وضعیت', isError: true);
      return;
    }
    if (res.justCompleted360) {
      showAppToast(
        context,
        track.trackType == MasteryTrackType.mastery
            ? 'تبریک! ۳۶۰ روز ملکه‌سازی با موفقیت کامل شد!'
            : 'تبریک! یک دوره کامل تثبیت ۳۶۰ روزه به پایان رسید!',
      );
    } else {
      showAppToast(context, toPersianDigits('روز $dayNumber ثبت شد.'));
    }
  }

  Future<void> _confirmAndBreakTrack(MasteryTrack track, int dayNumber) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('شکست در مسیر ۳۶۰ روزه'),
        content: Text(
          toPersianDigits(
            'با ثبت شکست در روز $dayNumber، این تلاش بسته شده و تلاش شماره ${track.attemptNumber + 1} از روز ۱ امروز آغاز می‌شود. مطمئن هستید؟',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('بله، از روز ۱ شروع کن'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.recordMasteryDay(
        track: track,
        dayNumber: dayNumber,
        biteType: BiteType.missed,
      );
      if (mounted) {
        showAppToast(context, 'تلاش جدید از روز ۱ امروز آغاز شد.');
      }
    }
  }

  Future<void> _promoteToStabilization(MasteryTrack completedMastery) async {
    final id = await widget.controller.createMasteryTrack(
      habitId: completedMastery.habitId,
      trackType: MasteryTrackType.stabilization,
      title: completedMastery.title,
      finalBite: completedMastery.finalBite,
    );
    if (!mounted) return;
    setState(() {
      _activeType = MasteryTrackType.stabilization;
      _selectedTrackId = id;
      _selectedSubChelle = 0;
    });
    showAppToast(
      context,
      'عادت «${completedMastery.title}» با موفقیت وارد جدول تثبیت شد!',
    );
  }

  Future<void> _confirmDeleteTrack(MasteryTrack track) async {
    if (track.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف مسیر'),
        content: Text('مسیر «${track.title}» و تمام لاگ‌هایش حذف شود؟'),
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
      await widget.controller.deleteMasteryTrack(track.id!);
      if (mounted) showAppToast(context, 'مسیر حذف شد.');
    }
  }

  Future<void> _openCreateTrackSheet(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final finalCtrl = TextEditingController();
    final specialCtrl = TextEditingController();
    final emergencyCtrl = TextEditingController();
    int? pickedHabitId;
    var startDateKey = widget.controller.todayKey;
    final isMastery = _activeType == MasteryTrackType.mastery;
    final habits = widget.controller.habits;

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
                        isMastery
                            ? 'شروع جدول ملکه‌سازی (۹ چله / ۳۶۰ روز)'
                            : 'افزودن به جدول تثبیت (مادام‌العمر)',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      if (habits.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'انتخاب سریع از عادت‌های جدول الف:',
                          style: TextStyle(
                            fontSize: 12,
                            color: pal.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: habits.take(10).map((h) {
                            final selected = pickedHabitId == h.id;
                            return ChoiceChip(
                              label: Text(h.title,
                                  style: const TextStyle(fontSize: 11.5)),
                              selected: selected,
                              onSelected: (_) {
                                setSheetState(() {
                                  pickedHabitId = h.id;
                                  titleCtrl.text = h.title;
                                  finalCtrl.text = h.finalBite.trim().isNotEmpty
                                      ? h.finalBite
                                      : h.smallBite;
                                  specialCtrl.text = h.specialBite;
                                  emergencyCtrl.text = h.emergencyBite;
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'عنوان عادت',
                          hintText: 'مثلاً: نماز اول وقت، تلاوت روزانه قرآن',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'عنوان عادت را بنویسید'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: finalCtrl,
                        decoration: const InputDecoration(
                          labelText: 'لقمه نهایی (الزامی)',
                          hintText: 'مثلاً: تلاوت روزانه ۱ حزب قرآن',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'لقمه نهایی را بنویسید'
                            : null,
                      ),
                      if (isMastery) ...[
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: specialCtrl,
                          decoration: const InputDecoration(
                            labelText: 'لقمه ویژه (اختیاری - سقف ۷ بار در هر چله)',
                            hintText: 'مثلاً: تلاوت نصف حزب',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: emergencyCtrl,
                          decoration: const InputDecoration(
                            labelText: 'لقمه اضطراری (اختیاری یا «ندارد»)',
                            hintText: 'مثلاً: خواندن ۱۰ آیه / یا خالی',
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          final picked = await showJalaliDatePickerDialog(
                            ctx,
                            initialDateKey: startDateKey,
                            maxDateKey: widget.controller.todayKey,
                          );
                          if (picked != null) {
                            setSheetState(() => startDateKey = picked);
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
                                  'تاریخ شروع: ${JalaliUtils.formatFull(startDateKey)}',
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
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final newId =
                              await widget.controller.createMasteryTrack(
                            habitId: pickedHabitId,
                            trackType: _activeType,
                            title: titleCtrl.text.trim(),
                            finalBite: finalCtrl.text.trim(),
                            specialBite: isMastery ? specialCtrl.text.trim() : '',
                            emergencyBite:
                                isMastery ? emergencyCtrl.text.trim() : 'ندارد',
                            startDateKey: startDateKey,
                          );
                          if (mounted) {
                            setState(() {
                              _selectedTrackId = newId;
                              final d = (JalaliUtils.daysBetween(
                                        startDateKey,
                                        widget.controller.todayKey,
                                      ) +
                                      1)
                                  .clamp(1, MasteryTrack.totalDays);
                              _selectedSubChelle = ((d - 1) ~/ 40).clamp(0, 8);
                            });
                          }
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          if (context.mounted) {
                            showAppToast(
                              context,
                              'مسیر ۳۶۰ روزه با موفقیت ایجاد شد.',
                            );
                          }
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('ساخت مسیر ۳۶۰ روزه'),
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
    finalCtrl.dispose();
    specialCtrl.dispose();
    emergencyCtrl.dispose();
  }
}

class _TypeSegmentButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final AppPalette pal;
  final VoidCallback onTap;

  const _TypeSegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.pal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : pal.textSecondary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : pal.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  final String label;
  final String value;

  const _HeroBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$label: ',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStatChip extends StatelessWidget {
  final String label;
  final Color color;
  final AppPalette pal;

  const _MiniStatChip({
    required this.label,
    required this.color,
    required this.pal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
