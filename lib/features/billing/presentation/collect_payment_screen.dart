import 'package:pirry_ledger_standard/shared/widgets/standard_brand.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_models.dart';
import 'package:pirry_ledger_standard/providers.dart';
import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';

class CollectPaymentScreen extends ConsumerStatefulWidget {
  const CollectPaymentScreen({
    required this.id,
    this.recovery = false,
    super.key,
  });

  final String id;
  final bool recovery;

  @override
  ConsumerState<CollectPaymentScreen> createState() =>
      _CollectPaymentScreenState();
}

class _CollectPaymentScreenState extends ConsumerState<CollectPaymentScreen> {
  Invoice? _invoice;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  String _method = 'Cash';
  final _receivedCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _receivedCtrl.dispose();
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

  double? _parseMoney(String input) =>
      double.tryParse(input.trim().replaceAll(',', '.'));

  Future<void> _submit() async {
    if (_submitting) return;
    final invoice = _invoice!;
    final amount = invoice.total;
    final needsCash = _method == 'Cash' && !invoice.isDelivery;
    final received = needsCash ? _parseMoney(_receivedCtrl.text) : null;
    if (amount <= 0 ||
        (needsCash &&
            (received == null || !received.isFinite || received < amount))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Revisa el monto del pago y el efectivo recibido.'),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final repository = ref.read(billingRepositoryProvider);
      final inv = widget.recovery
          ? await repository.recover(widget.id, _method, amount)
          : await repository.collect(
              id: widget.id,
              method: _method,
              amount: amount,
              receivedAmount: received,
            );
      if (mounted) {
        ref.read(invoiceHistoryRevisionProvider.notifier).state++;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            inv.state == 'PendingVerification'
                ? 'Transferencia pendiente de verificación.'
                : 'Pago registrado.',
          ),
        ),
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
    final invoice = _invoice;
    final theme = Theme.of(context);
    final needsCash = _method == 'Cash' && invoice?.isDelivery == false;
    final received = _parseMoney(_receivedCtrl.text);
    final amount = invoice?.total ?? 0;
    final validCash =
        received != null && received.isFinite && received >= amount;
    final change = validCash ? received - amount : null;

    return Scaffold(
      appBar: AppBar(title: const StandardBrand()),
      body: RefreshableContent(
        onRefresh: () async {
          if (!_submitting) await _load();
        },
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : invoice == null
            ? Center(
                child: Text(
                  _error ?? 'Desliza hacia abajo para consultar la factura.',
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    widget.recovery
                        ? 'Recuperar cobro de delivery'
                        : 'Cobrar factura',
                    style: theme.textTheme.headlineSmall,
                  ),
                  if (widget.recovery)
                    const Text(
                      'La factura conserva su fecha y jornada original.',
                    ),
                  const SizedBox(height: 12),
                  Card(
                    color: theme.colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invoice.isDelivery ? 'Delivery' : 'Mostrador',
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Monto a pagar',
                            style: TextStyle(color: Colors.white),
                          ),
                          Text(
                            _money(amount),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Método de pago', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (value, label, icon) in const [
                        ('Cash', 'Efectivo', Icons.payments_outlined),
                        (
                          'Transfer',
                          'Transferencia',
                          Icons.account_balance_outlined,
                        ),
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
                  const SizedBox(height: 16),
                  if (needsCash) ...[
                    TextField(
                      controller: _receivedCtrl,
                      enabled: !_submitting,
                      decoration: const InputDecoration(
                        labelText: 'Efectivo recibido',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.currency_exchange_rounded),
                        title: const Text('Devuelta'),
                        trailing: Text(change == null ? '—' : _money(change)),
                      ),
                    ),
                    if (received != null &&
                        received.isFinite &&
                        received < amount)
                      const Text(
                        'El efectivo recibido debe cubrir el monto a pagar.',
                      ),
                  ],
                  if (_method == 'Transfer')
                    const ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text(
                        'La transferencia queda pendiente de verificación.',
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed:
                        _submitting ||
                            (widget.recovery
                                ? invoice.state != 'NotDelivered' ||
                                      !invoice.isDelivery
                                : invoice.state != 'Issued') ||
                            amount <= 0 ||
                            (needsCash && !validCash)
                        ? null
                        : _submit,
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: Text(
                      _submitting ? 'Registrando…' : 'Registrar pago',
                    ),
                  ),
                  if (!widget.recovery)
                    OutlinedButton.icon(
                      onPressed: _submitting || invoice.state != 'Issued'
                          ? null
                          : () async {
                              final saved = await context.push<bool>(
                                '/leave-as-debt/${invoice.id}',
                              );
                                if (context.mounted && saved == true) {
                                  context.pop();
                                }
                            },
                      icon: const Icon(Icons.request_quote_outlined),
                      label: const Text('Dejar como deuda'),
                    ),
                ],
              ),
      ),
    );
  }

  String _money(double amount) => 'RD\$ ${amount.toStringAsFixed(2)}';
}
