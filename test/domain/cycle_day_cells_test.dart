import 'package:flutter_test/flutter_test.dart';

import 'package:aura/domain/contraceptive.dart';
import 'package:aura/domain/cycle_day_cells.dart';
import 'package:aura/domain/cycle_deriver.dart';
import 'package:aura/domain/cycle_phase_segments.dart';
import 'package:aura/domain/cycle_predictor.dart';
import 'package:aura/domain/fertile_marks.dart';
import 'package:aura/utils/day_key.dart';

/// Mismo escenario que cycle_phase_segments_test: ciclo de 28 dias,
/// menstruacion 1-5, folicular 6-9, ovulatoria 10-15, lutea 16-28.
List<CycleSummary> _ciclos() => deriveCycles([
      for (final inicio in ['2026-07-09', '2026-08-05', '2026-09-03'])
        for (var i = 0; i < 5; i++) DayKey.addDays(inicio, i),
    ]);

List<CycleDayCell> _celdas(String hoy,
    {PredictionConfig config = const PredictionConfig()}) {
  final cycles = _ciclos();
  final p = predictCycle(cycles: cycles, today: hoy, config: config)
      as ActivePrediction;
  final segs = getCyclePhaseSegments(
      cycles: cycles, prediction: p, today: hoy, showFertileWindow: true);
  return buildCycleDayCells(
    segments: segs,
    prediction: p,
    fertileMarks: visibleFertileMarks(p, showFertileWindow: true),
  );
}

void main() {
  test('una celda por dia: la suma calza con los segmentos', () {
    final cycles = _ciclos();
    final p = predictCycle(cycles: cycles, today: '2026-09-10')
        as ActivePrediction;
    final segs = getCyclePhaseSegments(
        cycles: cycles, prediction: p, today: '2026-09-10',
        showFertileWindow: true);
    final cells = _celdas('2026-09-10');
    expect(cells.length, segs.fold<int>(0, (n, s) => n + s.length));
    expect(cells.length, 28);
    expect([for (final c in cells) c.day], [for (var d = 1; d <= 28; d++) d]);
  });

  test('hoy esta marcado exactamente una vez, en el dia de ciclo actual', () {
    final cells = _celdas('2026-09-10');
    expect(cells.where((c) => c.isToday).length, 1);
    expect(cells.singleWhere((c) => c.isToday).day, 8);
    for (final c in cells) {
      expect(c.isFuture, c.day > 8, reason: 'dia ${c.day}');
    }
  });

  test('las fases calzan con los segmentos en un barrido de dias', () {
    for (var off = 0; off < 28; off++) {
      final hoy = DayKey.addDays('2026-09-03', off);
      final cycles = _ciclos();
      final p = predictCycle(cycles: cycles, today: hoy) as ActivePrediction;
      final segs = getCyclePhaseSegments(
          cycles: cycles, prediction: p, today: hoy, showFertileWindow: true);
      if (segs.isEmpty) continue;
      final cells = _celdas(hoy);
      expect(cells.where((c) => c.isToday).length, 1, reason: hoy);
      for (final c in cells) {
        final seg = segs.singleWhere(
            (s) => c.day >= s.startDay && c.day <= s.endDay);
        expect(c.type, seg.type, reason: '$hoy dia ${c.day}');
      }
      expect(cells.singleWhere((c) => c.isToday).type,
          segs.singleWhere((s) => s.isCurrent).type, reason: hoy);
    }
  });

  test('anticonceptivo: dos tipos y sin puntos fertiles', () {
    final cells = _celdas('2026-09-10',
        config: const PredictionConfig(contraceptive: ContraceptiveMethod.pill));
    expect({for (final c in cells) c.type}, {
      CyclePhaseSegmentType.menstrual,
      CyclePhaseSegmentType.anticonceptivo,
    });
    expect(cells.any((c) => c.inFertileWindow || c.isOvulation), isFalse);
    expect(cells.length, 28);
  });

  test('puntos fertiles: solo en la ventana (dias 10 a 15) y una ovulacion',
      () {
    final cells = _celdas('2026-09-10');
    expect([for (final c in cells) if (c.inFertileWindow) c.day],
        [10, 11, 12, 13, 14, 15]);
    final ov = cells.where((c) => c.isOvulation).toList();
    expect(ov.length, 1);
    expect(ov.single.inFertileWindow, isTrue);
  });
}
