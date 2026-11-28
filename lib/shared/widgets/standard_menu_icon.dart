import 'package:flutter/material.dart';

class StandardMenuIcon extends StatelessWidget {
  const StandardMenuIcon({
    required this.icon,
    required this.detail,
    this.selected = false,
    this.foregroundColor,
    super.key,
  });

  final IconData icon;
  final IconData detail;
  final bool selected;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 30,
      height: 26,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(selected),
              tween: Tween(begin: selected ? .92 : 1, end: 1),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Icon(icon, size: 24, color: foregroundColor),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? colors.primary : colors.surfaceContainerHigh,
                border: Border.all(
                  color: selected ? colors.primary : colors.surface,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  detail,
                  size: 9,
                  color: selected ? colors.onPrimary : colors.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
