import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_core/features/media/product_image_sync.dart';
import 'package:pirry_ledger_core/features/media/product_image_thumbnail.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_models.dart';
import 'package:pirry_ledger_standard/providers.dart';

class IssueInvoiceScreen extends ConsumerStatefulWidget {
  const IssueInvoiceScreen({super.key});

  @override
  ConsumerState<IssueInvoiceScreen> createState() => _IssueInvoiceScreenState();
}

class _IssueInvoiceScreenState extends ConsumerState<IssueInvoiceScreen> {
  List<Product> _products = const [];
  final Map<String, int> _quantities = {};
  bool _isDelivery = false;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _syncImages();
  }

  /// Trae las fotos del catalogo para mostrarlas junto al producto. No
  /// bloquea la pantalla: si falla, la factura se emite igual.
  Future<void> _syncImages() async {
    final ok = await syncProductImages(ref);
    if (!mounted || !ok) return;
    setState(() {});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref.read(billingRepositoryProvider).listProducts();
      if (!mounted) return;
      setState(() {
        _products = list.where((p) => p.isActive).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'No se pudo cargar.';
        _loading = false;
      });
    }
  }

  Future<void> _issue() async {
    final items = _quantities.entries
        .where((e) => e.value > 0)
        .map((e) => {'productId': e.key, 'quantity': e.value})
        .toList();
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un producto.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(billingRepositoryProvider).issueInvoice(
            isDelivery: _isDelivery,
            items: items,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Factura emitida.')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e is ApiException ? e.message : 'Error.')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emitir factura')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Delivery'),
                      value: _isDelivery,
                      onChanged: (v) => setState(() => _isDelivery = v),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _products.length,
                        itemBuilder: (ctx, i) {
                          final p = _products[i];
                          return ListTile(
                            leading: ProductImageThumbnail(imageKey: p.imageKey),
                            title: Text(p.name),
                            subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                            trailing: SizedBox(
                              width: 80,
                              child: TextField(
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Cant.'),
                                onChanged: (v) {
                                  final q = int.tryParse(v) ?? 0;
                                  if (q > 0) {
                                    _quantities[p.id] = q;
                                  } else {
                                    _quantities.remove(p.id);
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _submitting ? null : _issue,
                          child: _submitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Emitir'),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}