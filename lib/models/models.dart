import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum BiteType {
  small,
  special,
  emergency,
  missed;

  String get dbValue => name;

  String get label {
    switch (this) {
      case BiteType.small:
        return 'لقمه کوچک';
      case BiteType.special:
        return 'لقمه ویژه';
      case BiteType.emergency:
        return 'لقمه اضطراری';
      case BiteType.missed:
        return 'انجام نشده';
    }
  }

  String get shortLabel {
    switch (this) {
      case BiteType.small:
        return 'کوچک';
      case BiteType.special:
        return 'ویژه';
      case BiteType.emergency:
        return 'اضطراری';
      case BiteType.missed:
        return 'نشد';
    }
  }

  Color get color {
    switch (this) {
      case BiteType.small:
        return AppColors.smallBite;
      case BiteType.special:
        return AppColors.specialBite;
      case BiteType.emergency:
        return AppColors.emergencyBite;
      case BiteType.missed:
        return AppColors.danger;
    }
  }

  Color get softColor {
    switch (this) {
      case BiteType.small:
        return AppColors.smallBiteSoft;
      case BiteType.special:
        return AppColors.specialBiteSoft;
      case BiteType.emergency:
        return AppColors.emergencyBiteSoft;
      case BiteType.missed:
        return AppColors.dangerSoft;
    }
  }

  IconData get icon {
    switch (this) {
      case BiteType.small:
        return Icons.check_circle_rounded;
      case BiteType.special:
        return Icons.auto_awesome_rounded;
      case BiteType.emergency:
        return Icons.bolt_rounded;
      case BiteType.missed:
        return Icons.cancel_rounded;
    }
  }

  bool get isCompleted =>
      this == BiteType.small ||
      this == BiteType.special ||
      this == BiteType.emergency;

  static BiteType fromDb(String value) {
    return BiteType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => BiteType.small,
    );
  }
}

enum CycleStatus {
  active,
  completed,
  broken;

  String get dbValue => name;

  static CycleStatus fromDb(String value) {
    return CycleStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CycleStatus.active,
    );
  }
}

class Habit {
  final int? id;
  final String title;
  final String category;
  final String smallBite;
  final String specialBite;
  final String emergencyBite;
  final String finalBite;
  final String createdAt;
  final bool isArchived;
  final int initialFailures;

  const Habit({
    this.id,
    required this.title,
    required this.category,
    required this.smallBite,
    required this.specialBite,
    required this.emergencyBite,
    this.finalBite = '',
    required this.createdAt,
    this.isArchived = false,
    this.initialFailures = 0,
  });

  bool get hasEmergencyBite =>
      emergencyBite.trim().isNotEmpty && emergencyBite.trim() != 'ندارد';

  Habit copyWith({
    int? id,
    String? title,
    String? category,
    String? smallBite,
    String? specialBite,
    String? emergencyBite,
    String? finalBite,
    String? createdAt,
    bool? isArchived,
    int? initialFailures,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      smallBite: smallBite ?? this.smallBite,
      specialBite: specialBite ?? this.specialBite,
      emergencyBite: emergencyBite ?? this.emergencyBite,
      finalBite: finalBite ?? this.finalBite,
      createdAt: createdAt ?? this.createdAt,
      isArchived: isArchived ?? this.isArchived,
      initialFailures: initialFailures ?? this.initialFailures,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'category': category,
        'small_bite': smallBite,
        'special_bite': specialBite,
        'emergency_bite': emergencyBite,
        'final_bite': finalBite,
        'created_at': createdAt,
        'is_archived': isArchived ? 1 : 0,
        'initial_failures': initialFailures,
      };

  factory Habit.fromMap(Map<String, dynamic> map) => Habit(
        id: map['id'] as int?,
        title: map['title'] as String,
        category: (map['category'] as String?) ?? 'عمومی',
        smallBite: map['small_bite'] as String,
        specialBite: map['special_bite'] as String,
        emergencyBite: map['emergency_bite'] as String,
        finalBite: (map['final_bite'] as String?) ?? '',
        createdAt: map['created_at'] as String,
        isArchived: (map['is_archived'] as int? ?? 0) == 1,
        initialFailures: (map['initial_failures'] as int?) ?? 0,
      );
}

class ChelleCycle {
  static const int totalDays = 40;
  static const int maxSpecialBites = 7;
  static const int maxEmergencyBites = 1;

