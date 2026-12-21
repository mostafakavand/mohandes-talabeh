import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/extended_models.dart';
import '../services/chelle_engine.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/jalali_utils.dart';
import '../utils/list_ext.dart';
import '../widgets/app_toast.dart';
import '../widgets/motion.dart';

class MusharatahScreen extends StatefulWidget {
  final AppController controller;

  const MusharatahScreen({super.key, required this.controller});

  @override
  State<MusharatahScreen> createState() => _MusharatahScreenState();
}

class _MusharatahScreenState extends State<MusharatahScreen> {
  late String _weekStartKey;
  late int _selectedDayIndex; // 0 = شنبه .. 6 = جمعه
  String? _selectedTopic;

  @override
  void initState() {
    super.initState();
    final todayKey = widget.controller.todayKey;
    _weekStartKey = ChelleEngine.weekStartSaturdayKey(todayKey);
    _selectedDayIndex =
        JalaliUtils.persianWeekdayIndex(JalaliUtils.toJalali(todayKey));
  }

  void _shiftWeek(int deltaWeeks) {
    HapticFeedback.selectionClick();
    setState(() {
      _weekStartKey = JalaliUtils.addDays(_weekStartKey, deltaWeeks * 7);
    });
  }

  void _jumpToCurrentWeek() {
    final todayKey = widget.controller.todayKey;
    HapticFeedback.selectionClick();
    setState(() {
      _weekStartKey = ChelleEngine.weekStartSaturdayKey(todayKey);
      _selectedDayIndex =
          JalaliUtils.persianWeekdayIndex(JalaliUtils.toJalali(todayKey));
    });
  }

