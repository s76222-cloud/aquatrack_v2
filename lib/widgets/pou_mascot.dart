import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum PouMood { dehydrated, thirsty, hydrated, healthy }

class PouStateInfo {
  final PouMood mood;
  final String label;
  final String shortLabel;
  final String tip;
  final Color badgeBg;
  final Color badgeText;
  final Color badgeBorder;
  final List<Color> barColors;
  final Color auraColor;
  final Color defaultBodyColor;
  final Color strokeColor;

  const PouStateInfo({
    required this.mood,
    required this.label,
    required this.shortLabel,
    required this.tip,
    required this.badgeBg,
    required this.badgeText,
    required this.badgeBorder,
    required this.barColors,
    required this.auraColor,
    required this.defaultBodyColor,
    required this.strokeColor,
  });

  static PouStateInfo fromPercent(int pct) {
    if (pct >= 100) {
      return PouStateInfo(
        mood: PouMood.healthy,
        label: 'Healthy & Thriving!',
        shortLabel: 'Healthy',
        tip: 'Amazing job! You hit your daily goal!',
        badgeBg: AppColors.emerald100,
        badgeText: AppColors.emerald700,
        badgeBorder: AppColors.emerald200,
        barColors: const [AppColors.emerald400, AppColors.teal500],
        auraColor: const Color(0xFF6EE7B7).withValues(alpha: 0.40),
        defaultBodyColor: const Color(0xFFC28A4E),
        strokeColor: const Color(0xFF5C3A16),
      );
    } else if (pct >= 80) {
      return PouStateInfo(
        mood: PouMood.hydrated,
        label: 'Hydrated',
        shortLabel: 'Hydrated',
        tip: 'Almost there! One more glass to reach 100%.',
        badgeBg: AppColors.aqua100,
        badgeText: AppColors.aqua700,
        badgeBorder: AppColors.aqua200,
        barColors: const [AppColors.aqua400, AppColors.aqua600],
        auraColor: AppColors.aqua300.withValues(alpha: 0.35),
        defaultBodyColor: const Color(0xFFBA854B),
        strokeColor: const Color(0xFF4D3215),
      );
    } else if (pct >= 40) {
      return PouStateInfo(
        mood: PouMood.thirsty,
        label: 'Thirsty',
        shortLabel: 'Thirsty',
        tip: 'Doing okay! Sip some water to keep going.',
        badgeBg: AppColors.amber100,
        badgeText: AppColors.amber700,
        badgeBorder: AppColors.amber200,
        barColors: const [AppColors.amber400, AppColors.aqua500],
        auraColor: AppColors.amber200.withValues(alpha: 0.35),
        defaultBodyColor: const Color(0xFFB08456),
        strokeColor: const Color(0xFF3D2B18),
      );
    } else {
      return PouStateInfo(
        mood: PouMood.dehydrated,
        label: 'Dehydrated',
        shortLabel: 'Dehydrated',
        tip: 'Your Pou needs water! Drink a glass soon.',
        badgeBg: AppColors.rose100,
        badgeText: AppColors.rose700,
        badgeBorder: AppColors.rose200,
        barColors: const [AppColors.rose400, AppColors.orange400],
        auraColor: AppColors.rose200.withValues(alpha: 0.35),
        defaultBodyColor: const Color(0xFF9E8264),
        strokeColor: const Color(0xFF4A3828),
      );
    }
  }
}

/// Interactive, customizable Pou mascot drawn natively in Flutter.
/// Mirrors the SVG animations, expressions, and accessories in AquaTrack v3.
class PouMascot extends StatefulWidget {
  final int percent;
  final Color? bodyColor;
  final String accessoryKey; // 'none' | 'crown' | 'bow' | 'shades'
  final double size;
  final VoidCallback? onTap;
  final bool popTrigger;

  const PouMascot({
    super.key,
    required this.percent,
    this.bodyColor,
    this.accessoryKey = 'none',
    this.size = 185,
    this.onTap,
    this.popTrigger = false,
  });

