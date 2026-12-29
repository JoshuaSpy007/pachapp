import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/app_provider.dart';
import '../screens/notifications_screen.dart';

class PachHeader extends StatelessWidget {
  const PachHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final unread = app.dashboard?.unreadNotificationCount ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: PachColors.surface.withValues(alpha: 0.92),
        border: const Border(bottom: BorderSide(color: PachColors.border, width: 0.9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF165222).withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: PachColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.eco_rounded, color: PachColors.primary, size: 22),
          ),
          const SizedBox(width: 8),
          const Text(
            'PACHAPP',
            style: TextStyle(
              color: PachColors.primaryDark,
              fontWeight: FontWeight.w800,
              fontSize: 18,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          // Bilingual toggle pill: മലയാളം | EN
          Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: PachColors.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PachColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LangChip(
                  label: 'മലയാളം',
                  active: app.lang == 'ml',
                  onTap: () => app.setLanguage('ml'),
                ),
                _LangChip(
                  label: 'EN',
                  active: app.lang == 'en',
                  onTap: () => app.setLanguage('en'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: PachColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: PachColors.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_none_rounded, color: PachColors.primaryDark, size: 21),
                  if (unread > 0)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        decoration: BoxDecoration(
                          color: PachColors.primary,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          unread > 9 ? '9+' : '$unread',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _LangChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? PachColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : PachColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class VerifiedPill extends StatelessWidget {
  final bool verified;
  final String verifiedText;
  final String pendingText;

  const VerifiedPill({
    super.key,
    required this.verified,
    required this.verifiedText,
    required this.pendingText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: verified ? PachColors.primarySoft : PachColors.accentGoldBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            verified ? Icons.check_circle_rounded : Icons.schedule_rounded,
            size: 13,
            color: verified ? PachColors.primary : PachColors.accentGold,
          ),
          const SizedBox(width: 4),
          Text(
            verified ? verifiedText : pendingText,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: verified ? PachColors.primary : PachColors.accentGold,
            ),
          ),
        ],
      ),
    );
  }
}
