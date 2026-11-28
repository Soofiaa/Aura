import '../utils/day_key.dart';
import 'cycle_deriver.dart';
import 'cycle_predictor.dart';
import 'fertile_marks.dart';

enum CyclePhaseSegmentType {
  menstrual,
  folicular,
  ovulatoria,
  lutea,
  anticonceptivo,
}

/// Un tramo del ciclo actual, en dias de ciclo (1 = primer dia de sangrado).
/// Exactamente uno de [isPast], [isCurrent] y [isFuture] es true.
class CyclePhaseSegment {
  final CyclePhaseSegmentType type;
  final int startDay;
  final int endDay;
  final bool isPast;
  final bool isCurrent;
  final bool isFuture;

  const CyclePhaseSegment({
    required this.type,
    required this.startDay,
    required this.endDay,
    required this.isPast,
    required this.isCurrent,
    required this.isFuture,
  });

  int get length => endDay - startDay + 1;
}

/// Dia de ciclo de [today], con el conteo que muestra Inicio (el de
/// [predictCycle]: nunca menor que 1).
int cycleDayOf(ActivePrediction p) =>
    p.daysSinceLastPeriodStart + 1 < 1 ? 1 : p.daysSinceLastPeriodStart + 1;

/// Segmentos del ciclo actual; solo lee lo que el dominio ya calcula.
/// Vacia si no hay prediccion vigente, y tambien si la ovulacion no se
/// muestra (confianza baja, periodo atrasado, ajuste apagado: la misma
/// regla de [visibleFertileMarks]), porque sin ventana no hay anillo
/// honesto que dibujar. Con un anticonceptivo hormonal: Menstruacion y
/// Anticonceptivo, sin ovulacion.
///
/// Menstruacion: del dia 1 al ultimo dia de sangrado registrado del ciclo
/// mas reciente (los [cycles] ya vienen de [deriveCycles], que aplica la
/// regla del manchado). El ultimo dia del anillo es el anterior a
/// [ActivePrediction.nextPeriodExpectedDate].
List<CyclePhaseSegment> getCyclePhaseSegments({
  required List<CycleSummary> cycles,
  required CyclePrediction? prediction,
  required String today,
  required bool showFertileWindow,
}) {
  if (prediction is! ActivePrediction || cycles.isEmpty) return const [];
  final latest =
      cycles.reduce((a, b) => DayKey.isBefore(a.startDate, b.startDate) ? b : a);
  final start = prediction.lastPeriodStartDate;
  final todayDay = cycleDayOf(prediction);
  final lastDay = DayKey.diffInDays(start, prediction.nextPeriodExpectedDate);
  final bleedingEnd = latest.periodLengthDays;

  final ranges = <(CyclePhaseSegmentType, int, int)>[
    (CyclePhaseSegmentType.menstrual, 1, bleedingEnd),
  ];
  if (prediction.hormonalContraceptive) {
    ranges.add((CyclePhaseSegmentType.anticonceptivo, bleedingEnd + 1, lastDay));
  } else {
    final marks =
        visibleFertileMarks(prediction, showFertileWindow: showFertileWindow);
    if (marks == null) return const [];
    final winStart = DayKey.diffInDays(start, marks.windowStartDate) + 1;
    final winEnd = DayKey.diffInDays(start, marks.windowEndDate) + 1;
    ranges.addAll([
      (CyclePhaseSegmentType.folicular, bleedingEnd + 1, winStart - 1),
      (CyclePhaseSegmentType.ovulatoria, winStart, winEnd),
      (CyclePhaseSegmentType.lutea, winEnd + 1, lastDay),
    ]);
  }

  return [
    for (final (type, from, to) in ranges)
      if (to >= from)
        CyclePhaseSegment(
          type: type,
          startDay: from,
          endDay: to,
          isPast: todayDay > to,
          isCurrent: todayDay >= from && todayDay <= to,
          isFuture: todayDay < from,
        ),
  ];
}
