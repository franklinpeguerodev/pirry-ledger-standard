import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'standard_brand.dart';
import 'standard_menu_icon.dart';

class StandardShell extends StatelessWidget {
  const StandardShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const destinations = [
    (
      label: 'Facturar',
      icon: Icons.point_of_sale_outlined,
      selected: Icons.point_of_sale_rounded,
      detail: Icons.lunch_dining_rounded,
    ),
    (
      label: 'Facturas',
      icon: Icons.description_outlined,
      selected: Icons.description_rounded,
      detail: Icons.payments_rounded,
    ),
    (
      label: 'Deudas',
      icon: Icons.account_balance_wallet_outlined,
      selected: Icons.account_balance_wallet_rounded,
      detail: Icons.payments_rounded,
    ),
    (
      label: 'Jornada',
      icon: Icons.event_outlined,
      selected: Icons.event_rounded,
      detail: Icons.lock_clock_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 840;
      final colors = Theme.of(context).colorScheme;
      return Scaffold(
        appBar: AppBar(
          title: const StandardBrand(),
          actions: const [ProfileAction()],
        ),
        body: SafeArea(
          top: false,
          bottom: wide,
          child: Row(
            children: [
              if (wide) ...[
                NavigationRail(
                  extended: true,
                  minExtendedWidth: 152,
                  backgroundColor: colors.surfaceContainerLow,
                  indicatorColor: colors.primaryContainer,
                  indicatorShape: const StadiumBorder(),
                  groupAlignment: -.85,
                  selectedLabelTextStyle: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                  selectedIndex: shell.currentIndex,
                  onDestinationSelected: shell.goBranch,
                  destinations: [
                    for (final item in destinations)
                      NavigationRailDestination(
                        icon: StandardMenuIcon(
                          icon: item.icon,
                          detail: item.detail,
                        ),
                        selectedIcon: StandardMenuIcon(
                          icon: item.selected,
                          detail: item.detail,
                          selected: true,
                        ),
                        label: Text(item.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
              ],
              Expanded(child: shell),
            ],
          ),
        ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                backgroundColor: colors.surfaceContainerLow,
                height: 68,
                surfaceTintColor: Colors.transparent,
                indicatorColor: colors.primaryContainer,
                labelTextStyle: WidgetStatePropertyAll(
                  TextStyle(color: colors.onSurface, fontSize: 12),
                ),
                selectedIndex: shell.currentIndex,
                onDestinationSelected: shell.goBranch,
                animationDuration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                labelBehavior:
                    NavigationDestinationLabelBehavior.onlyShowSelected,
                destinations: [
                  for (final item in destinations)
                    NavigationDestination(
                      icon: StandardMenuIcon(
                        icon: item.icon,
                        detail: item.detail,
                        foregroundColor: colors.onSurface,
                      ),
                      selectedIcon: StandardMenuIcon(
                        icon: item.selected,
                        detail: item.detail,
                        selected: true,
                        foregroundColor: colors.onSurface,
                      ),
                      label: item.label,
                    ),
                ],
              ),
      );
    },
  );
}
