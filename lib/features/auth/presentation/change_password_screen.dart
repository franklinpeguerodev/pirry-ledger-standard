import 'package:flutter/material.dart';
import 'package:pirry_ledger_standard/shared/widgets/standard_panels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pirry_ledger_core/features/auth/presentation/auth_controller.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({this.isModal = false, super.key});

  final bool isModal;

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const ChangePasswordScreen(isModal: true),
  );

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(authControllerProvider).isLoading ||
        !_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _error = null);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .changePassword(_currentController.text, _newController.text);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Contraseña actualizada.')));
      Navigator.of(context).pop();
    } else {
      final err = ref.read(authControllerProvider).error;
      setState(() => _error = err ?? 'No se pudo actualizar la contraseña.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    const title = Text('Cambiar contraseña');
    final form = Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextFormField(
            enabled: !auth.isLoading,
            controller: _currentController,
            decoration: const InputDecoration(
              labelText: 'Contraseña actual',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            obscureText: true,
            validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            enabled: !auth.isLoading,
            controller: _newController,
            decoration: const InputDecoration(
              labelText: 'Nueva contraseña',
              prefixIcon: Icon(Icons.lock_reset),
            ),
            obscureText: true,
            validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            enabled: !auth.isLoading,
            controller: _confirmController,
            decoration: const InputDecoration(
              labelText: 'Confirmar nueva contraseña',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            obscureText: true,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Requerido';
              if (v != _newController.text) {
                return 'Las contraseñas no coinciden.';
              }
              return null;
            },
          ),
        ],
      ),
    );
    final submit = FilledButton(
      onPressed: auth.isLoading ? null : _submit,
      child: auth.isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Actualizar'),
    );
    if (widget.isModal) {
      return PopScope(
        canPop: !auth.isLoading,
        child: AlertDialog(
          title: title,
          scrollable: true,
          content: SizedBox(width: 400, child: form),
          actions: [
            TextButton(
              onPressed: auth.isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
            submit,
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: title),
      body: StandardContent(
        maxWidth: 520,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [form, const SizedBox(height: 24), submit],
        ),
      ),
    );
  }
}
