import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/debts/data/debts_repository.dart';
import 'package:pirry_ledger_standard/features/debts/debt_providers.dart';
import 'package:pirry_ledger_standard/features/debts/presentation/debt_payment_dialog.dart';

import 'debts_test.dart' show Client, fixture;

class PaymentClient extends Client {
  final requests = <(String, Map<String, dynamic>?)>[];
  Completer<void>? pending;
  bool fail = false;
  @override
  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    requests.add((path, body));
    if (pending != null) await pending!.future;
    if (fail) throw ApiException('La deuda tiene una anulación pendiente.');
    return {
      ...fixture(),
      'outstandingAmount': body!['method'] == 'Cash' ? 200 : 300,
    };
  }
}

void main() {
  test(
    'El abono envía monto y método y usa el saldo confirmado por el servidor',
    () async {
      final client = PaymentClient();
      final repository = DebtsRepository(client);
      expect(
        (await repository.registerPayment(
          'pendiente',
          100,
          'Transfer',
        )).outstandingAmount,
        300,
      );
      expect(
        (await repository.registerPayment(
          'pendiente',
          100,
          'Cash',
        )).outstandingAmount,
        200,
      );
      expect(client.requests.first.$1, '/api/billing/invoices/pendiente/payments');
      expect(client.requests.first.$2, {'amount': 100.0, 'method': 'Transfer'});
    },
  );

  testWidgets('El rechazo conserva monto y saldo y permite corregir el abono', (
    tester,
  ) async {
    final client = PaymentClient()..fail = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          debtsRepositoryProvider.overrideWithValue(DebtsRepository(client)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: DebtPaymentDialog(debt: DebtSummary.fromJson(fixture())),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.tap(find.text('Confirmar abono'));
    await tester.pump();
    expect(client.requests, isEmpty);
    await tester.enterText(find.byType(TextFormField).first, '100');
    await tester.tap(find.text('Confirmar abono'));
    await tester.pumpAndSettle();
    expect(
      find.text('La deuda tiene una anulación pendiente.'),
      findsOneWidget,
    );
    expect(find.text('Saldo RD\$ 300.00'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller!
          .text,
      '100',
    );
    client.pending = Completer<void>();
    await tester.tap(find.text('Confirmar abono'));
    await tester.pump();
    await tester.tap(find.text('Registrando…'));
    await tester.pump();
    expect(client.requests.length, 2);
    client.pending!.complete();
    await tester.pumpAndSettle();
  });
}
