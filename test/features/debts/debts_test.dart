import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_core/core/http/api_client.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/debts/data/debts_repository.dart';
import 'package:pirry_ledger_standard/features/debts/debt_providers.dart';
import 'package:pirry_ledger_standard/features/debts/presentation/debts_screen.dart';

Map<String, dynamic> fixture({bool settled = false}) => {
  'invoiceId': settled ? 'saldada' : 'pendiente',
  'debtorName': settled ? 'Ana' : 'Luis',
  'total': 500,
  'outstandingAmount': settled ? 0 : 300,
  'hasPendingTransfer': !settled,
  'isSettled': settled,
};

class Client extends Fake implements ApiClient {
  final paths = <String>[];
  bool reject = false;
  @override
  Future<dynamic> get(String path) async {
    paths.add(path);
    if (reject) throw ApiException('No tienes acceso.', statusCode: 404);
    return path == '/api/billing/debts'
        ? [fixture(), fixture(settled: true)]
        : fixture();
  }
}

void main() {
  test('La consulta usa el alcance de sucursal del servidor y el detalle operativo', () async {
    final client = Client();
    final repository = DebtsRepository(client);
    final debts = await repository.list();
    expect(debts.last.isSettled, isTrue);
    expect(debts.first.hasPendingTransfer, isTrue);
    expect((await repository.get('pendiente')).outstandingAmount, 300);
    expect(client.paths, [
      '/api/billing/debts',
      '/api/billing/debts/pendiente',
    ]);
  });

  test('Un detalle ajeno conserva el rechazo del servidor', () async {
    final repository = DebtsRepository(Client()..reject = true);
    await expectLater(
      repository.get('ajena'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'estado', 404)),
    );
  });

  testWidgets('La lista distingue deudas pendientes y saldadas', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          debtsRepositoryProvider.overrideWithValue(DebtsRepository(Client())),
        ],
        child: const MaterialApp(home: DebtsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Luis'), findsOneWidget);
    expect(find.text('Ana'), findsNothing);
    await tester.tap(find.text('Saldadas'));
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Luis'), findsNothing);
  });
}
