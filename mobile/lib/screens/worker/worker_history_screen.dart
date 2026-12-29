import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/app_provider.dart';

class WorkerHistoryScreen extends StatefulWidget {
  const WorkerHistoryScreen({super.key});

  @override
  State<WorkerHistoryScreen> createState() => _WorkerHistoryScreenState();
}

class _WorkerHistoryScreenState extends State<WorkerHistoryScreen> {
  String _filter = 'ALL';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() =>
      context.read<AppProvider>().fetchWorkerHistory(filter: _filter);

  @override
  Widget build(BuildContext context) {
    final items = context.watch<AppProvider>().workerHistory;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Collection History',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _filter == 'ALL',
                  onTap: () {
                    setState(() => _filter = 'ALL');
                    _load();
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Verified',
                  selected: _filter == 'VERIFIED',
                  onTap: () {
                    setState(() => _filter = 'VERIFIED');
                    _load();
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Flagged',
                  selected: _filter == 'FLAGGED',
                  onTap: () {
                    setState(() => _filter = 'FLAGGED');
                    _load();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: PachColors.primary,
              onRefresh: _load,
              child: items.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: const [
                        Center(
                          child: Text(
                            'No collection records found for this filter.',
                            style: TextStyle(
                                color: PachColors.textSecondary, fontSize: 14),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: items.length,
                      itemBuilder: (context, idx) {
                        final item = items[idx];
                        final approved = item.status == 'APPROVED';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: PachColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: PachColors.border),
                            boxShadow: PachColors.cardShadow,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: PachColors.primarySoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  item.hasScaleProof
                                      ? Icons.scale_rounded
                                      : Icons.recycling_rounded,
                                  color: PachColors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.houseLabel,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                        color: PachColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.pickupDate,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: PachColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      item.summaryText,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: PachColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 9, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: approved
                                            ? PachColors.primarySoft
                                            : PachColors.accentGoldBg,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            approved
                                                ? Icons.check_circle_rounded
                                                : Icons.schedule_rounded,
                                            size: 13,
                                            color: approved
                                                ? PachColors.primary
                                                : PachColors.accentGold,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            approved
                                                ? 'AI Verified'
                                                : 'Pending Review',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: approved
                                                  ? PachColors.primary
                                                  : PachColors.accentGold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '+${item.bonusTokens} pts',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                  color: approved
                                      ? PachColors.primary
                                      : PachColors.accentGold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? PachColors.primary : PachColors.primarySoft,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : PachColors.primaryDark,
          ),
        ),
      ),
    );
  }
}
