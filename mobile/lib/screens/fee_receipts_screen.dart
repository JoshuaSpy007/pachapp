import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';

class FeeReceiptsScreen extends StatefulWidget {
  const FeeReceiptsScreen({super.key});

  @override
  State<FeeReceiptsScreen> createState() => _FeeReceiptsScreenState();
}

class _FeeReceiptsScreenState extends State<FeeReceiptsScreen> {
  FeeOverview? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await context.read<AppProvider>().fetchFees();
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

  void _shareReceipt(FeePaymentItem p, FeeOverview overview) {
    final text = '''
PACHAPP Monthly Waste Fee Receipt
Receipt No: ${p.receiptNumber}
Local Body: ${overview.localBodyName} (${overview.wardName})
House No:   ${overview.houseNumber}
Month:      ${p.billingMonth}
Amount:     ₹${p.amountInr.toStringAsFixed(2)}
Method:     ${p.paymentMethod.replaceAll('_', ' ')}
Status:     ${p.status}
${p.collectedBy != null ? 'Collected By: ${p.collectedBy}\n' : ''}${p.paidAt != null ? 'Date: ${DateFormat('MMM d, yyyy h:mm a').format(p.paidAt!.toLocal())}' : ''}
''';
    Share.share(text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppProvider>().s;
    final data = _data;

    return Scaffold(
      appBar: AppBar(title: Text(s.feeReceipts)),
      body: RefreshIndicator(
        color: PachColors.primary,
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: PachColors.primary))
            : data == null
                ? ListView(
                    children: const [
                      SizedBox(height: 80),
                      Center(child: Text('Could not load fee history.')),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: data.currentMonthPaid
                                      ? PachColors.primarySoft
                                      : PachColors.accentGoldBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  data.currentMonthPaid
                                      ? Icons.verified_rounded
                                      : Icons.schedule_rounded,
                                  color: data.currentMonthPaid
                                      ? PachColors.primary
                                      : PachColors.accentGold,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '₹${data.monthlyFeeAmount.toStringAsFixed(0)} / month',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: PachColors.primaryDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      data.currentMonthPaid
                                          ? 'Current month paid${data.feePaidUntil != null ? ' • valid until ${DateFormat('MMM d, yyyy').format(data.feePaidUntil!)}' : ''}'
                                          : 'Payment pending for current month',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: PachColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Receipt History',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: PachColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (data.payments.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Center(
                              child: Text(
                                s.noFeeReceipts,
                                style: const TextStyle(color: PachColors.textSecondary),
                              ),
                            ),
                          ),
                        )
                      else
                        ...data.payments.map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: PachColors.primarySoft,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.receipt_long_rounded,
                                          color: PachColors.primaryDark,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${p.billingMonth} • ₹${p.amountInr.toStringAsFixed(0)}',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${p.receiptNumber} • ${p.paymentMethod.replaceAll('_', ' ')}'
                                              '${p.paidAt != null ? '\n${DateFormat('MMM d, yyyy').format(p.paidAt!.toLocal())}' : ''}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: PachColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Share receipt',
                                        onPressed: () => _shareReceipt(p, data),
                                        icon: const Icon(Icons.share_outlined,
                                            size: 20, color: PachColors.primary),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )),
                    ],
                  ),
      ),
    );
  }
}
