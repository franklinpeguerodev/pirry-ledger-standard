import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';

import 'data/notifications_repository.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  return NotificationsRepository(ref.watch(apiClientProvider));
});

final inboxProvider = FutureProvider.autoDispose<List<InboxNotification>>((
  ref,
) {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isAuthenticated) return [];
  return ref.watch(notificationsRepositoryProvider).inbox();
});
