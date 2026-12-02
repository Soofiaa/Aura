import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aura/main.dart';
import 'package:aura/screens/stats_screen.dart' show moodChartColors;
import 'package:aura/utils/colors.dart';

import '../support/contrast.dart';

void main() {
  test('la formula da los valores conocidos (blanco/negro 21:1)', () {
    expect(contrastRatio(Colors.white, Colors.black), closeTo(21, 0.001));
    expect(contrastRatio(Colors.white, Colors.white), closeTo(1, 0.001));
  });

  // HU-05, CP5d-2: las marcas de ventana fertil y ovulacion son graficos
  // (WCAG 1.4.11): al menos 3:1 sobre el fondo de la app y sobre blanco
  // (el fondo de los tests).
  group('AppColors.fertile', () {
    test('al menos 3:1 sobre AppColors.background', () {
      expect(
        contrastRatio(AppColors.fertile, AppColors.background),
        greaterThanOrEqualTo(3.0),
      );
    });

    test('al menos 3:1 sobre blanco', () {
      expect(
        contrastRatio(AppColors.fertile, Colors.white),
        greaterThanOrEqualTo(3.0),
      );
    });
  });

  // Auditoria de UI (commit 6 de fix/accesibilidad-contraste): pares
  // minimos con los colores reales del codigo. Texto 4,5:1; graficos,
  // bordes e iconos 3:1 (WCAG 1.4.3 y 1.4.11).
  group('contraste de la paleta', () {
    const fondo = AppColors.background;
    const blanco = Colors.white;
    Color tinte(Color base, double alfa) =>
        Color.alphaBlend(base.withValues(alpha: alfa), blanco);
    final tema = auraTheme().colorScheme;

    void minimo(String nombre, Color a, Color b, double razon) {
      test('$nombre: al menos $razon:1', () {
        expect(contrastRatio(a, b), greaterThanOrEqualTo(razon));
      });
    }

    // Texto (4,5:1).
    minimo('textSecondary sobre el fondo', AppColors.textSecondary, fondo, 4.5);
    minimo('textSecondary sobre blanco', AppColors.textSecondary, blanco, 4.5);
    minimo('blanco sobre el primario', blanco, AppColors.primary, 4.5);
    minimo('textPrimary sobre el primario suave', AppColors.textPrimary, AppColors.primarySoft, 4.5);
    // Inicio: el tinte del chip sale del color original (Colors.*) al 15 %.
    minimo('"Confianza: Alta" sobre su tinte', AppColors.confidenceHighText,
        tinte(Colors.green, 0.15), 4.5);
    minimo('"Confianza: Media" sobre su tinte',
        AppColors.confidenceMediumText, tinte(Colors.blueGrey, 0.15), 4.5);
    minimo('"Confianza: Baja" sobre su tinte', AppColors.confidenceLowText,
        tinte(Colors.orange, 0.15), 4.5);
    minimo('"Periodo atrasado" sobre su tinte', AppColors.lateText,
        tinte(Colors.red, 0.10), 4.5);
    minimo('"Borrar todos los datos" (error del tema) sobre el fondo',
        tema.error, fondo, 4.5);
    minimo('"Marcar periodo" de la hoja (textPrimary sobre accent)',
        AppColors.textPrimary, AppColors.accent, 4.5);
    for (final entry in moodChartColors.entries) {
      minimo('texto blanco sobre la porcion de ${entry.key.name}',
          blanco, entry.value, 4.5);
    }

    // Graficos, bordes e iconos (3:1).
    minimo('acento fuerte sobre el fondo', AppColors.accentStrong, fondo, 3);
    minimo('acento fuerte sobre blanco', AppColors.accentStrong, blanco, 3);
    minimo('icono del chip marcado sobre su relleno', AppColors.chipCheckIcon,
        AppColors.secondary, 3);
    minimo('borde de la pildora sobre la barra inferior',
        AppColors.navIndicatorBorder, tema.surfaceContainer, 3);
    minimo('ventana fertil sobre la barra inferior', AppColors.fertile,
        tema.surfaceContainer, 3);
    // Fase 3: el nuevo lila el borde de la pildora tambien sobre blanco y
    // sobre el card oscuro (>= 3:1).
    minimo('borde de la pildora sobre blanco', AppColors.navIndicatorBorder,
        blanco, 3);
    minimo('borde de la pildora sobre el card oscuro',
        AppColors.navIndicatorBorder, AuraColors.dark.card, 3);

    // Fase 3: identidad visual lila-rosada. Los tokens que camban con
    // esta fase se actualizan aqui; el resto se mantiene.
    test('primary y background de la fase 3', () {
      expect(AppColors.primary, const Color(0xFF7C4DBE));
      expect(AppColors.primarySoft, const Color(0xFFE3D7F2));
      expect(AppColors.background, const Color(0xFFFBF6EF));
    });
    // Fondo aurora de Inicio, con el color de la maqueta: el peor caso es la
    // parada superior (ahi vive el saludo).
    test('paradas del aurora: las de la maqueta', () {
      expect(AppColors.auroraTop, const Color(0xFFF6D9E3));
      expect(AppColors.auroraMid, const Color(0xFFE9DFF5));
      expect(AppColors.auroraBottom, const Color(0xFFFBF6EF));
    });
    test('textSecondary del tema claro: ciruela grisaceo', () {
      expect(AppColors.textSecondary, const Color(0xFF5C525E));
    });
    minimo('textPrimary sobre la parada superior del aurora',
        AppColors.textPrimary, AppColors.auroraTop, 7);
    minimo('textPrimary sobre la parada media del aurora',
        AppColors.textPrimary, AppColors.auroraMid, 7);
    minimo('textSecondary sobre la parada superior del aurora',
        AppColors.textSecondary, AppColors.auroraTop, 4.5);
    minimo('textSecondary sobre la parada media del aurora',
        AppColors.textSecondary, AppColors.auroraMid, 4.5);
    minimo('textSecondary sobre la parada inferior del aurora',
        AppColors.textSecondary, AppColors.auroraBottom, 4.5);
    // Rediseno floral: blanco sobre cada color fuerte de fase (hoy en la
    // rueda), >= 3:1 en claro.
    final fuertes = {
      'menstrual': AuraColors.light.phaseMenstrualStrong,
      'folicular': AuraColors.light.phaseFolicularStrong,
      'ovulatoria': AuraColors.light.phaseOvulatoriaStrong,
      'lutea': AuraColors.light.phaseLuteaStrong,
      'anticonceptivo': AuraColors.light.phaseAnticonceptivoStrong,
    };
    for (final e in fuertes.entries) {
      minimo('blanco sobre phase ${e.key} fuerte', blanco, e.value, 3);
    }
    test('los rellenos y botones pastel no cambiaron', () {
      expect(AppColors.secondary, const Color(0xFFFAD4D8));
      expect(AppColors.accent, const Color(0xFFEE8CA7));
      expect(AppColors.accentStrong, isNot(AppColors.accent));
    });

    test('bordes finos de 1,5', () {
      expect(AppColors.thinBorderWidth, 1.5);
    });
  });

  group('contraste del tema oscuro', () {
    const o = AuraColors.dark;
    final tema = auraTheme(Brightness.dark).colorScheme;
    Color tinte(Color base, double alfa) =>
        Color.alphaBlend(base.withValues(alpha: alfa), o.card);

    void minimo(String nombre, Color a, Color b, double razon) {
      test('$nombre: al menos $razon:1', () {
        expect(contrastRatio(a, b), greaterThanOrEqualTo(razon));
      });
    }

    for (final (nombre, fondo) in [('fondo', o.background), ('tarjeta', o.card)]) {
      minimo('textPrimary sobre $nombre', o.textPrimary, fondo, 4.5);
      minimo('textSecondary sobre $nombre', o.textSecondary, fondo, 4.5);
      minimo('acento fuerte sobre $nombre', AppColors.accentStrong, fondo, 3);
      minimo('ventana fertil sobre $nombre', AppColors.fertile, fondo, 3);
    }
    minimo('textSecondary sobre un chip', o.textSecondary, o.chip, 4.5);
    minimo('"Confianza: Alta" sobre su tinte', o.confidenceHighText,
        tinte(Colors.green, 0.15), 4.5);
    minimo('"Confianza: Media" sobre su tinte', o.confidenceMediumText,
        tinte(Colors.blueGrey, 0.15), 4.5);
    minimo('"Confianza: Baja" sobre su tinte', o.confidenceLowText,
        tinte(Colors.orange, 0.15), 4.5);
    minimo('"Periodo atrasado" sobre su tinte', o.lateText,
        tinte(Colors.red, 0.10), 4.5);
    minimo('"Borrar todos los datos" (error del tema) sobre el fondo',
        tema.error, o.background, 4.5);
    minimo('borde de la pildora sobre la barra inferior',
        AppColors.navIndicatorBorder, tema.surfaceContainer, 3);
    minimo('ventana fertil sobre la barra inferior', AppColors.fertile,
        tema.surfaceContainer, 3);
    minimo('borde de la pildora sobre el card oscuro',
        AppColors.navIndicatorBorder, o.card, 3);
  });

  // Rediseño floral: AppBar sin color solido, sin sombra ni tinte.
  for (final (brillo, fondo, texto) in [
    (Brightness.light, AppColors.auroraTop, AppColors.textPrimary),
    (Brightness.dark, AuraColors.dark.background, AuraColors.dark.textPrimary),
  ]) {
    test('AppBar ${brillo.name}: fondo, texto y sin elevacion', () {
      final barra = auraTheme(brillo).appBarTheme;
      expect(barra.backgroundColor, fondo);
      expect(barra.foregroundColor, texto);
      expect(barra.elevation, 0);
      expect(barra.scrolledUnderElevation, 0);
      expect(barra.surfaceTintColor, Colors.transparent);
      expect(contrastRatio(texto, fondo), greaterThanOrEqualTo(4.5));
    });
  }
}
