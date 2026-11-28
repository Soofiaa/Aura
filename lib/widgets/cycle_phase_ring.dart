import 'dart:math';

import 'package:flutter/material.dart';

import '../domain/cycle_phase_segments.dart';
import '../utils/aura_localizations.dart';
import '../utils/colors.dart';
import 'aura_card.dart';

/// Anillo de fases del ciclo para Inicio. El anillo es solo visual: la
/// leyenda de abajo es su alternativa en texto (y la que lee TalkBack).
/// Los colores de fase se leen del tema (Fase 3 de 1.4.0).
class CyclePhaseRing extends StatelessWidget {
  final List<CyclePhaseSegment> segments;
  final int currentDayOfCycle;

  const CyclePhaseRing({
    super.key,
    required this.segments,
    required this.currentDayOfCycle,
  });

  @override
  Widget build(BuildContext context) {
    final aura = context.aura;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final current = segments.where((s) => s.isCurrent).firstOrNull;
    return AuraCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: 180,
              width: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(180, 180),
                    painter: _RingPainter(
                      segments: segments,
                      aura: aura,
                      dark: dark,
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tr('Día $currentDayOfCycle',
                                'Day $currentDayOfCycle'),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: aura.textPrimary,
                            ),
                          ),
                          if (current != null)
                            Text(
                              _label(current.type),
                              style: TextStyle(
                                  fontSize: 16, color: aura.textSecondary),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final s in segments) _legendItem(context, s),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(BuildContext context, CyclePhaseSegment s) {
    final aura = context.aura;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
              color: _color(aura, s.type), shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '${_label(s.type)} · ${tr('días', 'days')} '
            '${s.startDay} ${tr('a', 'to')} ${s.endDay}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: s.isCurrent ? FontWeight.bold : FontWeight.normal,
              color: s.isCurrent ? aura.textPrimary : aura.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

String _label(CyclePhaseSegmentType t) => switch (t) {
      CyclePhaseSegmentType.menstrual => tr('Menstruación', 'Menstruation'),
      CyclePhaseSegmentType.folicular => tr('Folicular', 'Follicular'),
      CyclePhaseSegmentType.ovulatoria => tr('Ovulación', 'Ovulation'),
      CyclePhaseSegmentType.lutea => tr('Lútea', 'Luteal'),
      CyclePhaseSegmentType.anticonceptivo =>
        tr('Anticonceptivo', 'Contraceptive'),
    };

/// Colores de fase leídos del tema: misma paleta en ambos temas, con el
/// ajuste de claridad del oscuro para que no se hunda en la tarjeta.
Color _color(AuraColors aura, CyclePhaseSegmentType t) => switch (t) {
      CyclePhaseSegmentType.menstrual => aura.phaseMenstrual,
      CyclePhaseSegmentType.folicular => aura.phaseFolicular,
      CyclePhaseSegmentType.ovulatoria => aura.phaseOvulatoria,
      CyclePhaseSegmentType.lutea => aura.phaseLutea,
      CyclePhaseSegmentType.anticonceptivo => aura.phaseAnticonceptivo,
    };

class _RingPainter extends CustomPainter {
  final List<CyclePhaseSegment> segments;
  final AuraColors aura;
  final bool dark;

  _RingPainter({required this.segments, required this.aura, required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 24.0;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - stroke / 2,
    );
    final total = segments.fold<int>(0, (n, s) => n + s.length);
    var angle = -pi / 2;
    for (final s in segments) {
      final sweep = s.length / total * 2 * pi;
      // Actual y pasado a opacidad completa; futuro atenuado (estimacion).
      final color = _color(aura, s.type).withValues(
        alpha: s.isFuture ? (dark ? 0.35 : 0.45) : 1,
      );
      canvas.drawArc(
        rect,
        angle,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = color,
      );
      angle += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.aura != aura || old.dark != dark || old.segments != segments;
}
