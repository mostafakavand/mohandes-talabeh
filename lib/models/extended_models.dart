import 'dart:convert';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'models.dart';

/// ۱. جدول مشارطه و محاسبه (جلسه ۵۸ - هفتگی شنبه تا جمعه برای عادت‌های سخت/ترک گناه)
class MusharatahEntry {
  final int? id;
  final String weekStartDateKey; // شنبه هفته به فرمت YYYY-MM-DD
  final String topicTitle; // نام فرد انتخابی / عادت چالشی
  final String smallBite;
  final int dayIndex; // 0 = شنبه .. 6 = جمعه
  final bool condFajr;
  final bool condZuhr;
  final bool condMaghrib;
  final bool calcZuhrDone;
  final String calcZuhrNote;
  final bool calcMaghribDone;
  final String calcMaghribNote;
  final bool calcSleepDone;
  final String calcSleepNote;
  final String updatedAt;

  const MusharatahEntry({
    this.id,
    required this.weekStartDateKey,
    required this.topicTitle,
    this.smallBite = '',
    required this.dayIndex,
    this.condFajr = false,
    this.condZuhr = false,
    this.condMaghrib = false,
    this.calcZuhrDone = false,
    this.calcZuhrNote = '',
    this.calcMaghribDone = false,
    this.calcMaghribNote = '',
    this.calcSleepDone = false,
    this.calcSleepNote = '',
    required this.updatedAt,
  });

  MusharatahEntry copyWith({
    int? id,
    String? weekStartDateKey,
    String? topicTitle,
    String? smallBite,
    int? dayIndex,
    bool? condFajr,
    bool? condZuhr,
    bool? condMaghrib,
    bool? calcZuhrDone,
    String? calcZuhrNote,
    bool? calcMaghribDone,
    String? calcMaghribNote,
    bool? calcSleepDone,
    String? calcSleepNote,
    String? updatedAt,
  }) {
    return MusharatahEntry(
      id: id ?? this.id,
      weekStartDateKey: weekStartDateKey ?? this.weekStartDateKey,
      topicTitle: topicTitle ?? this.topicTitle,
      smallBite: smallBite ?? this.smallBite,
      dayIndex: dayIndex ?? this.dayIndex,
      condFajr: condFajr ?? this.condFajr,
      condZuhr: condZuhr ?? this.condZuhr,
      condMaghrib: condMaghrib ?? this.condMaghrib,
      calcZuhrDone: calcZuhrDone ?? this.calcZuhrDone,
      calcZuhrNote: calcZuhrNote ?? this.calcZuhrNote,
      calcMaghribDone: calcMaghribDone ?? this.calcMaghribDone,
      calcMaghribNote: calcMaghribNote ?? this.calcMaghribNote,
      calcSleepDone: calcSleepDone ?? this.calcSleepDone,
      calcSleepNote: calcSleepNote ?? this.calcSleepNote,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'week_start_key': weekStartDateKey,
        'topic_title': topicTitle,
        'small_bite': smallBite,
        'day_index': dayIndex,
        'cond_fajr': condFajr ? 1 : 0,
        'cond_zuhr': condZuhr ? 1 : 0,
        'cond_maghrib': condMaghrib ? 1 : 0,
        'calc_zuhr_done': calcZuhrDone ? 1 : 0,
        'calc_zuhr_note': calcZuhrNote,
        'calc_maghrib_done': calcMaghribDone ? 1 : 0,
        'calc_maghrib_note': calcMaghribNote,
        'calc_sleep_done': calcSleepDone ? 1 : 0,
        'calc_sleep_note': calcSleepNote,
        'updated_at': updatedAt,
      };

  factory MusharatahEntry.fromMap(Map<String, dynamic> map) => MusharatahEntry(
        id: map['id'] as int?,
        weekStartDateKey: map['week_start_key'] as String,
        topicTitle: map['topic_title'] as String,
        smallBite: (map['small_bite'] as String?) ?? '',
        dayIndex: map['day_index'] as int,
        condFajr: (map['cond_fajr'] as int? ?? 0) == 1,
        condZuhr: (map['cond_zuhr'] as int? ?? 0) == 1,
        condMaghrib: (map['cond_maghrib'] as int? ?? 0) == 1,
        calcZuhrDone: (map['calc_zuhr_done'] as int? ?? 0) == 1,
        calcZuhrNote: (map['calc_zuhr_note'] as String?) ?? '',
        calcMaghribDone: (map['calc_maghrib_done'] as int? ?? 0) == 1,
        calcMaghribNote: (map['calc_maghrib_note'] as String?) ?? '',
        calcSleepDone: (map['calc_sleep_done'] as int? ?? 0) == 1,
        calcSleepNote: (map['calc_sleep_note'] as String?) ?? '',
        updatedAt: map['updated_at'] as String,
      );
}

/// ۲. جداول ملکه‌سازی (۹ چله = ۳۶۰ روز) و تثبیت (حفظ دائمی ملکه) - جلسات ۷۷ و ۷۹
enum MasteryTrackType {
  mastery,
  stabilization;

