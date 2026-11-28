import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';

import 'data/debts_repository.dart';

final debtsRepositoryProvider = Provider<DebtsRepository>((ref) {
  return DebtsRepository(ref.watch(apiClientProvider));
});
