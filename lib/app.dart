import 'package:flutter/material.dart';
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
import 'features/billing/presentation/permissions_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final loggedIn = auth.isAuthenticated;
      final loggingIn = state.matchedLocation == '/login';
      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn && loggingIn) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/home',
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: const Text('Pirry Ledger Standard'),
            actions: [
              IconButton(
                tooltip: 'Cambiar contraseña',
                icon: const Icon(Icons.password),
                onPressed: () => context.push('/change-password'),
              ),
            ],
          ),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton(
                  onPressed: () => context.push('/products'),
                  child: const Text('Productos'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.push('/invoices'),
                  child: const Text('Facturas'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.push('/issue-invoice'),
                  child: const Text('Emitir factura'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.push('/permissions'),
                  child: const Text('Mis solicitudes'),
                ),
              ],
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => const ProductsScreen(),
      ),
      GoRoute(
        path: '/invoices',
        builder: (context, state) => const InvoicesScreen(),
      ),
      GoRoute(
        path: '/issue-invoice',
        builder: (context, state) => const IssueInvoiceScreen(),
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
});

class PirryLedgerStandardApp extends ConsumerWidget {
  const PirryLedgerStandardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Pirry Ledger Standard',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
