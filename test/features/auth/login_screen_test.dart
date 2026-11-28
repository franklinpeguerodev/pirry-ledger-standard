import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pirry_ledger_standard/features/auth/presentation/login_screen.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_theme.dart';

void main() {
  testWidgets('El acceso permite mostrar la contraseña y abrir la ayuda', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: standardTheme(), home: const LoginScreen()),
      ),
    );
    expect(find.text('Entrar a caja'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).last).obscureText,
      isFalse,
    );
    await tester.tap(find.text('¿No puedes entrar?'));
    await tester.pumpAndSettle();
    expect(find.text('Olvidé mi contraseña'), findsOneWidget);
    expect(find.text('No recibí la activación'), findsOneWidget);
    expect(find.text('Ya tengo un código'), findsOneWidget);
  });

  testWidgets('El teclado permite desplazar el acceso sin desbordamientos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: standardTheme(), home: const LoginScreen()),
      ),
    );
    await tester.ensureVisible(find.text('Entrar a caja'));
    await tester.tap(find.text('Entrar a caja'));
    await tester.pump();
    expect(find.text('Introduce tu correo.'), findsOneWidget);
    expect(find.text('Introduce tu contraseña.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