  @override
  State<PouMascot> createState() => _PouMascotState();
}

class _PouMascotState extends State<PouMascot> with TickerProviderStateMixin {
  late final AnimationController _idleCtrl;
  late final AnimationController _popCtrl;
  late final Animation<double> _popScale;
  Timer? _blinkTimer;
  bool _blinking = false;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: _idleDurationFor(widget.percent),
    )..repeat(reverse: true);

    _popCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _popScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.12), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 0.94), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 0.94, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _popCtrl, curve: Curves.easeOut));

    _scheduleBlink();
  }

  Duration _idleDurationFor(int pct) {
    if (pct >= 100) return const Duration(milliseconds: 700);
    if (pct >= 80) return const Duration(milliseconds: 1050);
    if (pct >= 40) return const Duration(milliseconds: 1500);
    return const Duration(milliseconds: 1400);
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 4200), (_) {
      if (!mounted) return;
      setState(() => _blinking = true);
      Future.delayed(const Duration(milliseconds: 140), () {
        if (mounted) setState(() => _blinking = false);
      });
    });
  }

  @override
  void didUpdateWidget(covariant PouMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percent != widget.percent) {
      _idleCtrl.duration = _idleDurationFor(widget.percent);
      if (!_idleCtrl.isAnimating) {
        _idleCtrl.repeat(reverse: true);
      }
    }
    if (widget.popTrigger && !oldWidget.popTrigger) {
      _popCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _idleCtrl.dispose();
    _popCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    _popCtrl.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final state = PouStateInfo.fromPercent(widget.percent);
    final fillColor = widget.bodyColor ?? state.defaultBodyColor;
    final height = widget.size * 0.88;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: Listenable.merge([_idleCtrl, _popCtrl]),
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_idleCtrl.value);
          double dy = 0;
          double angle = 0;
          double sx = 1.0;
          double sy = 1.0;

          switch (state.mood) {
            case PouMood.healthy:
              dy = -10.0 * t;
              sx = 1.02 - 0.04 * t;
              sy = 0.98 + 0.06 * t;
            case PouMood.hydrated:
              dy = -5.0 * t;
              sx = 1.0 + 0.02 * t;
              sy = 1.0 - 0.02 * t;
            case PouMood.thirsty:
              dy = -3.5 * t;
              sx = 1.0 + 0.015 * t;
              sy = 1.0 - 0.015 * t;
            case PouMood.dehydrated:
              angle = (t - 0.5) * 0.07;
              sx = 1.0 + 0.02 * t;
              sy = 0.96 - 0.02 * t;
          }

          final pop = _popCtrl.isAnimating ? _popScale.value : 1.0;

          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.rotate(
              angle: angle,
              alignment: Alignment.bottomCenter,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(sx * pop, sy * pop, 1.0),
                child: child,
              ),
            ),
          );
        },
        child: SizedBox(
          width: widget.size,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(widget.size, height),
                painter: _PouPainter(
                  mood: state.mood,
                  bodyColor: fillColor,
                  strokeColor: state.strokeColor,
                  blinking: _blinking,
                ),
              ),
              if (widget.accessoryKey == 'crown')
                Positioned(
                  top: -height * 0.14,
                  child: Text(
                    '👑',
                    style: TextStyle(fontSize: widget.size * 0.24, height: 1),
                  ),
                ),
              if (widget.accessoryKey == 'bow')
                Positioned(
                  top: -height * 0.08,
                  child: Text(
                    '🎀',
                    style: TextStyle(fontSize: widget.size * 0.20, height: 1),
                  ),
                ),
              if (widget.accessoryKey == 'shades')
                Positioned(
                  top: height * 0.17,
                  child: Text(
                    '🕶️',
                    style: TextStyle(fontSize: widget.size * 0.40, height: 1),
                  ),
                ),
              // Floating mood particles
              if (state.mood == PouMood.healthy) ...[
                Positioned(
                  top: height * 0.14,
                  left: widget.size * 0.02,
                  child: Text('✨', style: TextStyle(fontSize: widget.size * 0.11)),
                ),
                Positioned(
                  top: height * 0.10,
                  right: widget.size * 0.04,
                  child: Text('💧', style: TextStyle(fontSize: widget.size * 0.10)),
                ),
                Positioned(
                  bottom: height * 0.28,
                  right: widget.size * 0.0,
                  child: Text('✨', style: TextStyle(fontSize: widget.size * 0.09)),
                ),
                Positioned(
                  bottom: height * 0.24,
                  left: widget.size * 0.0,
                  child: Text('💧', style: TextStyle(fontSize: widget.size * 0.09)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PouPainter extends CustomPainter {
  final PouMood mood;
  final Color bodyColor;
  final Color strokeColor;
  final bool blinking;

  _PouPainter({
    required this.mood,
    required this.bodyColor,
    required this.strokeColor,
    required this.blinking,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 200.0;
    final sy = size.height / 175.0;

    Offset p(double x, double y) => Offset(x * sx, y * sy);

    // Subtle ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: p(100, 166),
        width: 140 * sx,
        height: 12 * sy,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.08),
    );

    // Iconic rounded-triangle Pou body matching v3 SVG path
    final bodyPath = Path()
      ..moveTo(100 * sx, 12 * sy)
      ..cubicTo(136 * sx, 12 * sy, 186 * sx, 92 * sy, 186 * sx, 130 * sy)
      ..cubicTo(186 * sx, 164 * sy, 152 * sx, 164 * sy, 100 * sx, 164 * sy)
      ..cubicTo(48 * sx, 164 * sy, 14 * sx, 164 * sy, 14 * sx, 130 * sy)
      ..cubicTo(14 * sx, 92 * sy, 64 * sx, 12 * sy, 100 * sx, 12 * sy)
      ..close();

    canvas.drawPath(bodyPath, Paint()..color = bodyColor);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5 * sx
        ..strokeJoin = StrokeJoin.round,
    );

    // Subtle top shine highlight
    final shinePath = Path()
      ..moveTo(72 * sx, 34 * sy)
      ..quadraticBezierTo(100 * sx, 20 * sy, 128 * sx, 34 * sy);
    canvas.drawPath(
      shinePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * sx
        ..strokeCap = StrokeCap.round,
    );

    // Eyes
    final eyeStroke = Paint()
      ..color = const Color(0xFF111111)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4 * sx;

    final leftEyeCenter = mood == PouMood.dehydrated ? p(80, 68) : p(81, 64);
    final rightEyeCenter = mood == PouMood.dehydrated ? p(120, 68) : p(119, 64);
    final eyeRadius = (mood == PouMood.healthy ? 20.0 : mood == PouMood.dehydrated ? 18.0 : 19.0) * sx;

    if (blinking) {
      // Closed blink line
      final blinkPaint = Paint()
        ..color = const Color(0xFF111111)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * sx
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(leftEyeCenter.dx - eyeRadius * 0.7, leftEyeCenter.dy),
        Offset(leftEyeCenter.dx + eyeRadius * 0.7, leftEyeCenter.dy),
        blinkPaint,
      );
      canvas.drawLine(
        Offset(rightEyeCenter.dx - eyeRadius * 0.7, rightEyeCenter.dy),
        Offset(rightEyeCenter.dx + eyeRadius * 0.7, rightEyeCenter.dy),
        blinkPaint,
      );
    } else {
      for (final center in [leftEyeCenter, rightEyeCenter]) {
        canvas.drawCircle(center, eyeRadius, Paint()..color = Colors.white);
        canvas.drawCircle(center, eyeRadius, eyeStroke);

        final pupilOffset = mood == PouMood.dehydrated
            ? const Offset(0, 4)
            : const Offset(0, 0);
        final pupilRadius = (mood == PouMood.healthy
                ? 6.5
                : mood == PouMood.hydrated
                    ? 6.0
                    : 5.2) *
            sx;
        final pupilCenter = Offset(
          center.dx + pupilOffset.dx * sx,
          center.dy + pupilOffset.dy * sy,
        );
        canvas.drawCircle(pupilCenter, pupilRadius, Paint()..color = const Color(0xFF111111));

        if (mood == PouMood.hydrated || mood == PouMood.healthy) {
          canvas.drawCircle(
            Offset(pupilCenter.dx + 2.6 * sx, pupilCenter.dy - 3.2 * sy),
            2.3 * sx,
            Paint()..color = Colors.white,
          );
        }

        // Half-closed sleepy eyelid for dehydrated state
        if (mood == PouMood.dehydrated) {
          final rect = Rect.fromCircle(center: center, radius: eyeRadius);
          final lidPath = Path()
            ..arcTo(rect, math.pi, math.pi, false)
            ..quadraticBezierTo(center.dx, center.dy + 5 * sy, center.dx - eyeRadius, center.dy)
            ..close();
          canvas.drawPath(lidPath, Paint()..color = bodyColor);
          canvas.drawPath(
            lidPath,
            Paint()
              ..color = const Color(0xFF111111)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4 * sx,
          );
        }
      }
    }

    // Rosy cheeks when Healthy (>= 100%)
    if (mood == PouMood.healthy) {
      final blushPaint = Paint()..color = AppColors.rose400.withValues(alpha: 0.55);
      canvas.drawOval(Rect.fromCenter(center: p(56, 96), width: 22 * sx, height: 13 * sy), blushPaint);
      canvas.drawOval(Rect.fromCenter(center: p(144, 96), width: 22 * sx, height: 13 * sy), blushPaint);
    }

    // Mouth expression
    final mouthStroke = Paint()
      ..color = const Color(0xFF111111)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.6 * sx
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (mood) {
      case PouMood.dehydrated:
        final frown = Path()
          ..moveTo(76 * sx, 118 * sy)
          ..quadraticBezierTo(98 * sx, 103 * sy, 120 * sx, 118 * sy);
        canvas.drawPath(frown, mouthStroke);
      case PouMood.thirsty:
        final smirk = Path()
          ..moveTo(64 * sx, 105 * sy)
          ..quadraticBezierTo(78 * sx, 122 * sy, 94 * sx, 108 * sy);
        canvas.drawPath(smirk, mouthStroke);
      case PouMood.hydrated:
        final smile = Path()
          ..moveTo(72 * sx, 105 * sy)
          ..quadraticBezierTo(100 * sx, 128 * sy, 128 * sx, 105 * sy);
        canvas.drawPath(smile, mouthStroke);
      case PouMood.healthy:
        final grin = Path()
          ..moveTo(72 * sx, 103 * sy)
          ..quadraticBezierTo(100 * sx, 134 * sy, 128 * sx, 103 * sy)
          ..close();
        canvas.drawPath(grin, Paint()..color = AppColors.rose600);
        canvas.drawPath(
          grin,
          Paint()
            ..color = const Color(0xFF111111)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5 * sx
            ..strokeJoin = StrokeJoin.round,
        );
    }

    // Sweat drop for dehydrated state
    if (mood == PouMood.dehydrated) {
      final drop = Path()
        ..moveTo(158 * sx, 42 * sy)
        ..cubicTo(158 * sx, 42 * sy, 167 * sx, 55 * sy, 167 * sx, 61 * sy)
        ..arcToPoint(Offset(149 * sx, 61 * sy), radius: Radius.circular(9 * sx))
        ..cubicTo(149 * sx, 55 * sy, 158 * sx, 42 * sy, 158 * sx, 42 * sy)
        ..close();
      canvas.drawPath(drop, Paint()..color = AppColors.aqua300);
      canvas.drawPath(
        drop,
        Paint()
          ..color = AppColors.aqua600
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * sx,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PouPainter oldDelegate) =>
      oldDelegate.mood != mood ||
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.blinking != blinking;
}
