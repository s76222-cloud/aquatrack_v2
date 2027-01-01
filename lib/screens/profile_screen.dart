import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../providers/auth_provider.dart';
import '../providers/hydration_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/pou_mascot.dart';
import 'goal_bmi_screen.dart';
import 'reminder_screen.dart';
import 'splash_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _openPouCustomizer(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return Consumer<HydrationProvider>(
          builder: (ctx, hp, _) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text(
                'Customize Your Pou',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 16),
                        child: PouMascot(
                          percent: hp.progressPercent,
                          bodyColor: hp.pouColor,
                          accessoryKey: hp.pouAccessoryKey,
                          size: 132,
                        ),
                      ),
                    ),
                    const Text(
                      'BODY COLOR',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.slate500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: kPouColors.map((opt) {
                        final selected = hp.pouColorHex.toLowerCase() == opt.hex.toLowerCase();
                        return GestureDetector(
                          onTap: () => hp.setPouColor(opt.hex, opt.name),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: opt.color,
                              border: Border.all(
                                color: selected ? AppColors.slate900 : AppColors.slate200,
                                width: selected ? 3 : 2,
                              ),
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color: opt.color.withValues(alpha: 0.45),
                                        blurRadius: 8,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'ACCESSORY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.slate500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kPouAccessories.map((acc) {
                        final selected = hp.pouAccessoryKey == acc.key;
                        final displayLabel = acc.emoji.isEmpty ? acc.label : '${acc.emoji} ${acc.label}';
                        final displayName = acc.key == 'none' ? 'No Accessory' : acc.label;
                        return GestureDetector(
                          onTap: () => hp.setPouAccessory(acc.key, displayName),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? const Color(0xFFE0F2FE) : AppColors.slate50,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: selected ? AppColors.primaryTeal : const Color(0xFFCBD5E1),
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              displayLabel,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: AppColors.slate800,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(dialogCtx),
                    child: const Text(
                      'Done',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openAboutModal(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.aqua500,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: const Text('💧', style: TextStyle(fontSize: 26)),
              ),
              const SizedBox(height: 12),
              const Text(
                'AquaTrack v2.0',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate800,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'UMT CSM3114 • SDG 3 Native Flutter App',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.aqua600,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'AquaTrack promotes everyday hydration awareness supporting SDG 3: Good Health and Well-Being. Built natively in Flutter & Dart.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: AppColors.slate500, height: 1.45),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.amber50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.amber100),
                ),
                child: const Text(
                  'Disclaimer: Daily hydration goals and BMI estimates are for general wellness tracking only and do not constitute medical advice.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: AppColors.amber700, height: 1.4),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.aqua600,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Close', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _signOut(BuildContext context) async {
    context.read<HydrationProvider>().clearUser();
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    showAquaToast(context, 'Signed out successfully.', type: AquaToastType.info);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SplashScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final hp = context.watch<HydrationProvider>();
    final initial = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.trim()[0].toUpperCase()
        : 'A';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Profile & Settings',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.slate800,
              ),
            ),

            const SizedBox(height: 16),

            // User Info Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.slate100),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slate900.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.aqua400, AppColors.teal500],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Guest',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.slate800,
                          ),
                        ),
                        Text(
                          user?.email ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.slate400),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _InfoPill(
                              text: 'BMI: ${(user?.bmi ?? 0).toStringAsFixed(1)}',
                              bg: AppColors.aqua50,
                              fg: AppColors.aqua700,
                            ),
                            _InfoPill(
                              text: '🔥 ${hp.streakDays}-day streak',
                              bg: AppColors.orange50,
                              fg: AppColors.orange600,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Settings Menu Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.slate100),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slate900.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _MenuRow(
                    emoji: '🎯',
                    title: 'Daily Goal & BMI',
                    subtitle: 'Current target: ${(hp.dailyGoalMl / 1000).toStringAsFixed(2)} L / day',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GoalBmiScreen()),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.slate100),
                  _MenuRow(
                    emoji: '⏰',
                    title: 'Reminder Settings',
                    subtitle: hp.reminders.enabled
                        ? 'Every ${hp.reminders.intervalHours} hr(s)'
                        : 'Paused',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ReminderScreen()),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.slate100),
                  _MenuRow(
                    emoji: '🎨',
                    title: 'Customize Pou',
                    subtitle: 'Color: ${hp.pouColorName} • ${hp.pouAccessoryName}',
                    onTap: () => _openPouCustomizer(context),
                  ),
                  const Divider(height: 1, color: AppColors.slate100),
                  _MenuRow(
                    emoji: 'ℹ️',
                    title: 'About AquaTrack',
                    subtitle: 'Version 2.0 • SDG 3 Native Flutter',
                    onTap: () => _openAboutModal(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Sign Out button
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.rose50,
                foregroundColor: AppColors.rose600,
                side: const BorderSide(color: AppColors.rose200),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: () => _signOut(context),
              child: const Text(
                'Sign Out',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _InfoPill({required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuRow({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(emoji, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.slate400),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.slate500, size: 22),
          ],
        ),
      ),
    );
  }
}
