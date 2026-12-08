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
  final String createdAt;
  final bool isArchived;

  const Habit({
    this.id,
    required this.title,
    required this.category,
    required this.smallBite,
    required this.specialBite,
    required this.emergencyBite,
    required this.createdAt,
    this.isArchived = false,
  });

  Habit copyWith({
    int? id,
    String? title,
    String? category,
    String? smallBite,
    String? specialBite,
    String? emergencyBite,
    String? createdAt,
    bool? isArchived,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      smallBite: smallBite ?? this.smallBite,
      specialBite: specialBite ?? this.specialBite,
      emergencyBite: emergencyBite ?? this.emergencyBite,
      createdAt: createdAt ?? this.createdAt,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'category': category,
        'small_bite': smallBite,
        'special_bite': specialBite,
        'emergency_bite': emergencyBite,
        'created_at': createdAt,
        'is_archived': isArchived ? 1 : 0,
      };

  factory Habit.fromMap(Map<String, dynamic> map) => Habit(
        id: map['id'] as int?,
        title: map['title'] as String,
        category: (map['category'] as String?) ?? 'عمومی',
        smallBite: map['small_bite'] as String,
        specialBite: map['special_bite'] as String,
        emergencyBite: map['emergency_bite'] as String,
        createdAt: map['created_at'] as String,
        isArchived: (map['is_archived'] as int? ?? 0) == 1,
      );
}

class ChelleCycle {
  static const int totalDays = 40;
  static const int maxSpecialBites = 3;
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
  });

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
      );
}

class HabitLog {
  final int? id;
  final int habitId;
  final int cycleId;
  final String dateKey;
  final BiteType biteType;
  final String updatedAt;

  const HabitLog({
    this.id,
    required this.habitId,
    required this.cycleId,
    required this.dateKey,
    required this.biteType,
    required this.updatedAt,
  });

  HabitLog copyWith({
    int? id,
    int? habitId,
    int? cycleId,
    String? dateKey,
    BiteType? biteType,
    String? updatedAt,
  }) {
    return HabitLog(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      cycleId: cycleId ?? this.cycleId,
      dateKey: dateKey ?? this.dateKey,
      biteType: biteType ?? this.biteType,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'habit_id': habitId,
        'cycle_id': cycleId,
        'date_key': dateKey,
        'bite_type': biteType.dbValue,
        'updated_at': updatedAt,
      };

  factory HabitLog.fromMap(Map<String, dynamic> map) => HabitLog(
        id: map['id'] as int?,
        habitId: map['habit_id'] as int,
        cycleId: map['cycle_id'] as int,
        dateKey: map['date_key'] as String,
        biteType: BiteType.fromDb(map['bite_type'] as String),
        updatedAt: map['updated_at'] as String,
      );
}

class AppSettings {
  final bool notificationEnabled;
  final int notificationHour;
  final int notificationMinute;
  final String? lastBackupAt;
  final bool onboardingCompleted;

  const AppSettings({
    this.notificationEnabled = true,
    this.notificationHour = 22,
    this.notificationMinute = 0,
    this.lastBackupAt,
    this.onboardingCompleted = false,
  });

  AppSettings copyWith({
    bool? notificationEnabled,
    int? notificationHour,
    int? notificationMinute,
    String? lastBackupAt,
    bool clearLastBackupAt = false,
    bool? onboardingCompleted,
  }) {
    return AppSettings(
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
      lastBackupAt:
          clearLastBackupAt ? null : (lastBackupAt ?? this.lastBackupAt),
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'notification_enabled': notificationEnabled,
        'notification_hour': notificationHour,
        'notification_minute': notificationMinute,
        'last_backup_at': lastBackupAt,
        'onboarding_completed': onboardingCompleted,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        notificationEnabled: (json['notification_enabled'] as bool?) ?? true,
        notificationHour: (json['notification_hour'] as int?) ?? 22,
        notificationMinute: (json['notification_minute'] as int?) ?? 0,
        lastBackupAt: json['last_backup_at'] as String?,
        onboardingCompleted: (json['onboarding_completed'] as bool?) ?? false,
      );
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
