import 'package:pirry_ledger_standard/shared/widgets/standard_brand.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';
import 'package:pirry_ledger_core/ui/pirry_theme.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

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
    return Scaffold(
      appBar: AppBar(title: const StandardBrand()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Perfil', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: pirryYellow,
                foregroundColor: pirryBlack,
                child: Icon(Icons.person_rounded),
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
                      : () => context.push('/change-password'),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: const Text('Mis solicitudes'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _closingSession
                      ? null
                      : () => context.push('/permissions'),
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
