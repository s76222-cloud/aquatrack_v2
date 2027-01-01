import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/app_models.dart';
import '../services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  UserProfile? _user;
  bool _initialized = false;

  UserProfile? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get initialized => _initialized;

  Future<void> init() async {
    try {
      final current = _auth.currentUser;
      if (current != null) {
        await _loadUserProfile(current);
      }
    } catch (e) {
      debugPrint('AuthProvider init error: $e');
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> _loadUserProfile(User fbUser) async {
    final uid = fbUser.uid;
    final ref = _db.collection('users').doc(uid);
    final snap = await ref.get();

    if (snap.exists && snap.data() != null) {
      final data = snap.data()!;
      _user = UserProfile(
        uid: uid,
        fullName: (data['name'] as String?) ?? (fbUser.email ?? 'User').split('@').first,
        email: (data['email'] as String?) ?? fbUser.email ?? '',
        heightCm: (data['heightCm'] as num?)?.toDouble() ?? 170.0,
        weightKg: (data['weightKg'] as num?)?.toDouble() ?? 65.0,
        activityLevel: (data['activityLevel'] as String?) ?? 'moderate',
      );
    } else {
      final email = (fbUser.email ?? '').toLowerCase();
      final name = email.contains('@') ? email.split('@').first : 'User';
      await ref.set({
        'name': name,
        'email': email,
        'dailyGoalMl': 2000,
        'heightCm': 170.0,
        'weightKg': 65.0,
        'activityLevel': 'moderate',
        'reminders': {
          'enabled': true,
          'startTime': '08:00',
          'endTime': '22:00',
          'intervalHours': 2,
        },
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _user = UserProfile(
        uid: uid,
        fullName: name,
        email: email,
        heightCm: 170.0,
        weightKg: 65.0,
        activityLevel: 'moderate',
      );
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      if (cred.user != null) {
        await _loadUserProfile(cred.user!);
      }
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('Login error: $e');
      return FirebaseHelpers.friendlyAuthError(e);
    }
  }

  Future<String?> register(String name, String email, String password) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      final trimmedName = name.trim();
      final cred = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final uid = cred.user!.uid;

      await _db.collection('users').doc(uid).set({
        'name': trimmedName,
        'email': normalizedEmail,
        'dailyGoalMl': 2000,
        'heightCm': 170.0,
        'weightKg': 65.0,
        'activityLevel': 'moderate',
        'reminders': {
          'enabled': true,
          'startTime': '08:00',
          'endTime': '22:00',
          'intervalHours': 2,
        },
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _user = UserProfile(
        uid: uid,
        fullName: trimmedName,
        email: normalizedEmail,
        heightCm: 170.0,
        weightKg: 65.0,
        activityLevel: 'moderate',
      );
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('Register error: $e');
      return FirebaseHelpers.friendlyAuthError(e);
    }
  }

  Future<void> updateBodyMetrics(
    double weightKg,
    double heightCm, {
    String? activityLevel,
  }) async {
    final user = _user;
    if (user == null) return;

    final newActivity = activityLevel ?? user.activityLevel;
    user.weightKg = weightKg;
    user.heightCm = heightCm;
    user.activityLevel = newActivity;
    notifyListeners();

    try {
      await _db.collection('users').doc(user.uid).update({
        'heightCm': heightCm,
        'weightKg': weightKg,
        'activityLevel': newActivity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('updateBodyMetrics Firestore error: $e');
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('Logout error: $e');
    }
    _user = null;
    notifyListeners();
  }
}