  final int? id;
  final int habitId;
  final int cycleNumber;
  final int attemptNumber;
  final String startDate;
  final String? endDate;
  final CycleStatus status;
  final String smallBite;
  final String specialBite;
  final String emergencyBite;
  final String createdAt;
  final int baselineDay;

  const ChelleCycle({
    this.id,
    required this.habitId,
    required this.cycleNumber,
    required this.attemptNumber,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.smallBite,
    required this.specialBite,
    required this.emergencyBite,
    required this.createdAt,
    this.baselineDay = 1,
  });

  bool get hasEmergencyBite =>
      emergencyBite.trim().isNotEmpty && emergencyBite.trim() != 'ندارد';

  ChelleCycle copyWith({
    int? id,
    int? habitId,
    int? cycleNumber,
    int? attemptNumber,
    String? startDate,
    String? endDate,
    bool clearEndDate = false,
    CycleStatus? status,
    String? smallBite,
    String? specialBite,
    String? emergencyBite,
    String? createdAt,
    int? baselineDay,
  }) {
    return ChelleCycle(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      cycleNumber: cycleNumber ?? this.cycleNumber,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      status: status ?? this.status,
      smallBite: smallBite ?? this.smallBite,
      specialBite: specialBite ?? this.specialBite,
      emergencyBite: emergencyBite ?? this.emergencyBite,
      createdAt: createdAt ?? this.createdAt,
      baselineDay: baselineDay ?? this.baselineDay,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'habit_id': habitId,
        'cycle_number': cycleNumber,
        'attempt_number': attemptNumber,
        'start_date': startDate,
        'end_date': endDate,
        'status': status.dbValue,
        'small_bite': smallBite,
        'special_bite': specialBite,
        'emergency_bite': emergencyBite,
        'created_at': createdAt,
        'baseline_day': baselineDay,
      };

  factory ChelleCycle.fromMap(Map<String, dynamic> map) => ChelleCycle(
        id: map['id'] as int?,
        habitId: map['habit_id'] as int,
        cycleNumber: map['cycle_number'] as int,
        attemptNumber: map['attempt_number'] as int,
        startDate: map['start_date'] as String,
        endDate: map['end_date'] as String?,
        status: CycleStatus.fromDb(map['status'] as String),
        smallBite: map['small_bite'] as String,
        specialBite: map['special_bite'] as String,
        emergencyBite: map['emergency_bite'] as String,
        createdAt: map['created_at'] as String,
        baselineDay: (map['baseline_day'] as int?) ?? 1,
      );
}

class HabitLog {
  final int? id;
  final int habitId;
  final int cycleId;
  final String dateKey;
  final BiteType biteType;
  final String updatedAt;
  final String? note;

  const HabitLog({
    this.id,
    required this.habitId,
    required this.cycleId,
    required this.dateKey,
    required this.biteType,
    required this.updatedAt,
    this.note,
  });

  HabitLog copyWith({
    int? id,
    int? habitId,
    int? cycleId,
    String? dateKey,
    BiteType? biteType,
    String? updatedAt,
    String? note,
    bool clearNote = false,
  }) {
    return HabitLog(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      cycleId: cycleId ?? this.cycleId,
      dateKey: dateKey ?? this.dateKey,
      biteType: biteType ?? this.biteType,
      updatedAt: updatedAt ?? this.updatedAt,
      note: clearNote ? null : (note ?? this.note),
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'habit_id': habitId,
        'cycle_id': cycleId,
        'date_key': dateKey,
        'bite_type': biteType.dbValue,
        'updated_at': updatedAt,
        'note': note,
      };

  factory HabitLog.fromMap(Map<String, dynamic> map) => HabitLog(
        id: map['id'] as int?,
        habitId: map['habit_id'] as int,
        cycleId: map['cycle_id'] as int,
        dateKey: map['date_key'] as String,
        biteType: BiteType.fromDb(map['bite_type'] as String),
        updatedAt: map['updated_at'] as String,
        note: map['note'] as String?,
      );
}

class AppSettings {
  final bool notificationEnabled;
  final int notificationHour;
  final int notificationMinute;
  final String? lastBackupAt;
  final bool onboardingCompleted;
  final int analysisIntervalDays;
  final String themeMode; // 'light', 'dark', 'system'
  final String? appPin; // 4-digit optional PIN
  final String? recoveryQuestion;
  final String? recoveryAnswer;
  final String? lastBackupReminderDismissedAt;

