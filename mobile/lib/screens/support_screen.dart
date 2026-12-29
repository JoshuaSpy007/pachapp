import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';

class SupportScreen extends StatefulWidget {
  final String? initialSubject;
  final String? initialMessage;

  const SupportScreen({super.key, this.initialSubject, this.initialMessage});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  SupportOverview? _data;
  bool _loading = true;
  bool _submitting = false;
  late final TextEditingController _subjectCtrl;
  late final TextEditingController _messageCtrl;

  @override
  void initState() {
    super.initState();
    _subjectCtrl = TextEditingController(text: widget.initialSubject ?? '');
    _messageCtrl = TextEditingController(text: widget.initialMessage ?? '');
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await context.read<AppProvider>().fetchSupport();
      if (mounted) {
        setState(() {
          _data = res;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitTicket() async {
    if (_subjectCtrl.text.trim().isEmpty || _messageCtrl.text.trim().isEmpty) return;
    setState(() => _submitting = true);
    try {
      await context.read<AppProvider>().createSupportTicket(_subjectCtrl.text, _messageCtrl.text);
      _subjectCtrl.clear();
      _messageCtrl.clear();
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Support request submitted.')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppProvider>().s;
    final ward = _data?.wardSupport;

    return Scaffold(
      appBar: AppBar(title: Text(s.localBodySupport)),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: PachColors.primary))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (ward != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${ward.localBodyName} (${ward.name})',
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: PachColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (ward.supportPhone != null) _InfoLine(Icons.phone_outlined, ward.supportPhone!),
                          if (ward.supportEmail != null) _InfoLine(Icons.email_outlined, ward.supportEmail!),
                          if (ward.officeHours != null) _InfoLine(Icons.schedule_outlined, ward.officeHours!),
                          if (ward.officeAddress != null)
                            _InfoLine(Icons.location_on_outlined, ward.officeAddress!),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          s.submitTicket,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: PachColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _subjectCtrl,
                          decoration: InputDecoration(labelText: s.supportSubject),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _messageCtrl,
                          maxLines: 3,
                          decoration: InputDecoration(labelText: s.supportMessage),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: _submitting ? null : _submitTicket,
                          child: Text(s.submitTicket),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  s.myTickets,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: PachColors.primaryDark),
                ),
                const SizedBox(height: 8),
                if ((_data?.tickets ?? []).isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(s.noNotifications, style: const TextStyle(color: PachColors.textSecondary)),
                    ),
                  )
                else
                  ..._data!.tickets.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            title: Text(t.subject, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(
                              '${t.message}\n${DateFormat('MMM d, yyyy').format(t.createdAt)}${t.resolutionNote != null ? "\nReply: ${t.resolutionNote}" : ""}',
                            ),
                            isThreeLine: true,
                            trailing: Chip(
                              label: Text(t.status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                              backgroundColor: t.status == 'RESOLVED'
                                  ? PachColors.primarySoft
                                  : PachColors.accentGoldBg,
                            ),
                          ),
                        ),
                      )),
              ],
            ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoLine(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: PachColors.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
        ],
      ),
    );
  }
}
