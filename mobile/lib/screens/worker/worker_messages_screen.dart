import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/pach_header.dart';
import 'worker_calendar_screen.dart';

class WorkerMessagesScreen extends StatefulWidget {
  const WorkerMessagesScreen({super.key});

  @override
  State<WorkerMessagesScreen> createState() => _WorkerMessagesScreenState();
}

class _WorkerMessagesScreenState extends State<WorkerMessagesScreen> {
  String _filter = 'ALL';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final all = app.workerMessages;
    final filtered = all.where((m) {
      if (_filter == 'HOUSEHOLD' && m.senderType != 'HOUSEHOLD') return false;
      if (_filter == 'ADMIN' && m.senderType != 'ADMIN') return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return m.senderName.toLowerCase().contains(q) ||
            m.body.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Column(
      children: [
        const PachHeader(),
        Expanded(
          child: RefreshIndicator(
            color: PachColors.primary,
            onRefresh: app.fetchWorkerMessages,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Messages',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: PachColors.primaryDark,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => showSendPickupAlertSheet(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Broadcast'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PachColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 9),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: PachColors.textMuted),
                    hintText: 'Search house or message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: PachColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _Chip(
                      label: 'All (${all.length})',
                      selected: _filter == 'ALL',
                      onTap: () => setState(() => _filter = 'ALL'),
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      label: 'Households',
                      selected: _filter == 'HOUSEHOLD',
                      onTap: () => setState(() => _filter = 'HOUSEHOLD'),
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      label: 'Admin',
                      selected: _filter == 'ADMIN',
                      onTap: () => setState(() => _filter = 'ADMIN'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (filtered.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: PachColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: PachColors.border),
                    ),
                    child: const Text(
                      'No messages yet. Use "+ Broadcast" to notify households in your ward.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: PachColors.textSecondary, fontSize: 13.5),
                    ),
                  )
                else
                  ...filtered.map((m) {
                    IconData icon = Icons.campaign_outlined;
                    if (m.senderType == 'HOUSEHOLD') icon = Icons.home_outlined;
                    if (m.senderType == 'ADMIN') icon = Icons.shield_outlined;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: m.read
                            ? PachColors.surface
                            : PachColors.primarySoft.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: m.read ? PachColors.border : PachColors.primary,
                          width: m.read ? 1 : 1.1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: PachColors.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: PachColors.primaryDark),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.senderName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.5,
                                    color: PachColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  m.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: PachColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!m.read)
                            Container(
                              width: 10,
                              height: 10,
                              margin: const EdgeInsets.only(left: 8),
                              decoration: const BoxDecoration(
                                color: PachColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? PachColors.primary : PachColors.primarySoft,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : PachColors.primaryDark,
          ),
        ),
      ),
    );
  }
}
