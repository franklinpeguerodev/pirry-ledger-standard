import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pirry_ledger_core/ui/pirry_theme.dart';

class StandardBrand extends StatelessWidget {
  const StandardBrand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const CircleAvatar(
        backgroundColor: pirryYellow,
        foregroundColor: pirryBlack,
        child: Icon(Icons.lunch_dining_rounded),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          'Pirry-Ledger',
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: pirryRed),
        ),
      ),
    ],
  );
}

class ProfileAction extends StatelessWidget {
  const ProfileAction({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Perfil',
    icon: const Icon(Icons.account_circle_outlined),
    onPressed: () => context.go('/profile'),
  );
}