  MusharatahEntry _entryFor(
    List<MusharatahEntry> entries,
    String topicTitle,
    String smallBite,
    int dayIdx,
  ) {
    final existing = entries.firstWhereOrNull(
      (e) =>
          e.weekStartDateKey == _weekStartKey &&
          e.topicTitle == topicTitle &&
          e.dayIndex == dayIdx,
    );
    if (existing != null) return existing;
    return MusharatahEntry(
      weekStartDateKey: _weekStartKey,
      topicTitle: topicTitle,
      smallBite: smallBite,
      dayIndex: dayIdx,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  Future<void> _saveEntry(MusharatahEntry updated) async {
    HapticFeedback.lightImpact();
    await widget.controller.upsertMusharatahEntry(
      updated.copyWith(updatedAt: DateTime.now().toIso8601String()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final pal = context.pal;
        final controller = widget.controller;
        final todayKey = controller.todayKey;
        final currentWeekKey = ChelleEngine.weekStartSaturdayKey(todayKey);
        final isCurrentWeek = _weekStartKey == currentWeekKey;
        final weekEndKey = JalaliUtils.addDays(_weekStartKey, 6);

        // موضوعات هفته انتخابی (و اگر خالی بود موضوعات قبلی جهت ادامه سریع)
        final weekEntries = controller.musharatahEntries
            .where((e) => e.weekStartDateKey == _weekStartKey)
            .toList();
        final weekTopics = <String, String>{};
        for (final e in weekEntries) {
          weekTopics[e.topicTitle] = e.smallBite;
        }
        final allKnownTopics = <String, String>{};
        for (final e in controller.musharatahEntries) {
          allKnownTopics.putIfAbsent(e.topicTitle, () => e.smallBite);
        }

        final availableTopics =
            weekTopics.isNotEmpty ? weekTopics : allKnownTopics;
        if (_selectedTopic == null ||
            !availableTopics.containsKey(_selectedTopic)) {
          _selectedTopic =
              availableTopics.isNotEmpty ? availableTopics.keys.first : null;
        }

        final activeTopic = _selectedTopic;
        final activeSmallBite =
            activeTopic != null ? (availableTopics[activeTopic] ?? '') : '';

        // محاسبه آمار هفتگی
        var condDoneTotal = 0;
        var calcDoneTotal = 0;
        if (activeTopic != null) {
          for (var d = 0; d < 7; d++) {
            final row =
                _entryFor(weekEntries, activeTopic, activeSmallBite, d);
            if (row.condFajr) condDoneTotal++;
            if (row.condZuhr) condDoneTotal++;
            if (row.condMaghrib) condDoneTotal++;
            if (row.calcZuhrDone) calcDoneTotal++;
            if (row.calcMaghribDone) calcDoneTotal++;
            if (row.calcSleepDone) calcDoneTotal++;
          }
        }

        final selectedDayKey =
            JalaliUtils.addDays(_weekStartKey, _selectedDayIndex);
        final selectedEntry = activeTopic != null
            ? _entryFor(
                weekEntries,
                activeTopic,
                activeSmallBite,
                _selectedDayIndex,
              )
            : null;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: pal.background,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'جدول مشارطه و محاسبه',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            actions: [
              IconButton(
                tooltip: 'افزودن موضوع مشارطه',
                onPressed: () => _openAddTopicDialog(context),
                icon: Icon(Icons.add_circle_outline_rounded, color: pal.turquoise),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddTopicDialog(context),
            backgroundColor: AppColors.turquoise,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.handshake_rounded),
            label: const Text(
              'موضوع جدید',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              StaggeredEntrance(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.turquoise, AppColors.lapis],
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
                            Icons.handshake_rounded,
                            color: AppColors.goldSoft,
                            size: 24,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'مشارطه و محاسبه هفتگی (جلسه ۵۸)',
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
                        'برای عادت‌های چالشی و ترک گناه: در نماز صبح، ظهر و مغرب با نفس شرط ببندید (مشارطه) و ظهر، مغرب و قبل از خواب نتیجه را ثبت کنید (محاسبه).',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ناوبری هفته
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: pal.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: pal.border),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'هفته قبل',
                      onPressed: () => _shiftWeek(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            toPersianDigits(
                              '${JalaliUtils.formatShort(_weekStartKey)} تا ${JalaliUtils.formatShort(weekEndKey)}',
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: pal.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isCurrentWeek ? 'هفته جاری' : 'هفته آرشیو / انتخابی',
                            style: TextStyle(
                              fontSize: 11,
                              color: isCurrentWeek
                                  ? pal.turquoise
                                  : pal.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isCurrentWeek)
                      TextButton(
                        onPressed: _jumpToCurrentWeek,
                        child: const Text('امروز'),
                      ),
                    IconButton(
                      tooltip: 'هفته بعد',
                      onPressed: () => _shiftWeek(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (availableTopics.isEmpty)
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
                        Icons.event_note_rounded,
                        size: 46,
                        color: pal.turquoise.withValues(alpha: 0.75),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'هنوز موضوعی برای مشارطه تعریف نشده است',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'یکی از عادت‌های سخت یا گناهی که قصد ترک آن را دارید اضافه کنید تا جدول هفتگی برایتان آماده شود.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: pal.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () => _openAddTopicDialog(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('ایجاد اولین مشارطه'),
                      ),
                    ],
                  ),
                )
              else ...[
                // انتخاب موضوع و حذف از هفته
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: availableTopics.keys.map((topic) {
                      final selected = topic == activeTopic;
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(topic),
                          selected: selected,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedTopic = topic);
                          },
                          selectedColor: pal.turquoiseSoft,
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? pal.turquoise
                                : pal.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                if (activeTopic != null && selectedEntry != null) ...[
                  // کارت خلاصه هفته + پیشرفت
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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activeTopic,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: pal.textPrimary,
                                    ),
                                  ),
                                  if (activeSmallBite.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'لقمه کوچک: $activeSmallBite',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.smallBite,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (weekTopics.containsKey(activeTopic))
                              IconButton(
                                tooltip: 'حذف موضوع از این هفته',
                                onPressed: () =>
                                    _confirmDeleteWeekTopic(activeTopic),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.danger,
                                  size: 20,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _WeekScoreBar(
                                title: 'مشارطه هفته',
                                count: condDoneTotal,
                                total: 21,
                                color: AppColors.turquoise,
                                pal: pal,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _WeekScoreBar(
                                title: 'محاسبه هفته',
                                count: calcDoneTotal,
                                total: 21,
                                color: AppColors.gold,
                                pal: pal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // نوار ۷ روز شنبه تا جمعه
                  Row(
                    children: List.generate(7, (idx) {
                      final dKey = JalaliUtils.addDays(_weekStartKey, idx);
                      final j = JalaliUtils.toJalali(dKey);
                      final dayRow = _entryFor(
                        weekEntries,
                        activeTopic,
                        activeSmallBite,
                        idx,
                      );
                      final isSelected = idx == _selectedDayIndex;
                      final isToday = dKey == todayKey;
                      final condScore = (dayRow.condFajr ? 1 : 0) +
                          (dayRow.condZuhr ? 1 : 0) +
                          (dayRow.condMaghrib ? 1 : 0);
                      final calcScore = (dayRow.calcZuhrDone ? 1 : 0) +
                          (dayRow.calcMaghribDone ? 1 : 0) +
                          (dayRow.calcSleepDone ? 1 : 0);

                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedDayIndex = idx);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: EdgeInsetsDirectional.only(
                              end: idx < 6 ? 5 : 0,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? pal.turquoise
                                  : (isToday ? pal.goldSoft : pal.surface),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? pal.turquoise
                                    : (isToday ? pal.gold : pal.border),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  JalaliUtils.weekdayShort[idx],
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? Colors.white
                                        : pal.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  toPersianDigits(j.day),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? Colors.white
                                        : pal.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  toPersianDigits('$condScore/$calcScore'),
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? Colors.white.withValues(alpha: 0.9)
                                        : pal.turquoise,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),

                  // هدر روز انتخاب‌شده
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          JalaliUtils.formatFull(selectedDayKey),
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: pal.textPrimary,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _saveEntry(
                          selectedEntry.copyWith(
                            condFajr: true,
                            condZuhr: true,
                            condMaghrib: true,
                            calcZuhrDone: true,
                            calcMaghribDone: true,
                            calcSleepDone: true,
                          ),
                        ),
                        icon: const Icon(Icons.done_all_rounded, size: 17),
                        label: const Text('تیک همه امروز'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // بخش ۱: جدول مشارطه (۳ نماز)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: pal.turquoise.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.wb_twilight_rounded,
                              size: 18,
                              color: pal.turquoise,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '۱. مشارطه (تجدید عهد در ۳ نوبت نماز)',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: pal.turquoise,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _PrayerToggleChip(
                                label: 'نماز صبح',
                                checked: selectedEntry.condFajr,
                                pal: pal,
                                onTap: () => _saveEntry(
                                  selectedEntry.copyWith(
                                    condFajr: !selectedEntry.condFajr,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PrayerToggleChip(
                                label: 'نماز ظهر',
                                checked: selectedEntry.condZuhr,
                                pal: pal,
                                onTap: () => _saveEntry(
                                  selectedEntry.copyWith(
                                    condZuhr: !selectedEntry.condZuhr,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PrayerToggleChip(
                                label: 'نماز مغرب',
                                checked: selectedEntry.condMaghrib,
                                pal: pal,
                                onTap: () => _saveEntry(
                                  selectedEntry.copyWith(
                                    condMaghrib: !selectedEntry.condMaghrib,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // بخش ۲: جدول محاسبه (۳ ایستگاه روزانه + توضیح کوتاه)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: pal.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.fact_check_rounded,
                              size: 18,
                              color: pal.gold,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '۲. محاسبه نفس (ارزیابی و یادداشت کوتاه)',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: pal.gold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _MuhasabahRowCard(
                          title: 'محاسبه بعد از نماز ظهر',
                          done: selectedEntry.calcZuhrDone,
                          note: selectedEntry.calcZuhrNote,
                          pal: pal,
                          onToggle: () => _saveEntry(
                            selectedEntry.copyWith(
                              calcZuhrDone: !selectedEntry.calcZuhrDone,
                            ),
                          ),
                          onEditNote: () => _editCheckpointNote(
                            title: 'یادداشت محاسبه ظهر',
                            initialNote: selectedEntry.calcZuhrNote,
                            onSave: (note) => _saveEntry(
                              selectedEntry.copyWith(calcZuhrNote: note),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MuhasabahRowCard(
                          title: 'محاسبه بعد از نماز مغرب',
                          done: selectedEntry.calcMaghribDone,
                          note: selectedEntry.calcMaghribNote,
                          pal: pal,
                          onToggle: () => _saveEntry(
                            selectedEntry.copyWith(
                              calcMaghribDone: !selectedEntry.calcMaghribDone,
                            ),
                          ),
                          onEditNote: () => _editCheckpointNote(
                            title: 'یادداشت محاسبه مغرب',
                            initialNote: selectedEntry.calcMaghribNote,
                            onSave: (note) => _saveEntry(
                              selectedEntry.copyWith(calcMaghribNote: note),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MuhasabahRowCard(
                          title: 'محاسبه قبل از خواب',
                          done: selectedEntry.calcSleepDone,
                          note: selectedEntry.calcSleepNote,
                          pal: pal,
                          onToggle: () => _saveEntry(
                            selectedEntry.copyWith(
                              calcSleepDone: !selectedEntry.calcSleepDone,
                            ),
                          ),
                          onEditNote: () => _editCheckpointNote(
                            title: 'یادداشت محاسبه قبل از خواب',
                            initialNote: selectedEntry.calcSleepNote,
                            onSave: (note) => _saveEntry(
                              selectedEntry.copyWith(calcSleepNote: note),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // نمای کلی جدول هفتگی شنبه تا جمعه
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
                          'نمای کلی جدول هفته',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: pal.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...List.generate(7, (idx) {
                          final r = _entryFor(
                            weekEntries,
                            activeTopic,
                            activeSmallBite,
                            idx,
                          );
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 68,
                                  child: Text(
                                    JalaliUtils.weekdayNames[idx],
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: idx == _selectedDayIndex
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: idx == _selectedDayIndex
                                          ? pal.turquoise
                                          : pal.textSecondary,
                                    ),
                                  ),
                                ),
                                _MiniStatusDot(r.condFajr, 'ص', pal),
                                _MiniStatusDot(r.condZuhr, 'ظ', pal),
                                _MiniStatusDot(r.condMaghrib, 'م', pal),
                                const SizedBox(width: 8),
                                _MiniStatusDot(r.calcZuhrDone, 'م‌ظ', pal,
                                    isGold: true),
                                _MiniStatusDot(r.calcMaghribDone, 'م‌م', pal,
                                    isGold: true),
                                _MiniStatusDot(r.calcSleepDone, 'خ', pal,
                                    isGold: true),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _openAddTopicDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final topicCtrl = TextEditingController();
    final smallCtrl = TextEditingController();
    final habits = widget.controller.habits;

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
                    'موضوع جدید مشارطه و محاسبه',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  if (habits.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'انتخاب سریع از عادت‌های جدول الف:',
                      style: TextStyle(fontSize: 12, color: pal.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: habits.take(10).map((h) {
                        return ActionChip(
                          label: Text(h.title, style: const TextStyle(fontSize: 11.5)),
                          onPressed: () {
                            topicCtrl.text = h.title;
                            smallCtrl.text = h.smallBite;
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: topicCtrl,
                    decoration: const InputDecoration(
                      labelText: 'عنوان عادت سخت / ترک گناه',
                      hintText: 'مثلاً: کنترل خشم، ترک غیبت، حفظ زبان',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'عنوان را بنویسید'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: smallCtrl,
                    decoration: const InputDecoration(
                      labelText: 'لقمه کوچک (اختیاری)',
                      hintText: 'مثلاً: هنگام عصبانیت ۳ صلوات و خروج از فضا',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final topic = topicCtrl.text.trim();
                      final small = smallCtrl.text.trim();
                      await widget.controller.upsertMusharatahEntry(
                        MusharatahEntry(
                          weekStartDateKey: _weekStartKey,
                          topicTitle: topic,
                          smallBite: small,
                          dayIndex: _selectedDayIndex,
                          updatedAt: DateTime.now().toIso8601String(),
                        ),
                      );
                      if (mounted) {
                        setState(() => _selectedTopic = topic);
                      }
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (context.mounted) {
                        showAppToast(
                          context,
                          'موضوع «$topic» به این هفته اضافه شد.',
                        );
                      }
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('ثبت در هفته جاری'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    topicCtrl.dispose();
    smallCtrl.dispose();
  }

  Future<void> _editCheckpointNote({
    required String title,
    required String initialNote,
    required Future<void> Function(String note) onSave,
  }) async {
    final ctrl = TextEditingController(text: initialNote);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final pal = ctx.pal;
        return AlertDialog(
          backgroundColor: pal.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(title),
          content: TextField(
            controller: ctrl,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'چه نکته‌ای در این نوبت رخ داد؟ (اختیاری)',
            ),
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
        );
      },
    );
    ctrl.dispose();
    if (saved != null) {
      await onSave(saved);
    }
  }

  Future<void> _confirmDeleteWeekTopic(String topic) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف از این هفته'),
        content: Text('موضوع «$topic» در این هفته حذف شود؟'),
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
      await widget.controller.deleteMusharatahTopicWeek(_weekStartKey, topic);
      if (mounted) showAppToast(context, 'موضوع از این هفته حذف شد.');
    }
  }
}

class _WeekScoreBar extends StatelessWidget {
  final String title;
  final int count;
  final int total;
  final Color color;
  final AppPalette pal;

  const _WeekScoreBar({
    required this.title,
    required this.count,
    required this.total,
    required this.color,
    required this.pal,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: pal.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              toPersianDigits('$count / $total'),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 420),
            builder: (_, val, __) => LinearProgressIndicator(
              value: val,
              minHeight: 7,
              backgroundColor: pal.border.withValues(alpha: 0.4),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
      ],
    );
  }
}

class _PrayerToggleChip extends StatelessWidget {
  final String label;
  final bool checked;
  final AppPalette pal;
  final VoidCallback onTap;

  const _PrayerToggleChip({
    required this.label,
    required this.checked,
    required this.pal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: checked ? pal.turquoiseSoft : pal.surfaceWarm,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: checked ? pal.turquoise : pal.border,
            width: checked ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              checked ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              size: 20,
              color: checked ? pal.turquoise : pal.textMuted,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: checked ? FontWeight.w800 : FontWeight.w600,
                color: checked ? pal.turquoise : pal.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MuhasabahRowCard extends StatelessWidget {
  final String title;
  final bool done;
  final String note;
  final AppPalette pal;
  final VoidCallback onToggle;
  final VoidCallback onEditNote;

  const _MuhasabahRowCard({
    required this.title,
    required this.done,
    required this.note,
    required this.pal,
    required this.onToggle,
    required this.onEditNote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: done ? pal.goldSoft.withValues(alpha: 0.45) : pal.surfaceWarm,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: done ? pal.gold : pal.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onToggle,
                child: Row(
                  children: [
                    Icon(
                      done ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                      color: done ? pal.gold : pal.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: pal.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onEditNote,
                icon: Icon(
                  note.isEmpty
                      ? Icons.note_add_outlined
                      : Icons.edit_note_rounded,
                  size: 16,
                  color: pal.lapis,
                ),
                label: Text(
                  note.isEmpty ? 'یادداشت' : 'ویرایش نکته',
                  style: TextStyle(fontSize: 11.5, color: pal.lapis),
                ),
              ),
            ],
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 30),
              child: Text(
                note,
                style: TextStyle(
                  fontSize: 11.5,
                  color: pal.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniStatusDot extends StatelessWidget {
  final bool active;
  final String label;
  final AppPalette pal;
  final bool isGold;

  const _MiniStatusDot(this.active, this.label, this.pal, {this.isGold = false});

  @override
  Widget build(BuildContext context) {
    final activeColor = isGold ? pal.gold : pal.turquoise;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: active
              ? activeColor.withValues(alpha: 0.18)
              : pal.surfaceWarm,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: active ? activeColor : pal.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: active ? activeColor : pal.textMuted,
          ),
        ),
      ),
    );
  }
}