  String get dbValue => name;

  static MasteryTrackType fromDb(String v) => v == 'stabilization'
      ? MasteryTrackType.stabilization
      : MasteryTrackType.mastery;
}

class MasteryTrack {
  static const int totalChelles = 9;
  static const int totalDays = 360; // 9 × 40

  final int? id;
  final int? habitId;
  final MasteryTrackType trackType;
  final String title;
  final String finalBite;
  final String specialBite;
  final String emergencyBite;
  final String startDate;
  final int attemptNumber;
  final CycleStatus status;
  final String createdAt;

  const MasteryTrack({
    this.id,
    this.habitId,
    required this.trackType,
    required this.title,
    required this.finalBite,
    this.specialBite = '',
    this.emergencyBite = 'ندارد',
    required this.startDate,
    this.attemptNumber = 1,
    this.status = CycleStatus.active,
    required this.createdAt,
  });

  bool get hasEmergencyBite =>
      emergencyBite.trim().isNotEmpty && emergencyBite.trim() != 'ندارد';

  bool get hasSpecialBite =>
      specialBite.trim().isNotEmpty && specialBite.trim() != 'ندارد';

  MasteryTrack copyWith({
    int? id,
    int? habitId,
    MasteryTrackType? trackType,
    String? title,
    String? finalBite,
    String? specialBite,
    String? emergencyBite,
    String? startDate,
    int? attemptNumber,
    CycleStatus? status,
    String? createdAt,
  }) {
    return MasteryTrack(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      trackType: trackType ?? this.trackType,
      title: title ?? this.title,
      finalBite: finalBite ?? this.finalBite,
      specialBite: specialBite ?? this.specialBite,
      emergencyBite: emergencyBite ?? this.emergencyBite,
      startDate: startDate ?? this.startDate,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'habit_id': habitId,
        'track_type': trackType.dbValue,
        'title': title,
        'final_bite': finalBite,
        'special_bite': specialBite,
        'emergency_bite': emergencyBite,
        'start_date': startDate,
        'attempt_number': attemptNumber,
        'status': status.dbValue,
        'created_at': createdAt,
      };

  factory MasteryTrack.fromMap(Map<String, dynamic> map) => MasteryTrack(
        id: map['id'] as int?,
        habitId: map['habit_id'] as int?,
        trackType: MasteryTrackType.fromDb(map['track_type'] as String),
        title: map['title'] as String,
        finalBite: map['final_bite'] as String,
        specialBite: (map['special_bite'] as String?) ?? '',
        emergencyBite: (map['emergency_bite'] as String?) ?? 'ندارد',
        startDate: map['start_date'] as String,
        attemptNumber: (map['attempt_number'] as int?) ?? 1,
        status: CycleStatus.fromDb(map['status'] as String),
        createdAt: map['created_at'] as String,
      );
}

class MasteryDayLog {
  final int? id;
  final int trackId;
  final int dayNumber; // 1..360
  final String dateKey;
  final BiteType biteType;
  final String updatedAt;

  const MasteryDayLog({
    this.id,
    required this.trackId,
    required this.dayNumber,
    required this.dateKey,
    required this.biteType,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'track_id': trackId,
        'day_number': dayNumber,
        'date_key': dateKey,
        'bite_type': biteType.dbValue,
        'updated_at': updatedAt,
      };

  factory MasteryDayLog.fromMap(Map<String, dynamic> map) => MasteryDayLog(
        id: map['id'] as int?,
        trackId: map['track_id'] as int,
        dayNumber: map['day_number'] as int,
        dateKey: map['date_key'] as String,
        biteType: BiteType.fromDb(map['bite_type'] as String),
        updatedAt: map['updated_at'] as String,
      );
}

/// ۳. جدول مدیریت مالی (جلسه ۲۶۲ - مخارج و تصمیم تثبیت / تغییر / حذف)
enum FinanceDecision {
  keep,
  change,
  delete;

