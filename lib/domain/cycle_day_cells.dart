import '../utils/day_key.dart';
import 'cycle_phase_segments.dart';
import 'cycle_predictor.dart';
import 'fertile_marks.dart';

/// Una celda del anillo de días del ciclo (una por día de ciclo, 1..N).
class CycleDayCell {
  /// Número de día de ciclo (1 = primer día de sangrado).
  final int day;

  /// Tipo de fase de la celda.
  final CyclePhaseSegmentType type;

  /// Es el día de hoy.
  final bool isToday;

  /// Es un día futuro (después de hoy).
  final bool isFuture;

  /// Cae dentro de la ventana fértil visible.
  final bool inFertileWindow;

  /// Es el día estimado de ovulación.
  final bool isOvulation;

  const CycleDayCell({
    required this.day,
    required this.type,
    required this.isToday,
    required this.isFuture,
    required this.inFertileWindow,
    required this.isOvulation,
  });
}

/// Construye una celda por día del ciclo (día 1..N, donde N es el largo total
/// de los segmentos). Cada celda lleva su tipo de fase, si es hoy, si es
/// futuro, si cae en la ventana fértil visible y si es el día de ovulación.
///
/// Lee solo lo que el dominio ya calcula: los segmentos de
/// [getCyclePhaseSegments], la predicción (para el día de hoy y la fecha de
/// inicio del ciclo) y [visibleFertileMarks].
List<CycleDayCell> buildCycleDayCells({
  required List<CyclePhaseSegment> segments,
  required ActivePrediction prediction,
  required FertileMarks? fertileMarks,
}) {
  final start = prediction.lastPeriodStartDate;
  final todayDay = cycleDayOf(prediction);

  final ovulationDay = fertileMarks == null
      ? null
      : DayKey.diffInDays(start, fertileMarks.ovulationDate) + 1;
  final windowStartDay = fertileMarks == null
      ? null
      : DayKey.diffInDays(start, fertileMarks.windowStartDate) + 1;
  final windowEndDay = fertileMarks == null
      ? null
      : DayKey.diffInDays(start, fertileMarks.windowEndDate) + 1;

  final cells = <CycleDayCell>[];
  for (final s in segments) {
    for (var d = s.startDay; d <= s.endDay; d++) {
      cells.add(CycleDayCell(
        day: d,
        type: s.type,
        isToday: d == todayDay,
        isFuture: d > todayDay,
        inFertileWindow: windowStartDay != null &&
            windowEndDay != null &&
            d >= windowStartDay &&
            d <= windowEndDay,
        isOvulation: d == ovulationDay,
      ));
    }
  }
  return cells;
}
