import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class GradientCard extends StatelessWidget {
  const GradientCard({required this.child, this.gradient, super.key});

  final Widget child;
  final LinearGradient? gradient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradient ?? AppTheme.cardGradient(theme.brightness),
        ),
        child: child,
      ),
    );
  }
}
