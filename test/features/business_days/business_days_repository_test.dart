import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_core/core/http/api_client.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_core/core/storage/secure_token_storage.dart';
import 'package:pirry_ledger_standard/features/business_days/data/business_days_repository.dart';

class RecordingClient extends ApiClient {
  RecordingClient() : super(SecureTokenStorage());
  String? path;
  Object? response;
  ApiException? error;

  @override
  Future<dynamic> get(String path) async {
    this.path = path;
    return response;
  }

  @override
  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    this.path = path;
    if (error != null) throw error!;
    return response;
  }
}

void main() {
  test('La sucursal sin jornada devuelve un resultado vacío', () async {
    final client = RecordingClient();
    final repository = BusinessDaysRepository(client);
    expect(await repository.current('sucursal'), isNull);
    expect(client.path, '/api/billing/branches/sucursal/business-days/current');
  });

  test('El cierre conserva los emisores que bloquean la operación', () async {
    final client = RecordingClient()
      ..error = ApiException(
        'Hay facturas inconclusas.',
        statusCode: 409,
        code: 'UnfinishedInvoices',
        details: {
          'invoices': [
            {'invoiceId': 'factura', 'issuerId': 'emisor', 'issuerName': 'Ana'},
          ],
        },
      );
    final repository = BusinessDaysRepository(client);
    await expectLater(
      repository.close('sucursal', 'jornada'),
      throwsA(
        isA<ClosingBlockedException>()
            .having(
              (error) => error.invoices.single.issuerName,
              'emisor',
              'Ana',
            )
            .having((error) => error.code, 'código', 'UnfinishedInvoices'),
      ),
    );
    expect(
      client.path,
      '/api/billing/branches/sucursal/business-days/jornada/close',
    );
  });

  test(
    'La reapertura conserva la fecha y el último cierre del servidor',
    () async {
      final client = RecordingClient()
        ..response = {
          'id': 'jornada',
          'branchId': 'sucursal',
          'businessDate': '2026-11-27',
          'isOpen': true,
          'isReopened': true,
          'openedAtUtc': '2026-11-27T22:00:00Z',
          'issueDeadlineUtc': '2026-11-28T20:00:00Z',
          'closing': {'sold': 500, 'cash': 300, 'pendingTransfers': 200},
        };
      final day = await BusinessDaysRepository(client)
          .reopen('sucursal', 'jornada');
      expect(day.businessDate, '2026-11-27');
      expect(day.isReopened, isTrue);
      expect(day.closing!['cash'], 300);
      expect(
        client.path,
        '/api/billing/branches/sucursal/business-days/jornada/reopen',
      );
    },
  );
}
