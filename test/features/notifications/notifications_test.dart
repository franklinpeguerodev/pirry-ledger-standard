import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_core/core/http/api_client.dart';
import 'package:pirry_ledger_core/core/http/api_exception.dart';
import 'package:pirry_ledger_standard/features/notifications/data/notifications_repository.dart';
import 'package:pirry_ledger_standard/features/notifications/notification_providers.dart';
import 'package:pirry_ledger_standard/features/notifications/presentation/notifications_screen.dart';

class Client extends Fake implements ApiClient {
  final paths = <String>[];
  bool read = false;
  bool reject = false;
  @override
  Future<dynamic> get(String path) async {
    paths.add(path);
    return [
      {
        'id': 'aviso',
        'subject': 'Permiso resuelto',
        'body': 'Tu solicitud fue aprobada.',
        'createdAtUtc': '2026-11-27T20:00:00Z',
        'readAtUtc': read ? '2026-11-27T21:00:00Z' : null,
      },
    ];
  }

  @override
  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    paths.add(path);
    if (reject) throw ApiException('No se pudo guardar la lectura.');
    read = true;
    return path.endsWith('read-all') ? {'marked': 1} : null;
  }
}

Widget app(Client client) {
  final repository = NotificationsRepository(client);
  return ProviderScope(
    overrides: [
      notificationsRepositoryProvider.overrideWithValue(repository),
      inboxProvider.overrideWith((ref) => repository.inbox()),
    ],
    child: const MaterialApp(home: NotificationsScreen()),
  );
}

void main() {
  test('La lectura colectiva usa el contrato de la bandeja propia', () async {
    final client = Client();
    expect(await NotificationsRepository(client).markAllRead(), 1);
    expect(client.paths, ['/api/notifications/read-all']);
  });

  testWidgets(
    'Abrir conserva sin leer y marcar actualiza el estado confirmado',
    (tester) async {
      final client = Client();
      await tester.pumpWidget(app(client));
      await tester.pumpAndSettle();
      expect(client.paths, ['/api/notifications']);
      expect(find.text('Sin leer'), findsOneWidget);
      await tester.tap(find.text('Marcar como leído'));
      await tester.pumpAndSettle();
      expect(client.paths, [
        '/api/notifications',
        '/api/notifications/aviso/read',
        '/api/notifications',
      ]);
      expect(find.text('Leído'), findsOneWidget);
      expect(find.text('Sin leer'), findsNothing);
    },
  );

  testWidgets('Un fallo al marcar conserva el aviso sin leer', (tester) async {
    final client = Client()..reject = true;
    await tester.pumpWidget(app(client));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marcar como leído'));
    await tester.pumpAndSettle();
    expect(find.text('No se pudo guardar la lectura.'), findsOneWidget);
    expect(find.text('Sin leer'), findsOneWidget);
    expect(client.read, isFalse);
  });
}
