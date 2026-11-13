import 'package:pirry_ledger_standard/shared/widgets/standard_brand.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StandardHome extends StatelessWidget {
  const StandardHome({super.key});

  static const _destinations = [
    (label: 'Productos', icon: Icons.inventory_2_outlined, path: '/products'),
    (label: 'Facturas', icon: Icons.receipt_long_outlined, path: '/invoices'),
    (
      label: 'Emitir factura',
      icon: Icons.add_circle_outline,
      path: '/issue-invoice',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const StandardBrand()),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Facturación', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            for (final item in _destinations)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colors.secondaryContainer,
                      foregroundColor: colors.onSecondaryContainer,
                      child: Icon(item.icon),
                    ),
                    title: Text(item.label, style: theme.textTheme.titleMedium),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(item.path),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
