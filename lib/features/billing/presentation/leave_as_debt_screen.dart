import 'package:pirry_ledger_standard/shared/widgets/standard_brand.dart';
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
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

  double? _parseMoney(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  Future<void> _submit() async {
    if (_submitting) return;
    final invoice = _invoice!;
    final partial = _withPayment ? _parseMoney(_amountCtrl.text) : null;
    final needsReceived =
        _withPayment && _method == 'Cash' && !invoice.isDelivery;
    final received = needsReceived ? partial : null;
    if (_withPayment &&
        (partial == null ||
            !partial.isFinite ||
            partial <= 0 ||
            partial >= invoice.total)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ingresa un monto pagado mayor que cero y menor que el total.',
          ),
        ),
      );
      return;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nombre del deudor requerido.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final inv = await ref
          .read(billingRepositoryProvider)
          .leaveAsDebt(
            id: widget.id,
            debtorName: _nameCtrl.text.trim(),
            method: _withPayment ? _method : null,
            amount: partial,
            receivedAmount: received,
          );
      if (mounted) {
        ref.read(invoiceHistoryRevisionProvider.notifier).state++;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Factura ${inv.state}. Saldo: \$${inv.balance.toStringAsFixed(2)}',
          ),
        ),
      );
      Navigator.of(context).pop(true);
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
      return Scaffold(
        appBar: AppBar(title: const StandardBrand()),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const StandardBrand()),
        body: Center(child: Text(_error!)),
      );
    }
    final inv = _invoice!;
    final theme = Theme.of(context);
    final partial = _withPayment ? _parseMoney(_amountCtrl.text) : 0.0;
    final pending =
        partial != null &&
            partial.isFinite &&
            partial >= 0 &&
            partial < inv.total
        ? inv.total - partial
        : null;
    return Scaffold(
      appBar: AppBar(title: const StandardBrand()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Dejar como deuda', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            color: theme.colorScheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    inv.isDelivery ? 'Delivery' : 'Mostrador',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Total de la factura',
                    style: TextStyle(color: Colors.white),
                  ),
                  Text(
                    _money(inv.total),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            enabled: !_submitting,
            decoration: const InputDecoration(
              labelText: 'Nombre del deudor',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Registrar pago parcial'),
            value: _withPayment,
            subtitle: Text(
              _withPayment
                  ? 'Cobra una parte ahora'
                  : 'Deja pendiente el total',
            ),
            onChanged: _submitting
                ? null
                : (v) => setState(() => _withPayment = v),
          ),
          if (_withPayment) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (value, label, icon) in const [
                  ('Cash', 'Efectivo', Icons.payments_outlined),
                  ('Transfer', 'Transferencia', Icons.account_balance_outlined),
                ])
                  ChoiceChip(
                    avatar: Icon(icon),
                    label: Text(label),
                    selected: _method == value,
                    selectedColor: theme.colorScheme.primaryContainer,
                    onSelected: _submitting
                        ? null
                        : (_) => setState(() => _method = value),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountCtrl,
              enabled: !_submitting,
              decoration: const InputDecoration(
                labelText: 'Monto pagado ahora',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 16),
          if (pending != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.request_quote_outlined),
                title: const Text('Queda en deuda'),
                trailing: Text(
                  _money(pending),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Dejar en deuda'),
            ),
          ),
        ],
      ),
    );
  }

  String _money(double amount) => 'RD\$ ${amount.toStringAsFixed(2)}';
}
