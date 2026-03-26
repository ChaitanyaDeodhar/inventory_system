import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/user_role.dart';
import '../../auth/logic/auth_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final role = auth.role ?? UserRole.employee;

    final items = role == UserRole.boss
        ? _bossTiles(context)
        : _employeeTiles(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.count(
        crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 3,
        children: items,
      ),
    );
  }

  List<Widget> _bossTiles(BuildContext context) {
    return [
      _dashboardTile(
        context,
        title: 'Physical Store',
        icon: Icons.store,
        route: '/inventory/physical',
      ),
      _dashboardTile(
        context,
        title: 'Online Store',
        icon: Icons.shopping_bag,
        route: '/inventory/online',
      ),
      _dashboardTile(
        context,
        title: 'Customer Data',
        icon: Icons.people,
        route: '/customers',
      ),
      _dashboardTile(
        context,
        title: 'Sell History',
        icon: Icons.receipt_long,
        route: '/sales/history',
      ),
      _dashboardTile(
        context,
        title: 'Buy Inventory',
        icon: Icons.inventory_2,
        route: '/purchases',
      ),
      _dashboardTile(
        context,
        title: 'Inventory Alerts',
        icon: Icons.warning,
        route: '/inventory/alerts',
      ),
    ];
  }

  List<Widget> _employeeTiles(BuildContext context) {
    return [
      _dashboardTile(
        context,
        title: 'Physical Store',
        icon: Icons.store,
        route: '/inventory/physical',
      ),
      _dashboardTile(
        context,
        title: 'Online Store',
        icon: Icons.shopping_bag,
        route: '/inventory/online',
      ),
      _dashboardTile(
        context,
        title: 'Customer Data',
        icon: Icons.people,
        route: '/customers',
      ),
    ];
  }

  Widget _dashboardTile(BuildContext context,
      {required String title, required IconData icon, required String route}) {
    return Card(
      child: InkWell(
        onTap: () => context.go(route),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
