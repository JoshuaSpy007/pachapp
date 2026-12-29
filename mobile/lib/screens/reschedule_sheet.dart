import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';

class RescheduleSheet extends StatefulWidget {
  final NextPickup pickup;
  const RescheduleSheet({super.key, required this.pickup});

  @override
  State<RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<RescheduleSheet> {
  RescheduleSlots? _slots;
  DateTime? _selectedDate;
  String? _selectedSlot;
  final _noteCtrl = TextEditingController();
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  Future<void> _loadSlots() async {
    try {
      final slots = await context.read<AppProvider>().fetchRescheduleSlots();
      if (!mounted) return;
      setState(() {
        _slots = slots;
        _selectedDate = slots.dates.isNotEmpty ? slots.dates.first : DateTime.now().add(const Duration(days: 2));
        _selectedSlot = slots.timeSlots.isNotEmpty ? slots.timeSlots.first : widget.pickup.timeSlot;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _confirm() async {
    if (_selectedDate == null || _selectedSlot == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await context.read<AppProvider>().reschedulePickup(
            scheduleId: widget.pickup.scheduleId,
            newDate: _selectedDate!,
            timeSlot: _selectedSlot!,
            note: _noteCtrl.text,
          );
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppProvider>().s;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: PachColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: PachColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.reschedulePickup,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: PachColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${s.currentLabel}: ${DateFormat('MMM d').format(widget.pickup.scheduledDate)} • ${widget.pickup.timeSlot}',
                        style: const TextStyle(fontSize: 13, color: PachColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: PachColors.textSecondary),
                ),
              ],
            ),
            const Divider(height: 20, color: PachColors.border),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator(color: PachColors.primary)),
              )
            else ...[
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: PachColors.alertText, fontSize: 13)),
                const SizedBox(height: 10),
              ],
              Text(s.pickNewDate, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (_slots?.dates ?? []).map((date) {
                  final selected = _selectedDate != null &&
                      DateUtils.isSameDay(_selectedDate!, date);
                  return ChoiceChip(
                    label: Text(DateFormat('MMM d (EEE)').format(date)),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: PachColors.primary,
                    backgroundColor: PachColors.surface,
                    side: BorderSide(color: selected ? PachColors.primary : PachColors.border),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : PachColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    onSelected: (_) => setState(() => _selectedDate = date),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(s.preferredTimeSlot, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (_slots?.timeSlots ?? []).map((slot) {
                  final selected = _selectedSlot == slot;
                  return ChoiceChip(
                    label: Text(slot),
                    selected: selected,
                    checkmarkColor: PachColors.primary,
                    selectedColor: PachColors.primarySoft,
                    backgroundColor: PachColors.surface,
                    side: BorderSide(color: selected ? PachColors.primary : PachColors.border),
                    labelStyle: TextStyle(
                      color: selected ? PachColors.primaryDark : PachColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    onSelected: (_) => setState(() => _selectedSlot = slot),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(s.noteForWorker, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 8),
              TextField(
                controller: _noteCtrl,
                decoration: InputDecoration(hintText: s.noteHint),
                maxLength: 200,
                buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _submitting ? null : _confirm,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(s.confirmNewDate),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