  String get dbValue => name;

  String get label {
    switch (this) {
      case FinanceDecision.keep:
        return 'تثبیت';
      case FinanceDecision.change:
        return 'تغییر';
      case FinanceDecision.delete:
        return 'حذف';
    }
  }

  Color get color {
    switch (this) {
      case FinanceDecision.keep:
        return AppColors.smallBite;
      case FinanceDecision.change:
        return AppColors.specialBite;
      case FinanceDecision.delete:
        return AppColors.danger;
    }
  }

  static FinanceDecision fromDb(String v) => FinanceDecision.values.firstWhere(
        (e) => e.name == v,
        orElse: () => FinanceDecision.keep,
      );
}

class FinanceExpenseItem {
  final int? id;
  final String title;
  final int amountToman;
  final String dateKey;
  final FinanceDecision decision;
  final String note;
  final String createdAt;

  const FinanceExpenseItem({
    this.id,
    required this.title,
    required this.amountToman,
    required this.dateKey,
    required this.decision,
    this.note = '',
    required this.createdAt,
  });

  FinanceExpenseItem copyWith({
    int? id,
    String? title,
    int? amountToman,
    String? dateKey,
    FinanceDecision? decision,
    String? note,
    String? createdAt,
  }) {
    return FinanceExpenseItem(
      id: id ?? this.id,
      title: title ?? this.title,
      amountToman: amountToman ?? this.amountToman,
      dateKey: dateKey ?? this.dateKey,
      decision: decision ?? this.decision,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'amount_toman': amountToman,
        'date_key': dateKey,
        'decision': decision.dbValue,
        'note': note,
        'created_at': createdAt,
      };

  factory FinanceExpenseItem.fromMap(Map<String, dynamic> map) =>
      FinanceExpenseItem(
        id: map['id'] as int?,
        title: map['title'] as String,
        amountToman: (map['amount_toman'] as int?) ?? 0,
        dateKey: map['date_key'] as String,
        decision: FinanceDecision.fromDb(map['decision'] as String),
        note: (map['note'] as String?) ?? '',
        createdAt: map['created_at'] as String,
      );
}

/// ۴. جدول هدف‌نویسی سه‌ماهه و محاسبه آن (جلسات ۳۳۴ و ۳۳۸)
class DomainQuarterGoals {
  final String goalM1;
  final String goalM2;
  final String goalM3;
  final String calcM1;
  final String calcM2;
  final String calcM3;
  final String finalConclusion;

  const DomainQuarterGoals({
    this.goalM1 = '',
    this.goalM2 = '',
    this.goalM3 = '',
    this.calcM1 = '',
    this.calcM2 = '',
    this.calcM3 = '',
    this.finalConclusion = '',
  });

  DomainQuarterGoals copyWith({
    String? goalM1,
    String? goalM2,
    String? goalM3,
    String? calcM1,
    String? calcM2,
    String? calcM3,
    String? finalConclusion,
  }) {
    return DomainQuarterGoals(
      goalM1: goalM1 ?? this.goalM1,
      goalM2: goalM2 ?? this.goalM2,
      goalM3: goalM3 ?? this.goalM3,
      calcM1: calcM1 ?? this.calcM1,
      calcM2: calcM2 ?? this.calcM2,
      calcM3: calcM3 ?? this.calcM3,
      finalConclusion: finalConclusion ?? this.finalConclusion,
    );
  }

  Map<String, dynamic> toJson() => {
        'goal_m1': goalM1,
        'goal_m2': goalM2,
        'goal_m3': goalM3,
        'calc_m1': calcM1,
        'calc_m2': calcM2,
        'calc_m3': calcM3,
        'final_conclusion': finalConclusion,
      };

