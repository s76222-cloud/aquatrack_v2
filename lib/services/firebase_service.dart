import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FirebaseHelpers {
  FirebaseHelpers._();

  static String formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatTime24(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatTimeOfDay24(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static DateTime parseDateAndTime(String dateStr, String timeStr) {
    final dParts = dateStr.split('-');
    final tParts = timeStr.split(':');
    final year = dParts.isNotEmpty ? int.tryParse(dParts[0]) ?? 2025 : 2025;
    final month = dParts.length > 1 ? int.tryParse(dParts[1]) ?? 1 : 1;
    final day = dParts.length > 2 ? int.tryParse(dParts[2]) ?? 1 : 1;
    final hour = tParts.isNotEmpty ? int.tryParse(tParts[0]) ?? 0 : 0;
    final minute = tParts.length > 1 ? int.tryParse(tParts[1]) ?? 0 : 0;
    return DateTime(year, month, day, hour, minute);
  }

  static TimeOfDay parseTimeOfDay(String timeStr, {TimeOfDay fallback = const TimeOfDay(hour: 8, minute: 0)}) {
    final parts = timeStr.split(':');
    if (parts.length != 2) return fallback;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return fallback;
    return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
  }

  static String friendlyAuthError(Object err) {
    if (err is FirebaseAuthException) {
      switch (err.code) {
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Invalid email or password.';
        case 'weak-password':
          return 'Password must be at least 6 characters.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'network-request-failed':
          return 'Network error. Check your internet connection.';
        default:
          return err.message ?? 'Authentication failed. Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
