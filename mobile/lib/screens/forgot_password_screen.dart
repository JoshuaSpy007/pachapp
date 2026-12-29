import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/theme.dart';
import '../providers/app_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _newPwCtrl = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;
  String? _info;

  Future<void> _sendCode() async {
    if (_emailCtrl.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await context.read<AppProvider>().forgotPassword(_emailCtrl.text);
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _info = 'If an account exists for that email, a 6-digit reset code has been sent.';
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_codeCtrl.text.trim().isEmpty || _newPwCtrl.text.length < 6) {
      setState(() => _error = 'Enter the 6-digit code and a password of at least 6 characters.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await context.read<AppProvider>().resetPassword(
            _emailCtrl.text,
            _codeCtrl.text,
            _newPwCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset successfully. Please sign in.')),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _newPwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppProvider>().s;

    return Scaffold(
      appBar: AppBar(title: Text(s.forgotPasswordTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        color: PachColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.lock_reset_rounded, color: PachColors.primary, size: 32),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _codeSent
                        ? 'Enter the 6-digit code sent to your email along with your new password.'
                        : 'Enter your registered email address to receive a 6-digit password reset code.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13.5, color: PachColors.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 18),
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: PachColors.alertBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: PachColors.alertBorder),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: PachColors.alertText, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_info != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: PachColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _info!,
                        style: const TextStyle(color: PachColors.primaryDark, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _emailCtrl,
                    enabled: !_codeSent,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email Address'),
                  ),
                  if (_codeSent) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _codeCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        labelText: '6-digit Reset Code',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _newPwCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'New Password (min 6 chars)'),
                    ),
                  ],
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: _busy ? null : (_codeSent ? _resetPassword : _sendCode),
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(_codeSent ? s.resetPasswordBtn : s.sendResetCode),
                  ),
                  if (_codeSent) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy ? null : _sendCode,
                      child: Text(s.resendEmail, style: const TextStyle(color: PachColors.primary)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
