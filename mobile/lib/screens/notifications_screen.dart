import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/app_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await context.read<AppProvider>().fetchNotifications();
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.notifications),
        actions: [
          if (app.notifications.any((n) => !n.read))
            TextButton(
              onPressed: () => app.markAllNotificationsRead(),
              child: Text(s.markAllRead, style: const TextStyle(color: PachColors.primary)),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: PachColors.primary,
        onRefresh: _load,
        child: loading
            ? const Center(child: CircularProgressIndicator(color: PachColors.primary))
            : app.notifications.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 80),
                      Center(
                        child: Text(
                          s.noNotifications,
                          style: const TextStyle(color: PachColors.textSecondary),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: app.notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final n = app.notifications[idx];
                      final icon = switch (n.type) {
                        'PLASTIC_ALERT' => Icons.warning_amber_rounded,
                        'PICKUP' => Icons.local_shipping_outlined,
                        'REWARD' => Icons.toll_rounded,
                        'VOUCHER' => Icons.confirmation_number_outlined,
                        _ => Icons.notifications_outlined,
                      };
                      return Card(
                        color: n.read ? PachColors.surface : PachColors.primarySoft.withValues(alpha: 0.55),
                        child: ListTile(
                          onTap: () {
                            if (!n.read) app.markNotificationRead(n.id);
                          },
                          leading: Icon(
                            icon,
                            color: n.type == 'PLASTIC_ALERT' ? PachColors.alertText : PachColors.primaryDark,
                          ),
                          title: Text(
                            n.localizedTitle(app.lang),
                            style: TextStyle(fontWeight: n.read ? FontWeight.w500 : FontWeight.w800),
                          ),
                          subtitle: Text(
                            '${n.localizedMessage(app.lang)}\n${DateFormat('MMM d, h:mm a').format(n.createdAt.toLocal())}',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
