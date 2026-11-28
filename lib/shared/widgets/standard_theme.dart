import 'package:flutter/material.dart';
import 'package:pirry_ledger_core/ui/pirry_theme.dart' show pirryTheme;

const standardRed = Color(0xFFB51F28);
const standardInk = Color(0xFF171719);
const standardSuccessContainer = Color(0xFF262629);
const standardOnSuccessContainer = Color(0xFFF5F5F6);

ThemeData standardTheme() {
  final shared = pirryTheme();
  final scheme =
      ColorScheme.fromSeed(
        seedColor: standardInk,
        brightness: Brightness.dark,
        dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
      ).copyWith(
        primary: const Color(0xFFFF858C),
        onPrimary: const Color(0xFF380006),
        primaryContainer: const Color(0xFF382025),
        onPrimaryContainer: const Color(0xFFFFDADD),
        secondaryContainer: const Color(0xFF29292D),
        onSecondaryContainer: const Color(0xFFF5F5F6),
        surface: const Color(0xFF0D0D0F),
        surfaceContainerLow: const Color(0xFF161618),
        surfaceContainer: const Color(0xFF1C1C1F),
        surfaceContainerHigh: const Color(0xFF242427),
        onSurface: const Color(0xFFF5F5F6),
        onSurfaceVariant: const Color(0xFFBDBDC5),
        outline: const Color(0xFF85858F),
        outlineVariant: const Color(0xFF38383F),
        surfaceTint: Colors.transparent,
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    textTheme: shared.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
  );
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 1,
      scrolledUnderElevation: 1,
      shadowColor: scheme.shadow.withValues(alpha: .14),
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: standardRed,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    listTileTheme: shared.listTileTheme.copyWith(
      tileColor: scheme.surfaceContainerLow,
      textColor: scheme.onSurface,
      iconColor: scheme.onSurfaceVariant,
    ),
    inputDecorationTheme: shared.inputDecorationTheme.copyWith(
      fillColor: scheme.surface,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outline),
      ),
    ),
    cardTheme: shared.cardTheme.copyWith(
      color: scheme.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    floatingActionButtonTheme: shared.floatingActionButtonTheme.copyWith(
      backgroundColor: standardRed,
      foregroundColor: Colors.white,
    ),
  );
}
