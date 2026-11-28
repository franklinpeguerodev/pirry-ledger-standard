import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';

import '../data/permission_models.dart';

final cancellationRequestsProvider =
    FutureProvider.autoDispose<Map<String, PermissionRequest>>((ref) async {
      ref.watch(authControllerProvider);
      final data =
          await ref
                  .watch(apiClientProvider)
                  .get('/api/permissions/requests/mine')
              as List<dynamic>;
      final requests =
          data
              .map(
                (row) =>
                    PermissionRequest.fromJson(row as Map<String, dynamic>),
              )
              .toList()
            ..sort((a, b) => a.createdAtUtc.compareTo(b.createdAtUtc));
      return {
        for (final request in requests)
          if (request.requestedPermission.startsWith('CancelInvoice:'))
            request.requestedPermission
                    .substring('CancelInvoice:'.length)
                    .toLowerCase():
                request,
      };
    });

class CancellationStatus extends ConsumerWidget {
  const CancellationStatus({
    required this.invoiceId,
    required this.onReturn,
    super.key,
  });
  final String invoiceId;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(cancellationRequestsProvider);
    return requests.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => TextButton(
        onPressed: () => ref.invalidate(cancellationRequestsProvider),
        child: const Text('Reintentar estado de anulación'),
      ),
      data: (requests) {
        final request = requests[invoiceId.toLowerCase()];
        if (request == null) return const SizedBox.shrink();
        final label = switch (request.state) {
          'Pending' => 'Anulación pendiente de aprobación',
          'Approved' => 'Anulación aprobada',
          'Applied' => 'Anulación aplicada',
          'Rejected' => 'Anulación rechazada',
          _ => 'Solicitud de anulación',
        };
        return TextButton.icon(
          icon: const Icon(Icons.assignment_outlined),
          label: Text(
            [
              label,
              if (request.rejectionReason case final reason?) reason,
            ].join('\n'),
          ),
          onPressed: () async {
            await context.push('/permissions');
            if (!context.mounted) return;
            ref.invalidate(cancellationRequestsProvider);
            onReturn();
          },
        );
      },
    );
  }
}
