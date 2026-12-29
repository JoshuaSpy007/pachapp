import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/theme.dart';
import '../providers/app_provider.dart';
import '../widgets/pach_header.dart';
import '../widgets/pach_qr_code.dart';
import 'fee_receipts_screen.dart';
import 'saved_vouchers_screen.dart';
import 'segregation_guide_screen.dart';
import 'support_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showHouseQrDialog(BuildContext context, String name, String qrCode, String subtitle) {
    final s = context.read<AppProvider>().s;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: PachColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.myHouseQr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: PachColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: PachColors.primarySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.offline_pin_rounded, size: 14, color: PachColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          s.offlineQrBadge,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: PachColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: PachColors.border),
                    ),
                    child: PachQrCode(data: qrCode, size: 190),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  qrCode,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, letterSpacing: 0.8),
                ),
                const SizedBox(height: 4),
                Text(
                  '$name • $subtitle',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12.5, color: PachColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Text(
                  s.houseQrHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: PachColors.textMuted),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(s.done),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final app = context.read<AppProvider>();
    final p = app.profile;
    if (p == null) return;
    final s = app.s;
    final nameCtrl = TextEditingController(text: p.fullName);
    final phoneCtrl = TextEditingController(text: p.phone ?? '');
    final houseCtrl = TextEditingController(text: p.houseNumber);
    final localityCtrl = TextEditingController(text: p.locality);
    String? error;
    bool saving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(s.editProfile, style: const TextStyle(color: PachColors.primaryDark)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) ...[
                  Text(error!, style: const TextStyle(color: PachColors.alertText, fontSize: 12.5)),
                  const SizedBox(height: 8),
                ],
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 10),
                TextField(controller: houseCtrl, decoration: const InputDecoration(labelText: 'House Number')),
                const SizedBox(height: 10),
                TextField(controller: localityCtrl, decoration: const InputDecoration(labelText: 'Locality')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      setState(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        await app.updateProfile(
                          fullName: nameCtrl.text,
                          phone: phoneCtrl.text,
                          houseNumber: houseCtrl.text,
                          locality: localityCtrl.text,
                        );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Profile updated.')),
                          );
                        }
                      } on ApiException catch (e) {
                        setState(() => error = e.message);
                      } finally {
                        if (ctx.mounted) setState(() => saving = false);
                      }
                    },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final app = context.read<AppProvider>();
    final s = app.s;
    final curCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    String? error;
    bool saving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(s.changePassword, style: const TextStyle(color: PachColors.primaryDark)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (error != null) ...[
                Text(error!, style: const TextStyle(color: PachColors.alertText, fontSize: 12.5)),
                const SizedBox(height: 8),
              ],
              TextField(
                controller: curCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Current Password'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: newCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password (min 6 chars)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      setState(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        await app.changePassword(curCtrl.text, newCtrl.text);
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Password updated successfully.')),
                          );
                        }
                      } on ApiException catch (e) {
                        setState(() => error = e.message);
                      } finally {
                        if (ctx.mounted) setState(() => saving = false);
                      }
                    },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final app = context.read<AppProvider>();
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Language / ഭാഷ'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        children: [
          SimpleDialogOption(
            onPressed: () {
              app.setLanguage('en');
              Navigator.pop(ctx);
            },
            child: Row(
              children: [
                const Expanded(child: Text('English', style: TextStyle(fontSize: 16))),
                if (app.lang == 'en') const Icon(Icons.check_rounded, color: PachColors.primary),
              ],
            ),
          ),
          SimpleDialogOption(
            onPressed: () {
              app.setLanguage('ml');
              Navigator.pop(ctx);
            },
            child: Row(
              children: [
                const Expanded(child: Text('മലയാളം (Malayalam)', style: TextStyle(fontSize: 16))),
                if (app.lang == 'ml') const Icon(Icons.check_rounded, color: PachColors.primary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;
    final p = app.profile;
    final numFmt = NumberFormat('#,##0');

    return Column(
      children: [
        const PachHeader(),
        Expanded(
          child: RefreshIndicator(
            color: PachColors.primary,
            onRefresh: () => app.fetchProfile(),
            child: p == null
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const SizedBox(height: 40),
                      const Center(child: CircularProgressIndicator(color: PachColors.primary)),
                      if (app.cachedHouseQr != null) ...[
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _showHouseQrDialog(
                            context,
                            app.cachedHouseName ?? 'Household',
                            app.cachedHouseQr!,
                            app.cachedHouseAddress ?? '',
                          ),
                          icon: const Icon(Icons.qr_code_2_rounded),
                          label: Text('${s.myHouseQr} (${s.offlineQrBadge})'),
                        ),
                      ],
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    children: [
                      // User Profile Summary Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: PachColors.primary.withValues(alpha: 0.28), width: 2),
                                    ),
                                    child: CircleAvatar(
                                      radius: 28,
                                      backgroundColor: PachColors.primarySoft,
                                      child: Text(
                                        p.initials,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: PachColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          spacing: 8,
                                          runSpacing: 4,
                                          children: [
                                            Text(
                                              p.fullName,
                                              style: const TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.w800,
                                                color: PachColors.primaryDark,
                                              ),
                                            ),
                                            VerifiedPill(
                                              verified: p.verified,
                                              verifiedText: s.verified,
                                              pendingText: s.pendingVerification,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          p.addressLine1,
                                          style: const TextStyle(fontSize: 13, color: PachColors.textSecondary),
                                        ),
                                        Text(
                                          p.addressLine2,
                                          style: const TextStyle(fontSize: 13, color: PachColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: s.editProfile,
                                    onPressed: () => _showEditProfileDialog(context),
                                    icon: const Icon(Icons.edit_outlined, size: 20, color: PachColors.primaryDark),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: PachColors.primarySoft,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.toll_rounded, size: 15, color: PachColors.primaryDark),
                                        const SizedBox(width: 5),
                                        Text(
                                          '${numFmt.format(p.tokenBalance)} ${s.tokens} (₹${p.rupeeValue.toStringAsFixed(0)})',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: PachColors.primaryDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const FeeReceiptsScreen()),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: p.monthlyFeePaid ? PachColors.primarySoft : PachColors.accentGoldBg,
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: Text(
                                        '${s.feeLabel}: ₹${p.monthlyFeeAmount.toStringAsFixed(0)}${s.feePerMonth} ${p.monthlyFeePaid ? "✓" : "• Pending"}',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: p.monthlyFeePaid ? PachColors.primaryDark : PachColors.accentGold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Menu Card
                      Card(
                        child: Column(
                          children: [
                            _MenuRow(
                              icon: Icons.qr_code_2_rounded,
                              title: s.myHouseQr,
                              onTap: () => _showHouseQrDialog(context, p.fullName, p.houseQrCode, p.addressLine1),
                            ),
                            const Divider(height: 1, indent: 54, color: PachColors.border),
                            _MenuRow(
                              icon: Icons.confirmation_number_outlined,
                              title: s.savedVouchers,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const SavedVouchersScreen()),
                              ),
                            ),
                            const Divider(height: 1, indent: 54, color: PachColors.border),
                            _MenuRow(
                              icon: Icons.receipt_long_rounded,
                              title: s.feeReceipts,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const FeeReceiptsScreen()),
                              ),
                            ),
                            const Divider(height: 1, indent: 54, color: PachColors.border),
                            _MenuRow(
                              icon: Icons.recycling_rounded,
                              title: s.segregationGuide,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const SegregationGuideScreen()),
                              ),
                            ),
                            const Divider(height: 1, indent: 54, color: PachColors.border),
                            _MenuRow(
                              icon: Icons.translate_rounded,
                              title: s.languageMenu,
                              trailingText: app.lang == 'ml' ? 'മലയാളം' : 'English',
                              onTap: () => _showLanguageDialog(context),
                            ),
                            const Divider(height: 1, indent: 54, color: PachColors.border),
                            _MenuRow(
                              icon: Icons.support_agent_rounded,
                              title: s.localBodySupport,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const SupportScreen()),
                              ),
                            ),
                            const Divider(height: 1, indent: 54, color: PachColors.border),
                            _MenuRow(
                              icon: Icons.vpn_key_outlined,
                              title: s.changePassword,
                              onTap: () => _showChangePasswordDialog(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        onPressed: () => app.logout(),
                        icon: const Icon(Icons.logout_rounded, size: 19),
                        label: Text(s.logout),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: PachColors.logoutRed,
                          side: const BorderSide(color: Color(0xFFD69A9A)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.title,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: PachColors.primarySoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: PachColors.primaryDark, size: 19),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: PachColors.textPrimary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(
              trailingText!,
              style: const TextStyle(fontSize: 13.5, color: PachColors.textSecondary),
            ),
            const SizedBox(width: 4),
          ],
          const Icon(Icons.chevron_right_rounded, color: PachColors.textMuted),
        ],
      ),
    );
  }
}
