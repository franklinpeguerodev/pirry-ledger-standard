import 'package:flutter/material.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_models.dart';
import 'package:pirry_ledger_standard/providers.dart';

class EditItemsScreen extends ConsumerStatefulWidget {
  const EditItemsScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<EditItemsScreen> createState() => _EditItemsScreenState();
}

class _EditItemsScreenState extends ConsumerState<EditItemsScreen> {
  List<Product> _products = const [];
  final Map<String, int> _quantities = {};
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final inv = await ref
          .read(billingRepositoryProvider)
          .getInvoice(widget.id);
      final products = await ref.read(billingRepositoryProvider).listProducts();
      if (!mounted) return;
      for (final it in inv.items) {
        if (it.productId != null) {
          _quantities[it.productId!] = it.quantity;
        }
      }
      setState(() {
        _products = products.where((p) => p.isActive).toList();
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

  Future<void> _submit() async {
    final items = _quantities.entries
        .where((e) => e.value > 0)
        .map((e) => {'productId': e.key, 'quantity': e.value})
        .toList();
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe quedar al menos un item.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref
          .read(billingRepositoryProvider)
          .editItems(id: widget.id, items: items);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Items actualizados.')));
      ref.read(invoiceHistoryRevisionProvider.notifier).state++;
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
      appBar: AppBar(title: const Text('Editar productos')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? StandardFeedback(Icons.cloud_off_outlined, _error!)
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _products.length,
                    itemBuilder: (ctx, i) {
                      final p = _products[i];
                      final ctrl = TextEditingController(
                        text: (_quantities[p.id] ?? 0).toString(),
                      );
                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.restaurant_menu_outlined),
                          ),
                          title: Text(p.name),
                          subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                          trailing: SizedBox(
                            width: 80,
                            child: TextField(
                              controller: ctrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Cant.',
                              ),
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
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Guardar'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
