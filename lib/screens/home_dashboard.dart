import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../providers/auth_provider.dart';
import '../providers/hydration_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/pou_mascot.dart';
import 'add_intake_screen.dart';
import 'goal_bmi_screen.dart';
import 'reminder_screen.dart';

class HomeDashboard extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeDashboard({super.key, this.onNavigateTab});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  String _pouMessage = '';
  bool _pouPop = false;
  Timer? _msgTimer;

  @override
  void dispose() {
    _msgTimer?.cancel();
    super.dispose();
  }

  void _tapPou(PouStateInfo state) {
    _msgTimer?.cancel();
    setState(() {
      _pouMessage = state.tip;
      _pouPop = true;
    });
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _pouPop = false);
    });
    _msgTimer = Timer(const Duration(milliseconds: 2800), () {
      if (mounted) setState(() => _pouMessage = '');
    });
  }

  Future<void> _quickAdd(int amountMl) async {
    final hp = context.read<HydrationProvider>();
    final hitGoal = await hp.addLog('Water', amountMl, DateTime.now());
    if (!mounted) return;

    setState(() => _pouPop = true);
    showAquaToast(context, 'Added +$amountMl ml Water!', type: AquaToastType.success);

    if (hitGoal) {
      Future.delayed(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        showAquaToast(
          context,
          'Daily goal reached! ${hp.streakDays}-day streak!',
          type: AquaToastType.success,
        );
      });
    }

    Future.delayed(const Duration(milliseconds: 460), () {
      if (mounted) setState(() => _pouPop = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final hp = context.watch<HydrationProvider>();

    final todayTotal = hp.todayTotalMl;
    final goal = hp.dailyGoalMl;
    final pct = hp.progressPercent;
    final progressFactor = (pct / 100).clamp(0.0, 1.0);
    final pouState = PouStateInfo.fromPercent(pct);
    final streak = hp.streakDays;
    final nextReminder = hp.reminders.getNextReminder();
    final recentLogs = hp.logsForDate(DateTime.now()).take(3).toList();
    final weeklyDays = hp.weeklyDays;
    final formatter = NumberFormat('#,###');

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Good hydration day,',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slate500,
                      ),
                    ),
                    Text(
                      '${user?.firstName ?? 'Friend'} 👋',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slate800,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _HeaderIconButton(
                      icon: Icons.calculate_outlined,
                      tooltip: 'BMI & Goal',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GoalBmiScreen()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _HeaderIconButton(
                      icon: Icons.notifications_outlined,
                      tooltip: 'Reminders',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ReminderScreen()),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Pou Mascot Hero Card
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.slate100),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slate900.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  // Soft aura glow behind Pou
                  Positioned(
                    top: 12,
                    child: IgnorePointer(
                      child: Container(
                        width: 190,
                        height: 190,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              pouState.auraColor,
                              pouState.auraColor.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      // Speech tip or hint
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _pouMessage.isNotEmpty
                            ? Container(
                                key: ValueKey(_pouMessage),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.slate800,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _pouMessage,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              )
                            : const Text(
                                'Tap your hydration buddy!',
                                key: ValueKey('hint'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.slate400,
                                ),
                              ),
                      ),

                      const SizedBox(height: 12),

                      PouMascot(
                        percent: pct,
                        bodyColor: hp.pouColor,
                        accessoryKey: hp.pouAccessoryKey,
                        size: 176,
                        popTrigger: _pouPop,
                        onTap: () => _tapPou(pouState),
                      ),

                      const SizedBox(height: 14),

                      // State badge pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: pouState.badgeBg,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: pouState.badgeBorder),
                        ),
                        child: Text(
                          pouState.label,
                          style: TextStyle(
                            color: pouState.badgeText,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Percentage readout
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$pct%',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: AppColors.slate800,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'daily intake',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slate400,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Gradient horizontal progress bar
                      Container(
                        height: 14,
                        width: double.infinity,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.slate100,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 450),
                                curve: Curves.easeOutCubic,
                                width: constraints.maxWidth * progressFactor,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  gradient: LinearGradient(colors: pouState.barColors),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${formatter.format(todayTotal)} ml logged',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate500,
                            ),
                          ),
                          Text(
                            'Goal: ${formatter.format(goal)} ml',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Quick Add section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'QUICK ADD',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppColors.slate500,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddIntakeScreen()),
                  ),
                  child: const Text(
                    '+ Custom Drink',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.aqua600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [150, 250, 500].map((amt) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: amt == 150 ? 0 : 5,
                      right: amt == 500 ? 0 : 5,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _quickAdd(amt),
                        child: Ink(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [AppColors.aqua500, AppColors.aqua600],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.aqua600.withValues(alpha: 0.22),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                '+$amt ml',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const Text(
                                'Water',
                                style: TextStyle(
                                  color: AppColors.aqua100,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Streak Counter Card with 7-day dots
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.slate100),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slate900.withValues(alpha: 0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.orange50,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: const Text('🔥', style: TextStyle(fontSize: 20)),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$streak-day streak!',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.slate800,
                                ),
                              ),
                              Text(
                                pct >= 100
                                    ? 'Goal completed today!'
                                    : 'Hit 100% to grow your streak',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.slate400,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => widget.onNavigateTab?.call(2),
                        child: const Text(
                          'Insights →',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.aqua600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.slate50),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: weeklyDays.map((day) {
                      return Column(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: day.metGoal
                                  ? const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [AppColors.aqua400, AppColors.teal500],
                                    )
                                  : null,
                              color: day.metGoal
                                  ? null
                                  : day.isToday
                                      ? AppColors.aqua50
                                      : AppColors.slate100,
                              border: !day.metGoal && day.isToday
                                  ? Border.all(color: AppColors.aqua300, width: 2)
                                  : null,
                            ),
                            child: Text(
                              day.metGoal ? '✓' : day.dayLetter,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: day.metGoal
                                    ? Colors.white
                                    : day.isToday
                                        ? AppColors.aqua600
                                        : AppColors.slate400,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            day.dayLetter,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
                              color: day.isToday ? AppColors.aqua600 : AppColors.slate400,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Next Reminder Banner
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReminderScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.aqua50.withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.aqua100),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.aqua500,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text('⏰', style: TextStyle(fontSize: 17)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hp.reminders.enabled && nextReminder != null
                                ? 'Next reminder: ${formatTimeOfDay(nextReminder)}'
                                : 'Reminders paused',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.aqua900,
                            ),
                          ),
                          Text(
                            hp.reminders.enabled
                                ? 'Every ${hp.reminders.intervalHours} hr(s) • ${formatTimeOfDay(hp.reminders.startTime)}–${formatTimeOfDay(hp.reminders.endTime)}'
                                : 'Tap to turn on Hydration Rhythm',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.aqua700.withValues(alpha: 0.82),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.aqua500),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Recent Activity Preview
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.slate100),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slate900.withValues(alpha: 0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Activity',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate800,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => widget.onNavigateTab?.call(1),
                        child: const Text(
                          'View all',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.aqua600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (recentLogs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        'No drinks logged yet today. Tap a Quick Add button!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppColors.slate400),
                      ),
                    )
                  else
                    ...recentLogs.map((log) {
                      final meta = kDrinkTypes[log.drinkType] ?? kDrinkTypes['Other']!;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: meta.bgColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: meta.borderColor),
                              ),
                              alignment: Alignment.center,
                              child: Text(meta.icon, style: const TextStyle(fontSize: 16)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.drinkType,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.slate800,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('h:mm a').format(log.consumedAt),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.slate400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '+${log.amountMl} ml',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.aqua600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.slate100),
            boxShadow: [
              BoxShadow(
                color: AppColors.slate900.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: AppColors.aqua600, size: 21),
        ),
      ),
    );
  }
}
