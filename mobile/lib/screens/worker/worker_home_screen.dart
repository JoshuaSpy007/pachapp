import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/pach_header.dart';
import 'worker_bonus_screen.dart';
import 'worker_calendar_screen.dart';
import 'worker_collect_flow_screen.dart';

class WorkerHomeScreen extends StatelessWidget {
  const WorkerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final d = app.workerDashboard;
    final isMl = app.lang == 'ml';
    final name = d?.fullName.split(' ').first ?? 'Worker';
    final progress = (d != null && d.monthlyTargetHouses > 0)
        ? (d.housesCompletedThisMonth / d.monthlyTargetHouses).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      children: [
        const PachHeader(),
        Expanded(
          child: RefreshIndicator(
            color: PachColors.primary,
            onRefresh: app.refreshWorkerAll,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              children: [
                Text(
                  isMl ? 'നമസ്കാരം, $name!' : 'Good morning, $name!',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: PachColors.primaryDark,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  d != null
                      ? '${d.workerCode} • ${d.localBodyName}, ${d.wardName}'
                      : 'Green Army • Assigned Ward',
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: PachColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),

                // Today's Task Card with left green accent bar
                Container(
                  decoration: BoxDecoration(
                    color: PachColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PachColors.border),
                    boxShadow: PachColors.cardShadow,
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        Container(
                          width: 5,
                          decoration: const BoxDecoration(
                            color: PachColors.primary,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(18),
                              bottomLeft: Radius.circular(18),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isMl ? 'ഇന്നത്തെ ചുമതല' : "Today's Task",
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: PachColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${d?.todayLocality ?? 'Assigned Ward'} • ${d?.todayHousesCount ?? 0} Houses',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: PachColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.schedule_rounded,
                                        size: 16, color: PachColors.textSecondary),
                                    const SizedBox(width: 5),
                                    Text(
                                      d?.todayTimeSlot ?? '9:00 AM - 1:00 PM',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        color: PachColors.textPrimary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _StatusChip(
                                      label: '${d?.todayAvailableCount ?? 0} Available',
                                      bg: PachColors.primarySoft,
                                      fg: PachColors.primaryDark,
                                    ),
                                    _StatusChip(
                                      label: '${d?.todayRescheduledCount ?? 0} Rescheduled',
                                      bg: PachColors.accentGoldBg,
                                      fg: PachColors.accentGold,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Monthly Target Card (tappable -> Bonus & Incentives)
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const WorkerBonusScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: PachColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: PachColors.border),
                      boxShadow: PachColors.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isMl ? 'പ്രതിമാസ ലക്ഷ്യം' : 'Monthly Target',
                          style: const TextStyle(
                            fontSize: 13,
                            color: PachColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 9,
                            backgroundColor: const Color(0xFFE6EDE7),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(PachColors.primary),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${d?.housesCompletedThisMonth ?? 0} / ${d?.monthlyTargetHouses ?? 250} Houses',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: PachColors.textPrimary,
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
                                '${d?.bonusTokens ?? 0} Tokens = ₹${(d?.bonusInr ?? 0).toStringAsFixed(0)} Bonus',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: PachColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Primary Scan CTA
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const WorkerCollectFlowScreen()),
                      );
                    },
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
                    label: Text(
                      isMl
                          ? 'ഹൗസ് QR സ്കാൻ & ശേഖരിക്കുക'
                          : 'Scan House QR & Collect',
                      style: const TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.w700),
                    ),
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

                // Quick Action Tiles: Notify Houses | Messages
                Row(
                  children: [
                    Expanded(
                      child: _QuickTile(
                        icon: Icons.campaign_outlined,
                        label: isMl ? 'വീടുകളെ അറിയിക്കുക' : 'Notify Houses',
                        onTap: () {
                          app.setTab(1);
                          showSendPickupAlertSheet(context);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickTile(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: isMl ? 'സന്ദേശങ്ങൾ' : 'Messages',
                        badge: d?.unreadMessagesCount ?? 0,
                        onTap: () => app.setTab(2),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _StatusChip({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    this.badge = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: PachColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PachColors.border),
          boxShadow: PachColors.cardShadow,
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 28, color: PachColors.primaryDark),
                if (badge > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: PachColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: PachColors.primaryDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