  const AppSettings({
    this.notificationEnabled = true,
    this.notificationHour = 22,
    this.notificationMinute = 0,
    this.lastBackupAt,
    this.onboardingCompleted = false,
    this.analysisIntervalDays = 10,
    this.themeMode = 'light',
    this.appPin,
    this.recoveryQuestion,
    this.recoveryAnswer,
    this.lastBackupReminderDismissedAt,
  });

  bool get isLockEnabled => appPin != null && appPin!.length == 4;

  bool get hasRecoveryQuestion =>
      (recoveryQuestion ?? '').trim().isNotEmpty &&
      (recoveryAnswer ?? '').trim().isNotEmpty;

  static String normalizeRecoveryAnswer(String raw) {
    var s = raw
        .trim()
        .toLowerCase()
        .replaceAll('\u064A', '\u06CC')
        .replaceAll('\u0643', '\u06A9')
        .replaceAll('\u200c', ' ');
    const faDigits = '۰۱۲۳۴۵۶۷۸۹';
    const arDigits = '٠١٢٣٤٥٦٧٨٩';
    for (var i = 0; i < 10; i++) {
      s = s.replaceAll(faDigits[i], '$i').replaceAll(arDigits[i], '$i');
    }
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  AppSettings copyWith({
    bool? notificationEnabled,
    int? notificationHour,
    int? notificationMinute,
    String? lastBackupAt,
    bool clearLastBackupAt = false,
    bool? onboardingCompleted,
    int? analysisIntervalDays,
    String? themeMode,
    String? appPin,
    String? recoveryQuestion,
    String? recoveryAnswer,
    bool clearAppPin = false,
    String? lastBackupReminderDismissedAt,
  }) {
    return AppSettings(
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
      lastBackupAt:
          clearLastBackupAt ? null : (lastBackupAt ?? this.lastBackupAt),
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      analysisIntervalDays:
          (analysisIntervalDays ?? this.analysisIntervalDays).clamp(2, 40),
      themeMode: themeMode ?? this.themeMode,
      appPin: clearAppPin ? null : (appPin ?? this.appPin),
      recoveryQuestion:
          clearAppPin ? null : (recoveryQuestion ?? this.recoveryQuestion),
      recoveryAnswer:
          clearAppPin ? null : (recoveryAnswer ?? this.recoveryAnswer),
      lastBackupReminderDismissedAt:
          lastBackupReminderDismissedAt ?? this.lastBackupReminderDismissedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'notification_enabled': notificationEnabled,
        'notification_hour': notificationHour,
        'notification_minute': notificationMinute,
        'last_backup_at': lastBackupAt,
        'onboarding_completed': onboardingCompleted,
        'analysis_interval_days': analysisIntervalDays,
        'theme_mode': themeMode,
        'app_pin': appPin,
        'recovery_question': recoveryQuestion,
        'recovery_answer': recoveryAnswer,
        'last_backup_reminder_dismissed_at': lastBackupReminderDismissedAt,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        notificationEnabled: (json['notification_enabled'] as bool?) ?? true,
        notificationHour: (json['notification_hour'] as int?) ?? 22,
        notificationMinute: (json['notification_minute'] as int?) ?? 0,
        lastBackupAt: json['last_backup_at'] as String?,
        onboardingCompleted: (json['onboarding_completed'] as bool?) ?? false,
        analysisIntervalDays:
            ((json['analysis_interval_days'] as int?) ?? 10).clamp(2, 40),
        themeMode: (json['theme_mode'] as String?) ?? 'light',
        appPin: json['app_pin'] as String?,
        recoveryQuestion: json['recovery_question'] as String?,
        recoveryAnswer: json['recovery_answer'] as String?,
        lastBackupReminderDismissedAt:
            json['last_backup_reminder_dismissed_at'] as String?,
      );
}

class SmartHabitInsights {
  final int longestStreakDays;
  final String? weakestWeekdayLabel;
  final int weakestWeekdayCount;
  final String? weakestQuarterLabel;
  final int weakestQuarterCount;
  final String? topSatanTactic;
  final int topSatanTacticCount;
  final int totalNotesCount;

  const SmartHabitInsights({
    required this.longestStreakDays,
    this.weakestWeekdayLabel,
    this.weakestWeekdayCount = 0,
    this.weakestQuarterLabel,
    this.weakestQuarterCount = 0,
    this.topSatanTactic,
    this.topSatanTacticCount = 0,
    this.totalNotesCount = 0,
  });
}

class HabitCycleProgress {
  final Habit habit;
  final ChelleCycle cycle;
  final int currentDayNumber;
  final int completedDaysInCycle;
  final int smallUsed;
  final int specialUsed;
  final int emergencyUsed;
  final int failuresCount;
  final int completedChellesCount;

  const HabitCycleProgress({
    required this.habit,
    required this.cycle,
    required this.currentDayNumber,
    required this.completedDaysInCycle,
    required this.smallUsed,
    required this.specialUsed,
    required this.emergencyUsed,
    required this.failuresCount,
    required this.completedChellesCount,
  });

  int get specialRemaining =>
      (ChelleCycle.maxSpecialBites - specialUsed).clamp(0, ChelleCycle.maxSpecialBites);

  int get emergencyRemaining =>
      (ChelleCycle.maxEmergencyBites - emergencyUsed).clamp(0, ChelleCycle.maxEmergencyBites);
}

class PendingResetItem {
  final Habit habit;
  final ChelleCycle cycle;
  final List<String> missingDates;

  const PendingResetItem({
    required this.habit,
    required this.cycle,
    required this.missingDates,
  });
}

class PendingNextChelleItem {
  final Habit habit;
  final ChelleCycle completedCycle;

  const PendingNextChelleItem({
    required this.habit,
    required this.completedCycle,
  });
}

class CycleAnalysis {
  final int? id;
  final int habitId;
  final int cycleId;
  final int milestoneDay; // 10, 20, or 30, 40
  final String strengths;
  final String weaknesses;
  final bool earlySpecial;
  final bool earlyEmergency;
  final bool excessiveSpecial;
  final bool excessiveEmergency;
  final String createdAt;

  const CycleAnalysis({
    this.id,
    required this.habitId,
    required this.cycleId,
    required this.milestoneDay,
    required this.strengths,
    required this.weaknesses,
    this.earlySpecial = false,
    this.earlyEmergency = false,
    this.excessiveSpecial = false,
    this.excessiveEmergency = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'habit_id': habitId,
        'cycle_id': cycleId,
        'milestone_day': milestoneDay,
        'strengths': strengths,
        'weaknesses': weaknesses,
        'early_special': earlySpecial ? 1 : 0,
        'early_emergency': earlyEmergency ? 1 : 0,
        'excessive_special': excessiveSpecial ? 1 : 0,
        'excessive_emergency': excessiveEmergency ? 1 : 0,
        'created_at': createdAt,
      };

  factory CycleAnalysis.fromMap(Map<String, dynamic> map) => CycleAnalysis(
        id: map['id'] as int?,
        habitId: map['habit_id'] as int,
        cycleId: map['cycle_id'] as int,
        milestoneDay: map['milestone_day'] as int,
        strengths: (map['strengths'] as String?) ?? '',
        weaknesses: (map['weaknesses'] as String?) ?? '',
        earlySpecial: (map['early_special'] as int? ?? 0) == 1,
        earlyEmergency: (map['early_emergency'] as int? ?? 0) == 1,
        excessiveSpecial: (map['excessive_special'] as int? ?? 0) == 1,
        excessiveEmergency: (map['excessive_emergency'] as int? ?? 0) == 1,
        createdAt: map['created_at'] as String,
      );
}

class MotivationLog {
  final int? id;
  final String dateKey;
  final String itemTitle;
  final String checkedAt;

  const MotivationLog({
    this.id,
    required this.dateKey,
    required this.itemTitle,
    required this.checkedAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'date_key': dateKey,
        'item_title': itemTitle,
        'checked_at': checkedAt,
      };

  factory MotivationLog.fromMap(Map<String, dynamic> map) => MotivationLog(
        id: map['id'] as int?,
        dateKey: map['date_key'] as String,
        itemTitle: map['item_title'] as String,
        checkedAt: map['checked_at'] as String,
      );
}

class SatanTacticEntry {
  final int? id;
  final int habitId;
  final String tacticName;
  final String solutionText;
  final String dateKey;
  final String createdAt;

  const SatanTacticEntry({
    this.id,
    required this.habitId,
    required this.tacticName,
    required this.solutionText,
    required this.dateKey,
    required this.createdAt,
  });

  SatanTacticEntry copyWith({
    int? id,
    int? habitId,
    String? tacticName,
    String? solutionText,
    String? dateKey,
    String? createdAt,
  }) {
    return SatanTacticEntry(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      tacticName: tacticName ?? this.tacticName,
      solutionText: solutionText ?? this.solutionText,
      dateKey: dateKey ?? this.dateKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'habit_id': habitId,
        'tactic_name': tacticName,
        'solution_text': solutionText,
        'date_key': dateKey,
        'created_at': createdAt,
      };

  factory SatanTacticEntry.fromMap(Map<String, dynamic> map) =>
      SatanTacticEntry(
        id: map['id'] as int?,
        habitId: map['habit_id'] as int,
        tacticName: map['tactic_name'] as String,
        solutionText: map['solution_text'] as String,
        dateKey: map['date_key'] as String,
        createdAt: map['created_at'] as String,
      );
}

class CustomReminder {
  final int? id;
  final String title;
  final String body;
  final int hour;
  final int minute;
  final bool enabled;
  final String createdAt;

  const CustomReminder({
    this.id,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
    this.enabled = true,
    required this.createdAt,
  });

  CustomReminder copyWith({
    int? id,
    String? title,
    String? body,
    int? hour,
    int? minute,
    bool? enabled,
    String? createdAt,
  }) {
    return CustomReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'body': body,
        'hour': hour,
        'minute': minute,
        'enabled': enabled ? 1 : 0,
        'created_at': createdAt,
      };

  factory CustomReminder.fromMap(Map<String, dynamic> map) => CustomReminder(
        id: map['id'] as int?,
        title: map['title'] as String,
        body: map['body'] as String,
        hour: map['hour'] as int,
        minute: map['minute'] as int,
        enabled: (map['enabled'] as int? ?? 1) == 1,
        createdAt: map['created_at'] as String,
      );
}

class AppConstants {
  AppConstants._();

  static const List<String> tableACategories = [
    'واجب',
    'حرام',
    'مستحب',
    'مکروه',
    'اخلاق',
    'سلامتی',
    'شغلی',
    'تفریحی',
    'خانواده',
    'علمی',
  ];

  static const List<String> motivationItems = [
    'یادآوری انگیزه',
    'تفکر',
    'کتاب',
    'کلاس',
    'کلاس اخلاق و موعظه',
    'سخنرانی',
    'آیات قرآن',
    'احادیث',
    'دعا',
    'توسل',
    'ارتباط با امام زمان(عج)',
    'اشک بر امام حسین(ع)',
    'تلقین مثبت',
    'ارتباط با افراد موفق',
    'همیار',
    'کمک به دیگران',
  ];

  static const List<String> satanTactics = [
    'گام به گام',
    'تسویف',
    'فراموشی',
    'عجله در گناه',
    'دوری از جبهه حق',
    'حمله از جلو(ترس)',
    'حمله از عقب(ناامیدی)',
    'حمله از راست(عبادت)',
    'حمله از چپ(تسویل)',
  ];
}
