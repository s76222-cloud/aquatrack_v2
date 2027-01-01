import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../providers/hydration_provider.dart';
import '../theme/app_theme.dart';
import 'add_intake_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _selectedDate = DateTime.now();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _openEditModal(IntakeLog log) {
    String selectedType = log.drinkType;
    final amountCtrl = TextEditingController(text: log.amountMl.toString());
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(log.consumedAt);

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text(
                'Edit Intake Entry',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate800,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Drink Type',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate500),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(fillColor: AppColors.slate50),
                      items: kDrinkTypes.values
                          .map((m) => DropdownMenuItem(value: m.name, child: Text('${m.icon} ${m.name}')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => selectedType = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Amount (ml)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate500),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                      decoration: const InputDecoration(fillColor: AppColors.slate50),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Time',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate500),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: selectedTime,
                        );
                        if (picked != null) {
                          setModalState(() => selectedTime = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.slate50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.slate200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              formatTimeOfDay(selectedTime),
                              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate800),
                            ),
                            const Icon(Icons.access_time_rounded, size: 18, color: AppColors.aqua600),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.slate600,
                    backgroundColor: AppColors.slate100,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.aqua600,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    final amount = int.tryParse(amountCtrl.text.trim()) ?? 0;
                    if (amount < 1 || amount > 5000) {
                      showAquaToast(context, 'Amount must be between 1 and 5,000 ml.', type: AquaToastType.error);
                      return;
                    }
                    final updatedTime = DateTime(
                      log.consumedAt.year,
                      log.consumedAt.month,
                      log.consumedAt.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    );
                    await context.read<HydrationProvider>().updateLog(
                          log.id,
                          selectedType,
                          amount,
                          updatedTime,
                        );
                    if (!dialogCtx.mounted) return;
                    Navigator.pop(dialogCtx);
                    if (!mounted) return;
                    showAquaToast(context, 'Entry updated!', type: AquaToastType.success);
                  },
                  child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(amountCtrl.dispose);
  }

  void _openDeleteModal(IntakeLog log) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            'Delete Entry?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.slate800,
            ),
          ),
          content: const Text(
            'This will remove the record and recalculate your daily total and Pou state.',
            style: TextStyle(fontSize: 13.5, color: AppColors.slate500, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.slate600,
                backgroundColor: AppColors.slate100,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.rose600,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                await context.read<HydrationProvider>().deleteLog(log.id);
                if (!dialogCtx.mounted) return;
                Navigator.pop(dialogCtx);
                if (!mounted) return;
                showAquaToast(context, 'Entry deleted.', type: AquaToastType.info);
              },
              child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hp = context.watch<HydrationProvider>();
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final isToday = isSameDay(_selectedDate, now);
    final isYesterday = isSameDay(_selectedDate, yesterday);

    final logs = hp.logsForDate(_selectedDate);
    final total = logs.fold<int>(0, (sum, l) => sum + l.amountMl);
    final pct = hp.dailyGoalMl > 0 ? ((total / hp.dailyGoalMl) * 100).round() : 0;
    final dateLabel = isToday ? 'Today' : DateFormat('yyyy-MM-dd').format(_selectedDate);
    final formatter = NumberFormat('#,###');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Intake History',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate800,
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.aqua600,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddIntakeScreen(initialDate: _selectedDate),
                    ),
                  ),
                  child: const Text(
                    '+ Add',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Date filter pills + calendar picker
            Row(
              children: [
                _FilterPill(
                  label: 'Today',
                  active: isToday,
                  onTap: () => setState(() => _selectedDate = now),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Yesterday',
                  active: isYesterday,
                  onTap: () => setState(() => _selectedDate = yesterday),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.slate200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('dd MMM yyyy').format(_selectedDate),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate700,
                            ),
                          ),
                          const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.aqua600),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Daily Summary Gradient Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [AppColors.aqua500, AppColors.teal500],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.aqua500.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total for $dateLabel',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.aqua100,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatter.format(total)} ml',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Goal Progress',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.aqua100,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$pct%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Logs List
            Expanded(
              child: logs.isEmpty
                  ? Center(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.slate100),
                        ),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('💧', style: TextStyle(fontSize: 32)),
                            SizedBox(height: 8),
                            Text(
                              'No entries found',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.slate700,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'No drinks logged for this date.',
                              style: TextStyle(fontSize: 12, color: AppColors.slate400),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: logs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final log = logs[i];
                        final meta = kDrinkTypes[log.drinkType] ?? kDrinkTypes['Other']!;
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.slate100),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.slate900.withValues(alpha: 0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: meta.bgColor,
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(color: meta.borderColor),
                                ),
                                alignment: Alignment.center,
                                child: Text(meta.icon, style: const TextStyle(fontSize: 19)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.slate800,
                                        ),
                                        children: [
                                          TextSpan(text: log.drinkType),
                                          TextSpan(
                                            text: ' • ${log.amountMl} ml',
                                            style: const TextStyle(color: AppColors.aqua600),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      DateFormat('h:mm a').format(log.consumedAt),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.slate400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _RowActionButton(
                                icon: Icons.edit_outlined,
                                color: AppColors.aqua600,
                                hoverBg: AppColors.aqua50,
                                onTap: () => _openEditModal(log),
                              ),
                              const SizedBox(width: 6),
                              _RowActionButton(
                                icon: Icons.delete_outline_rounded,
                                color: AppColors.rose600,
                                hoverBg: AppColors.rose50,
                                onTap: () => _openDeleteModal(log),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.aqua600 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.aqua600 : AppColors.slate200,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.slate600,
          ),
        ),
      ),
    );
  }
}

class _RowActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color hoverBg;
  final VoidCallback onTap;

  const _RowActionButton({
    required this.icon,
    required this.color,
    required this.hoverBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.slate50,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: AppColors.slate500),
        ),
      ),
    );
  }
}
