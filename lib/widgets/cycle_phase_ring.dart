import 'dart:math';

import 'package:flutter/material.dart';

import '../domain/cycle_phase_segments.dart';
import '../utils/aura_localizations.dart';
import '../utils/colors.dart';

/// Anillo de fases del ciclo para Inicio. El anillo es solo visual: la
/// leyenda de abajo es su alternativa en texto (y la que lee TalkBack).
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: aura.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
                    painter: _RingPainter(segments: segments, dark: dark),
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
              for (final s in segments) _legendItem(context, s, dark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(BuildContext context, CyclePhaseSegment s, bool dark) {
    final aura = context.aura;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
              color: _color(s.type, dark), shape: BoxShape.circle),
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

/// Rosa empolvado y lila, suaves; en oscuro un poco mas claros para que
/// no se hundan en la tarjeta.
Color _color(CyclePhaseSegmentType t, bool dark) => switch (t) {
      CyclePhaseSegmentType.menstrual =>
        dark ? const Color(0xFFE8A0B4) : const Color(0xFFE59AAE),
      CyclePhaseSegmentType.folicular =>
        dark ? const Color(0xFFC9B6E4) : const Color(0xFFD9C8EE),
      CyclePhaseSegmentType.ovulatoria =>
        dark ? const Color(0xFFB08FD8) : const Color(0xFFB391DC),
      CyclePhaseSegmentType.lutea =>
        dark ? const Color(0xFFD9A7C7) : const Color(0xFFEBB9D3),
      CyclePhaseSegmentType.anticonceptivo =>
        dark ? const Color(0xFF8E959B) : const Color(0xFFC4C9CD),
    };

class _RingPainter extends CustomPainter {
  final List<CyclePhaseSegment> segments;
  final bool dark;

  _RingPainter({required this.segments, required this.dark});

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
      final color = _color(s.type, dark)
          .withValues(alpha: s.isFuture ? (dark ? 0.35 : 0.45) : 1);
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
      old.dark != dark || old.segments != segments;
}
