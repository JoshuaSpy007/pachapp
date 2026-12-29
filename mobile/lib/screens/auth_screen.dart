import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/theme.dart';
import '../providers/app_provider.dart';
import 'forgot_password_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isRegister = false;
  bool submitting = false;
  String? error;

  // Login controllers
  final _loginIdCtrl = TextEditingController();
  final _loginPwCtrl = TextEditingController();

  // Register controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _regPwCtrl = TextEditingController();
  final _houseCtrl = TextEditingController();
  final _localityCtrl = TextEditingController();
  final _wardNameCtrl = TextEditingController();
  final _localBodyCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  int? _selectedWardId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadPublicWards();
    });
  }

  @override
  void dispose() {
    _loginIdCtrl.dispose();
    _loginPwCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _regPwCtrl.dispose();
    _houseCtrl.dispose();
    _localityCtrl.dispose();
    _wardNameCtrl.dispose();
    _localBodyCtrl.dispose();
    _districtCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final app = context.read<AppProvider>();
    setState(() {
      submitting = true;
      error = null;
    });
    try {
      if (isRegister) {
        await app.register(
          fullName: _nameCtrl.text,
          email: _emailCtrl.text,
          phone: _phoneCtrl.text,
          password: _regPwCtrl.text,
          houseNumber: _houseCtrl.text,
          locality: _localityCtrl.text,
          wardId: _selectedWardId,
          wardName: _wardNameCtrl.text,
          localBodyName: _localBodyCtrl.text,
          district: _districtCtrl.text,
        );
      } else {
        await app.login(_loginIdCtrl.text, _loginPwCtrl.text);
      }
    } on ApiException catch (e) {
      setState(() => error = e.message);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<void> _openServerUrlDialog() async {
    final app = context.read<AppProvider>();
    final current = await app.getServerUrl();
    final ctrl = TextEditingController(text: current);
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(app.s.serverSettings),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'http://192.168.1.10:8080',
            helperText: 'Android emulator: http://10.0.2.2:8080\nWeb/Desktop: http://localhost:8080',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(app.s.cancel)),
          ElevatedButton(
            onPressed: () async {
              await app.setServerUrl(ctrl.text);
              await app.loadPublicWards();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(app.s.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;

    return Scaffold(
      backgroundColor: PachColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: PachColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.eco_rounded, color: PachColors.primary, size: 24),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'PACHAPP',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: PachColors.primaryDark,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: s.serverSettings,
                        onPressed: _openServerUrlDialog,
                        icon: const Icon(Icons.settings_ethernet_rounded, color: PachColors.primaryDark),
                      ),
                      TextButton(
                        onPressed: () => app.setLanguage(app.lang == 'en' ? 'ml' : 'en'),
                        child: Text(
                          app.lang == 'en' ? 'മലയാളം' : 'EN',
                          style: const TextStyle(color: PachColors.primary, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            isRegister ? s.registerTitle : s.loginTitle,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: PachColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isRegister ? s.registerSubtitle : s.loginSubtitle,
                            style: const TextStyle(fontSize: 13.5, color: PachColors.textSecondary),
                          ),
                          const SizedBox(height: 18),
                          if (error != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: PachColors.alertBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: PachColors.alertBorder),
                              ),
                              child: Text(
                                error!,
                                style: const TextStyle(color: PachColors.alertText, fontSize: 13),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          if (!isRegister) ...[
                            TextField(
                              controller: _loginIdCtrl,
                              decoration: InputDecoration(labelText: s.emailOrPhone),
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _loginPwCtrl,
                              obscureText: true,
                              decoration: InputDecoration(labelText: s.password),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                                  );
                                },
                                child: Text(
                                  s.forgotPassword,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: PachColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ] else ...[
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(labelText: 'Full Name'),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _emailCtrl,
                              decoration: const InputDecoration(labelText: 'Email (or use Phone below)'),
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _phoneCtrl,
                              decoration: const InputDecoration(labelText: 'Phone Number'),
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _regPwCtrl,
                              obscureText: true,
                              decoration: const InputDecoration(labelText: 'Password (min 6 chars)'),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _houseCtrl,
                                    decoration: const InputDecoration(labelText: 'House No.'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _localityCtrl,
                                    decoration: const InputDecoration(labelText: 'Locality'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (app.publicWards.isNotEmpty) ...[
                              DropdownButtonFormField<int?>(
                                initialValue: _selectedWardId,
                                decoration: const InputDecoration(labelText: 'Select Ward'),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('Enter new ward details...')),
                                  ...app.publicWards.map(
                                    (w) => DropdownMenuItem(
                                      value: w.id,
                                      child: Text('${w.name} • ${w.localBodyName}'),
                                    ),
                                  ),
                                ],
                                onChanged: (val) => setState(() => _selectedWardId = val),
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (_selectedWardId == null) ...[
                              TextField(
                                controller: _wardNameCtrl,
                                decoration: const InputDecoration(labelText: 'Ward Name (e.g., Ward 4)'),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _localBodyCtrl,
                                decoration: const InputDecoration(labelText: 'Panchayat / Municipality'),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _districtCtrl,
                                decoration: const InputDecoration(labelText: 'District'),
                              ),
                            ],
                          ],
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: submitting ? null : _submit,
                            child: submitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Text(isRegister ? s.createAccount : s.signIn),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                isRegister = !isRegister;
                                error = null;
                              });
                              if (isRegister) app.loadPublicWards();
                            },
                            child: Text(
                              isRegister ? s.haveAccount : s.noAccount,
                              style: const TextStyle(color: PachColors.primary, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
