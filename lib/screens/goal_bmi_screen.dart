import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/hydration_provider.dart';
import '../theme/app_theme.dart';

class GoalBmiScreen extends StatefulWidget {
  const GoalBmiScreen({super.key});

  @override
  State<GoalBmiScreen> createState() => _GoalBmiScreenState();
}

class _GoalBmiScreenState extends State<GoalBmiScreen> {
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _goalCtrl;
  String _activityLevel = 'moderate';

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    final hp = context.read<HydrationProvider>();
    _heightCtrl = TextEditingController(
      text: (user?.heightCm ?? 170).toStringAsFixed(0),
    );
    _weightCtrl = TextEditingController(
      text: (user?.weightKg ?? 65).toStringAsFixed(0),
    );
    _activityLevel = user?.activityLevel ?? 'moderate';
    _goalCtrl = TextEditingController(text: hp.dailyGoalMl.toString());
  }

  @override
  void dispose() {
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  Future<void> _recalculate() async {
    final h = double.tryParse(_heightCtrl.text.trim()) ?? 0;
    final w = double.tryParse(_weightCtrl.text.trim()) ?? 0;
    if (h < 80 || h > 250 || w < 20 || w > 300) {
      showAquaToast(
        context,
        'Please enter valid height (80–250 cm) and weight (20–300 kg).',
        type: AquaToastType.error,
      );
      return;
    }

    await context.read<AuthProvider>().updateBodyMetrics(
          w,
          h,
          activityLevel: _activityLevel,
        );
    if (!mounted) return;
    showAquaToast(context, 'BMI and recommended intake saved!', type: AquaToastType.info);
  }

  Future<void> _applyRecommended(int ml) async {
    await context.read<HydrationProvider>().setDailyGoal(ml);
    _goalCtrl.text = ml.toString();
    if (!mounted) return;
    showAquaToast(
      context,
      'Daily goal updated to ${(ml / 1000).toStringAsFixed(2)} L!',
      type: AquaToastType.success,
    );
  }

  Future<void> _saveManualGoal() async {
    final ml = int.tryParse(_goalCtrl.text.trim()) ?? 0;
    if (ml < 500 || ml > 10000) {
      showAquaToast(
        context,
        'Goal must be between 500 and 10,000 ml.',
        type: AquaToastType.error,
      );
      return;
    }
    await context.read<HydrationProvider>().setDailyGoal(ml);
    if (!mounted) return;
    showAquaToast(
      context,
      'Daily goal saved: ${NumberFormat('#,###').format(ml)} ml',
      type: AquaToastType.success,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final bmi = user?.bmi ?? 0;
    final category = user?.bmiCategory ?? '—';
    final categoryColor = user?.bmiCategoryColor ?? AppColors.slate500;
    final recMl = user?.recommendedWaterMl ?? 2000;
    final recL = (recMl / 1000).toStringAsFixed(2);
    final formatter = NumberFormat('#,###');

    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.slate200),
                        ),
                        child: const Icon(Icons.chevron_left_rounded, color: AppColors.slate600, size: 22),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Goal & BMI Setup',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate800,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // BMI Calculator Card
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
                    const Text(
                      'BMI & Hydration Calculator',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slate800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Estimate your BMI and suggested daily water intake.',
                      style: TextStyle(fontSize: 11.5, color: AppColors.slate400),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Height (cm)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.slate600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _heightCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                                decoration: const InputDecoration(fillColor: AppColors.slate50),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Weight (kg)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.slate600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _weightCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                                decoration: const InputDecoration(fillColor: AppColors.slate50),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),
                    const Text(
                      'Activity Level',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _activityLevel,
                      decoration: const InputDecoration(fillColor: AppColors.slate50),
                      items: const [
                        DropdownMenuItem(value: 'sedentary', child: Text('Sedentary (mostly sitting)')),
                        DropdownMenuItem(value: 'moderate', child: Text('Moderate / Typical Day')),
                        DropdownMenuItem(value: 'active', child: Text('Active (regular exercise)')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _activityLevel = v);
                      },
                    ),

                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.slate800,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _recalculate,
                      child: const Text(
                        'Calculate BMI & Water Need',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                    ),

                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.aqua50,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.aqua100),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Your BMI',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.slate600,
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.slate800,
                                  ),
                                  children: [
                                    TextSpan(text: '${bmi.toStringAsFixed(1)} '),
                                    TextSpan(
                                      text: '($category)',
                                      style: TextStyle(color: categoryColor),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recommended Intake',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.slate600,
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.aqua700,
                                  ),
                                  children: [
                                    TextSpan(text: '$recL L '),
                                    TextSpan(
                                      text: '(${formatter.format(recMl)} ml)',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.aqua600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.aqua600,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                              ),
                              onPressed: () => _applyRecommended(recMl),
                              child: Text(
                                'Apply Recommended Goal ($recL L)',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Optional wellness starting point only — not medical advice.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 10.5, color: AppColors.slate500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Manual Goal Card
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
                    const Text(
                      'Manual Daily Goal',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slate800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Target amount (ml / day)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _goalCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slate800,
                      ),
                      decoration: const InputDecoration(
                        fillColor: AppColors.slate50,
                        suffixText: 'ml',
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal600,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _saveManualGoal,
                      child: const Text(
                        'Save Goal',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
