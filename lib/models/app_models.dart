import 'package:flutter/material.dart';

class DrinkTypeMeta {
  final String name;
  final String icon;
  final Color bgColor;
  final Color textColor;
  final Color borderColor;

  const DrinkTypeMeta({
    required this.name,
    required this.icon,
    required this.bgColor,
    required this.textColor,
    required this.borderColor,
  });
}

const Map<String, DrinkTypeMeta> kDrinkTypes = {
  'Water': DrinkTypeMeta(
    name: 'Water',
    icon: '💧',
    bgColor: Color(0xFFECFEFF),
    textColor: Color(0xFF0E7490),
    borderColor: Color(0xFFCFFAFE),
  ),
  'Tea': DrinkTypeMeta(
    name: 'Tea',
    icon: '🍵',
    bgColor: Color(0xFFECFDF5),
    textColor: Color(0xFF047857),
    borderColor: Color(0xFFD1FAE5),
  ),
  'Coffee': DrinkTypeMeta(
    name: 'Coffee',
    icon: '☕',
    bgColor: Color(0xFFFFFBEB),
    textColor: Color(0xFFB45309),
    borderColor: Color(0xFFFEF3C7),
  ),
  'Juice': DrinkTypeMeta(
    name: 'Juice',
    icon: '🧃',
    bgColor: Color(0xFFFFF7ED),
    textColor: Color(0xFFC2410C),
    borderColor: Color(0xFFFFEDD5),
  ),
  'Other': DrinkTypeMeta(
    name: 'Other',
    icon: '🥤',
    bgColor: Color(0xFFEEF2FF),
    textColor: Color(0xFF4338CA),
    borderColor: Color(0xFFE0E7FF),
  ),
};

class PouColorOption {
  final String hex;
  final String name;
  final Color color;

  const PouColorOption({
    required this.hex,
    required this.name,
    required this.color,
  });
}

const List<PouColorOption> kPouColors = [
  PouColorOption(hex: '#9b7048', name: 'Classic Brown', color: Color(0xFF9B7048)),
  PouColorOption(hex: '#2dd4bf', name: 'Aqua Teal', color: Color(0xFF2DD4BF)),
  PouColorOption(hex: '#f472b6', name: 'Berry Pink', color: Color(0xFFF472B6)),
  PouColorOption(hex: '#a78bfa', name: 'Lavender', color: Color(0xFFA78BFA)),
  PouColorOption(hex: '#fbbf24', name: 'Sunny Gold', color: Color(0xFFFBBF24)),
  PouColorOption(hex: '#60a5fa', name: 'Sky Blue', color: Color(0xFF60A5FA)),
];

class PouAccessoryOption {
  final String key; // 'none' | 'crown' | 'bow' | 'shades'
  final String label;
  final String emoji;

  const PouAccessoryOption({
    required this.key,
    required this.label,
    required this.emoji,
  });
}

const List<PouAccessoryOption> kPouAccessories = [
  PouAccessoryOption(key: 'none', label: 'None', emoji: ''),
  PouAccessoryOption(key: 'crown', label: 'Crown', emoji: '👑'),
  PouAccessoryOption(key: 'bow', label: 'Bow', emoji: '🎀'),
  PouAccessoryOption(key: 'shades', label: 'Shades', emoji: '🕶️'),
];

class IntakeLog {
  final String id;
  final String drinkType;
  final int amountMl;
  final DateTime consumedAt;

  IntakeLog({
    required this.id,
    required this.drinkType,
    required this.amountMl,
    required this.consumedAt,
  });

  IntakeLog copyWith({String? drinkType, int? amountMl, DateTime? consumedAt}) {
    return IntakeLog(
      id: id,
      drinkType: drinkType ?? this.drinkType,
      amountMl: amountMl ?? this.amountMl,
      consumedAt: consumedAt ?? this.consumedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'drinkType': drinkType,
        'amountMl': amountMl,
        'consumedAt': consumedAt.toIso8601String(),
      };

  factory IntakeLog.fromJson(Map<String, dynamic> json) => IntakeLog(
        id: json['id'] as String,
        drinkType: (json['drinkType'] as String?) ?? 'Water',
        amountMl: (json['amountMl'] as num).toInt(),
        consumedAt: DateTime.parse(json['consumedAt'] as String),
      );
}

class ReminderSettings {
  final bool enabled;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int intervalHours;

