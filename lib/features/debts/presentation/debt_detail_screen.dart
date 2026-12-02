import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';

import '../data/debts_repository.dart';
import '../debt_providers.dart';
import '../../../providers.dart';
import 'debt_payment_dialog.dart';

class DebtDetailScreen extends ConsumerStatefulWidget {
  const DebtDetailScreen({required this.id, super.key});
  final String id;
  @override
  ConsumerState<DebtDetailScreen> createState() => _DebtDetailScreenState();
}

class _DebtDetailScreenState extends ConsumerState<DebtDetailScreen> {
  late Future<DebtSummary> _debt = _load();
  Future<DebtSummary> _load() =>
      ref.read(debtsRepositoryProvider).get(widget.id);
  Future<void> _refresh() async {
    final request = _load();
    setState(() {
      _debt = request;
    });
    try {
      await request;
    } catch (_) {
      /* El FutureBuilder presenta el error. */
    }
  }

  Future<void> _pay(DebtSummary debt) async {
    final updated = await showDialog<DebtSummary>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DebtPaymentDialog(debt: debt),
    );
    if (!mounted || updated == null) return;
    setState(() {
      _debt = Future.value(updated);
    });
    ref.read(invoiceHistoryRevisionProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(invoiceHistoryRevisionProvider, (_, _) => _refresh());
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de deuda')),
      body: RefreshableContent(
        onRefresh: _refresh,
        child: StandardContent(
          child: FutureBuilder<DebtSummary>(
            future: _debt,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                final error = snapshot.error;
                return Center(
                  child: Text(
                    error is ApiException ? error.message : 'No se pudo cargar la deuda. Desliza hacia abajo para consultar de nuevo.',
                  ),
                );
              }
              final debt = snapshot.data!;
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    debt.debtorName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text('Factura ${debt.invoiceId}'),
                  const SizedBox(height: 16),
                  StandardMetric(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Saldo pendiente',
                    value: 'RD\$ ${debt.outstandingAmount.toStringAsFixed(2)}',
                    detail: StandardStatus(
                      debt.statusLabel,
                      debt.isSettled
                          ? StandardStatusTone.success
                          : StandardStatusTone.warning,
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.receipt_long_outlined),
                      title: const Text('Total de la factura'),
                      trailing: Text('RD\$ ${debt.total.toStringAsFixed(2)}'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed:
                        debt.isSettled ||
                            debt.hasPendingTransfer ||
                            debt.outstandingAmount <= 0
                        ? null
                        : () => _pay(debt),
                    icon: const Icon(Icons.payments_outlined),
                    label: const Text('Registrar abono'),
                  ),
                  if (debt.hasPendingTransfer)
                    const Text(
                      'La transferencia requiere resolución administrativa antes de registrar otro abono.',
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
