import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';

import '../data/debts_repository.dart';
import '../debt_providers.dart';

class DebtPaymentDialog extends ConsumerStatefulWidget {
  const DebtPaymentDialog({required this.debt, super.key});
  final DebtSummary debt;
  @override
  ConsumerState<DebtPaymentDialog> createState() => _DebtPaymentDialogState();
}

class _DebtPaymentDialogState extends ConsumerState<DebtPaymentDialog> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  String _method = 'Cash';
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await ref
          .read(debtsRepositoryProvider)
          .registerPayment(
            widget.debt.invoiceId,
            double.parse(_amount.text.trim().replaceAll(',', '.')),
            _method,
          );
      if (mounted) Navigator.pop(context, updated);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is ApiException ? error.message : 'No se pudo registrar el abono. Comprueba la deuda antes de reintentar.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: const Text('Registrar abono'),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.debt.debtorName),
              Text(
                'Saldo RD\$ ${widget.debt.outstandingAmount.toStringAsFixed(2)}',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                enabled: !_saving,
                decoration: const InputDecoration(labelText: 'Monto del abono'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (input) {
                  final value = input?.trim().replaceAll(',', '.') ?? '';
                  final amount = double.tryParse(value);
                  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(value) ||
                      amount == null ||
                      !amount.isFinite ||
                      amount <= 0 ||
                      (amount * 100).round() >
                          (widget.debt.outstandingAmount * 100).round()) {
                    return 'Introduce un monto mayor que cero y hasta el saldo, con máximo dos decimales.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: const InputDecoration(labelText: 'Método'),
                items: const [
                  DropdownMenuItem(value: 'Cash', child: Text('Efectivo')),
                  DropdownMenuItem(
                    value: 'Transfer',
                    child: Text('Transferencia'),
                  ),
                ],
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _method = value!),
              ),
              if (_method == 'Transfer')
                const Text(
                  'El saldo se reduce cuando un administrador confirma la transferencia.',
                ),
              if (_error != null)
                Semantics(liveRegion: true, child: Text(_error!)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Volver'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? 'Registrando…' : 'Confirmar abono'),
        ),
      ],
    ),
  );
}
