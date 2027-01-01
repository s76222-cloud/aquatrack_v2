import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';
import '../services/firebase_service.dart';

class HydrationProvider extends ChangeNotifier {
  static const _kPouColorHexKey = 'aquatrack_v2_pou_color_hex';
  static const _kPouColorNameKey = 'aquatrack_v2_pou_color_name';
  static const _kPouAccKey = 'aquatrack_v2_pou_acc_key';
  static const _kPouAccNameKey = 'aquatrack_v2_pou_acc_name';

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  String? _uid;
  int _dailyGoalMl = 2000;
  ReminderSettings _reminders = const ReminderSettings();
  List<IntakeLog> _logs = [];

  // Pou customization stays local because firestore.rules forbids extra user fields
  String _pouColorHex = '#9b7048';
  String _pouColorName = 'Classic Brown';
  String _pouAccessoryKey = 'none';
  String _pouAccessoryName = 'No Accessory';

  bool _initialized = false;
  bool _loading = false;

  int get dailyGoalMl => _dailyGoalMl;
  ReminderSettings get reminders => _reminders;
  List<IntakeLog> get logs => List.unmodifiable(_logs);
  bool get initialized => _initialized;
  bool get loading => _loading;

  bool get remindersEnabled => _reminders.enabled;
  TimeOfDay get startTime => _reminders.startTime;
  TimeOfDay get endTime => _reminders.endTime;
  int get intervalHours => _reminders.intervalHours;

  String get pouColorHex => _pouColorHex;
  String get pouColorName => _pouColorName;
  String get pouAccessoryKey => _pouAccessoryKey;
  String get pouAccessoryName => _pouAccessoryName;

  Color get pouColor {
    for (final opt in kPouColors) {
      if (opt.hex.toLowerCase() == _pouColorHex.toLowerCase()) {
        return opt.color;
      }
    }
    return kPouColors.first.color;
  }

  String get pouAccessoryEmoji {
    for (final opt in kPouAccessories) {
      if (opt.key == _pouAccessoryKey) return opt.emoji;
    }
    return '';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _pouColorHex = prefs.getString(_kPouColorHexKey) ?? '#9b7048';
    _pouColorName = prefs.getString(_kPouColorNameKey) ?? 'Classic Brown';
    _pouAccessoryKey = prefs.getString(_kPouAccKey) ?? 'none';
    _pouAccessoryName = prefs.getString(_kPouAccNameKey) ?? 'No Accessory';
    _initialized = true;
    notifyListeners();
  }

