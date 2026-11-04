import 'package:pirry_ledger_core/core/http/api_client.dart';
import 'billing_models.dart';

class BillingRepository {
  BillingRepository(this._client);

  final ApiClient _client;

  Future<List<Product>> listProducts() async {
    final data = await _client.get('/api/billing/products');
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
}