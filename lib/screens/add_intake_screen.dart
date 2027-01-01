import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../providers/hydration_provider.dart';
import '../theme/app_theme.dart';

class AddIntakeScreen extends StatefulWidget {
  final IntakeLog? existing;
  final DateTime? initialDate;

  const AddIntakeScreen({super.key, this.existing, this.initialDate});

  @override
  State<AddIntakeScreen> createState() => _AddIntakeScreenState();
}

class _AddIntakeScreenState extends State<AddIntakeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController(text: '250');
  String _drinkType = 'Water';
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _drinkType = existing.drinkType;
      _amountCtrl.text = existing.amountMl.toString();
      _selectedDate = existing.consumedAt;
      _selectedTime = TimeOfDay.fromDateTime(existing.consumedAt);
    } else {
      final base = widget.initialDate ?? DateTime.now();
      _selectedDate = base;
      _selectedTime = TimeOfDay.now();
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = int.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (amount < 1 || amount > 5000) {
      showAquaToast(context, 'Amount must be between 1 and 5,000 ml.', type: AquaToastType.error);
      return;
    }

    setState(() => _saving = true);
    final consumedAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final hp = context.read<HydrationProvider>();
    if (widget.existing == null) {
      final hitGoal = await hp.addLog(_drinkType, amount, consumedAt);
      if (!mounted) return;
      showAquaToast(context, 'Added +$amount ml $_drinkType!', type: AquaToastType.success);
      if (hitGoal) {
        Future.delayed(const Duration(milliseconds: 900), () {
          if (!mounted) return;
          showAquaToast(
            context,
            'Daily goal reached! ${hp.streakDays}-day streak!',
            type: AquaToastType.success,
          );
        });
      }
    } else {
      await hp.updateLog(widget.existing!.id, _drinkType, amount, consumedAt);
      if (!mounted) return;
      showAquaToast(context, 'Entry updated!', type: AquaToastType.success);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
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
                  Text(
                    isEdit ? 'Edit Intake' : 'Add Water Intake',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate800,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Form Card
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'CHOOSE DRINK TYPE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AppColors.slate500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: kDrinkTypes.values.map((meta) {
                          final active = _drinkType == meta.name;
                          return SizedBox(
                            width: (MediaQuery.of(context).size.width - 96) / 3,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => setState(() => _drinkType = meta.name),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
                                  decoration: BoxDecoration(
                                    color: active ? AppColors.aqua600 : AppColors.slate50,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: active ? AppColors.aqua600 : AppColors.slate200,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(meta.icon, style: const TextStyle(fontSize: 14)),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          meta.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: active ? Colors.white : AppColors.slate600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 22),

                      const Text(
                        'AMOUNT (ML)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AppColors.slate500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _amountCtrl,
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
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          if (n == null || n < 10 || n > 5000) {
                            return 'Enter between 10 and 5,000 ml';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [150, 250, 350, 500, 750].map((val) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: val == 150 ? 0 : 3,
                                right: val == 750 ? 0 : 3,
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => setState(() => _amountCtrl.text = val.toString()),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.aqua50,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$val',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.aqua700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 22),

                      const Text(
                        'TIME CONSUMED',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AppColors.slate500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: _pickTime,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.slate200),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                formatTimeOfDay(_selectedTime),
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slate800,
                                ),
                              ),
                              const Icon(Icons.access_time_rounded, color: AppColors.aqua600, size: 20),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.aqua600,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text(
                                'Save Intake',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
