import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';

import '../data/permission_models.dart';
import 'cancellation_status.dart';

class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({this.isModal = false, super.key});

  final bool isModal;

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const PermissionsScreen(isModal: true),
  );

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen> {
  late Future<List<PermissionRequest>> _requests = _load();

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

  @override
  Widget build(BuildContext context) {
    const title = Text('Mis solicitudes');
    final body = RefreshableContent(
      onRefresh: _refresh,
      child: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<PermissionRequest>>(
              future: _requests,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  final error = snapshot.error;
                  return Center(
                    child: Text(
                      error is ApiException
                          ? error.message
                          : 'No se pudieron consultar las solicitudes.',
                    ),
                  );
                }
                final requests = snapshot.data!;
                if (requests.isEmpty) {
                  return const StandardFeedback(
                    Icons.assignment_outlined,
                    'Sin solicitudes.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    final permission = request.requestedPermission;
                    final title = switch (permission.split(':').first) {
                      'CancelInvoice' => 'Anulación de factura',
                      'ViewSalesSummary' => 'Resumen de ventas (retirado)',
                      _ => permission,
                    };
                    final state = switch (request.state) {
                      'Pending' => 'Pendiente',
                      'Approved' => 'Aprobada',
                      'Applied' => 'Aplicada',
                      'Rejected' => 'Rechazada',
                      _ => request.state,
                    };
                    final tone = switch (request.state) {
                      'Approved' || 'Applied' => StandardStatusTone.success,
                      'Rejected' => StandardStatusTone.danger,
                      'Pending' => StandardStatusTone.warning,
                      _ => StandardStatusTone.neutral,
                    };
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.assignment_outlined),
                        ),
                        title: Text(title),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            StandardStatus(state, tone),
                            if (permission.startsWith('CancelInvoice:'))
                              Text('Factura · ${permission.split(':').last}'),
                            if (request.rejectionReason case final reason?)
                              Text(reason),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
    if (widget.isModal) {
      return AlertDialog(
        title: title,
        content: SizedBox(width: 520, height: 460, child: body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: title),
      body: body,
    );
  }
}
