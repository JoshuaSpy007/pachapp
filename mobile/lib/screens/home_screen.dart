import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/pach_header.dart';
import 'reschedule_sheet.dart';
import 'segregation_guide_screen.dart';
import 'support_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;
    final data = app.dashboard;
    final numFmt = NumberFormat('#,##0');

    return Column(
      children: [
        const PachHeader(),
        Expanded(
          child: RefreshIndicator(
            color: PachColors.primary,
            onRefresh: () => app.fetchDashboard(),
            child: data == null
                ? ListView(
                    children: [
                      const SizedBox(height: 80),
                      Center(
                        child: app.loadingDashboard
                            ? const CircularProgressIndicator(color: PachColors.primary)
                            : Column(
                                children: [
                                  Text(app.errorMessage ?? s.loading, textAlign: TextAlign.center),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: () => app.fetchDashboard(),
                                    child: Text(s.retry),
                                  ),
                                  const SizedBox(height: 10),
                                  TextButton.icon(
                                    onPressed: () => app.logout(),
                                    icon: const Icon(Icons.logout_rounded, size: 18, color: PachColors.logoutRed),
                                    label: const Text(
                                      'Sign out & switch account',
                                      style: TextStyle(color: PachColors.logoutRed, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    children: [
                      // Greeting row
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Text(
                            s.helloUser(data.fullName.split(' ').first),
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: PachColors.primaryDark,
                            ),
                          ),
                          VerifiedPill(
                            verified: data.verified,
                            verifiedText: s.verified,
                            pendingText: s.pendingVerification,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data.addressLine,
                        style: const TextStyle(fontSize: 13.5, color: PachColors.textSecondary),
                      ),

                      // High Plastic Usage Alert (dynamic from backend 3-month calc)
                      if (data.plasticAlert.aboveLimit) ...[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: PachColors.alertBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: PachColors.alertBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.warning_amber_rounded, color: PachColors.alertText, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.highPlasticAlert,
                                      style: const TextStyle(
                                        color: PachColors.alertText,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      app.lang == 'ml'
                                          ? data.plasticAlert.messageMl
                                          : data.plasticAlert.messageEn,
                                      style: const TextStyle(
                                        color: PachColors.textPrimary,
                                        fontSize: 13,
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    InkWell(
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const SegregationGuideScreen(),
                                        ),
                                      ),
                                      child: Text(
                                        '${s.segregationGuide} →',
                                        style: const TextStyle(
                                          color: PachColors.alertText,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),
                      // Next Waste Pickup card with green left accent stripe
                      _NextPickupCard(pickup: data.nextPickup),

                      const SizedBox(height: 16),
                      // Reward Wallet Summary card
                      Container(
                        decoration: BoxDecoration(
                          color: PachColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: PachColors.border),
                          boxShadow: PachColors.cardShadow,
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -12,
                              bottom: -14,
                              child: Icon(
                                Icons.eco_rounded,
                                size: 86,
                                color: PachColors.primary.withValues(alpha: 0.05),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: PachColors.primarySoft,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.account_balance_wallet_outlined,
                                            size: 16, color: PachColors.primaryDark),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        s.myRewardWallet,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: PachColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        '${numFmt.format(data.tokenBalance)} ${s.tokens}',
                                        style: const TextStyle(
                                          fontSize: 23,
                                          fontWeight: FontWeight.w800,
                                          color: PachColors.primaryDark,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '= ₹${data.rupeeValue.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: PachColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(height: 1, color: PachColors.border),
                                  const SizedBox(height: 12),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => app.setTab(2),
                                    child: Text(
                                      s.redeemAtLink,
                                      style: const TextStyle(
                                        color: PachColors.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Real DB Eco-Impact stats card
                      _EcoImpactCard(impact: data.ecoImpact),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _NextPickupCard extends StatefulWidget {
  final NextPickup? pickup;
  const _NextPickupCard({this.pickup});

  @override
  State<_NextPickupCard> createState() => _NextPickupCardState();
}

class _NextPickupCardState extends State<_NextPickupCard> {
  bool confirming = false;

  Future<void> _confirm() async {
    final p = widget.pickup;
    if (p == null) return;
    setState(() => confirming = true);
    try {
      await context.read<AppProvider>().confirmAvailability(p.scheduleId);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => confirming = false);
    }
  }

  void _openReschedule() {
    final p = widget.pickup;
    if (p == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RescheduleSheet(pickup: p),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppProvider>().s;
    final p = widget.pickup;

    return Container(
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
                borderRadius: BorderRadius.horizontal(left: Radius.circular(18)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: p == null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.nextWastePickup,
                            style: const TextStyle(fontSize: 13.5, color: PachColors.textSecondary),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            s.noPickupScheduled,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: PachColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.noPickupHint,
                            style: const TextStyle(fontSize: 12.5, color: PachColors.textMuted),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.nextWastePickup,
                            style: const TextStyle(fontSize: 13.5, color: PachColors.textSecondary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${DateFormat('MMM d').format(p.scheduledDate)} • ${p.timeSlot}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: PachColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.badge_outlined, size: 16, color: PachColors.textSecondary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  p.worker != null
                                      ? '${s.workerLabel}: ${p.worker!.displayName} (${p.worker!.workerCode})'
                                      : '${s.workerLabel}: ${s.workerUnassigned}',
                                  style: const TextStyle(fontSize: 13, color: PachColors.textSecondary),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: PachColors.border),
                          const SizedBox(height: 12),
                          Text(
                            s.areYouAvailable,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: confirming || p.availabilityStatus == 'AVAILABLE'
                                      ? null
                                      : _confirm,
                                  style: ElevatedButton.styleFrom(
                                    disabledBackgroundColor: PachColors.primarySoft,
                                    disabledForegroundColor: PachColors.primary,
                                    padding: const EdgeInsets.symmetric(vertical: 11),
                                  ),
                                  child: Text(
                                    p.availabilityStatus == 'AVAILABLE'
                                        ? '✓ ${s.confirmedAvailable}'
                                        : s.yesAvailable,
                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _openReschedule,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: PachColors.accentGold,
                                    side: const BorderSide(color: Color(0xFFD6B98C)),
                                    padding: const EdgeInsets.symmetric(vertical: 11),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    s.reschedule,
                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                final dateText = DateFormat('MMM d, yyyy').format(p.scheduledDate);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SupportScreen(
                                      initialSubject: 'Missed Pickup - $dateText',
                                      initialMessage:
                                          'Waste pickup scheduled for $dateText (${p.timeSlot}) was missed. Please reschedule or assist.',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.report_gmailerrorred_outlined,
                                  size: 16, color: PachColors.textSecondary),
                              label: Text(
                                s.reportMissedPickup,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: PachColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EcoImpactCard extends StatelessWidget {
  final EcoImpact impact;
  const _EcoImpactCard({required this.impact});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppProvider>().s;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.public_rounded, size: 18, color: PachColors.primary),
                const SizedBox(width: 7),
                Text(
                  s.ecoImpactTitle,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: PachColors.primaryDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _ImpactStat('${impact.totalWeightKg.toStringAsFixed(1)} kg', s.totalRecycled, PachColors.primarySoft),
                const SizedBox(width: 8),
                _ImpactStat('${impact.totalBottles}', s.bottlesHanded, PachColors.rationBg),
                const SizedBox(width: 8),
                _ImpactStat('${impact.totalCovers}', s.coversHanded, PachColors.ksebBg),
                const SizedBox(width: 8),
                _ImpactStat('${impact.estimatedCo2SavedKg.toStringAsFixed(1)} kg', s.co2Saved, PachColors.primarySoft),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ImpactStat extends StatelessWidget {
  final String value;
  final String label;
  final Color bg;
  const _ImpactStat(this.value, this.label, this.bg);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: PachColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, color: PachColors.textSecondary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
