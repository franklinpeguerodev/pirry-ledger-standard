import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_models.dart';
import 'package:pirry_ledger_standard/providers.dart';

class CollectPaymentScreen extends ConsumerStatefulWidget {
  const CollectPaymentScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<CollectPaymentScreen> createState() => _CollectPaymentScreenState();
}

class _CollectPaymentScreenState extends ConsumerState<CollectPaymentScreen> {
  Invoice? _invoice;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  String _method = 'Cash';
  final _amountCtrl = TextEditingController();
  final _receivedCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _receivedCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final inv = await ref.read(billingRepositoryProvider).getInvoice(widget.id);
      if (!mounted) return;
      setState(() {
        _invoice = inv;
        _amountCtrl.text = inv.balance.toStringAsFixed(2);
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
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final received = _method == 'Cash' ? double.tryParse(_receivedCtrl.text.trim()) : null;
    setState(() => _submitting = true);
    try {
      final inv = await ref.read(billingRepositoryProvider).collect(
            id: widget.id,
            method: _method,
            amount: amount,
            receivedAmount: received,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Factura ${inv.state}. Saldo: \$${inv.balance.toStringAsFixed(2)}')),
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
    if (_loading) {
      return Scaffold(appBar: AppBar(title: const Text('Cobrar')), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(appBar: AppBar(title: const Text('Cobrar')), body: Center(child: Text(_error!)));
    }
    final inv = _invoice!;
    return Scaffold(
      appBar: AppBar(title: const Text('Cobrar factura')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total: \$${inv.total.toStringAsFixed(2)}'),
            Text('Pagado: \$${inv.paidAmount.toStringAsFixed(2)}'),
            Text('Saldo: \$${inv.balance.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            DropdownButton<String>(
              value: _method,
              items: const [
                DropdownMenuItem(value: 'Cash', child: Text('Efectivo')),
                DropdownMenuItem(value: 'Transfer', child: Text('Transferencia')),
              ],
              onChanged: (v) => setState(() => _method = v ?? 'Cash'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _amountCtrl,
              decoration: const InputDecoration(labelText: 'Monto'),
              keyboardType: TextInputType.number,
            ),
            if (_method == 'Cash') ...[
              const SizedBox(height: 8),
              TextField(
                controller: _receivedCtrl,
                decoration: const InputDecoration(labelText: 'Monto recibido'),
                keyboardType: TextInputType.number,
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Cobrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}