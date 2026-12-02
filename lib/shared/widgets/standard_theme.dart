import 'package:flutter/material.dart';
import 'package:pirry_ledger_core/ui/pirry_theme.dart' show pirryTheme;

const standardRed = Color(0xFFC32132);
const standardInk = Color(0xFF0D0D0F);
const standardSuccessContainer = Color(0xFF163627);
const standardOnSuccessContainer = Color(0xFF81E7AC);

ThemeData standardTheme() {
  final shared = pirryTheme();
  const colors = ColorScheme.dark(
    primary: Color(0xFFFF929A),
    onPrimary: Color(0xFF380006),
    primaryContainer: Color(0xFF421A20),
    onPrimaryContainer: Color(0xFFFFDADD),
    secondaryContainer: Color(0xFF2A2A30),
    onSecondaryContainer: Color(0xFFF2F2F4),
    surface: standardInk,
    surfaceContainerLow: Color(0xFF17171A),
    surfaceContainer: Color(0xFF1F1F24),
    surfaceContainerHigh: Color(0xFF25252A),
    surfaceContainerHighest: Color(0xFF2A2A30),
    onSurface: Color(0xFFF2F2F4),
    onSurfaceVariant: Color(0xFFB6B6C0),
    outline: Color(0xFF888893),
    outlineVariant: Color(0xFF36363E),
    surfaceTint: Colors.transparent,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: colors);
  final typography = shared.textTheme.apply(
    bodyColor: colors.onSurface,
    displayColor: colors.onSurface,
  );

  return base.copyWith(
    textTheme: typography.copyWith(
      headlineSmall: typography.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      titleLarge: typography.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: typography.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF17171A),
      foregroundColor: Color(0xFFF2F2F4),
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 64,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: standardRed,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: 60,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      textColor: colors.onSurface,
      iconColor: colors.onSurfaceVariant,
    ),
    inputDecorationTheme: shared.inputDecorationTheme.copyWith(
      filled: true,
      fillColor: colors.surfaceContainer,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    floatingActionButtonTheme: shared.floatingActionButtonTheme.copyWith(
      backgroundColor: standardRed,
      foregroundColor: Colors.white,
    ),
  );
}
