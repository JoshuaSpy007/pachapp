import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/pach_header.dart';
import '../widgets/plastic_usage_chart.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;
    final data = app.history;

    return Column(
      children: [
        const PachHeader(),
        Expanded(
          child: RefreshIndicator(
            color: PachColors.primary,
            onRefresh: () => app.fetchHistory(),
            child: data == null
                ? ListView(
                    children: const [
                      SizedBox(height: 80),
                      Center(child: CircularProgressIndicator(color: PachColors.primary)),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    children: [
                      Text(
                        s.pickupHistory,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: PachColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data.addressLine,
                        style: const TextStyle(fontSize: 13.5, color: PachColors.textSecondary),
                      ),
                      const SizedBox(height: 18),
                      // 3-Month Plastic Usage Chart Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      s.threeMonthPlastic,
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        color: PachColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: data.aboveLimit ? PachColors.alertBg : PachColors.primarySoft,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      data.aboveLimit ? s.aboveLimit : s.withinLimit,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: data.aboveLimit ? PachColors.alertText : PachColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              PlasticUsageChart(
                                bars: data.monthlyUsage,
                                limitKg: data.plasticLimit3mKg,
                                limitLabel: s.limitLabel,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        s.pastPickups,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: PachColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (data.pastPickups.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Center(
                              child: Text(
                                s.noPickupsYet,
                                style: const TextStyle(color: PachColors.textSecondary),
                              ),
                            ),
                          ),
                        )
                      else
                        ...data.pastPickups.map((record) {
                          final (bg, fg, label) = switch (record.status) {
                            'APPROVED' => (PachColors.primarySoft, PachColors.primary, s.statusApproved),
                            'REJECTED' => (PachColors.alertBg, PachColors.alertText, s.statusRejected),
                            _ => (PachColors.accentGoldBg, PachColors.accentGold, s.statusPending),
                          };
                          final (srcIcon, srcBg) = switch (record.verificationSource) {
                            'SCALE_PHOTO' => (Icons.scale_outlined, PachColors.ksebBg),
                            'AI_VISION' => (Icons.auto_awesome_outlined, PachColors.rationBg),
                            _ => (Icons.recycling_rounded, PachColors.primarySoft),
                          };
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => _showPickupDetails(context, record, bg, fg, label),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: srcBg,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(srcIcon, size: 20, color: PachColors.primaryDark),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              DateFormat('MMM d, yyyy').format(record.pickupDate),
                                              style: const TextStyle(
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w700,
                                                color: PachColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              record.summaryText,
                                              style: const TextStyle(fontSize: 13, color: PachColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '+${record.tokensAwarded} ${s.tokens}',
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              color: PachColors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: bg,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              label,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: fg,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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

  void _showPickupDetails(
    BuildContext context,
    PickupRecord record,
    Color statusBg,
    Color statusFg,
    String statusLabel,
  ) {
    final s = context.read<AppProvider>().s;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                    child: Text(
                      s.pickupDetails,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: PachColors.primaryDark,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(14)),
                    child: Text(
                      statusLabel,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: statusFg),
                    ),
                  ),
                ],
              ),
              const Divider(height: 22, color: PachColors.border),
              _DetailRow('Date', DateFormat('MMM d, yyyy').format(record.pickupDate)),
              _DetailRow('Summary', record.summaryText),
              _DetailRow('Total Weight', '${record.weightKg.toStringAsFixed(2)} kg'),
              _DetailRow('Plastic Weight', '${record.plasticWeightKg.toStringAsFixed(2)} kg'),
              _DetailRow('Bottles / Covers', '${record.bottleCount} Bottles, ${record.coverCount} Covers'),
              _DetailRow('Verification', record.verificationSource.replaceAll('_', ' ')),
              _DetailRow('Reward Tokens', '+${record.tokensAwarded} ${s.tokens}'),
              if (record.reviewNote != null && record.reviewNote!.isNotEmpty)
                _DetailRow('Reviewer Note', record.reviewNote!),
              if (record.photoUrl != null && record.photoUrl!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Verification / Scale Photo',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    record.photoUrl!,
                    height: 200,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) => progress == null
                        ? child
                        : const SizedBox(
                            height: 160,
                            child: Center(child: CircularProgressIndicator(color: PachColors.primary)),
                          ),
                    errorBuilder: (context, error, stack) => Container(
                      height: 90,
                      color: PachColors.background,
                      alignment: Alignment.center,
                      child: const Text(
                        'Unable to load photo',
                        style: TextStyle(color: PachColors.textMuted),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(s.done),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: PachColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: PachColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
