import 'package:pirry_ledger_standard/shared/widgets/standard_brand.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';

import '../../billing/presentation/permissions_screen.dart';
import 'change_password_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({this.isModal = false, super.key});
  final bool isModal;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _closingSession = false;

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('Si tienes un borrador de factura, se descartará.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _closingSession = true);
    try {
      await ref.read(authControllerProvider.notifier).logout();
    } finally {
      if (mounted) setState(() => _closingSession = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final theme = Theme.of(context);
    if (widget.isModal) {
      return AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: theme.colorScheme.shadow.withValues(alpha: .30),
        title: const Text('Mi cuenta'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (label, value) in [
              ('Nombre', auth.name),
              ('Correo electrónico', auth.email),
              ('Rol', auth.role == 'Standard' ? 'Estándar' : auth.role),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: theme.textTheme.labelMedium),
                        const SizedBox(height: 4),
                        SelectableText(value ?? 'Sin información'),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _closingSession
                ? null
                : () {
                    Navigator.pop(context);
                    ChangePasswordScreen.show(context);
                  },
            child: const Text('Cambiar contraseña'),
          ),
          TextButton(
            onPressed: _closingSession
                ? null
                : () {
                    Navigator.pop(context);
                    PermissionsScreen.show(context);
                  },
            child: const Text('Mis solicitudes'),
          ),
          TextButton(
            onPressed: _closingSession ? null : _logout,
            child: Text(_closingSession ? 'Cerrando sesión…' : 'Cerrar sesión'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: const StandardBrand()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Perfil', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.secondaryContainer,
                foregroundColor: theme.colorScheme.onSecondaryContainer,
                child: const Icon(Icons.person_rounded),
              ),
              title: Text(auth.name ?? 'Mi cuenta'),
              subtitle: auth.email == null ? null : Text(auth.email!),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Cambiar contraseña'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _closingSession
                      ? null
                      : () => ChangePasswordScreen.show(context),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: const Text('Mis solicitudes'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _closingSession
                      ? null
                      : () => PermissionsScreen.show(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _closingSession ? null : _logout,
            icon: const Icon(Icons.logout_rounded),
            label: Text(_closingSession ? 'Cerrando sesión…' : 'Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}