  factory DomainQuarterGoals.fromJson(Map<String, dynamic> j) =>
      DomainQuarterGoals(
        goalM1: (j['goal_m1'] as String?) ?? '',
        goalM2: (j['goal_m2'] as String?) ?? '',
        goalM3: (j['goal_m3'] as String?) ?? '',
        calcM1: (j['calc_m1'] as String?) ?? '',
        calcM2: (j['calc_m2'] as String?) ?? '',
        calcM3: (j['calc_m3'] as String?) ?? '',
        finalConclusion: (j['final_conclusion'] as String?) ?? '',
      );
}

class QuarterlyPlan {
  final int? id;
  final String quarterTitle;
  final String dateKey;
  final DomainQuarterGoals godRelation; // ارتباط با خداوند
  final DomainQuarterGoals business; // کسب و کار
  final DomainQuarterGoals recreation; // تفریحات
  final String createdAt;

  const QuarterlyPlan({
    this.id,
    required this.quarterTitle,
    required this.dateKey,
    this.godRelation = const DomainQuarterGoals(),
    this.business = const DomainQuarterGoals(),
    this.recreation = const DomainQuarterGoals(),
    required this.createdAt,
  });

  QuarterlyPlan copyWith({
    int? id,
    String? quarterTitle,
    String? dateKey,
    DomainQuarterGoals? godRelation,
    DomainQuarterGoals? business,
    DomainQuarterGoals? recreation,
    String? createdAt,
  }) {
    return QuarterlyPlan(
      id: id ?? this.id,
      quarterTitle: quarterTitle ?? this.quarterTitle,
      dateKey: dateKey ?? this.dateKey,
      godRelation: godRelation ?? this.godRelation,
      business: business ?? this.business,
      recreation: recreation ?? this.recreation,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'quarter_title': quarterTitle,
        'date_key': dateKey,
        'god_json': jsonEncode(godRelation.toJson()),
        'business_json': jsonEncode(business.toJson()),
        'recreation_json': jsonEncode(recreation.toJson()),
        'created_at': createdAt,
      };

  factory QuarterlyPlan.fromMap(Map<String, dynamic> map) => QuarterlyPlan(
        id: map['id'] as int?,
        quarterTitle: map['quarter_title'] as String,
        dateKey: map['date_key'] as String,
        godRelation: DomainQuarterGoals.fromJson(
          jsonDecode((map['god_json'] as String?) ?? '{}')
              as Map<String, dynamic>,
        ),
        business: DomainQuarterGoals.fromJson(
          jsonDecode((map['business_json'] as String?) ?? '{}')
              as Map<String, dynamic>,
        ),
        recreation: DomainQuarterGoals.fromJson(
          jsonDecode((map['recreation_json'] as String?) ?? '{}')
              as Map<String, dynamic>,
        ),
        createdAt: map['created_at'] as String,
      );
}

/// ۵. جداول برنامه‌ریزی سالیانه (شمسی و قمری) و محاسبه سالیانه - جلسات ۳۴۱ و ۳۴۵
enum YearlyCalendarType {
  jalali,
  hijri;

  String get dbValue => name;

  static YearlyCalendarType fromDb(String v) =>
      v == 'hijri' ? YearlyCalendarType.hijri : YearlyCalendarType.jalali;
}

class YearlyPlannerConstants {
  YearlyPlannerConstants._();

  static const List<String> jalaliMonths = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  /// ترتیب ماه‌های قمری طبق صفحه ۱۵ پی‌دی‌اف دوره (از رمضان تا شعبان)
  static const List<String> hijriMonths = [
    'رمضان',
    'شوال',
    'ذیقعده',
    'ذیحجه',
    'محرم',
    'صفر',
    'ربیع‌الاول',
    'ربیع‌الثانی',
    'جمادی‌الاول',
    'جمادی‌الثانی',
    'رجب',
    'شعبان',
  ];
}

class MonthPlanCell {
  final String text;
  final bool done;

  const MonthPlanCell({this.text = '', this.done = false});

  Map<String, dynamic> toJson() => {'text': text, 'done': done};

  factory MonthPlanCell.fromJson(Map<String, dynamic> j) => MonthPlanCell(
        text: (j['text'] as String?) ?? '',
        done: (j['done'] as bool?) ?? false,
      );
}

class YearlyPlanRow {
  final int? id;
  final YearlyCalendarType calendarType;
  final String yearLabel;
  final String title;
  final Map<int, MonthPlanCell> months; // کلید ۱ تا ۱۲
  final String createdAt;

  const YearlyPlanRow({
    this.id,
    required this.calendarType,
    required this.yearLabel,
    required this.title,
    this.months = const {},
    required this.createdAt,
  });

