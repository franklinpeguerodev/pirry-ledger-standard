import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_core/core/http/api_client.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';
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

  @override
  Future<void> logout() async => state = const AuthState();
}

class Client extends Fake implements ApiClient {
  int dayReads = 0;
  int requestReads = 0;
  String currentPassword = 'PruebaActual1';

  @override
  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    expect(path, '/api/auth/change-password');
    if (body!['currentPassword'] != currentPassword) {
      throw ApiException('La contraseña actual es incorrecta.');
    }
    currentPassword = body['newPassword'] as String;
  }

  @override
  Future<dynamic> get(String path) async {
    if (path == '/api/permissions/requests/mine') {
      requestReads++;
      return [
        {
          'id': 'solicitud',
          'requesterId': 'cajero',
          'requestedPermission': 'CancelInvoice:123',
          'state': 'Rejected',
          'rejectionReason': 'La factura ya se entregó.',
          'createdAtUtc': '2026-11-28T12:00:00Z',
        },
        {
          'id': 'solicitud-histórica',
          'requesterId': 'cajero',
          'requestedPermission': 'ViewSalesSummary',
          'state': 'Applied',
          'createdAtUtc': '2026-11-27T12:00:00Z',
        },
      ];
    }
    if (path == '/api/billing/products') {
      return [
        {
          'id': 'producto',
          'name': 'Hamburguesa',
          'price': 125,
          'isActive': true,
        },
      ];
    }
    if (path.endsWith('/business-days/current')) {
      dayReads++;
      return null;
    }
    return [];
  }
}

void main() {
  testWidgets(
    'Consulta solicitudes y cambia contraseña sin abandonar el borrador',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1280));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final client = Client();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(client),
            authControllerProvider.overrideWith(SignedInController.new),
          ],
          child: const PirryLedgerStandardApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Agregar Hamburguesa'));
      await tester.pumpAndSettle();
      final draft = find.textContaining('Emitir factura ·');
      final draftLabel = tester.widget<Text>(draft).data!;
      await tester.tap(find.byTooltip('Mi cuenta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mis solicitudes'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Solicitar acceso al resumen'), findsNothing);
      expect(find.text('Ver resumen de ejemplo'), findsNothing);
      expect(find.text('Resumen de ventas (retirado)'), findsOneWidget);
      expect(find.textContaining('Rechazada'), findsOneWidget);
      expect(find.textContaining('La factura ya se entregó.'), findsOneWidget);
      final reads = client.requestReads;
      await tester.drag(
        find.text('Anulación de factura'),
        const Offset(0, 250),
      );
      await tester.pumpAndSettle();
      expect(client.requestReads, greaterThan(reads));
      await tester.tap(find.text('Cerrar'));
      await tester.pumpAndSettle();
      expect(find.text(draftLabel), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(1280, 800));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Mi cuenta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cambiar contraseña'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      const newPassword = 'PruebaNueva2';
      await tester.enterText(fields.at(0), 'PruebaErrada1');
      await tester.enterText(fields.at(1), newPassword);
      await tester.enterText(fields.at(2), newPassword);
      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();
      expect(find.text('La contraseña actual es incorrecta.'), findsOneWidget);
      expect(client.currentPassword, 'PruebaActual1');
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.enterText(fields.first, client.currentPassword);
      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();
      expect(client.currentPassword, newPassword);
      expect(find.text('Contraseña actualizada.'), findsOneWidget);
      expect(find.text(draftLabel), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'La barra deja cuenta y avisos y permite navegar entre deudas y jornada',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1280));
      addTearDown(() => tester.binding.setSurfaceSize(null));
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
      expect(find.text('Facturas'), findsOneWidget);
      expect(find.text('Historial'), findsNothing);
      expect(
        tester
            .widget<MaterialApp>(find.byType(MaterialApp))
            .debugShowCheckedModeBanner,
        isFalse,
      );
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
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Estándar'), findsOneWidget);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(
        find.text('Si tienes un borrador de factura, se descartará.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Volver'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerrar'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/debts');
      await tester.tap(find.byTooltip('Mis avisos'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, '/debts');
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      await tester.tap(find.text('Facturas'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/invoices');
      await tester.tap(find.text('Facturar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Agregar Hamburguesa'));
      await tester.pumpAndSettle();
      expect(find.text('Pedido actual'), findsOneWidget);
      expect(find.text('1 × RD\$ 125.00'), findsOneWidget);
      final draftLabel = tester
          .widget<Text>(find.textContaining('Emitir factura ·'))
          .data;
      for (final tooltip in ['Mi cuenta', 'Mis avisos']) {
        await tester.tap(find.byTooltip(tooltip));
        await tester.pumpAndSettle();
        await tester.tap(
          tooltip == 'Mi cuenta'
              ? find.text('Cerrar')
              : find.byTooltip('Cerrar'),
        );
        await tester.pumpAndSettle();
        expect(find.text(draftLabel!), findsOneWidget);
      }
      await tester.binding.setSurfaceSize(const Size(800, 1280));
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .animationDuration,
        Duration.zero,
      );
      expect(find.text(draftLabel!), findsOneWidget);
      expect(find.text('Pedido actual'), findsNothing);
      await tester.tap(find.byTooltip('Mi cuenta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.text('Cerrar sesión'),
        ),
      );
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/login');
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Entrar a caja'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