  const ReminderSettings({
    this.enabled = true,
    this.startTime = const TimeOfDay(hour: 8, minute: 0),
    this.endTime = const TimeOfDay(hour: 22, minute: 0),
    this.intervalHours = 2,
  });

  List<TimeOfDay> getSchedule() {
    if (!enabled) return [];
    final startMin = startTime.hour * 60 + startTime.minute;
    final endMin = endTime.hour * 60 + endTime.minute;
    final step = intervalHours.clamp(1, 12) * 60;
    final list = <TimeOfDay>[];
    for (int m = startMin; m <= endMin && list.length < 16; m += step) {
      list.add(TimeOfDay(hour: m ~/ 60, minute: m % 60));
    }
    return list;
  }

  TimeOfDay? getNextReminder([TimeOfDay? now]) {
    final schedule = getSchedule();
    if (schedule.isEmpty) return null;
    final current = now ?? TimeOfDay.now();
    final currentMin = current.hour * 60 + current.minute;
    for (final t in schedule) {
      if (t.hour * 60 + t.minute > currentMin) {
        return t;
      }
    }
    return schedule.first;
  }

  ReminderSettings copyWith({
    bool? enabled,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    int? intervalHours,
  }) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      intervalHours: intervalHours ?? this.intervalHours,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'startHour': startTime.hour,
        'startMinute': startTime.minute,
        'endHour': endTime.hour,
        'endMinute': endTime.minute,
        'intervalHours': intervalHours,
      };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) => ReminderSettings(
        enabled: (json['enabled'] as bool?) ?? true,
        startTime: TimeOfDay(
          hour: (json['startHour'] as num?)?.toInt() ?? 8,
          minute: (json['startMinute'] as num?)?.toInt() ?? 0,
        ),
        endTime: TimeOfDay(
          hour: (json['endHour'] as num?)?.toInt() ?? 22,
          minute: (json['endMinute'] as num?)?.toInt() ?? 0,
        ),
        intervalHours: (json['intervalHours'] as num?)?.toInt() ?? 2,
      );
}

class UserProfile {
  final String uid;
  final String fullName;
  final String email;
  double weightKg;
  double heightCm;
  String activityLevel; // 'sedentary' | 'moderate' | 'active'

  UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    this.weightKg = 65.0,
    this.heightCm = 170.0,
    this.activityLevel = 'moderate',
  });

  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Friend';
    return trimmed.split(' ').first;
  }

  double get bmi {
    final h = heightCm / 100;
    return h > 0 ? weightKg / (h * h) : 0;
  }

  String get bmiCategory {
    final value = bmi;
    if (value < 18.5) return 'Underweight';
    if (value < 25) return 'Normal';
    if (value < 30) return 'Overweight';
    return 'Obese';
  }

  Color get bmiCategoryColor {
    final value = bmi;
    if (value < 18.5) return const Color(0xFF0284C7);
    if (value < 25) return const Color(0xFF059669);
    if (value < 30) return const Color(0xFFD97706);
    return const Color(0xFFE11D48);
  }

  /// Matches AquaTrack v3's exact formula:
  /// ~32 ml per kg body weight + activity offset, rounded to nearest 50 ml.
  int get recommendedWaterMl {
    final base = weightKg * 32;
    final extra = activityLevel == 'active'
        ? 500
        : activityLevel == 'moderate'
            ? 200
            : 0;
    return (((base + extra) / 50).round() * 50).clamp(500, 8000);
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'activityLevel': activityLevel,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        uid: json['uid'] as String,
        fullName: (json['fullName'] as String?) ?? 'AquaTrack User',
        email: (json['email'] as String?) ?? '',
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 65.0,
        heightCm: (json['heightCm'] as num?)?.toDouble() ?? 170.0,
        activityLevel: (json['activityLevel'] as String?) ?? 'moderate',
      );
}

class WeeklyDayStat {
  final DateTime date;
  final String dayLetter;
  final String dayShort;
  final int totalMl;
  final bool isToday;
  final bool metGoal;

  const WeeklyDayStat({
    required this.date,
    required this.dayLetter,
    required this.dayShort,
    required this.totalMl,
    required this.isToday,
    required this.metGoal,
  });
}

String formatTimeOfDay(TimeOfDay time) {
  final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final min = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour12:$min $period';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
