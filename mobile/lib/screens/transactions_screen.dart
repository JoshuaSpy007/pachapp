import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<WalletTransaction> _all = [];
  String _filter = 'ALL';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await context.read<AppProvider>().fetchAllTransactions();
      if (mounted) {
        setState(() {
          _all = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;
    final numFmt = NumberFormat('#,##0');

    final filtered = _filter == 'ALL'
        ? _all
        : _all.where((t) => t.type == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: Text(s.allTransactions)),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(
              children: ['ALL', 'CREDIT', 'DEBIT', 'REFUND'].map((key) {
                final selected = _filter == key;
                final label = switch (key) {
                  'CREDIT' => 'Credits',
                  'DEBIT' => 'Debits',
                  'REFUND' => 'Refunds',
                  _ => 'All',
                };
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    selectedColor: PachColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : PachColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _filter = key),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: PachColors.primary,
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: PachColors.primary))
                  : filtered.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 80),
                            Center(
                              child: Text(
                                s.noTransactionsYet,
                                style: const TextStyle(color: PachColors.textSecondary),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final tx = filtered[idx];
                            final isPositive = tx.type == 'CREDIT' || tx.type == 'REFUND';
                            final (bg, fg, icon) = switch (tx.type) {
                              'CREDIT' => (PachColors.primarySoft, PachColors.primary, Icons.south_west_rounded),
                              'REFUND' => (PachColors.rationBg, PachColors.rationIcon, Icons.replay_rounded),
                              _ => (PachColors.alertBg, PachColors.alertText, Icons.north_east_rounded),
                            };
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: bg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(icon, color: fg, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tx.localizedDesc(app.lang),
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: PachColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${DateFormat('MMM d, yyyy • h:mm a').format(tx.createdAt.toLocal())}\nBalance: ${numFmt.format(tx.balanceAfter)} ${s.tokens}',
                                            style: const TextStyle(fontSize: 12, color: PachColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${isPositive ? '+' : '-'}${numFmt.format(tx.amountTokens)}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: isPositive ? PachColors.primary : PachColors.alertText,
                                      ),
                                    ),
                                  ],
                                ),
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
