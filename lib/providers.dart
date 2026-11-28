import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/business_days/data/business_days_repository.dart';

import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';
import 'package:pirry_ledger_standard/features/billing/data/billing_repository.dart';

final billingRepositoryProvider = Provider<BillingRepository>((ref) {
  return BillingRepository(ref.read(apiClientProvider));
});
final invoiceHistoryRevisionProvider = StateProvider<int>((ref) => 0);

final businessDaysRepositoryProvider = Provider<BusinessDaysRepository>((ref) {
  return BusinessDaysRepository(ref.watch(apiClientProvider));
});
