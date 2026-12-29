import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/pach_header.dart';

class WorkerCalendarScreen extends StatelessWidget {
  const WorkerCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cal = app.workerCalendar;
    final monthLabel = DateFormat('MMMM yyyy').format(DateTime.now());

    return Column(
      children: [
        const PachHeader(),
        Expanded(
          child: RefreshIndicator(
            color: PachColors.primary,
            onRefresh: app.fetchWorkerCalendar,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                const Text(
                  'Collection Calendar',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: PachColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => showSendPickupAlertSheet(context),
                    icon: const Icon(Icons.campaign_outlined, size: 22),
                    label: const Text('Send Pickup Alert to Ward'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PachColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: PachColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PachColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        monthLabel,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: PachColors.primaryDark,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: PachColors.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '${cal?.wardHouseCount ?? 0} Houses',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: PachColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Assigned Tasks',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: PachColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 10),
                if (cal == null || cal.tasks.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: PachColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: PachColors.border),
                    ),
                    child: const Text(
                      'No tasks published by your IT Officer yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: PachColors.textSecondary),
                    ),
                  )
                else
                  ...cal.tasks.map((t) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: PachColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: PachColors.border),
                          boxShadow: PachColors.cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.ward,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: PachColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.schedule_rounded,
                                    size: 15, color: PachColors.textSecondary),
                                const SizedBox(width: 5),
                                Text(
                                  t.scheduleLabel,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: PachColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: PachColors.primarySoft,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                t.targetText,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: PachColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

void showSendPickupAlertSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _SendPickupAlertSheet(),
  );
}

class _SendPickupAlertSheet extends StatefulWidget {
  const _SendPickupAlertSheet();

  @override
  State<_SendPickupAlertSheet> createState() => _SendPickupAlertSheetState();
}

class _SendPickupAlertSheetState extends State<_SendPickupAlertSheet> {
  final _noteCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(
      text: DateFormat('MMM d, yyyy').format(DateTime.now()));
  String _timeSlot = '9:00 AM - 1:00 PM';
  int _selectedTemplate = 0;
  bool _includeMl = true;
  bool _sending = false;

  static const _templates = [
    'Coming for waste collection. Are you available?',
    'Please keep clean dry waste outside.',
  ];

  @override
  void dispose() {
    _noteCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    try {
      final count = await context.read<AppProvider>().sendWorkerBroadcast(
            pickupDate: _dateCtrl.text,
            timeSlot: _timeSlot,
            message: _templates[_selectedTemplate],
            note: _noteCtrl.text.trim(),
            includeMalayalam: _includeMl,
          );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pickup alert sent to $count houses!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send alert: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cal = context.watch<AppProvider>().workerCalendar;
    final ward = cal?.wardName ?? 'Assigned Ward';
    final count = cal?.wardHouseCount ?? 0;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: PachColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: PachColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Send Pickup Alert',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: PachColors.primaryDark,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: PachColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'To: $ward ($count Houses)',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: PachColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _dateCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Pickup Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _timeSlot,
                      decoration: const InputDecoration(labelText: 'Time Slot'),
                      items: const [
                        DropdownMenuItem(
                            value: '9:00 AM - 1:00 PM',
                            child: Text('9 AM - 1 PM')),
                        DropdownMenuItem(
                            value: '2:00 PM - 5:00 PM',
                            child: Text('2 PM - 5 PM')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _timeSlot = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Quick Message Template',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...List.generate(_templates.length, (idx) {
                final selected = _selectedTemplate == idx;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTemplate = idx),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: selected
                          ? PachColors.primarySoft
                          : PachColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? PachColors.primary : PachColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _templates[idx],
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: PachColors.textPrimary,
                            ),
                          ),
                        ),
                        if (selected)
                          const Icon(Icons.check_rounded,
                              color: PachColors.primary, size: 18),
                      ],
                    ),
                  ),
                );
              }),
              TextField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  hintText: 'Add optional note...',
                  prefixIcon: Icon(Icons.edit_note_rounded),
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: PachColors.primary,
                title: const Text(
                  'Include Malayalam translation',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                value: _includeMl,
                onChanged: (v) => setState(() => _includeMl = v),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _sending ? null : _send,
                  icon: const Icon(Icons.campaign_outlined),
                  label: Text(
                    _sending ? 'Sending...' : 'Send Alert to $count Houses',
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
