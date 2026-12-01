import 'dart:math';

import 'package:flutter/material.dart';

import '../domain/cycle_day_cells.dart';
import '../domain/cycle_phase_segments.dart';
import '../utils/aura_localizations.dart';
import '../utils/colors.dart';
import '../utils/floral_typography.dart';

/// Ciruela oscuro de los números de día (tema claro).
const Color _plum = Color(0xFF4A2A4A);

/// Nombre de la fase (ES/EN), también para el centro de la rueda en Inicio.
String phaseLabel(CyclePhaseSegmentType t) => switch (t) {
      CyclePhaseSegmentType.menstrual => tr('Menstruación', 'Menstruation'),
      CyclePhaseSegmentType.folicular => tr('Folicular', 'Follicular'),
      CyclePhaseSegmentType.ovulatoria => tr('Ovulación', 'Ovulation'),
      CyclePhaseSegmentType.lutea => tr('Lútea', 'Luteal'),
      CyclePhaseSegmentType.anticonceptivo =>
        tr('Anticonceptivo', 'Contraceptive'),
    };

Color _pastel(AuraColors a, CyclePhaseSegmentType t) => switch (t) {
      CyclePhaseSegmentType.menstrual => a.phaseMenstrual,
      CyclePhaseSegmentType.folicular => a.phaseFolicular,
      CyclePhaseSegmentType.ovulatoria => a.phaseOvulatoria,
      CyclePhaseSegmentType.lutea => a.phaseLutea,
      CyclePhaseSegmentType.anticonceptivo => a.phaseAnticonceptivo,
    };

Color _strong(AuraColors a, CyclePhaseSegmentType t) => switch (t) {
      CyclePhaseSegmentType.menstrual => a.phaseMenstrualStrong,
      CyclePhaseSegmentType.folicular => a.phaseFolicularStrong,
      CyclePhaseSegmentType.ovulatoria => a.phaseOvulatoriaStrong,
      CyclePhaseSegmentType.lutea => a.phaseLuteaStrong,
      CyclePhaseSegmentType.anticonceptivo => a.phaseAnticonceptivoStrong,
    };

/// Rueda de días del ciclo para Inicio: una celda por día, en el color
/// pastel de su fase, con hoy en la versión fuerte. Es solo visual: la
/// leyenda de abajo es su alternativa en texto (la que lee TalkBack).
class CycleDayWheel extends StatelessWidget {
  final List<CycleDayCell> cells;
  final String currentDayLabel;
  final String phaseLabelText;

  /// Diámetro de la rueda en dp.
  final double size;

  const CycleDayWheel({
    super.key,
    required this.cells,
    required this.currentDayLabel,
    required this.phaseLabelText,
    this.size = 240,
  });

  @override
  Widget build(BuildContext context) {
    final aura = context.aura;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ranges = _ranges(cells);
    // Sin tarjeta opaca: huecos entre celdas y centro dejan ver el fondo
    // (el degradado aurora de Inicio).
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size(size, size),
                    painter: _WheelPainter(cells: cells, aura: aura, dark: dark),
                  ),
                  SizedBox(
                    width: size - 110,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(currentDayLabel,
                              style: floralSerifStyle(
                                  fontSize: 30, color: aura.textPrimary)),
                          Text(phaseLabelText,
                              style: floralSerifStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                  color: aura.textSecondary)),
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
            children: [for (final r in ranges) _legendItem(aura, r)],
          ),
        ],
      ),
    );
  }
}

class _Range {
  final CyclePhaseSegmentType type;
  final int from;
  final int to;
  final bool current;
  const _Range(this.type, this.from, this.to, this.current);
}

