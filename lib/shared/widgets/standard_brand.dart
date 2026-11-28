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
      DecoratedBox(
        decoration: BoxDecoration(
          color: standardRed,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.lunch_dining_rounded, color: Colors.white),
        ),
      ),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          'Pirry Ledger',
          maxLines: 1,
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
        tooltip: 'Mi cuenta',
        icon: const Icon(Icons.account_circle_outlined),
        onPressed: () => context.push('/profile'),
      ),
      const SizedBox(width: 8),
    ],
  );
}
