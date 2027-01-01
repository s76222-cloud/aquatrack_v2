import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../providers/hydration_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  late bool _enabled;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late int _interval;

  @override
  void initState() {
    super.initState();
    final r = context.read<HydrationProvider>().reminders;
    _enabled = r.enabled;
    _start = r.startTime;
    _end = r.endTime;
    _interval = r.intervalHours;
  }

  Future<void> _pickStart() async {
    final picked = await showTimePicker(context: context, initialTime: _start);
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _pickEnd() async {
    final picked = await showTimePicker(context: context, initialTime: _end);
    if (picked != null) setState(() => _end = picked);
  }

  Future<void> _save() async {
    await context.read<HydrationProvider>().updateReminders(
          enabled: _enabled,
          start: _start,
          end: _end,
          interval: _interval,
        );

    final settings = ReminderSettings(
      enabled: _enabled,
      startTime: _start,
      endTime: _end,
      intervalHours: _interval,
    );
    if (_enabled) {
      await NotificationService.instance
          .scheduleDailyReminders(settings.getSchedule());
    } else {
      await NotificationService.instance.cancelAll();
    }

    if (!mounted) return;
    showAquaToast(context, 'Reminder schedule saved!', type: AquaToastType.success);
  }

  @override
  Widget build(BuildContext context) {
    final previewSchedule = ReminderSettings(
      enabled: _enabled,
      startTime: _start,
      endTime: _end,
      intervalHours: _interval,
    ).getSchedule();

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
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reminder Settings',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.slate800,
                        ),
                      ),
                      Text(
                        'Hydration Rhythm',
                        style: TextStyle(fontSize: 11.5, color: AppColors.slate400),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Settings Card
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
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Enable Reminders',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slate800,
                                ),
                              ),
                              Text(
                                'Gentle prompts during your active hours',
                                style: TextStyle(fontSize: 11.5, color: AppColors.slate400),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _enabled,
                          activeTrackColor: AppColors.aqua500,
                          onChanged: (v) => setState(() => _enabled = v),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: AppColors.slate100),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _TimePickerField(
                            label: 'Start Time',
                            time: _start,
                            onTap: _pickStart,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TimePickerField(
                            label: 'End Time',
                            time: _end,
                            onTap: _pickEnd,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Interval',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<int>(
                      initialValue: _interval,
                      decoration: const InputDecoration(fillColor: AppColors.slate50),
                      items: [1, 2, 3, 4]
                          .map((h) => DropdownMenuItem(
                                value: h,
                                child: Text('Every $h hour${h == 1 ? '' : 's'}'),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _interval = v);
                      },
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.aqua600,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _save,
                      child: const Text(
                        'Save Schedule',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Schedule Preview Card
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
                      "Today's Reminder Schedule",
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (previewSchedule.isEmpty)
                      const Text(
                        'Reminders are currently turned off.',
                        style: TextStyle(fontSize: 12.5, color: AppColors.slate400),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: previewSchedule
                            .map(
                              (t) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: AppColors.aqua50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.aqua100),
                                ),
                                child: Text(
                                  formatTimeOfDay(t),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.aqua700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.amber50,
                        foregroundColor: AppColors.amber700,
                        side: const BorderSide(color: AppColors.amber200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      onPressed: () {
                        showAquaToast(
                          context,
                          'Time to drink a glass of water! Stay hydrated 💧',
                          type: AquaToastType.warn,
                        );
                        NotificationService.instance.showTestNotification();
                      },
                      child: const Text(
                        '🔔 Test Reminder Notification',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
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

class _TimePickerField extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;

  const _TimePickerField({
    required this.label,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.slate600,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.slate50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.slate200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatTimeOfDay(time),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate800,
                  ),
                ),
                const Icon(Icons.access_time_rounded, size: 17, color: AppColors.aqua600),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
