import 'package:pirry_ledger_core/core/http/api_client.dart';

class DebtSummary {
  const DebtSummary({
    required this.invoiceId,
    required this.debtorName,
    required this.total,
    required this.outstandingAmount,
    required this.hasPendingTransfer,
    required this.isSettled,
  });

  factory DebtSummary.fromJson(Map<String, dynamic> json) => DebtSummary(
    invoiceId: json['invoiceId'] as String,
    debtorName: json['debtorName'] as String,
    total: (json['total'] as num).toDouble(),
    outstandingAmount: (json['outstandingAmount'] as num).toDouble(),
    hasPendingTransfer: json['hasPendingTransfer'] as bool,
    isSettled: json['isSettled'] as bool,
  );

  final String invoiceId;
  final String debtorName;
  final double total;
  final double outstandingAmount;
  final bool hasPendingTransfer;
  final bool isSettled;

  String get statusLabel => isSettled
      ? 'Deuda saldada'
      : hasPendingTransfer
      ? 'Transferencia pendiente'
      : 'Pendiente de pago';
}

class DebtsRepository {
  DebtsRepository(this._client);
  final ApiClient _client;

  Future<List<DebtSummary>> list() async {
    final data = await _client.get('/api/billing/debts') as List<dynamic>;
    return data
        .map((item) => DebtSummary.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<DebtSummary> get(String id) async => DebtSummary.fromJson(
    await _client.get('/api/billing/debts/$id') as Map<String, dynamic>,
  );

  Future<DebtSummary> registerPayment(
    String id,
    double amount,
    String method,
  ) async => DebtSummary.fromJson(
    await _client.post(
      '/api/billing/invoices/$id/payments',
      body: {'amount': amount, 'method': method},
    ) as Map<String, dynamic>,
  );
}
