import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';

import '../data/permission_models.dart';
import 'cancellation_status.dart';

class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key});

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  late Future<List<PermissionRequest>> _requests = _load();
  bool _requesting = false;

  Future<List<PermissionRequest>> _load() async {
    final data =
        await ref.read(apiClientProvider).get('/api/permissions/requests/mine')
            as List<dynamic>;
    return data
        .map((item) => PermissionRequest.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _refresh() async {
    ref.invalidate(cancellationRequestsProvider);
    final request = _load();
    setState(() {
      _requests = request;
    });
    try {
      await request;
    } catch (_) {
      /* El FutureBuilder presenta el error. */
    }
  }

  Future<void> _requestSummary() async {
    setState(() => _requesting = true);
    try {
      await ref
          .read(apiClientProvider)
          .post(
            '/api/permissions/requests',
            body: {'requestedPermission': 'ViewSalesSummary'},
          );
      if (mounted) _refresh();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  void _showSummary() {
    final summary = ref
        .read(apiClientProvider)
        .get('/api/permissions/sales-summary');
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resumen de ventas de ejemplo'),
        content: FutureBuilder<dynamic>(
          future: summary,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            if (snapshot.hasError) return Text(snapshot.error.toString());
            final data = snapshot.data as Map<String, dynamic>;
            return Text(
              '${data['branch']} · ${data['date']}\n'
              'Facturas: ${data['totalInvoices']}\n'
              'Total: ${data['totalAmount']}',
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis solicitudes')),
      body: RefreshableContent(
        onRefresh: _refresh,
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: _requesting ? null : _requestSummary,
                  child: const Text('Solicitar acceso al resumen'),
                ),
                TextButton(
                  onPressed: _showSummary,
                  child: const Text('Ver resumen de ejemplo'),
                ),
              ],
            ),
            Expanded(
              child: FutureBuilder<List<PermissionRequest>>(
                future: _requests,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final requests = snapshot.data!;
                  if (requests.isEmpty) {
                    return const Center(child: Text('Sin solicitudes.'));
                  }
                  return ListView.builder(
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final request = requests[index];
                      final permission = request.requestedPermission;
                      final title = switch (permission.split(':').first) {
                        'CancelInvoice' => 'Anulación de factura',
                        'ViewSalesSummary' => 'Resumen de ventas',
                        _ => permission,
                      };
                      final state = switch (request.state) {
                        'Pending' => 'Pendiente',
                        'Approved' => 'Aprobada',
                        'Applied' => 'Aplicada',
                        'Rejected' => 'Rechazada',
                        _ => request.state,
                      };
                      return ListTile(
                        title: Text(title),
                        subtitle: Text(
                          [
                            state,
                            if (permission.startsWith('CancelInvoice:'))
                              'Factura: ${permission.split(':').last}',
                            if (request.rejectionReason case final reason?)
                              reason,
                          ].join('\n'),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
