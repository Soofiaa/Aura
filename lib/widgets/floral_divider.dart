import 'package:flutter/material.dart';

import '../utils/colors.dart';

/// Separador floral de Inicio: línea fina, flor, línea fina. Decorativo.
class FloralDivider extends StatelessWidget {
  const FloralDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
        child: Divider(height: 1, thickness: 1, color: context.aura.chipBorder));
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          line,
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.local_florist,
                size: 18, color: AppColors.accentStrong),
          ),
          line,
        ]),
      ),
    );
  }
}
