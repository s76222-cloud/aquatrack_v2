import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/hydration_provider.dart';
import '../theme/app_theme.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hp = context.watch<HydrationProvider>();
    final goal = hp.dailyGoalMl;
    final days = hp.weeklyDays;
    final formatter = NumberFormat('#,###');

    final sum = days.fold<int>(0, (acc, d) => acc + d.totalMl);
    final avg = (sum / 7).round();
    final metCount = days.where((d) => d.metGoal).length;

    var bestDayLabel = '—';
    var bestDayAmount = 0;
    for (final d in days) {
      if (d.totalMl > bestDayAmount) {
        bestDayAmount = d.totalMl;
        bestDayLabel = d.dayShort;
      }
    }

    final maxVal = [
      goal * 1.15,
      ...days.map((d) => d.totalMl.toDouble()),
      1000.0,
    ].reduce(math.max);
    final goalRatio = (goal / maxVal).clamp(0.08, 0.92);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Progress Insights',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.slate800,
              ),
            ),

            const SizedBox(height: 16),

            // Weekly Bar Chart Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.slate100),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slate900.withValues(alpha: 0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Weekly Summary',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slate800,
                            ),
                          ),
                          Text(
                            'Average: ${formatter.format(avg)} ml / day',
                            style: const TextStyle(fontSize: 12, color: AppColors.slate400),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.aqua50,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Goal: ${(goal / 1000).toStringAsFixed(1)}L',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.aqua700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 184,
                    child: Stack(
                      children: [
                        // Dashed goal line behind bars
                        Positioned.fill(
                          bottom: 24,
                          top: 18,
                          child: CustomPaint(
                            painter: _DashedGoalLinePainter(ratioFromBottom: goalRatio),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: days.map((d) {
                            final heightFactor = (d.totalMl / maxVal).clamp(0.06, 1.0);
                            final barLabel = d.totalMl >= 1000
                                ? '${(d.totalMl / 1000).toStringAsFixed(1)}L'
                                : '${d.totalMl}';
                            return Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    barLabel,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slate400,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 450),
                                    curve: Curves.easeOutCubic,
                                    width: 26,
                                    height: 132 * heightFactor,
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(10),
                                      ),
                                      gradient: d.metGoal
                                          ? const LinearGradient(
                                              begin: Alignment.bottomCenter,
                                              end: Alignment.topCenter,
                                              colors: [AppColors.teal500, AppColors.aqua400],
                                            )
                                          : null,
                                      color: d.metGoal
                                          ? null
                                          : d.isToday
                                              ? AppColors.aqua400
                                              : AppColors.aqua200,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    d.dayLetter,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: d.isToday ? AppColors.aqua600 : AppColors.slate400,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 2x2 Stats Grid
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Best Day',
                    value: bestDayLabel,
                    subtitle: '${formatter.format(bestDayAmount)} ml',
                    subtitleColor: AppColors.aqua600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Current Streak',
                    value: '🔥 ${hp.streakDays} days',
                    subtitle: 'Keep it going!',
                    subtitleColor: AppColors.slate400,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Days Goal Met',
                    value: '$metCount / 7',
                    valueColor: AppColors.emerald600,
                    subtitle: 'Last 7 days',
                    subtitleColor: AppColors.slate400,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Weekly Total',
                    value: '${(sum / 1000).toStringAsFixed(1)} L',
                    valueColor: AppColors.aqua600,
                    subtitle: '${formatter.format(sum)} ml',
                    subtitleColor: AppColors.slate400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;
  final String subtitle;
  final Color subtitleColor;

  const _StatCard({
    required this.title,
    required this.value,
    this.valueColor = AppColors.slate800,
    required this.subtitle,
    required this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate900.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.slate400,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedGoalLinePainter extends CustomPainter {
  final double ratioFromBottom;

  _DashedGoalLinePainter({required this.ratioFromBottom});

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * (1.0 - ratioFromBottom);
    final paint = Paint()
      ..color = AppColors.aqua300
      ..strokeWidth = 2;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + dashWidth, size.width), y), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedGoalLinePainter oldDelegate) =>
      oldDelegate.ratioFromBottom != ratioFromBottom;
}