  /// Bind to the signed-in Firebase user and load their Firestore data.
  Future<void> bindUser(String uid) async {
    _uid = uid;
    _loading = true;
    notifyListeners();

    try {
      // Load dailyGoalMl & reminders from users/{uid}
      final userSnap = await _db.collection('users').doc(uid).get();
      if (userSnap.exists && userSnap.data() != null) {
        final data = userSnap.data()!;
        _dailyGoalMl = (data['dailyGoalMl'] as num?)?.toInt() ?? 2000;
        final rem = data['reminders'];
        if (rem is Map) {
          _reminders = ReminderSettings(
            enabled: (rem['enabled'] as bool?) ?? true,
            startTime: FirebaseHelpers.parseTimeOfDay(
              (rem['startTime'] as String?) ?? '08:00',
            ),
            endTime: FirebaseHelpers.parseTimeOfDay(
              (rem['endTime'] as String?) ?? '22:00',
              fallback: const TimeOfDay(hour: 22, minute: 0),
            ),
            intervalHours: (rem['intervalHours'] as num?)?.toInt() ?? 2,
          );
        }
      }

      // Fetch only this user's hydration logs (no composite index required)
      final logsSnap = await _db
          .collection('hydration_logs')
          .where('userId', isEqualTo: uid)
          .get();

      final loaded = <IntakeLog>[];
      for (final doc in logsSnap.docs) {
        final d = doc.data();
        final dateStr = (d['date'] as String?) ?? FirebaseHelpers.formatDate(DateTime.now());
        final timeStr = (d['time'] as String?) ?? '08:00';
        loaded.add(
          IntakeLog(
            id: doc.id,
            drinkType: (d['type'] as String?) ?? 'Water',
            amountMl: (d['amount'] as num?)?.toInt() ?? 250,
            consumedAt: FirebaseHelpers.parseDateAndTime(dateStr, timeStr),
          ),
        );
      }
      _logs = loaded;
      _sortLogs();
    } catch (e) {
      debugPrint('bindUser Firestore error: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearUser() {
    _uid = null;
    _logs = [];
    _dailyGoalMl = 2000;
    _reminders = const ReminderSettings();
    notifyListeners();
  }

  void _sortLogs() {
    _logs.sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
  }

  List<IntakeLog> logsForDate(DateTime date) {
    return _logs.where((l) => isSameDay(l.consumedAt, date)).toList()
      ..sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
  }

  int totalForDate(DateTime date) {
    return logsForDate(date).fold(0, (sum, item) => sum + item.amountMl);
  }

  int get todayTotalMl => totalForDate(DateTime.now());

  double get progress =>
      (_dailyGoalMl > 0) ? (todayTotalMl / _dailyGoalMl).clamp(0.0, 1.5) : 0.0;

  int get progressPercent =>
      (_dailyGoalMl > 0) ? ((todayTotalMl / _dailyGoalMl) * 100).round() : 0;

  int get streakDays {
    if (_dailyGoalMl <= 0) return 0;
    int streak = 0;
    final today = DateTime.now();
    final todayMet = totalForDate(today) >= _dailyGoalMl;
    int offset = todayMet ? 0 : 1;
    while (offset <= 30) {
      final date = today.subtract(Duration(days: offset));
      if (totalForDate(date) >= _dailyGoalMl) {
        streak++;
        offset++;
      } else {
        break;
      }
    }
    return streak;
  }

  List<WeeklyDayStat> get weeklyDays {
    const dayShorts = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = DateTime.now();
    final result = <WeeklyDayStat>[];
    for (int i = 6; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final total = totalForDate(d);
      final shortName = dayShorts[d.weekday - 1];
      result.add(
        WeeklyDayStat(
          date: d,
          dayLetter: shortName[0],
          dayShort: shortName,
          totalMl: total,
          isToday: i == 0,
          metGoal: total >= _dailyGoalMl,
        ),
      );
    }
    return result;
  }

  List<int> get weeklyTotals => weeklyDays.map((d) => d.totalMl).toList();

  Future<bool> addLog(String drinkType, int amountMl, DateTime time) async {
    final beforePct = progressPercent;
    final safeAmount = amountMl.clamp(1, 5000);
    final uid = _uid;

    if (uid != null) {
      try {
        final ref = await _db.collection('hydration_logs').add({
          'userId': uid,
          'date': FirebaseHelpers.formatDate(time),
          'type': kDrinkTypes.containsKey(drinkType) ? drinkType : 'Other',
          'amount': safeAmount,
          'time': FirebaseHelpers.formatTime24(time),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        _logs.add(
          IntakeLog(
            id: ref.id,
            drinkType: drinkType,
            amountMl: safeAmount,
            consumedAt: time,
          ),
        );
      } catch (e) {
        debugPrint('addLog Firestore error: $e');
        return false;
      }
    } else {
      _logs.add(
        IntakeLog(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          drinkType: drinkType,
          amountMl: safeAmount,
          consumedAt: time,
        ),
      );
    }

    _sortLogs();
    notifyListeners();
    final afterPct = progressPercent;
    return beforePct < 100 && afterPct >= 100;
  }

  Future<void> updateLog(
    String id,
    String drinkType,
    int amountMl,
    DateTime time,
  ) async {
    final safeAmount = amountMl.clamp(1, 5000);
    final safeType = kDrinkTypes.containsKey(drinkType) ? drinkType : 'Other';
    final idx = _logs.indexWhere((l) => l.id == id);
    if (idx != -1) {
      _logs[idx] = _logs[idx].copyWith(
        drinkType: safeType,
        amountMl: safeAmount,
        consumedAt: time,
      );
      _sortLogs();
      notifyListeners();
    }

    if (_uid != null) {
      try {
        await _db.collection('hydration_logs').doc(id).update({
          'date': FirebaseHelpers.formatDate(time),
          'type': safeType,
          'amount': safeAmount,
          'time': FirebaseHelpers.formatTime24(time),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        debugPrint('updateLog Firestore error: $e');
      }
    }
  }

  Future<void> deleteLog(String id) async {
    _logs.removeWhere((l) => l.id == id);
    notifyListeners();

    if (_uid != null) {
      try {
        await _db.collection('hydration_logs').doc(id).delete();
      } catch (e) {
        debugPrint('deleteLog Firestore error: $e');
      }
    }
  }

  Future<void> setDailyGoal(int newGoalMl) async {
    final safeGoal = newGoalMl.clamp(500, 10000);
    _dailyGoalMl = safeGoal;
    notifyListeners();

    final uid = _uid;
    if (uid != null) {
      try {
        await _db.collection('users').doc(uid).update({
          'dailyGoalMl': safeGoal,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        debugPrint('setDailyGoal Firestore error: $e');
      }
    }
  }

  Future<void> updateReminders({
    required bool enabled,
    required TimeOfDay start,
    required TimeOfDay end,
    required int interval,
  }) async {
    final safeInterval = interval.clamp(1, 12);
    _reminders = ReminderSettings(
      enabled: enabled,
      startTime: start,
      endTime: end,
      intervalHours: safeInterval,
    );
    notifyListeners();

    final uid = _uid;
    if (uid != null) {
      try {
        await _db.collection('users').doc(uid).update({
          'reminders': {
            'enabled': enabled,
            'startTime': FirebaseHelpers.formatTimeOfDay24(start),
            'endTime': FirebaseHelpers.formatTimeOfDay24(end),
            'intervalHours': safeInterval,
          },
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        debugPrint('updateReminders Firestore error: $e');
      }
    }
  }

  Future<void> setPouColor(String hex, String name) async {
    _pouColorHex = hex;
    _pouColorName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPouColorHexKey, hex);
    await prefs.setString(_kPouColorNameKey, name);
    notifyListeners();
  }

  Future<void> setPouAccessory(String key, String name) async {
    _pouAccessoryKey = key;
    _pouAccessoryName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPouAccKey, key);
    await prefs.setString(_kPouAccNameKey, name);
    notifyListeners();
  }
}
