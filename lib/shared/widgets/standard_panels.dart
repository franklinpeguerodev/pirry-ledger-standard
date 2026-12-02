import 'package:flutter/material.dart';

import 'standard_theme.dart';

class StandardContent extends StatelessWidget {
  const StandardContent({required this.child, this.maxWidth = 780, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

class StandardHeading extends StatelessWidget {
  const StandardHeading(this.title, {this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.headlineSmall),
          ),
          if (subtitle case final subtitle?)
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class StandardFeedback extends StatelessWidget {
  const StandardFeedback(this.icon, this.message, {super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              foregroundColor: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(icon, size: 26),
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class StandardMetric extends StatelessWidget {
  const StandardMetric({
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? detail;

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).textTheme;
    return Card(
      color: standardRed,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: typography.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: typography.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (detail case final detail?) ...[
                const SizedBox(height: 8),
                detail,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum StandardStatusTone { neutral, success, warning, danger }

class StandardStatus extends StatelessWidget {
  const StandardStatus(this.label, this.tone, {super.key});

  final String label;
  final StandardStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (tone) {
      StandardStatusTone.neutral => theme.colorScheme.onSurfaceVariant,
      StandardStatusTone.success => const Color(0xFF81E7AC),
      StandardStatusTone.warning => const Color(0xFFFFCB71),
      StandardStatusTone.danger => const Color(0xFFFF9B9F),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(color.withValues(alpha: .15), standardInk),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: color),
        ),
      ),
    );
  }
}
