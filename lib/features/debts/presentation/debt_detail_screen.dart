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
  void _refresh() => setState(() {
    _debt = _load();
  });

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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Detalle de deuda'),
      actions: [
        IconButton(
          tooltip: 'Actualizar deuda',
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<DebtSummary>(
      future: _debt,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          return Center(
            child: TextButton(
              onPressed: _refresh,
              child: Text(
                error is ApiException
                    ? error.message
                    : 'No se pudo cargar la deuda. Reintentar',
              ),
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
            Card(
              child: ListTile(
                leading: Icon(
                  debt.isSettled
                      ? Icons.check_circle_outline
                      : Icons.request_quote_outlined,
                ),
                title: Text(debt.statusLabel),
                subtitle: Text('Total RD\$ ${debt.total.toStringAsFixed(2)}'),
              ),
            ),
            Text(
              'Saldo RD\$ ${debt.outstandingAmount.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.headlineMedium,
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
  );
}
