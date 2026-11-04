import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_models.dart';
import 'package:pirry_ledger_standard/providers.dart';

class LeaveAsDebtScreen extends ConsumerStatefulWidget {
  const LeaveAsDebtScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<LeaveAsDebtScreen> createState() => _LeaveAsDebtScreenState();
}

class _LeaveAsDebtScreenState extends ConsumerState<LeaveAsDebtScreen> {
  Invoice? _invoice;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  final _nameCtrl = TextEditingController();
  bool _withPayment = false;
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
    _nameCtrl.dispose();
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
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nombre del deudor requerido.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final inv = await ref.read(billingRepositoryProvider).leaveAsDebt(
            id: widget.id,
            debtorName: _nameCtrl.text.trim(),
            method: _withPayment ? _method : null,
            amount: _withPayment ? double.tryParse(_amountCtrl.text.trim()) : null,
            receivedAmount: _withPayment && _method == 'Cash'
                ? double.tryParse(_receivedCtrl.text.trim())
                : null,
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
      return Scaffold(appBar: AppBar(title: const Text('Dejar en deuda')), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(appBar: AppBar(title: const Text('Dejar en deuda')), body: Center(child: Text(_error!)));
    }
    final inv = _invoice!;
    return Scaffold(
      appBar: AppBar(title: const Text('Dejar en deuda')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total: \$${inv.total.toStringAsFixed(2)}'),
            Text('Saldo: \$${inv.balance.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nombre del deudor')),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Pago parcial'),
              value: _withPayment,
              onChanged: (v) => setState(() => _withPayment = v),
            ),
            if (_withPayment) ...[
              DropdownButton<String>(
                value: _method,
                items: const [
                  DropdownMenuItem(value: 'Cash', child: Text('Efectivo')),
                  DropdownMenuItem(value: 'Transfer', child: Text('Transferencia')),
                ],
                onChanged: (v) => setState(() => _method = v ?? 'Cash'),
              ),
              TextField(controller: _amountCtrl, decoration: const InputDecoration(labelText: 'Monto'), keyboardType: TextInputType.number),
              if (_method == 'Cash')
                TextField(controller: _receivedCtrl, decoration: const InputDecoration(labelText: 'Monto recibido'), keyboardType: TextInputType.number),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Dejar en deuda'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}