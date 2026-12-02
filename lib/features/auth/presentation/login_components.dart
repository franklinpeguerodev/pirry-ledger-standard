import 'package:flutter/material.dart';

import '../../../shared/widgets/standard_theme.dart';

const loginBackgroundDecoration = BoxDecoration(
  gradient: RadialGradient(
    center: Alignment(0, -.65),
    radius: 1.15,
    colors: [Color(0xFF39161D), Color(0xFF0D0D0F)],
  ),
);

class LoginBrand extends StatelessWidget {
  const LoginBrand({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFD3414F), standardRed],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: .10)),
          boxShadow: [
            BoxShadow(
              color: standardRed.withValues(alpha: .07),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(
          Icons.lunch_dining_rounded,
          color: Colors.white,
          size: 32,
        ),
      ),
      const SizedBox(height: 16),
      Text(
        'Pirry Ledger',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.6),
      ),
    ],
  );
}

class LoginPanel extends StatelessWidget {
  const LoginPanel({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fieldShape = BorderRadius.circular(16);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .75)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .25),
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Theme(
        data: theme.copyWith(
          inputDecorationTheme: theme.inputDecorationTheme.copyWith(
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(borderRadius: fieldShape),
            enabledBorder: OutlineInputBorder(
              borderRadius: fieldShape,
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: fieldShape,
              borderSide: BorderSide(color: colors.primary, width: 1.5),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: standardRed,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(54),
              shape: const StadiumBorder(),
            ),
          ),
        ),
        child: Padding(padding: const EdgeInsets.all(24), child: child),
      ),
    );
  }
}
