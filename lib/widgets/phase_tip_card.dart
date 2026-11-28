import 'package:flutter/material.dart';

import '../domain/cycle_phase_segments.dart';
import '../domain/phase_tips.dart';
import '../utils/aura_localizations.dart';
import '../utils/colors.dart';
import 'aura_card.dart';

/// Consejo de bienestar del día para la fase actual, bajo el anillo de
/// Inicio. Mismo contenedor visual que el anillo (AuraCard); el texto es
/// de estilo de vida, no consejo médico.
class PhaseTipCard extends StatelessWidget {
  const PhaseTipCard({
    super.key,
    required this.type,
    required this.cycleDay,
  });

  final CyclePhaseSegmentType type;
  final int cycleDay;

  @override
  Widget build(BuildContext context) {
    final aura = context.aura;
    return AuraCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              tr('Consejo de bienestar', 'Wellness tip'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: aura.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            phaseTipFor(type, cycleDay).text,
            style: TextStyle(fontSize: 14, color: aura.textSecondary),
          ),
        ],
      ),
    );
  }
}
