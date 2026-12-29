import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/app_provider.dart';
import '../../widgets/pach_header.dart';
import 'worker_bonus_screen.dart';
import 'worker_history_screen.dart';

class WorkerProfileScreen extends StatelessWidget {
  const WorkerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final p = app.workerProfile;
    final name = p?.fullName ?? app.workerDashboard?.fullName ?? 'Worker';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'W';

    return Column(
      children: [
        const PachHeader(),
        Expanded(
          child: RefreshIndicator(
            color: PachColors.primary,
            onRefresh: app.fetchWorkerProfile,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              children: [
                // Profile Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: PachColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: PachColors.border),
                    boxShadow: PachColors.cardShadow,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: PachColors.primary,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: PachColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: PachColors.primarySoft,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle_rounded,
                                      size: 13, color: PachColors.primary),
                                  SizedBox(width: 4),
                                  Text(
                                    'Green Army • Verified',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: PachColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'ID: ${p?.workerCode ?? '-'} • ${p?.wardName ?? '-'}',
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

                const SizedBox(height: 14),

                // Two Stat Cards
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const WorkerBonusScreen()),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: PachColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: PachColors.border),
                            boxShadow: PachColors.cardShadow,
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${p?.bonusTokens ?? 0} pts',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: PachColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '₹${(p?.bonusInr ?? 0).toStringAsFixed(0)} Bonus Earned',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: PachColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: PachColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: PachColors.border),
                          boxShadow: PachColors.cardShadow,
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${p?.housesThisMonth ?? 0}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: PachColors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Houses This Month',
                              style: TextStyle(
                                fontSize: 12,
                                color: PachColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Menu List Card
                Container(
                  decoration: BoxDecoration(
                    color: PachColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PachColors.border),
                    boxShadow: PachColors.cardShadow,
                  ),
                  child: Column(
                    children: [
                      _MenuRow(
                        icon: Icons.history_rounded,
                        title: 'Collection History',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const WorkerHistoryScreen()),
                        ),
                      ),
                      const Divider(height: 1, color: PachColors.border),
                      _MenuRow(
                        icon: Icons.language_rounded,
                        title: 'Language / ഭാഷ',
                        trailingText: app.lang == 'ml' ? 'മലയാളം' : 'English',
                        onTap: () =>
                            app.setLanguage(app.lang == 'ml' ? 'en' : 'ml'),
                      ),
                      const Divider(height: 1, color: PachColors.border),
                      _MenuRow(
                        icon: Icons.phone_outlined,
                        title: 'Local Body Support',
                        subtitle: p?.supportPhone ?? p?.localBodyName ?? 'Contact IT Officer',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Support: ${p?.supportPhone ?? p?.supportEmail ?? 'Contact your IT Officer'}',
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, color: PachColors.border),
                      _MenuRow(
                        icon: Icons.lock_outline_rounded,
                        title: 'Change Password',
                        onTap: () => _showChangePasswordDialog(context, app),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Logout Button
                OutlinedButton.icon(
                  onPressed: app.logout,
                  icon: const Icon(Icons.logout_rounded,
                      color: PachColors.logoutRed),
                  label: const Text(
                    'Logout',
                    style: TextStyle(
                      color: PachColors.logoutRed,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    side: const BorderSide(color: PachColors.border),
                    backgroundColor: PachColors.surface,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showChangePasswordDialog(BuildContext context, AppProvider app) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current password'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await app.changePassword(currentCtrl.text, newCtrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password updated!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: PachColors.primaryDark, size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: PachColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: const TextStyle(
                  fontSize: 12.5, color: PachColors.textSecondary),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText!,
              style: const TextStyle(
                color: PachColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: PachColors.textMuted),
        ],
      ),
    );
  }
}
