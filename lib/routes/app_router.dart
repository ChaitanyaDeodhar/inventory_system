// lib/routes/app_router.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/logic/auth_providers.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/inventory/presentation/physical_inventory_screen.dart';
import '../features/inventory/presentation/online_inventory_screen.dart';
import '../features/customers/presentation/customer_data_screen.dart';
import '../features/sales/presentation/sell_history_screen.dart';
import '../features/purchases/presentation/buy_inventory_screen.dart';
import '../features/inventory/presentation/inventory_alerts_screen.dart';
import '../features/sales/presentation/new_sale_screen.dart';
import '../shared/layout/main_layout.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final location = state.uri.toString();
      final loggingIn = location == '/login';

      if (!authNotifier.isLoggedIn) {
        return loggingIn ? null : '/login';
      }

      if (loggingIn) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainLayout(currentLocation: state.uri.toString(), child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/inventory/physical',
            name: 'physical-inventory',
            builder: (context, state) => const PhysicalInventoryScreen(),
          ),
          GoRoute(
            path: '/inventory/online',
            name: 'online-inventory',
            builder: (context, state) => const OnlineInventoryScreen(),
          ),
          GoRoute(
            path: '/customers',
            name: 'customers',
            builder: (context, state) => const CustomerDataScreen(),
          ),
          GoRoute(
            path: '/sales/history',
            name: 'sell-history',
            builder: (context, state) => const SellHistoryScreen(),
          ),
          GoRoute(
            path: '/purchases',
            name: 'buy-inventory',
            builder: (context, state) => const BuyInventoryScreen(),
          ),
          GoRoute(
            path: '/inventory/alerts',
            name: 'inventory-alerts',
            builder: (context, state) => const InventoryAlertsScreen(),
          ),
          GoRoute(
            path: '/sales/new',
            name: 'new-sale',
            builder: (context, state) => const NewSaleScreen(),
          ),
        ],
      ),
    ],
  );
});
