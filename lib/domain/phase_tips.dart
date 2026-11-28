import '../utils/aura_localizations.dart';
import 'cycle_phase_segments.dart';

/// Un consejo de bienestar general (estilo de vida, no consejo médico).
/// Guarda los dos idiomas para poder revisarlos y probarlos; [text] elige
/// el de la app con [tr].
class PhaseTip {
  const PhaseTip(this.es, this.en);

  final String es;
  final String en;

  String get text => tr(es, en);
}

/// Exactamente [phaseTipsPerType] consejos por tipo de segmento. Solo
/// energía, movimiento, descanso, hidratación, alimentación general,
/// registro de síntomas y autocuidado: nada de diagnósticos, tratamientos
/// ni promesas sobre síntomas.
const int phaseTipsPerType = 3;

const Map<CyclePhaseSegmentType, List<PhaseTip>> phaseTips = {
  CyclePhaseSegmentType.menstrual: [
    PhaseTip(
      'Es un buen momento para bajar el ritmo: prioriza el descanso y '
          'duerme lo que tu cuerpo te pida.',
      'It can be a good time to slow down: make room for rest and sleep '
          'as much as your body asks for.',
    ),
    PhaseTip(
      'Toma agua con frecuencia y elige comidas que te resulten '
          'reconfortantes y fáciles de preparar.',
      'Drink water often and choose meals that feel comforting and are '
          'easy to prepare.',
    ),
    PhaseTip(
      'Anota cómo te sientes estos días en tu registro; con el tiempo te '
          'ayuda a conocer tus propios patrones.',
      'Note how you feel these days in your log; over time it helps you '
          'get to know your own patterns.',
    ),
  ],
  CyclePhaseSegmentType.folicular: [
    PhaseTip(
      'Si sientes más energía, aprovéchala para empezar algo nuevo o '
          'retomar un hábito que te guste.',
      'If you feel more energetic, use it to start something new or pick '
          'up a habit you enjoy.',
    ),
    PhaseTip(
      'Mover el cuerpo, ya sea caminar, bailar o estirarte, puede ser '
          'una buena forma de cuidarte hoy.',
      'Moving your body, whether walking, dancing or stretching, can be '
          'a good way to look after yourself today.',
    ),
    PhaseTip(
      'Incluye en tus comidas frutas, verduras y alimentos variados, y '
          'mantén el agua a mano durante el día.',
      'Include fruit, vegetables and a variety of foods in your meals, '
          'and keep water within reach during the day.',
    ),
  ],
  CyclePhaseSegmentType.ovulatoria: [
    PhaseTip(
      'Si te apetece, es un buen momento para planes con otras personas '
          'o actividades que disfrutes.',
      'If you feel like it, it can be a good time for plans with other '
          'people or activities you enjoy.',
    ),
    PhaseTip(
      'Hidrátate bien, sobre todo si haces ejercicio o pasas tiempo al '
          'aire libre.',
      'Stay well hydrated, especially if you exercise or spend time '
          'outdoors.',
    ),
    PhaseTip(
      'Registra tu energía y tu ánimo estos días: es una buena forma de '
          'ver cómo cambian a lo largo de tu ciclo.',
      'Log your energy and mood these days: it is a good way to see how '
          'they change across your cycle.',
    ),
  ],
  CyclePhaseSegmentType.lutea: [
    PhaseTip(
      'Planifica momentos de calma: una caminata tranquila, estirarte o '
          'un rato sin pantallas.',
      'Plan some calm moments: a quiet walk, some stretching or a while '
          'away from screens.',
    ),
    PhaseTip(
      'Mantén horarios regulares de sueño y comidas; una rutina simple '
          'puede ayudarte a sentirte con más equilibrio.',
      'Keep regular sleep and meal times; a simple routine can help you '
          'feel more balanced.',
    ),
    PhaseTip(
      'Si notas cambios en cómo te sientes, anótalos en tu registro; te '
          'servirá para reconocer tus patrones.',
      'If you notice changes in how you feel, note them in your log; it '
          'will help you recognise your patterns.',
    ),
  ],
  CyclePhaseSegmentType.anticonceptivo: [
    PhaseTip(
      'Sigue la pauta de tu método con constancia; una alarma o un hábito fijo, '
          'como lavarte los dientes, ayuda a no olvidarlo.',
      "Follow your method's schedule consistently; an alarm or a fixed habit, "
          'like brushing your teeth, helps you not to forget it.',
    ),
    PhaseTip(
      'Si olvidas una toma o un cambio programado de tu método, revisa sus '
          'indicaciones o consulta con tu profesional de salud sobre qué hacer.',
      'If you miss a dose or a scheduled change of your method, check its '
          'instructions or ask your healthcare professional what to do.',
    ),
    PhaseTip(
      'Dormir bien, moverte con suavidad y mantenerte hidratada son formas '
          'simples de cuidarte en cualquier etapa de tu método.',
      'Sleeping well, moving gently and staying hydrated are simple ways to '
          'look after yourself at any stage of your method.',
    ),
  ],
};

/// Consejo del día: rota entre los de [type] según el día de ciclo. Pura:
/// el mismo día da siempre el mismo consejo y días seguidos dan distintos.
/// shortcut: el día 1 de cada ciclo reinicia la rotación; sin memoria entre
/// ciclos, no hay nada que guardar.
PhaseTip phaseTipFor(CyclePhaseSegmentType type, int cycleDay) {
  final tips = phaseTips[type]!;
  return tips[cycleDay % tips.length];
}
