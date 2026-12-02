import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:math' as math;

import 'package:pirry_ledger_core/core/http/api_exception.dart';

import '../notification_providers.dart';

Future<void> showNotificationsModal(
  BuildContext context,
) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Colors.black.withValues(alpha: .55),
  transitionDuration: MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 180),
  pageBuilder: (context, animation, secondaryAnimation) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: Theme.of(context).colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: SizedBox(
          width: 440,
          height: math.min(440, constraints.maxHeight * .60),
          child: const NotificationsScreen(isModal: true),
        ),
      ),
    ),
  ),
  transitionBuilder: (context, animation, secondaryAnimation, child) {
    final curve = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curve,
      child: ScaleTransition(
        scale: Tween<double>(begin: .96, end: 1).animate(curve),
        child: child,
      ),
    );
  },
);

class NotificationAction extends ConsumerWidget {
  const NotificationAction({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count =
        ref
            .watch(inboxProvider)
            .asData
            ?.value
            .where((notice) => !notice.isRead)
            .length ??
        0;
    return IconButton(
      tooltip: 'Mis avisos',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () async {
        ref.invalidate(inboxProvider);
        await showNotificationsModal(context);
      },
    );
  }
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({this.isModal = false, super.key});
  final bool isModal;
  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _saving = false;
  String? _error;

  Future<void> _read(String? id) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repository = ref.read(notificationsRepositoryProvider);
      if (id == null) {
        await repository.markAllRead();
      } else {
        await repository.markRead(id);
      }
      ref.invalidate(inboxProvider);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : 'No se pudo marcar el aviso. Intenta de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inbox = ref.watch(inboxProvider);
    final unread =
        inbox.asData?.value.where((notice) => !notice.isRead).length ?? 0;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.isModal,
        title: const Text('Mis avisos'),
        actions: [
          if (widget.isModal)
            IconButton(
              tooltip: 'Cerrar',
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(context),
            ),
        ],
      ),
      body: RefreshableContent(
        onRefresh: () async {
          if (!_saving) {
            ref.invalidate(inboxProvider);
            await ref.read(inboxProvider.future);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        unread == 1
                            ? '1 aviso sin leer'
                            : '$unread avisos sin leer',
                      ),
                      TextButton.icon(
                        onPressed: unread == 0 || _saving
                            ? null
                            : () => _read(null),
                        icon: const Icon(Icons.done_all),
                        label: Text(
                          _saving ? 'Guardando…' : 'Marcar todos como leídos',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Semantics(liveRegion: true, child: Text(_error!)),
              ),
            Expanded(
              child: inbox.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Text(
                    error is ApiException ? error.message : 'No se pudieron cargar los avisos. Desliza hacia abajo para consultar de nuevo.',
                  ),
                ),
                data: (notices) {
                  if (notices.isEmpty) {
                    return const StandardFeedback(
                      Icons.notifications_none_outlined,
                      'Sin avisos.',
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: notices.length,
                    itemBuilder: (context, index) {
                      final notice = notices[index];
                      final date = notice.createdAtUtc.toUtc().subtract(
                        const Duration(hours: 4),
                      );
                      return Card(
                        color: notice.isRead
                            ? null
                            : theme.colorScheme.surfaceContainerHigh,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notice.subject,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              StandardStatus(
                                notice.isRead ? 'Leído' : 'Sin leer',
                                notice.isRead
                                    ? StandardStatusTone.neutral
                                    : StandardStatusTone.warning,
                              ),
                              const SizedBox(height: 8),
                              Text(notice.body),
                              Text('${date.toString().substring(0, 16)} (RD)'),
                              if (!notice.isRead)
                                TextButton(
                                  onPressed: _saving
                                      ? null
                                      : () => _read(notice.id),
                                  child: const Text('Marcar como leído'),
                                ),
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
      ),
    );
  }
}
