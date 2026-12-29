import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/app_provider.dart';
import 'voucher_sheet.dart';

class SavedVouchersScreen extends StatefulWidget {
  const SavedVouchersScreen({super.key});

  @override
  State<SavedVouchersScreen> createState() => _SavedVouchersScreenState();
}

class _SavedVouchersScreenState extends State<SavedVouchersScreen> {
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await context.read<AppProvider>().fetchVouchers();
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;

    return Scaffold(
      appBar: AppBar(title: Text(s.savedVouchers)),
      body: RefreshIndicator(
        color: PachColors.primary,
        onRefresh: _load,
        child: loading
            ? const Center(child: CircularProgressIndicator(color: PachColors.primary))
            : app.vouchers.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 80),
                      Center(
                        child: Text(
                          s.noVouchersYet,
                          style: const TextStyle(color: PachColors.textSecondary),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: app.vouchers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final v = app.vouchers[idx];
                      final (bg, fg) = switch (v.status) {
                        'ACTIVE' => (PachColors.primarySoft, PachColors.primary),
                        'REDEEMED' => (PachColors.rationBg, PachColors.rationIcon),
                        _ => (PachColors.accentGoldBg, PachColors.accentGold),
                      };
                      return Card(
                        child: ListTile(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => RedeemVoucherSheet(existingVoucher: v),
                            );
                          },
                          leading: const Icon(Icons.qr_code_2_rounded, color: PachColors.primaryDark, size: 30),
                          title: Text(
                            v.localizedPartnerName(app.lang),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '₹${v.discountInr.toStringAsFixed(0)} off • Code: ${v.formattedBackupCode}\nExp: ${DateFormat('MMM d, yyyy').format(v.expiresAt)}',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          isThreeLine: true,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                            child: Text(
                              v.status,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
