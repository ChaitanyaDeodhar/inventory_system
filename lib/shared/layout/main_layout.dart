import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/logic/auth_providers.dart';
import '../../models/user_role.dart';
import '../../core/utils/responsive.dart';

class MainLayout extends ConsumerWidget {
  const MainLayout({
    super.key,
    required this.child,
    required this.currentLocation,
    this.title,
  });

  final Widget child;
  final String currentLocation;
  final String? title;

  static const _bossItems = [
    _NavItem(label: 'Dashboard', icon: Icons.dashboard, route: '/dashboard'),
    _NavItem(label: 'Physical Store', icon: Icons.store, route: '/inventory/physical'),
    _NavItem(label: 'Online Store', icon: Icons.shopping_bag, route: '/inventory/online'),
    _NavItem(label: 'Customers', icon: Icons.people, route: '/customers'),
    _NavItem(label: 'Sell History', icon: Icons.receipt_long, route: '/sales/history'),
    _NavItem(label: 'Buy Inventory', icon: Icons.inventory_2, route: '/purchases'),
    _NavItem(label: 'Alerts', icon: Icons.warning, route: '/inventory/alerts'),
  ];

  static const _employeeItems = [
    _NavItem(label: 'Dashboard', icon: Icons.dashboard, route: '/dashboard'),
    _NavItem(label: 'Physical Store', icon: Icons.store, route: '/inventory/physical'),
    _NavItem(label: 'Online Store', icon: Icons.shopping_bag, route: '/inventory/online'),
    _NavItem(label: 'Customers', icon: Icons.people, route: '/customers'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final role = auth.role ?? UserRole.employee;

    final items = role == UserRole.boss ? _bossItems : _employeeItems;
    final location = currentLocation;
    final currentIndex = items.indexWhere((item) => location.startsWith(item.route));
    final selectedIndex = currentIndex >= 0 ? currentIndex : 0;

    final titleText = title ?? items[selectedIndex].label;

    return Scaffold(
      appBar: AppBar(
        title: Text(titleText),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              ref.read(authNotifierProvider).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      drawer: Responsive.isMobile(context)
          ? Drawer(
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Navigation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    const Divider(),
                    ...items.map((item) {
                      final selected = item.route == items[selectedIndex].route;
                      return ListTile(
                        leading: Icon(item.icon),
                        title: Text(item.label),
                        selected: selected,
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(item.route);
                        },
                      );
                    }),
                  ],
                ),
              ),
            )
          : null,
      body: Row(
        children: [
          if (!Responsive.isMobile(context))
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                context.go(items[index].route);
              },
              labelType: NavigationRailLabelType.all,
              destinations: items
                  .map((item) => NavigationRailDestination(
                        icon: Icon(item.icon),
                        label: Text(item.label),
                      ))
                  .toList(),
            ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.label, required this.icon, required this.route});

  final String label;
  final IconData icon;
  final String route;
}
