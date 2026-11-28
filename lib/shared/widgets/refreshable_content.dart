import 'package:flutter/material.dart';

class RefreshableContent extends StatelessWidget {
  const RefreshableContent({
    required this.onRefresh,
    required this.child,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async {
      try {
        await onRefresh();
      } catch (_) {
        // La pantalla conserva y presenta el error de su consulta.
      }
    },
    notificationPredicate: (notification) =>
        notification.metrics.axis == Axis.vertical,
    child: ScrollConfiguration(
      behavior: const _RefreshScrollBehavior(),
      child: CustomScrollView(
        slivers: [SliverFillRemaining(hasScrollBody: true, child: child)],
      ),
    ),
  );
}

class _RefreshScrollBehavior extends MaterialScrollBehavior {
  const _RefreshScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics());
}
