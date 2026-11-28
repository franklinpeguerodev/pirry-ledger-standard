import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_core/core/http/api_client.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/cancellation_status.dart';
import 'package:pirry_ledger_standard/features/billing/presentation/invoices_screen.dart';

class Client extends Fake implements ApiClient {
  String state = 'Pending';
  String? path;
  @override
  Future<dynamic> get(String path) async {
    this.path = path;
    if (path == '/api/billing/invoices') {
      return [
        {
          'id': 'factura',
          'state': 'Paid',
          'isDelivery': false,
          'branchId': 'sucursal',
          'issuedAtUtc': '2026-11-27T18:00:00Z',
          'total': 500,
          'paidAmount': 500,
          'balance': 0,
        },
      ];
    }
    return [
      {
        'id': 'vieja',
        'requesterId': 'usuario',
        'requestedPermission': 'CancelInvoice:FACTURA',
        'state': 'Rejected',
        'createdAtUtc': '2026-11-26T20:00:00Z',
      },
      {
        'id': 'actual',
        'requesterId': 'usuario',
        'requestedPermission': 'CancelInvoice:FACTURA',
        'state': state,
        'createdAtUtc': '2026-11-27T20:00:00Z',
        'rejectionReason': state == 'Rejected' ? 'Revisa el pedido.' : null,
      },
      {
        'id': 'otra',
        'requesterId': 'usuario',
        'requestedPermission': 'ViewSalesSummary',
        'state': 'Approved',
        'createdAtUtc': '2026-11-27T22:00:00Z',
      },
    ];
  }
}

void main() {
  testWidgets('Una anulación pendiente evita otra solicitud en el historial', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiClientProvider.overrideWithValue(Client())],
        child: const MaterialApp(home: InvoicesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Anulación pendiente de aprobación'), findsOneWidget);
    expect(find.byTooltip('Acciones de la factura'), findsNothing);
  });
  test('El indicador usa la solicitud más reciente de la factura', () async {
    final client = Client();
    final container = ProviderContainer(
      overrides: [apiClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    final result = await container.read(cancellationRequestsProvider.future);
    expect(client.path, '/api/permissions/requests/mine');
    expect(result.keys, ['factura']);
    expect(result['factura']!.state, 'Pending');
  });

  testWidgets('Actualizar muestra el rechazo y conserva su motivo', (
    tester,
  ) async {
    final client = Client();
    final container = ProviderContainer(
      overrides: [apiClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: CancellationStatus(invoiceId: 'factura', onReturn: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Anulación pendiente de aprobación'), findsOneWidget);
    client.state = 'Rejected';
    container.invalidate(cancellationRequestsProvider);
    await tester.pumpAndSettle();
    expect(find.text('Anulación rechazada\nRevisa el pedido.'), findsOneWidget);
    expect(find.text('Anulación pendiente de aprobación'), findsNothing);
  });
}
