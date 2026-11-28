import 'package:pirry_ledger_core/core/http/api_client.dart';

import 'billing_models.dart';

class BillingRepository {
  BillingRepository(this._client);

  final ApiClient _client;

  Future<List<ProductCategory>> listProductCategories() async {
    final data = await _client.get('/api/billing/categories');
    return (data as List<dynamic>)
        .map((item) => ProductCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Product>> listProducts({
    String? categoryId,
    String? subcategoryId,
    bool unclassified = false,
  }) async {
    final query = <String, String>{
      if (categoryId != null) 'categoryId': categoryId,
      if (subcategoryId != null) 'subcategoryId': subcategoryId,
      if (unclassified) 'unclassified': 'true',
    };
    final path = Uri(
      path: '/api/billing/products',
      queryParameters: query.isEmpty ? null : query,
    );
    final data = await _client.get(path.toString());
    return (data as List<dynamic>)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Invoice>> listInvoices() async {
    final data = await _client.get('/api/billing/invoices');
    return (data as List<dynamic>)
        .map((e) => Invoice.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Invoice> getInvoice(String id) async {
    final data = await _client.get('/api/billing/invoices/$id');
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  Future<Invoice> issueInvoice({
    required bool isDelivery,
    required List<Map<String, dynamic>> items,
  }) async {
    final data = await _client.post(
      '/api/billing/invoices',
      body: {'isDelivery': isDelivery, 'items': items},
    );
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  Future<Invoice> collect({
    required String id,
    required String method,
    required double amount,
    double? receivedAmount,
  }) async {
    final payment = <String, dynamic>{'method': method, 'amount': amount};
    if (receivedAmount != null) {
      payment['receivedAmount'] = receivedAmount;
    }
    final data = await _client.post(
      '/api/billing/invoices/$id/collect',
      body: {
        'payments': [payment],
      },
    );
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  Future<Invoice> leaveAsDebt({
    required String id,
    required String debtorName,
    String? method,
    double? amount,
    double? receivedAmount,
  }) async {
    final body = <String, dynamic>{'debtorName': debtorName};
    if (method != null && amount != null) {
      final payment = <String, dynamic>{'method': method, 'amount': amount};
      if (receivedAmount != null) {
        payment['receivedAmount'] = receivedAmount;
      }
      body['payments'] = [payment];
    }
    final data = await _client.post(
      '/api/billing/invoices/$id/debt',
      body: body,
    );
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  Future<Invoice> markNotDelivered(String id) async {
    final data = await _client.post('/api/billing/invoices/$id/not-delivered');
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  Future<Invoice> recover(String id, String method, double amount) async {
    final data = await _client.post(
      '/api/billing/invoices/$id/recover',
      body: {
        'payments': [
          {'method': method, 'amount': amount},
        ],
      },
    );
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  Future<Invoice> cancel(String id) async {
    final data = await _client.post('/api/billing/invoices/$id/cancel');
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  Future<Invoice> editItems({
    required String id,
    required List<Map<String, dynamic>> items,
  }) async {
    final data = await _client.put(
      '/api/billing/invoices/$id/items',
      body: {'items': items},
    );
    return Invoice.fromJson(data as Map<String, dynamic>);
  }
}
