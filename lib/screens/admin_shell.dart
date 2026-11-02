import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/admin_state.dart';
import '../theme.dart';
import 'admin_account_screen.dart';
import 'admin_alerts_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_orders_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdminState>().start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<AdminState>().unreadCount;
    const pages = [
      AdminDashboardScreen(),
      AdminOrdersScreen(),
      AdminAlertsScreen(),
      AdminAccountScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unread > 0,
              backgroundColor: HtColors.secondary,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: unread > 0,
              backgroundColor: HtColors.secondary,
              label: Text('$unread'),
              child: const Icon(Icons.notifications),
            ),
            label: 'Alerts',
          ),
          const NavigationDestination(icon: Icon(Icons.manage_accounts_outlined), selectedIcon: Icon(Icons.manage_accounts), label: 'Admin'),
        ],
      ),
    );
  }
}
