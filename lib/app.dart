import 'package:flutter/material.dart';

import 'shared/widgets/standard_theme.dart';
import 'features/business_days/presentation/business_day_screen.dart';
import 'features/notifications/presentation/notifications_screen.dart';

import 'features/debts/presentation/debts_screen.dart';
import 'features/debts/presentation/debt_detail_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';
import 'package:pirry_ledger_standard/features/auth/presentation/login_screen.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/products_screen.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/invoices_screen.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/issue_invoice_screen.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/collect_payment_screen.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/leave_as_debt_screen.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/edit_items_screen.dart';
import 'package:pirry_ledger_standard/shared/widgets/blocked_screen.dart';

import 'features/auth/presentation/change_password_screen.dart';
import 'features/auth/presentation/profile_screen.dart';
import 'features/billing/presentation/invoice_detail_screen.dart';
import 'features/billing/presentation/permissions_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(
    ref.read(authControllerProvider).isAuthenticated,
  );
  ref.listen(
    authControllerProvider.select((auth) => auth.isAuthenticated),
    (_, authenticated) => refresh.value = authenticated,
  );

  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = refresh.value;
      final loggingIn = state.matchedLocation == '/login';
      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn && loggingIn) return '/issue-invoice';
      return null;
    },
    routes: [
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(
        path: '/debts/:id',
        builder: (_, state) =>
            DebtDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/recover-invoice/:id',
        builder: (_, state) => CollectPaymentScreen(
          id: state.pathParameters['id']!,
          recovery: true,
        ),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/home', redirect: (_, _) => '/issue-invoice'),
      GoRoute(
        path: '/products',
        builder: (context, state) => const ProductsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Scaffold(
          body: shell,
          bottomNavigationBar: NavigationBar(
            backgroundColor: Theme.of(context).colorScheme.surface,
            indicatorColor: Theme.of(context).colorScheme.primaryContainer,
            surfaceTintColor: Colors.transparent,
            labelTextStyle: WidgetStatePropertyAll(
              TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 12,
              ),
            ),
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (index) => shell.goBranch(index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.point_of_sale_outlined),
                selectedIcon: Icon(Icons.point_of_sale_rounded),
                label: 'Facturar',
              ),
              NavigationDestination(
                icon: Icon(Icons.history_rounded),
                selectedIcon: Icon(Icons.history_rounded),
                label: 'Historial',
              ),
              NavigationDestination(
                icon: Icon(Icons.request_quote_outlined),
                selectedIcon: Icon(Icons.request_quote),
                label: 'Deudas',
              ),
              NavigationDestination(
                icon: Icon(Icons.store_outlined),
                selectedIcon: Icon(Icons.store),
                label: 'Jornada',
              ),
            ],
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/issue-invoice',
                builder: (_, _) => const IssueInvoiceScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/invoices',
                builder: (_, _) => const InvoicesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/debts', builder: (_, _) => const DebtsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/business-day',
                builder: (_, _) => const BusinessDayScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/invoices/:id',
        builder: (context, state) =>
            InvoiceDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/collect-payment/:id',
        builder: (context, state) =>
            CollectPaymentScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/leave-as-debt/:id',
        builder: (context, state) =>
            LeaveAsDebtScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/edit-items/:id',
        builder: (context, state) =>
            EditItemsScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/permissions',
        builder: (context, state) => const PermissionsScreen(),
      ),
      GoRoute(
        path: '/blocked',
        builder: (context, state) => const BlockedScreen(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

class PirryLedgerStandardApp extends ConsumerWidget {
  const PirryLedgerStandardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Pirry Ledger Standard',
      theme: standardTheme(),
      routerConfig: router,
    );
  }
}
