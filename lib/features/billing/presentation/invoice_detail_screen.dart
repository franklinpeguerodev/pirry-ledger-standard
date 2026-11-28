import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_brand.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../providers.dart';
import '../data/billing_models.dart';
import 'cancellation_status.dart';

class InvoiceDetailScreen extends ConsumerStatefulWidget {
  const InvoiceDetailScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<InvoiceDetailScreen> createState() =>
      _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends ConsumerState<InvoiceDetailScreen> {
  late Future<Invoice> _invoice = _load();

  Future<Invoice> _load() =>
      ref.read(billingRepositoryProvider).getInvoice(widget.id);

  Future<void> _refresh() async {
    ref.invalidate(cancellationRequestsProvider);
    final request = _load();
    setState(() {
      _invoice = request;
    });
    try {
      await request;
    } catch (_) {
      /* El FutureBuilder presenta el error. */
    }
  }

  String _money(double amount) => 'RD\$ ${amount.toStringAsFixed(2)}';

  String _stateLabel(String state) => switch (state) {
    'Issued' => 'Emitida',
    'Paid' => 'Pagada',
    'InDebt' => 'En deuda',
    'PendingVerification' => 'Pendiente de verificación',
    'Cancelled' => 'Anulada',
    'NotDelivered' => 'No entregada',
    'Confirmed' => 'Confirmado',
    'Registered' => 'Registrado',
    'Rejected' => 'Rechazado',
    _ => state,
  };
  @override
  Widget build(BuildContext context) {
    ref.listen(invoiceHistoryRevisionProvider, (_, _) => _refresh());
    final theme = Theme.of(context);
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const StandardBrand()),
      body: RefreshableContent(
        onRefresh: _refresh,
        child: FutureBuilder<Invoice>(
          future: _invoice,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [Text(snapshot.error.toString())],
                  ),
                ),
              );
            }
            final invoice = snapshot.data!;
            final date = invoice.issuedAtUtc.toLocal();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Detalle de factura',
                  style: theme.textTheme.headlineSmall,
                ),
                CancellationStatus(
                  invoiceId: invoice.id,
                  onReturn: () => setState(() {
                    _invoice = _load();
                  }),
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
                          'Total de la factura',
                          style: TextStyle(color: Colors.white),
                        ),
                        Text(
                          _money(invoice.total),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _stateLabel(invoice.state),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.storefront_outlined),
                    title: Text(invoice.branchName),
                    subtitle: Text(
                      '${dates.formatMediumDate(date)} · ${dates.formatTimeOfDay(TimeOfDay.fromDateTime(date))}',
                    ),
                  ),
                ),
                if (invoice.state == 'InDebt')
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.request_quote_outlined),
                      title: Text(
                        'Queda en deuda · ${_money(invoice.balance)}',
                      ),
                      subtitle: invoice.debtorName == null
                          ? null
                          : Text(invoice.debtorName!),
                    ),
                  ),
                const SizedBox(height: 20),
                Text('Productos', style: theme.textTheme.titleMedium),
                for (final item in invoice.items)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.restaurant_menu_rounded),
                      title: Text(item.name),
                      subtitle: Text(
                        '${item.quantity} × ${_money(item.unitPrice)}',
                      ),
                      trailing: Text(_money(item.lineTotal)),
                    ),
                  ),
                const SizedBox(height: 16),
                Text('Pagos', style: theme.textTheme.titleMedium),
                if (invoice.isDelivery && invoice.state == 'NotDelivered')
                  FilledButton.icon(
                    icon: const Icon(Icons.payments_outlined),
                    label: const Text('Recuperar cobro'),
                    onPressed: () async {
                      await context.push('/recover-invoice/${invoice.id}');
                      if (mounted) {
                        setState(() {
                          _invoice = _load();
                        });
                      }
                    },
                  ),
                if (invoice.payments.isEmpty)
                  const ListTile(title: Text('Sin pagos registrados.')),
                for (final payment in invoice.payments)
                  Card(
                    child: ListTile(
                      title: Text(
                        payment.method == 'Cash' ? 'Efectivo' : 'Transferencia',
                      ),
                      subtitle: Text(_stateLabel(payment.status)),
                      trailing: Text(_money(payment.amount)),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
