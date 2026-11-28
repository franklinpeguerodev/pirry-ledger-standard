import 'package:flutter/material.dart';

import 'dart:ui' show ImageFilter;

import '../../features/auth/presentation/profile_screen.dart';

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
        onPressed: () => showDialog<void>(
          context: context,
          barrierColor: Theme.of(context).colorScheme.scrim
              .withValues(alpha: .30),
          builder: (context) => Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: .8, sigmaY: .8),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              const ProfileScreen(isModal: true),
            ],
          ),
        ),
      ),
      const SizedBox(width: 8),
    ],
  );
}
