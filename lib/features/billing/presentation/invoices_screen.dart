import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';

import 'invoice_status.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_models.dart';
import 'package:pirry_ledger_standard/providers.dart';

import 'cancellation_status.dart';
import 'permissions_screen.dart';

class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key});

  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  List<Invoice> _invoices = const [];
  bool _loading = true;
  int _loadVersion = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(refreshRequests: false);
  }

  Future<void> _load({bool refreshRequests = true}) async {
    if (refreshRequests) ref.invalidate(cancellationRequestsProvider);
    final version = ++_loadVersion;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref.read(billingRepositoryProvider).listInvoices();
      if (!mounted || version != _loadVersion) return;
      setState(() {
        _invoices = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || version != _loadVersion) return;
      setState(() {
        _error = e is ApiException ? e.message : 'No se pudo cargar.';
        _loading = false;
      });
    }
  }

  bool _updating = false;

  Future<void> _update(Invoice inv, {required bool notDelivered}) async {
    if (_updating) return;
    setState(() => _updating = true);
    try {
      final repository = ref.read(billingRepositoryProvider);
      if (notDelivered) {
        await repository.markNotDelivered(inv.id);
      } else {
        await repository.cancel(inv.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            notDelivered
                ? 'Factura marcada como no entregada.'
                : 'Factura anulada.',
          ),
        ),
      );
      ref.read(invoiceHistoryRevisionProvider.notifier).state++;
    } catch (e) {
      if (!mounted) return;
      ref.invalidate(cancellationRequestsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is ApiException ? e.message : 'No se pudo actualizar la factura.',
          ),
          action:
              !notDelivered &&
                  (inv.state == 'Paid' || inv.state == 'InDebt') &&
                  e is ApiException &&
                  (e.statusCode == 403 || e.statusCode == 409)
              ? SnackBarAction(
                  label: 'Mis solicitudes',
                  onPressed: () => PermissionsScreen.show(context),
                )
              : null,
        ),
      );
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cancellations = ref.watch(cancellationRequestsProvider).asData?.value;
    ref.listen(invoiceHistoryRevisionProvider, (_, _) => _load());
    final invoices = [..._invoices]
      ..sort((a, b) => b.issuedAtUtc.compareTo(a.issuedAtUtc));
    final localizations = MaterialLocalizations.of(context);
    return Scaffold(
      body: RefreshableContent(
        onRefresh: _load,
        child: StandardContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StandardHeading('Facturas emitidas'),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [Text(_error!), const SizedBox(height: 12)],
                        ),
                      )
                    : _invoices.isEmpty
                    ? const StandardFeedback(
                        Icons.receipt_long_outlined,
                        'Sin facturas.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: invoices.length,
                        itemBuilder: (ctx, i) {
                          final inv = invoices[i];
                          final date = inv.issuedAtUtc.toLocal();
                          final startsDay =
                              i == 0 ||
                              !DateUtils.isSameDay(
                                date,
                                invoices[i - 1].issuedAtUtc.toLocal(),
                              );
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (startsDay)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    16,
                                    16,
                                    6,
                                  ),
                                  child: Text(
                                    localizations.formatMediumDate(date),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                              Card(
                                child: ListTile(
                                  onTap: () async {
                                    await context.push('/invoices/${inv.id}');
                                    if (mounted) _load();
                                  },
                                  leading: CircleAvatar(
                                    child: Icon(
                                      inv.isDelivery
                                          ? Icons.delivery_dining
                                          : Icons.receipt_long_outlined,
                                    ),
                                  ),
                                  title: Text(
                                    'RD\$ ${inv.total.toStringAsFixed(2)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      StandardStatus(
                                        invoiceStatusLabel(inv.state),
                                        invoiceStatusTone(inv.state),
                                      ),
                                      Text(
                                        localizations.formatTimeOfDay(
                                          TimeOfDay.fromDateTime(date),
                                        ),
                                      ),
                                      CancellationStatus(
                                        invoiceId: inv.id,
                                        onReturn: _load,
                                      ),
                                    ],
                                  ),
                                  trailing:
                                      (([
                                                'Issued',
                                                'Paid',
                                                'InDebt',
                                              ].contains(inv.state) &&
                                              (inv.state == 'Issued' ||
                                                  cancellations?[inv.id
                                                              .toLowerCase()]
                                                          ?.isPending !=
                                                      true)) ||
                                          (inv.state == 'NotDelivered' &&
                                              inv.isDelivery))
                                      ? PopupMenuButton<String>(
                                          tooltip: 'Acciones de la factura',
                                          enabled: !_updating,
                                          onSelected: (action) {
                                            if (action == 'cancel' ||
                                                action == 'not-delivered') {
                                              _update(
                                                inv,
                                                notDelivered:
                                                    action == 'not-delivered',
                                              );
                                            } else {
                                              context.push(
                                                '/$action/${inv.id}',
                                              );
                                            }
                                          },
                                          itemBuilder: (context) => [
                                            if (inv.state == 'NotDelivered')
                                              const PopupMenuItem(
                                                value: 'recover-invoice',
                                                child: Text('Recuperar cobro'),
                                              ),
                                            if (inv.state == 'Issued') ...[
                                              const PopupMenuItem(
                                                value: 'collect-payment',
                                                child: Text('Cobrar'),
                                              ),
                                              const PopupMenuItem(
                                                value: 'leave-as-debt',
                                                child: Text('Dejar como deuda'),
                                              ),
                                              const PopupMenuItem(
                                                value: 'edit-items',
                                                child: Text('Editar'),
                                              ),
                                              if (inv.isDelivery)
                                                const PopupMenuItem(
                                                  value: 'not-delivered',
                                                  child: Text(
                                                    'Marcar como no entregada',
                                                  ),
                                                ),
                                            ],
                                            if (inv.state != 'NotDelivered' &&
                                                cancellations?[inv.id
                                                            .toLowerCase()]
                                                        ?.isPending !=
                                                    true)
                                              const PopupMenuItem(
                                                value: 'cancel',
                                                child: Text('Anular'),
                                              ),
                                          ],
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
