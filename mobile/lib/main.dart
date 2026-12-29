import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'providers/app_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/verify_email_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/worker/worker_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider()..bootstrap(),
      child: const PachApp(),
    ),
  );
}

class PachApp extends StatelessWidget {
  const PachApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return MaterialApp(
      title: 'PACHAPP',
      debugShowCheckedModeBanner: false,
      theme: buildPachTheme(),
      builder: (context, child) {
        return ColoredBox(
          color: PachColors.outerCanvas,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: app.initializing
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator(color: PachColors.primary)),
            )
          : (app.pendingVerification
              ? const VerifyEmailScreen()
              : (app.authenticated
                  ? (app.isWorker ? const WorkerShell() : const HouseholdShell())
                  : const AuthScreen())),
    );
  }
}

class HouseholdShell extends StatelessWidget {
  const HouseholdShell({super.key});

  static const List<Widget> _pages = [
    HomeScreen(),
    HistoryScreen(),
    WalletScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final s = app.s;

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: app.currentTab,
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
            selectedIndex: app.currentTab,
            onDestinationSelected: app.setTab,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: s.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.history_rounded),
                selectedIcon: const Icon(Icons.history_rounded),
                label: s.navHistory,
              ),
              NavigationDestination(
                icon: const Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: const Icon(Icons.account_balance_wallet_rounded),
                label: s.navWallet,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: s.navProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
