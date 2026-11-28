import 'package:flutter_test/flutter_test.dart';

import 'package:aura/domain/contraceptive.dart';
import 'package:aura/domain/cycle_deriver.dart';
import 'package:aura/domain/cycle_phase_segments.dart';
import 'package:aura/domain/cycle_predictor.dart';
import 'package:aura/utils/day_key.dart';

/// Periodos de 5 dias desde 09/07, 05/08 y 03/09 de 2026: ciclos de 27 y
/// 29 dias, promedio 28. Proxima regla esperada: 01/10 (dia 29). Ventana
/// fertil 12/09 a 17/09 (dias 10 a 15).
List<CycleSummary> _ciclos() => deriveCycles([
      for (final inicio in ['2026-07-09', '2026-08-05', '2026-09-03'])
        for (var i = 0; i < 5; i++) DayKey.addDays(inicio, i),
    ]);

List<CyclePhaseSegment> _segmentos(
  String hoy, {
  PredictionConfig config = const PredictionConfig(),
  bool mostrarFertilidad = true,
  List<CycleSummary>? ciclos,
}) {
  final cycles = ciclos ?? _ciclos();
  return getCyclePhaseSegments(
    cycles: cycles,
    prediction: predictCycle(cycles: cycles, today: hoy, config: config),
    today: hoy,
    showFertileWindow: mostrarFertilidad,
  );
}

List<(CyclePhaseSegmentType, int, int)> _rangos(List<CyclePhaseSegment> s) =>
    [for (final x in s) (x.type, x.startDay, x.endDay)];

void main() {
  const rangosEstandar = [
    (CyclePhaseSegmentType.menstrual, 1, 5),
    (CyclePhaseSegmentType.folicular, 6, 9),
    (CyclePhaseSegmentType.ovulatoria, 10, 15),
    (CyclePhaseSegmentType.lutea, 16, 28),
  ];

  group('ciclo estandar: 4 segmentos con rangos exactos', () {
    // hoy -> indice del segmento actual
    final casos = {
      '2026-09-05': 0, // dia 3, menstruacion
      '2026-09-10': 1, // dia 8, folicular
      '2026-09-14': 2, // dia 12, ovulacion
      '2026-09-22': 3, // dia 20, lutea
    };
    casos.forEach((hoy, actual) {
      test('hoy $hoy: fase actual ${rangosEstandar[actual].$1.name}', () {
        final s = _segmentos(hoy);
        expect(_rangos(s), rangosEstandar);
        for (var i = 0; i < s.length; i++) {
          expect(s[i].isCurrent, i == actual, reason: 'isCurrent[$i]');
          expect(s[i].isPast, i < actual, reason: 'isPast[$i]');
          expect(s[i].isFuture, i > actual, reason: 'isFuture[$i]');
        }
      });
    });

    test('la ovulacion coincide con la ventana que marca el dominio', () {
      final cycles = _ciclos();
      final p = predictCycle(cycles: cycles, today: '2026-09-10')
          as ActivePrediction;
      final ov = _segmentos('2026-09-10')[2];
      expect(DayKey.addDays(p.lastPeriodStartDate, ov.startDay - 1),
          '2026-09-12');
      expect(DayKey.addDays(p.lastPeriodStartDate, ov.endDay - 1),
          p.fertileWindowEndDate);
      // El anillo termina el dia anterior a la regla esperada.
      expect(DayKey.addDays(p.lastPeriodStartDate, 28),
          p.nextPeriodExpectedDate);
    });
  });

  test('anticonceptivo hormonal: solo Menstruacion y Anticonceptivo', () {
    final s = _segmentos('2026-09-10',
        config: const PredictionConfig(contraceptive: ContraceptiveMethod.pill));
    expect(_rangos(s), [
      (CyclePhaseSegmentType.menstrual, 1, 5),
      (CyclePhaseSegmentType.anticonceptivo, 6, 28),
    ]);
    expect(s.any((x) => x.type == CyclePhaseSegmentType.ovulatoria), isFalse);
    expect(s[1].isCurrent, isTrue);
  });

  test('sin prediccion: lista vacia', () {
    expect(_segmentos('2026-09-10', ciclos: const []), isEmpty);
  });

  test('con la ventana fertil oculta no hay anillo (misma regla que Inicio)',
      () {
    expect(_segmentos('2026-09-10', mostrarFertilidad: false), isEmpty);
  });
}
