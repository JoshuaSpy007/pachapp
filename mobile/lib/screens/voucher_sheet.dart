import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/api_client.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/pach_qr_code.dart';

class RedeemVoucherSheet extends StatefulWidget {
  final RewardPartner? partner;
  final int? walletBalance;
  final int? tokensPerRupee;
  final VoucherItem? existingVoucher;

  const RedeemVoucherSheet({
    super.key,
    this.partner,
    this.walletBalance,
    this.tokensPerRupee,
    this.existingVoucher,
  });

  @override
  State<RedeemVoucherSheet> createState() => _RedeemVoucherSheetState();
}

class _RedeemVoucherSheetState extends State<RedeemVoucherSheet> {
  final GlobalKey _qrKey = GlobalKey();
  VoucherItem? _voucher;
  late int _selectedTokens;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _voucher = widget.existingVoucher;
    final min = widget.partner?.minTokens ?? 500;
    final bal = widget.walletBalance ?? min;
    _selectedTokens = (bal >= 1000 && min <= 1000) ? 1000 : min;
  }

  Future<void> _generate() async {
    final p = widget.partner;
    if (p == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final v = await context.read<AppProvider>().redeemVoucher(
            partner: p,
            tokensToSpend: _selectedTokens,
          );
      if (mounted) setState(() => _voucher = v);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _saveOrShareQr() async {
    if (_voucher == null) return;
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup code: ${_voucher!.formattedBackupCode}')),
      );
      return;
    }
    try {
      final boundary = _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/pachapp_voucher_${_voucher!.backupCode}.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await Share.shareXFiles([XFile(file.path)], text: 'PachApp Voucher: ${_voucher!.formattedBackupCode}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not export QR: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;
    final numFmt = NumberFormat('#,##0');
    final v = _voucher;
    final partnerName = v != null
        ? v.localizedPartnerName(app.lang)
        : (widget.partner?.localizedName(app.lang) ?? '');

    final options = <int>[];
    if (widget.partner != null && widget.walletBalance != null) {
      for (final amt in [500, 1000, 2000, 5000]) {
        if (amt >= widget.partner!.minTokens &&
            amt <= widget.partner!.maxTokens &&
            amt <= widget.walletBalance!) {
          options.add(amt);
        }
      }
      if (options.isEmpty && widget.walletBalance! >= widget.partner!.minTokens) {
        options.add(widget.partner!.minTokens);
      }
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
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
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.redeemVoucher,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: PachColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: PachColors.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          partnerName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: PachColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: PachColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_error != null) ...[
              Text(_error!, style: const TextStyle(color: PachColors.alertText, fontSize: 13)),
              const SizedBox(height: 10),
            ],
            if (v == null) ...[
              Text(s.enterTokenAmount, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: options.map((amt) {
                  final rs = amt / (widget.tokensPerRupee ?? 10);
                  final selected = _selectedTokens == amt;
                  return ChoiceChip(
                    label: Text('${numFmt.format(amt)} = ₹${rs.toStringAsFixed(0)}'),
                    selected: selected,
                    selectedColor: PachColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : PachColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => setState(() => _selectedTokens = amt),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitting ? null : _generate,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(s.confirmRedeem),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                decoration: BoxDecoration(
                  color: PachColors.primarySoft.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: PachColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.confirmation_number_outlined, color: PachColors.primaryDark, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${numFmt.format(v.tokensSpent)} ${s.tokens} = ₹${v.discountInr.toStringAsFixed(2)} Off',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PachColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: RepaintBoundary(
                  key: _qrKey,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: PachColors.primary.withValues(alpha: 0.35), width: 1.5),
                    ),
                    child: PachQrCode(
                      data: v.voucherCode,
                      size: 180,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                    '${s.backupCode}: ${v.formattedBackupCode}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: PachColors.primarySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      s.validForDays(
                        v.expiresAt.difference(DateTime.now()).inDays.clamp(0, 365),
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: PachColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                s.voucherHelper(v.discountInr.toStringAsFixed(0)),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, color: PachColors.textSecondary, height: 1.35),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: PachColors.primaryDark,
                        side: const BorderSide(color: PachColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(s.done, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveOrShareQr,
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: Text(s.saveQr),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