/// Celdas consecutivas del mismo tipo -> un rango de leyenda.
List<_Range> _ranges(List<CycleDayCell> cells) {
  final out = <_Range>[];
  var i = 0;
  while (i < cells.length) {
    var j = i;
    var current = cells[i].isToday;
    while (j + 1 < cells.length && cells[j + 1].type == cells[i].type) {
      j++;
      current = current || cells[j].isToday;
    }
    out.add(_Range(cells[i].type, cells[i].day, cells[j].day, current));
    i = j + 1;
  }
  return out;
}

Widget _legendItem(AuraColors aura, _Range r) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
              color: _pastel(aura, r.type), shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '${phaseLabel(r.type)} · ${tr('días', 'days')} '
            '${r.from} ${tr('a', 'to')} ${r.to}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: r.current ? FontWeight.bold : FontWeight.normal,
              color: r.current ? aura.textPrimary : aura.textSecondary,
            ),
          ),
        ),
      ],
    );

class _WheelPainter extends CustomPainter {
  final List<CycleDayCell> cells;
  final AuraColors aura;
  final bool dark;

  _WheelPainter({required this.cells, required this.aura, required this.dark});

  static const _stroke = 34.0;
  static const _gap = 0.03; // separador fino entre celdas (rad)

  @override
  void paint(Canvas canvas, Size size) {
    if (cells.isEmpty) return;
    final center = size.center(Offset.zero);
    final mid = size.width / 2 - _stroke / 2; // radio medio del anillo
    final sweep = 2 * pi / cells.length;
    final numberColor = dark ? aura.textPrimary : _plum;

    for (var i = 0; i < cells.length; i++) {
      final c = cells[i];
      final a0 = -pi / 2 + i * sweep;
      final color = c.isToday ? _strong(aura, c.type) : _pastel(aura, c.type);
      final alpha = c.isFuture ? (dark ? 0.35 : 0.45) : 1.0;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: mid),
        a0 + _gap / 2,
        sweep - _gap,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke
          ..color = color.withValues(alpha: alpha),
      );
      final am = a0 + sweep / 2;
      final p = center + Offset(cos(am), sin(am)) * mid;

      if (c.isToday) {
        _todayBorder(canvas, center, mid, a0, sweep);
        _text(canvas, '${c.day}', p.translate(0, -5), Colors.white,
            FontWeight.bold);
        _flower(canvas, p.translate(0, 9), color);
      } else {
        _text(canvas, '${c.day}', p, numberColor, FontWeight.normal);
      }
      if (c.inFertileWindow) {
        final dp = center + Offset(cos(am), sin(am)) * (mid - _stroke / 2 + 4);
        canvas.drawCircle(dp, 2.2,
            Paint()..color = c.isOvulation ? AppColors.accentStrong : numberColor);
      }
    }
  }

  // Borde blanco de 2 px alrededor de la celda de hoy.
  void _todayBorder(Canvas canvas, Offset c, double mid, double a0, double sweep) {
    final r0 = mid - _stroke / 2 + 1;
    final r1 = mid + _stroke / 2 - 1;
    final s = a0 + _gap / 2;
    final e = sweep - _gap;
    final path = Path()
      ..arcTo(Rect.fromCircle(center: c, radius: r1), s, e, true)
      ..arcTo(Rect.fromCircle(center: c, radius: r0), s + e, -e, false)
      ..close();
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white);
  }

  void _text(Canvas canvas, String t, Offset at, Color color, FontWeight w) {
    final tp = TextPainter(
      text: TextSpan(
          text: t,
          style: TextStyle(color: color, fontWeight: w, fontSize: 13)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  // Florecita de 5 pétalos blancos con el centro en el color fuerte.
  void _flower(Canvas canvas, Offset at, Color strong) {
    final petal = Paint()..color = Colors.white;
    for (var k = 0; k < 5; k++) {
      final a = -pi / 2 + 2 * pi * k / 5;
      canvas.drawCircle(at + Offset(cos(a), sin(a)) * 3, 2.2, petal);
    }
    canvas.drawCircle(at, 1.6, Paint()..color = strong);
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.aura != aura || old.dark != dark || old.cells != cells;
}
