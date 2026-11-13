import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_models.dart';
import 'package:pirry_ledger_standard/providers.dart';

class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key});

  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  List<Invoice> _invoices = const [];
  bool _loading = true;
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
      final list = await ref.read(billingRepositoryProvider).listInvoices();
      if (!mounted) return;
      setState(() {
        _invoices = list;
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
      await _load();
    } catch (e) {
      if (!mounted) return;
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
                  onPressed: () => context.push('/permissions'),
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
    return Scaffold(
      appBar: AppBar(title: const Text('Facturas')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _load,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            )
          : _invoices.isEmpty
          ? const Center(child: Text('Sin facturas.'))
          : ListView.builder(
              itemCount: _invoices.length,
              itemBuilder: (ctx, i) {
                final inv = _invoices[i];
                return ListTile(
                  title: Text(
                    '${inv.state} - \$${inv.total.toStringAsFixed(2)}',
                  ),
                  subtitle: Text(inv.issuedAtUtc.toLocal().toString()),
                  trailing: ['Issued', 'Paid', 'InDebt'].contains(inv.state)
                      ? PopupMenuButton<String>(
                          tooltip: 'Acciones de la factura',
                          enabled: !_updating,
                          onSelected: (action) {
                            if (action == 'cancel' ||
                                action == 'not-delivered') {
                              _update(
                                inv,
                                notDelivered: action == 'not-delivered',
                              );
                            } else {
                              context.push('/$action/${inv.id}');
                            }
                          },
                          itemBuilder: (context) => [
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
                                  child: Text('Marcar como no entregada'),
                                ),
                            ],
                            const PopupMenuItem(
                              value: 'cancel',
                              child: Text('Anular'),
                            ),
                          ],
                        )
                      : null,
                );
              },
            ),
    );
  }
}
