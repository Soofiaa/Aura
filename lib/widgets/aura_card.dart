import 'package:flutter/material.dart';

import '../utils/colors.dart';

/// Tarjeta consistente de Aura (Fase 3 de 1.4.0): fondo [aura.card],
/// esquinas redondeadas de 20, sombra suave y padding configurable.
class AuraCard extends StatelessWidget {
  const AuraCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 20.0,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final aura = context.aura;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: aura.card,
        borderRadius: BorderRadius.circular(borderRadius),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
