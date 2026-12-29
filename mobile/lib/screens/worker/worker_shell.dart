import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/app_provider.dart';
import 'worker_calendar_screen.dart';
import 'worker_home_screen.dart';
import 'worker_messages_screen.dart';
import 'worker_profile_screen.dart';

class WorkerShell extends StatelessWidget {
  const WorkerShell({super.key});

  static const List<Widget> _pages = [
    WorkerHomeScreen(),
    WorkerCalendarScreen(),
    WorkerMessagesScreen(),
    WorkerProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isMl = app.lang == 'ml';

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: app.currentTab.clamp(0, 3),
          children: _pages,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: PachColors.surface,
          border: Border(top: BorderSide(color: PachColors.border)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: PachColors.surface,
            indicatorColor: PachColors.primarySoft,
            height: 68,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? PachColors.primaryDark : PachColors.textSecondary,
              );
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(
                color: selected ? PachColors.primaryDark : PachColors.textSecondary,
                size: 23,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: app.currentTab.clamp(0, 3),
            onDestinationSelected: app.setTab,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: isMl ? 'ഹോം' : 'Home',
              ),
              NavigationDestination(
                icon: const Icon(Icons.calendar_today_outlined),
                selectedIcon: const Icon(Icons.calendar_today_rounded),
                label: isMl ? 'കലണ്ടർ' : 'Calendar',
              ),
              NavigationDestination(
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                selectedIcon: const Icon(Icons.chat_bubble_rounded),
                label: isMl ? 'സന്ദേശങ്ങൾ' : 'Messages',
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: isMl ? 'പ്രൊഫൈൽ' : 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
