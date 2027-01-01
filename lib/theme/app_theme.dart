import 'dart:async';
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Aqua / Teal palette matched to AquaTrack v3
  static const Color aqua50 = Color(0xFFECFEFF);
  static const Color aqua100 = Color(0xFFCFFAFE);
  static const Color aqua200 = Color(0xFFA5F3FC);
  static const Color aqua300 = Color(0xFF67E8F9);
  static const Color aqua400 = Color(0xFF22D3EE);
  static const Color aqua500 = Color(0xFF06B6D4);
  static const Color aqua600 = Color(0xFF0891B2);
  static const Color aqua700 = Color(0xFF0E7490);
  static const Color aqua800 = Color(0xFF155E75);
  static const Color aqua900 = Color(0xFF164E63);

  static const Color primaryTeal = Color(0xFF0E8A96);
  static const Color teal500 = Color(0xFF14B8A6);
  static const Color teal600 = Color(0xFF0D9488);
  static const Color teal700 = Color(0xFF0F766E);

  // Neutral slate palette
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);

  // Semantic colors
  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color emerald200 = Color(0xFFA7F3D0);
  static const Color emerald400 = Color(0xFF34D399);
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald700 = Color(0xFF047857);

  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color amber200 = Color(0xFFFDE68A);
  static const Color amber400 = Color(0xFFFBBF24);
  static const Color amber500 = Color(0xFFF59E0B);
  static const Color amber700 = Color(0xFFB45309);

  static const Color rose50 = Color(0xFFFFF1F2);
  static const Color rose100 = Color(0xFFFFE4E6);
  static const Color rose200 = Color(0xFFFECDD3);
  static const Color rose400 = Color(0xFFFB7185);
  static const Color rose600 = Color(0xFFE11D48);
  static const Color rose700 = Color(0xFFBE123C);

  static const Color orange50 = Color(0xFFFFF7ED);
  static const Color orange400 = Color(0xFFFB923C);
  static const Color orange500 = Color(0xFFF97316);
  static const Color orange600 = Color(0xFFEA580C);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.aqua600,
      primary: AppColors.aqua600,
      secondary: AppColors.teal500,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.slate50,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.slate800,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.slate800,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.slate100),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.aqua400, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.rose400),
        ),
      ),
    );
  }
}

/// Soft hydration background with subtle radial gradients & floating bubbles
/// matching the post-login background in AquaTrack v3.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE8F8FB),
            Color(0xFFF3FBFE),
            Color(0xFFE4F4FA),
          ],
          stops: [0.0, 0.48, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 40,
            left: -30,
            child: _SoftGlow(size: 160, color: const Color(0xFF2DD4BF).withValues(alpha: 0.16)),
          ),
          Positioned(
            top: 120,
            right: -40,
            child: _SoftGlow(size: 190, color: const Color(0xFF38BDF8).withValues(alpha: 0.18)),
          ),
          Positioned(
            bottom: 80,
            left: 10,
            child: _SoftGlow(size: 160, color: const Color(0xFF0EA5E9).withValues(alpha: 0.12)),
          ),
          Positioned(
            top: 210,
            left: 52,
            child: _Bubble(size: 36, color: Colors.white.withValues(alpha: 0.68)),
          ),
          Positioned(
            top: 90,
            right: 48,
            child: _Bubble(size: 52, color: Colors.white.withValues(alpha: 0.62)),
          ),
          Positioned(
            bottom: 180,
            right: 70,
            child: _Bubble(size: 28, color: Colors.white.withValues(alpha: 0.56)),
          ),
          Positioned(
            bottom: 120,
            left: 28,
            child: _Bubble(size: 44, color: Colors.white.withValues(alpha: 0.54)),
          ),
          child,
        ],
      ),
    );
  }
}

class _SoftGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _SoftGlow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  final Color color;

  const _Bubble({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

enum AquaToastType { info, success, warn, error }

OverlayEntry? _activeToastEntry;
Timer? _toastTimer;

/// Floating top banner notification matching AquaTrack v3's toast component.
void showAquaToast(
  BuildContext context,
  String message, {
  AquaToastType type = AquaToastType.info,
}) {
  _toastTimer?.cancel();
  _activeToastEntry?.remove();
  _activeToastEntry = null;

  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;

  final Color bg;
  final String icon;
  switch (type) {
    case AquaToastType.success:
      bg = AppColors.emerald600;
      icon = '🎉';
    case AquaToastType.warn:
      bg = AppColors.amber500;
      icon = '⏰';
    case AquaToastType.error:
      bg = AppColors.rose600;
      icon = '⚠️';
    case AquaToastType.info:
      bg = AppColors.aqua600;
      icon = '💧';
  }

  final entry = OverlayEntry(
    builder: (ctx) {
      final topPadding = MediaQuery.of(ctx).padding.top;
      return Positioned(
        top: topPadding + 14,
        left: 18,
        right: 18,
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, (1 - value) * -20),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(icon, style: const TextStyle(fontSize: 17)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  _activeToastEntry = entry;
  overlay.insert(entry);
  _toastTimer = Timer(const Duration(milliseconds: 3000), () {
    _activeToastEntry?.remove();
    _activeToastEntry = null;
  });
}
