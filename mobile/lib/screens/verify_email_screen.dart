import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/theme.dart';
import '../providers/app_provider.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _codeCtrl = TextEditingController();
  Timer? _pollTimer;
  Timer? _cooldownTimer;
  bool _checking = false;
  bool _verified = false;
  bool _submittingCode = false;
  bool _resending = false;
  int _resendCooldown = 0;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    _startPolling();
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _checkStatus();
    });
  }

  Future<void> _checkStatus() async {
    if (_checking || _verified || !mounted) return;
    _checking = true;
    try {
      final app = context.read<AppProvider>();
      final ok = await app.isEmailVerifiedOnly();
      if (ok && mounted) {
        _pollTimer?.cancel();
        setState(() {
          _verified = true;
          _error = null;
        });
        await Future.delayed(const Duration(milliseconds: 1100));
        if (mounted) {
          await app.completeEmailVerification();
        }
      }
    } catch (_) {
      // Silently keep polling while waiting for user to click the link
    } finally {
      _checking = false;
    }
  }

  Future<void> _submitCode() async {
    if (_codeCtrl.text.trim().isEmpty || _verified) return;
    setState(() {
      _submittingCode = true;
      _error = null;
      _info = null;
    });
    try {
      final app = context.read<AppProvider>();
      await app.verifyEmailWithCode(_codeCtrl.text);
      _pollTimer?.cancel();
      if (mounted) {
        setState(() => _verified = true);
        await Future.delayed(const Duration(milliseconds: 1100));
        if (mounted) await app.completeEmailVerification();
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _submittingCode = false);
    }
  }

  Future<void> _resend() async {
    if (_resending || _resendCooldown > 0) return;
    setState(() {
      _resending = true;
      _error = null;
      _info = null;
    });
    try {
      await context.read<AppProvider>().resendVerificationEmail();
      if (!mounted) return;
      setState(() {
        _info = 'Verification email sent! Check your inbox (or backend console in local dev).';
        _resendCooldown = 30;
      });
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        if (_resendCooldown <= 1) {
          t.cancel();
          setState(() => _resendCooldown = 0);
        } else {
          setState(() => _resendCooldown--);
        }
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _showChangeEmailDialog() async {
    final app = context.read<AppProvider>();
    final ctrl = TextEditingController(text: app.pendingEmail ?? '');
    String? dialogErr;
    bool saving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Change Email', style: TextStyle(color: PachColors.primaryDark)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dialogErr != null) ...[
                Text(dialogErr!, style: const TextStyle(color: PachColors.alertText, fontSize: 12.5)),
                const SizedBox(height: 8),
              ],
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'New Email Address'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(app.s.cancel)),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() {
                        saving = true;
                        dialogErr = null;
                      });
                      try {
                        await app.updatePendingEmail(ctrl.text);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          setState(() {
                            _error = null;
                            _info = 'Verification link sent to your updated email!';
                          });
                        }
                      } on ApiException catch (e) {
                        setDialogState(() => dialogErr = e.message);
                      } finally {
                        if (ctx.mounted) setDialogState(() => saving = false);
                      }
                    },
              child: Text(app.s.save),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _cooldownTimer?.cancel();
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;
    final email = app.pendingEmail ?? '';

    return Scaffold(
      backgroundColor: PachColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(26),
                  child: _verified
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 76,
                              height: 76,
                              decoration: const BoxDecoration(
                                color: PachColors.primarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_circle_rounded,
                                size: 46,
                                color: PachColors.primary,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              s.emailVerifiedLoading,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: PachColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const CircularProgressIndicator(color: PachColors.primary),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.eco_rounded, color: PachColors.primary, size: 24),
                                SizedBox(width: 6),
                                Text(
                                  'PACHAPP',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: PachColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Center(
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: const BoxDecoration(
                                  color: PachColors.primarySoft,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.mark_email_unread_outlined,
                                  size: 38,
                                  color: PachColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              s.verifyEmailTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: PachColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.verifyEmailSubtitle(email),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: PachColors.textSecondary,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: PachColors.primarySoft.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: PachColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      s.waitingAutoCheck,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: PachColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: PachColors.alertBg,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: PachColors.alertBorder),
                                ),
                                child: Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: PachColors.alertText, fontSize: 12.5),
                                ),
                              ),
                            ],
                            if (_info != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: PachColors.primarySoft,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _info!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: PachColors.primaryDark, fontSize: 12.5),
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),
                            const Divider(height: 1, color: PachColors.border),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _codeCtrl,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              maxLength: 6,
                              decoration: InputDecoration(
                                labelText: s.verifyCodeLabel,
                                counterText: '',
                              ),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: _submittingCode ? null : _submitCode,
                              child: _submittingCode
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(s.verifyCodeBtn),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: (_resending || _resendCooldown > 0) ? null : _resend,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: Text(
                                _resendCooldown > 0
                                    ? s.resendWait(_resendCooldown)
                                    : s.resendEmail,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: PachColors.primaryDark,
                                side: const BorderSide(color: PachColors.border),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _showChangeEmailDialog,
                              child: Text(
                                s.changeEmail,
                                style: const TextStyle(
                                  color: PachColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => app.logout(),
                              child: Text(
                                s.backToLogin,
                                style: const TextStyle(color: PachColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
