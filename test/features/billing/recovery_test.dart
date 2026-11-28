import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_core/core/http/api_client.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_repository.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/collect_payment_screen.dart';
import 'package:pirry_ledger_standard/providers.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/invoices_screen.dart';

class Client extends Fake implements ApiClient {
  String? path;
  Map<String, dynamic>? payload;
  bool reject = false;
  final invoice = <String, dynamic>{
    'id': 'factura',
    'state': 'NotDelivered',
    'isDelivery': true,
    'branchId': 'sucursal',
    'issuedAtUtc': '2026-11-20T23:00:00Z',
    'total': 500,
    'paidAmount': 0,
    'balance': 500,
  };
  @override
  Future<dynamic> get(String path) async {
    if (path == '/api/billing/invoices') return [invoice];
    if (path == '/api/permissions/requests/mine') return [];
    return invoice;
  }

  @override
  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    this.path = path;
    payload = body;
    if (reject) throw ApiException('La factura ya fue recuperada.');
    return {...invoice, 'state': 'PendingVerification'};
  }
}

void main() {
  testWidgets('El menú conserva recuperar cobro tras integrar anulaciones', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiClientProvider.overrideWithValue(Client())],
        child: const MaterialApp(home: InvoicesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Acciones de la factura'));
    await tester.pumpAndSettle();
    expect(find.text('Recuperar cobro'), findsOneWidget);
    expect(find.text('Anular'), findsNothing);
  });
  test(
    'La recuperación usa su ruta exclusiva y conserva la fecha del servidor',
    () async {
      final client = Client();
      final invoice = await BillingRepository(client)
          .recover('factura', 'Transfer', 500);
      expect(client.path, '/api/billing/invoices/factura/recover');
      expect(client.payload, {
        'payments': [
          {'method': 'Transfer', 'amount': 500.0},
        ],
      });
      expect(invoice.state, 'PendingVerification');
      expect(invoice.issuedAtUtc, DateTime.utc(2026, 11, 20, 23));
    },
  );

  testWidgets('Un rechazo conserva la factura y permite revisar el cobro', (
    tester,
  ) async {
    final client = Client()..reject = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          billingRepositoryProvider.overrideWithValue(
            BillingRepository(client),
          ),
        ],
        child: const MaterialApp(
          home: CollectPaymentScreen(id: 'factura', recovery: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dejar como deuda'), findsNothing);
    expect(find.text('Efectivo recibido'), findsNothing);
    await tester.ensureVisible(find.text('Registrar pago'));
    await tester.tap(find.text('Registrar pago'));
    await tester.pumpAndSettle();
    expect(find.text('La factura ya fue recuperada.'), findsOneWidget);
    expect(find.text('Recuperar cobro de delivery'), findsOneWidget);
    expect(client.invoice['state'], 'NotDelivered');
    expect(client.payload!['payments'], [
      {'method': 'Cash', 'amount': 500.0},
    ]);
  });
}
