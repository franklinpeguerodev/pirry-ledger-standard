import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';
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
      if (mounted &&
          widget.isModal &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _closingSession = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final theme = Theme.of(context);
    final role = auth.role == 'Standard' ? 'Estándar' : auth.role;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StandardMetric(
          icon: Icons.person_outline_rounded,
          label: role ?? 'Cuenta',
          value: auth.name ?? 'Mi cuenta',
          detail: auth.email == null ? null : SelectableText(auth.email!),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.lock_outline_rounded),
                title: const Text('Cambiar contraseña'),
                trailing: const Icon(Icons.chevron_right),
                enabled: !_closingSession,
                onTap: () {
                  if (widget.isModal) Navigator.pop(context);
                  ChangePasswordScreen.show(context);
                },
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.assignment_outlined),
                title: const Text('Mis solicitudes'),
                trailing: const Icon(Icons.chevron_right),
                enabled: !_closingSession,
                onTap: () {
                  if (widget.isModal) Navigator.pop(context);
                  PermissionsScreen.show(context);
                },
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: Text(
                  _closingSession ? 'Cerrando sesión…' : 'Cerrar sesión',
                ),
                textColor: theme.colorScheme.error,
                iconColor: theme.colorScheme.error,
                enabled: !_closingSession,
                onTap: _logout,
              ),
            ],
          ),
        ),
      ],
    );

    if (widget.isModal) {
      return AlertDialog(
        title: const Text('Mi cuenta'),
        scrollable: true,
        content: SizedBox(width: 420, child: content),
        actions: [
          TextButton(
            onPressed: _closingSession ? null : () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Mi cuenta')),
      body: StandardContent(
        maxWidth: 520,
        child: ListView(padding: const EdgeInsets.all(20), children: [content]),
      ),
    );
  }
}
