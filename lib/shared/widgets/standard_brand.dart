import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'standard_theme.dart';
import '../../features/notifications/presentation/notifications_screen.dart';

class StandardBrand extends StatelessWidget {
  const StandardBrand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const CircleAvatar(
        backgroundColor: standardRed,
        foregroundColor: Colors.white,
        child: Icon(Icons.lunch_dining_rounded),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          'Pirry-Ledger',
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
    ],
  );
}

class ProfileAction extends StatelessWidget {
  const ProfileAction({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const NotificationAction(),
      IconButton(
        tooltip: 'Perfil',
        icon: const Icon(Icons.account_circle_outlined),
        onPressed: () => context.go('/profile'),
      ),
    ],
  );
}
