import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_standard/shared/widgets/refreshable_content.dart';

void main() {
  for (final size in [const Size(800, 1280), const Size(1280, 800)]) {
    for (final empty in [true, false]) {
      testWidgets(
        'Deslizar consulta y espera al servidor en $size con lista vacía $empty',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final response = Completer<void>();
          var requests = 0;
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: RefreshableContent(
                  onRefresh: () {
                    requests++;
                    return response.future;
                  },
                  child: empty
                      ? const Center(child: Text('Sin datos'))
                      : ListView(
                          children: const [ListTile(title: Text('Factura'))],
                        ),
                ),
              ),
            ),
          );
          await tester.drag(
            find.text(empty ? 'Sin datos' : 'Factura'),
            Offset(0, size.height),
          );
          await tester.pump(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 1));
          expect(requests, 1);
          expect(find.byType(RefreshProgressIndicator), findsOneWidget);
          response.complete();
          await tester.pumpAndSettle();
          expect(find.byType(RefreshProgressIndicator), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
