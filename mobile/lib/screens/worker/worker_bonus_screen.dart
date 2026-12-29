import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/app_provider.dart';

class WorkerBonusScreen extends StatefulWidget {
  const WorkerBonusScreen({super.key});

  @override
  State<WorkerBonusScreen> createState() => _WorkerBonusScreenState();
}

class _WorkerBonusScreenState extends State<WorkerBonusScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().fetchWorkerBonuses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final b = app.workerBonuses;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bonus & Incentives',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
        ),
      ),
      body: RefreshIndicator(
        color: PachColors.primary,
        onRefresh: app.fetchWorkerBonuses,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // Green Gradient Incentive Card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E8540), Color(0xFF165222)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: PachColors.cardShadow,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      b?.periodLabel ?? 'Monthly Incentive',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '₹${(b?.totalInr ?? 0).toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${b?.totalTokens ?? 0} Tokens • ${b?.tokensPerRupee ?? 10} tokens = ₹1',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded,
                            size: 15, color: PachColors.primary),
                        SizedBox(width: 5),
                        Text(
                          'Credited with Monthly Pay',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: PachColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: 'Verified',
                    value: '${b?.verifiedTokens ?? 0} pts',
                    icon: Icons.check_circle_rounded,
                    color: PachColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniStat(
                    label: 'Pending Review',
                    value: '${b?.pendingTokens ?? 0} pts',
                    icon: Icons.schedule_rounded,
                    color: PachColors.accentGold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            const Text(
              'Recent Earnings',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: PachColors.primaryDark,
              ),
            ),
            const SizedBox(height: 10),

            if (b == null || b.recentEarnings.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: PachColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: PachColors.border),
                ),
                child: const Text(
                  'No earnings recorded yet. Scan a House QR to submit your first collection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: PachColors.textSecondary, fontSize: 13.5),
                ),
              )
            else
              ...b.recentEarnings.map((e) {
                final approved = e.status == 'APPROVED';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: PachColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: PachColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.houseLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                                color: PachColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  '${e.pickupDate} • ',
                                  style: const TextStyle(
                                      fontSize: 12, color: PachColors.textSecondary),
                                ),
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
                                  approved ? 'AI Verified' : 'Pending Review',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: approved
                                        ? PachColors.primary
                                        : PachColors.accentGold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '+${e.bonusTokens} pts',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: approved
                              ? PachColors.primary
                              : PachColors.accentGold,
                        ),
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 16),
            Text(
              'Incentives are released monthly by ${b?.localBodyName ?? 'your Local Body'}.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: PachColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                    fontSize: 12.5,
                    color: PachColors.textSecondary,
                    fontWeight: FontWeight.w600),
              ),
              Icon(icon, size: 17, color: color),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
