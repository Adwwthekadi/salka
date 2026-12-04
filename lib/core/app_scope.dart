import 'package:flutter/material.dart';

import '../state/app_state.dart';

/// Simple InheritedWidget + listener wrapper to expose [AppState] down the tree.
class AppScope extends InheritedWidget {
  final AppState app;
  const AppScope({super.key, required this.app, required super.child});

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.app;

  @override
  bool updateShouldNotify(AppScope old) => app != old.app;
}

/// Rebuilds [builder] whenever AppState notifies listeners.
class AppBuilder extends StatefulWidget {
  final Widget Function(BuildContext) builder;
  const AppBuilder({super.key, required this.builder});

  @override
  State<AppBuilder> createState() => _AppBuilderState();
}

class _AppBuilderState extends State<AppBuilder> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppScope.of(context);
    app.removeListener(_reb);
    app.addListener(_reb);
  }

  void _reb() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppScope.maybeOf(context)?.removeListener(_reb);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Builder(builder: widget.builder);
}