  YearlyPlanRow copyWith({
    int? id,
    YearlyCalendarType? calendarType,
    String? yearLabel,
    String? title,
    Map<int, MonthPlanCell>? months,
    String? createdAt,
  }) {
    return YearlyPlanRow(
      id: id ?? this.id,
      calendarType: calendarType ?? this.calendarType,
      yearLabel: yearLabel ?? this.yearLabel,
      title: title ?? this.title,
      months: months ?? this.months,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    final encodedMap = {
      for (final e in months.entries) '${e.key}': e.value.toJson(),
    };
    return {
      if (id != null) 'id': id,
      'calendar_type': calendarType.dbValue,
      'year_label': yearLabel,
      'title': title,
      'months_json': jsonEncode(encodedMap),
      'created_at': createdAt,
    };
  }

  factory YearlyPlanRow.fromMap(Map<String, dynamic> map) {
    final raw = jsonDecode((map['months_json'] as String?) ?? '{}')
        as Map<String, dynamic>;
    final parsed = <int, MonthPlanCell>{};
    for (final entry in raw.entries) {
      final k = int.tryParse(entry.key);
      if (k != null && entry.value is Map<String, dynamic>) {
        parsed[k] = MonthPlanCell.fromJson(entry.value as Map<String, dynamic>);
      }
    }
    return YearlyPlanRow(
      id: map['id'] as int?,
      calendarType: YearlyCalendarType.fromDb(map['calendar_type'] as String),
      yearLabel: map['year_label'] as String,
      title: map['title'] as String,
      months: parsed,
      createdAt: map['created_at'] as String,
    );
  }
}

class YearlyReview {
  final int? id;
  final String yearLabel;
  final String godVictories;
  final String godDefeats;
  final String livelihoodVictories;
  final String livelihoodDefeats;
  final String halalVictories;
  final String halalDefeats;
  final String updatedAt;

  const YearlyReview({
    this.id,
    required this.yearLabel,
    this.godVictories = '',
    this.godDefeats = '',
    this.livelihoodVictories = '',
    this.livelihoodDefeats = '',
    this.halalVictories = '',
    this.halalDefeats = '',
    required this.updatedAt,
  });

  YearlyReview copyWith({
    int? id,
    String? yearLabel,
    String? godVictories,
    String? godDefeats,
    String? livelihoodVictories,
    String? livelihoodDefeats,
    String? halalVictories,
    String? halalDefeats,
    String? updatedAt,
  }) {
    return YearlyReview(
      id: id ?? this.id,
      yearLabel: yearLabel ?? this.yearLabel,
      godVictories: godVictories ?? this.godVictories,
      godDefeats: godDefeats ?? this.godDefeats,
      livelihoodVictories: livelihoodVictories ?? this.livelihoodVictories,
      livelihoodDefeats: livelihoodDefeats ?? this.livelihoodDefeats,
      halalVictories: halalVictories ?? this.halalVictories,
      halalDefeats: halalDefeats ?? this.halalDefeats,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'year_label': yearLabel,
        'god_victories': godVictories,
        'god_defeats': godDefeats,
        'livelihood_victories': livelihoodVictories,
        'livelihood_defeats': livelihoodDefeats,
        'halal_victories': halalVictories,
        'halal_defeats': halalDefeats,
        'updated_at': updatedAt,
      };

  factory YearlyReview.fromMap(Map<String, dynamic> map) => YearlyReview(
        id: map['id'] as int?,
        yearLabel: map['year_label'] as String,
        godVictories: (map['god_victories'] as String?) ?? '',
        godDefeats: (map['god_defeats'] as String?) ?? '',
        livelihoodVictories: (map['livelihood_victories'] as String?) ?? '',
        livelihoodDefeats: (map['livelihood_defeats'] as String?) ?? '',
        halalVictories: (map['halal_victories'] as String?) ?? '',
        halalDefeats: (map['halal_defeats'] as String?) ?? '',
        updatedAt: map['updated_at'] as String,
      );
}

/// ۶. جدول برنامه‌ریزی روزانه بر اساس ۳ بازه اذان و تحلیل روز (جلسه ۳۶۴)
enum DailyTimeSlot {
  morning, // اذان صبح تا ظهر
  afternoon, // اذان ظهر تا مغرب
  evening; // اذان مغرب تا خواب

