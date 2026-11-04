import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pirry_ledger_core/config/env.dart';
import 'package:pirry_ledger_core/core/storage/secure_token_storage.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';
import 'package:pirry_ledger_standard/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Env.validate();
  final container = ProviderContainer(
    overrides: [
      secureTokenStorageProvider.overrideWithValue(
        SecureTokenStorage(storageKey: 'pirry_ledger_standard_token'),
      ),
    ],
  );
  container.read(authControllerProvider.notifier).init();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const PirryLedgerStandardApp(),
    ),
  );
}