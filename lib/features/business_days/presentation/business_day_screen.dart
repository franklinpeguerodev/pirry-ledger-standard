import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';

import '../../../providers.dart';
import '../data/business_days_repository.dart';
import '../../../shared/widgets/standard_panels.dart';

class BusinessDayScreen extends ConsumerStatefulWidget {
  const BusinessDayScreen({super.key});

  @override
  ConsumerState<BusinessDayScreen> createState() => _BusinessDayScreenState();
}

class _BusinessDayScreenState extends ConsumerState<BusinessDayScreen> {
  BusinessDay? _day;
  bool _loading = true;
  int _loadVersion = 0;
  bool _saving = false;
  String? _error;
  List<BlockingInvoice> _blockers = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  String get _branchId => ref.read(authControllerProvider).branchId ?? '';

  Future<void> _load() async {
    final version = ++_loadVersion;
    setState(() {
      _loading = true;
      _error = null;
      _blockers = const [];
    });
    try {
      if (_branchId.isEmpty) {
        throw ApiException(
          'La sesión no tiene una sucursal asignada. Vuelve a iniciar sesión.',
        );
      }
      final day = await ref
          .read(businessDaysRepositoryProvider)
          .current(_branchId);
      if (mounted && version == _loadVersion) setState(() => _day = day);
    } catch (error) {
      if (mounted && version == _loadVersion) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : 'No se pudo consultar la jornada.',
        );
      }
    } finally {
      if (mounted && version == _loadVersion) setState(() => _loading = false);
    }
  }

  Future<void> _changeDay() async {
    final day = _day;
    if (day == null || _saving) return;
    final close = day.isOpen;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(close ? 'Cerrar jornada' : 'Reabrir jornada'),
        content: Text(
          close
              ? 'Se comprobarán las facturas de todos los emisores de la sucursal y se guardará el resumen de ventas.'
              : 'Se conservará la fecha original de esta jornada. El servidor comprobará si todavía puede reabrirse.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      _saving = true;
      _error = null;
      _blockers = const [];
    });
    try {
      final repository = ref.read(businessDaysRepositoryProvider);
      final updated = close
          ? await repository.close(day.branchId, day.id)
          : await repository.reopen(day.branchId, day.id);
      if (!mounted) return;
      setState(() => _day = updated);
      ref.read(invoiceHistoryRevisionProvider.notifier).state++;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            close
                ? 'Jornada cerrada.'
                : 'Jornada reabierta. Puedes volver al pedido.',
          ),
        ),
      );
    } on ClosingBlockedException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _blockers = error.invoices;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : 'No se pudo actualizar la jornada.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(invoiceHistoryRevisionProvider, (_, _) => _load());
    final day = _day;
    final labels = {
      'sold': 'Total vendido',
      'cash': 'Efectivo de ventas',
      'confirmedTransfers': 'Transferencias confirmadas',
      'pendingTransfers': 'Transferencias pendientes',
      'debt': 'Saldo dejado fiado',
      'pendingCancellation': 'Anulación pendiente',
      'cancelled': 'Anuladas',
      'notDelivered': 'No entregadas',
    };
    return Scaffold(
      body: RefreshableContent(
        onRefresh: () async {
          if (!_saving) await _load();
        },
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const StandardHeading('Jornada de mi sucursal'),
                      const SizedBox(height: 16),
                      if (_error != null) ...[
                        Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        for (final invoice in _blockers)
                          ListTile(
                            leading: const Icon(Icons.receipt_long_outlined),
                            title: Text('Factura ${invoice.invoiceId}'),
                            subtitle: Text('Emisor · ${invoice.issuerName}'),
                          ),
                      ],
                      if (day == null && _error == null)
                        const StandardFeedback(
                          Icons.event_outlined,
                          'La primera factura abrirá la jornada de tu sucursal.',
                        ),
                      if (day != null) ...[
                        StandardMetric(
                          icon: Icons.event_available_outlined,
                          label: 'Fecha de la jornada',
                          value: day.businessDate,
                          detail: StandardStatus(
                            day.isOpen
                                ? (day.isReopened
                                      ? 'Jornada reabierta'
                                      : 'Jornada abierta')
                                : 'Jornada cerrada',
                            day.isOpen
                                ? StandardStatusTone.success
                                : StandardStatusTone.neutral,
                          ),
                        ),
                        if (day.closing != null) ...[
                          const SizedBox(height: 24),
                          Text(
                            day.isOpen
                                ? 'Último cierre guardado'
                                : 'Resumen del cierre',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Text(
                            'El efectivo corresponde a ventas de esta jornada. Los abonos de deuda se consultan por separado.',
                          ),
                          for (final entry in labels.entries)
                            Card(
                              child: ListTile(
                                title: Text(entry.value),
                                trailing: Text(
                                  'RD\$ ${(day.closing![entry.key] ?? 0).toStringAsFixed(2)}',
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _saving ? null : _changeDay,
                          child: Text(
                            _saving
                                ? 'Actualizando…'
                                : day.isOpen
                                ? 'Cerrar jornada'
                                : 'Solicitar reapertura',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