  String get dbValue => name;

  String get label {
    switch (this) {
      case DailyTimeSlot.morning:
        return 'اذان صبح تا ظهر';
      case DailyTimeSlot.afternoon:
        return 'اذان ظهر تا مغرب';
      case DailyTimeSlot.evening:
        return 'اذان مغرب تا خواب';
    }
  }

  static DailyTimeSlot fromDb(String v) => DailyTimeSlot.values.firstWhere(
        (e) => e.name == v,
        orElse: () => DailyTimeSlot.morning,
      );
}

enum DailyTaskStatus {
  pending,
  done,
  deleted,
  later;

  String get dbValue => name;

  String get label {
    switch (this) {
      case DailyTaskStatus.pending:
        return 'در انتظار';
      case DailyTaskStatus.done:
        return 'انجام شد';
      case DailyTaskStatus.deleted:
        return 'حذف شد';
      case DailyTaskStatus.later:
        return 'بعداً';
    }
  }

  Color get color {
    switch (this) {
      case DailyTaskStatus.pending:
        return AppColors.textSecondary;
      case DailyTaskStatus.done:
        return AppColors.smallBite;
      case DailyTaskStatus.deleted:
        return AppColors.danger;
      case DailyTaskStatus.later:
        return AppColors.lapis;
    }
  }

  static DailyTaskStatus fromDb(String v) => DailyTaskStatus.values.firstWhere(
        (e) => e.name == v,
        orElse: () => DailyTaskStatus.pending,
      );
}

class DailyPlanTask {
  final int? id;
  final String dateKey;
  final DailyTimeSlot slot;
  final String title;
  final String predictedTime;
  final String actualTime;
  final DailyTaskStatus status;
  final String createdAt;

  const DailyPlanTask({
    this.id,
    required this.dateKey,
    required this.slot,
    required this.title,
    this.predictedTime = '',
    this.actualTime = '',
    this.status = DailyTaskStatus.pending,
    required this.createdAt,
  });

  DailyPlanTask copyWith({
    int? id,
    String? dateKey,
    DailyTimeSlot? slot,
    String? title,
    String? predictedTime,
    String? actualTime,
    DailyTaskStatus? status,
    String? createdAt,
  }) {
    return DailyPlanTask(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      slot: slot ?? this.slot,
      title: title ?? this.title,
      predictedTime: predictedTime ?? this.predictedTime,
      actualTime: actualTime ?? this.actualTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'date_key': dateKey,
        'slot': slot.dbValue,
        'title': title,
        'predicted_time': predictedTime,
        'actual_time': actualTime,
        'status': status.dbValue,
        'created_at': createdAt,
      };

  factory DailyPlanTask.fromMap(Map<String, dynamic> map) => DailyPlanTask(
        id: map['id'] as int?,
        dateKey: map['date_key'] as String,
        slot: DailyTimeSlot.fromDb(map['slot'] as String),
        title: map['title'] as String,
        predictedTime: (map['predicted_time'] as String?) ?? '',
        actualTime: (map['actual_time'] as String?) ?? '',
        status: DailyTaskStatus.fromDb(map['status'] as String),
        createdAt: map['created_at'] as String,
      );
}

class DailyPlanReflection {
  final String dateKey;
  final String doneAnalysis;
  final String deletedAnalysis;
  final String laterAnalysis;
  final String daySummary;
  final String updatedAt;

  const DailyPlanReflection({
    required this.dateKey,
    this.doneAnalysis = '',
    this.deletedAnalysis = '',
    this.laterAnalysis = '',
    this.daySummary = '',
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'date_key': dateKey,
        'done_analysis': doneAnalysis,
        'deleted_analysis': deletedAnalysis,
        'later_analysis': laterAnalysis,
        'day_summary': daySummary,
        'updated_at': updatedAt,
      };

  factory DailyPlanReflection.fromMap(Map<String, dynamic> map) =>
      DailyPlanReflection(
        dateKey: map['date_key'] as String,
        doneAnalysis: (map['done_analysis'] as String?) ?? '',
        deletedAnalysis: (map['deleted_analysis'] as String?) ?? '',
        laterAnalysis: (map['later_analysis'] as String?) ?? '',
        daySummary: (map['day_summary'] as String?) ?? '',
        updatedAt: map['updated_at'] as String,
      );
}
