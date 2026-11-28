import 'package:flutter_test/flutter_test.dart';

import 'package:aura/domain/cycle_phase_segments.dart';
import 'package:aura/domain/phase_tips.dart';

void main() {
  group('catalogo', () {
    test('los 5 tipos tienen exactamente 3 consejos', () {
      expect(phaseTips.keys.toSet(), CyclePhaseSegmentType.values.toSet());
      for (final type in CyclePhaseSegmentType.values) {
        expect(phaseTips[type], hasLength(phaseTipsPerType), reason: '$type');
        expect(phaseTipsPerType, 3);
      }
    });

    test('ninguno vacio, en espanol e ingles, y distintos entre si', () {
      for (final type in CyclePhaseSegmentType.values) {
        final tips = phaseTips[type]!;
        for (final t in tips) {
          expect(t.es.trim(), isNotEmpty, reason: '$type es');
          expect(t.en.trim(), isNotEmpty, reason: '$type en');
          expect(t.es, isNot(t.en), reason: '$type: ES y EN iguales');
        }
        expect(tips.map((t) => t.es).toSet(), hasLength(3), reason: '$type es');
        expect(tips.map((t) => t.en).toSet(), hasLength(3), reason: '$type en');
      }
    });
  });

  group('seleccion', () {
    test('tres dias seguidos dan tres consejos distintos', () {
      for (final type in CyclePhaseSegmentType.values) {
        final tres = {for (var d = 7; d < 10; d++) phaseTipFor(type, d).es};
        expect(tres, hasLength(3), reason: '$type');
      }
    });

    test('el mismo dia da siempre el mismo consejo', () {
      for (final type in CyclePhaseSegmentType.values) {
        for (var d = 1; d <= 30; d++) {
          expect(phaseTipFor(type, d), same(phaseTipFor(type, d)));
        }
      }
    });

    test('rota con periodo 3: el dia d y d+3 coinciden', () {
      for (final type in CyclePhaseSegmentType.values) {
        expect(phaseTipFor(type, 4), same(phaseTipFor(type, 7)));
      }
    });
  });
}
