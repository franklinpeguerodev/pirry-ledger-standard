import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_core/core/http/api_client.dart';
import 'package:pirry_ledger_core/core/storage/secure_token_storage.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';
import 'package:pirry_ledger_standard/app.dart';
import 'package:pirry_ledger_standard/providers.dart';

class SignedInController extends AuthController {
  SignedInController(Ref ref) : super(SecureTokenStorage(), ref) {
    state = const AuthState(
      role: 'Standard',
      name: 'Cajero',
      branchId: 'sucursal',
    );
  }
}

class Client extends Fake implements ApiClient {
  int dayReads = 0;
  @override
  Future<dynamic> get(String path) async {
    if (path.endsWith('/business-days/current')) {
      dayReads++;
      return null;
    }
    return [];
  }
}

void main() {
  testWidgets(
    'La barra deja cuenta y avisos y permite navegar entre deudas y jornada',
    (tester) async {
      final client = Client();
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(client),
          authControllerProvider.overrideWith((ref) => SignedInController(ref)),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(routerProvider);
      router.go('/debts');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const PirryLedgerStandardApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Mis avisos'), findsOneWidget);
      expect(find.byTooltip('Mi cuenta'), findsOneWidget);
      expect(find.byTooltip('Deudas de mi sucursal'), findsNothing);
      expect(find.byTooltip('Jornada de mi sucursal'), findsNothing);
      await tester.tap(find.text('Jornada'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/business-day');
      expect(find.text('Jornada de mi sucursal'), findsOneWidget);
      final reads = client.dayReads;
      container.read(invoiceHistoryRevisionProvider.notifier).state++;
      await tester.pumpAndSettle();
      expect(client.dayReads, greaterThan(reads));
      await tester.tap(find.text('Deudas'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/debts');
      await tester.drag(
        find.text('Sin deudas en esta lista.'),
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Mi cuenta'));
      await tester.pumpAndSettle();
      expect(find.text('Cambiar contraseña'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/debts');
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
