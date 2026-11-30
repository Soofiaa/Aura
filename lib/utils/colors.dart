import 'package:flutter/material.dart';

class AppColors {
  /// Lila profundo: piso para rellenos con texto o iconos BLANCOS
  /// (blanco sobre él da 5,73:1). Reemplaza el celeste.
  static const Color primary = Color(0xFF7C4DBE);

  /// Lila suave: piso para rellenos con texto OSCURO.
  static const Color primarySoft = Color(0xFFE3D7F2);

  static const Color secondary = Color(0xFFFAD4D8);
  static const Color accent = Color(0xFFEE8CA7);

  /// Fondo crema de Inicio (rediseño floral Fase 1); reemplaza 0xFFF8FAFB.
  static const Color background = Color(0xFFFBF6EF);

  static const Color textPrimary = Color(0xFF333333);
  /// Texto secundario (tema claro): ciruela grisáceo, 5,65:1 sobre la
  /// parada superior del aurora y 5,79:1 sobre la media (antes 0xFF717171,
  /// que daba 3,71:1 y 3,80:1 ahí). 6,92:1 sobre [background].
  static const Color textSecondary = Color(0xFF5C525E);

  /// Acento fuerte: SOLO bordes, iconos y contornos (hoy, estimados,
  /// menos/mas, chip marcado, periodo registrado, rango, barras de
  /// sintomas). Misma familia que [accent], mas profundo: 3,13:1 sobre
  /// [background] y 3,28:1 sobre blanco. No reemplaza a [accent] ni a
  /// los rellenos pastel.
  static const Color accentStrong = Color(0xFFE76085);

  /// Icono del chip de sintoma marcado: 3,10:1 sobre su relleno
  /// [secondary].
  static const Color chipCheckIcon = Color(0xFFE23866);

  /// Texto de "Confianza: ..." (Inicio). El fondo sigue siendo el tinte al
  /// 15 % del color original (Colors.green, blueGrey, orange); solo el
  /// texto es mas oscuro para llegar a 4,5:1 sobre ese tinte.
  static const Color confidenceHighText = Color(0xFF347837);
  static const Color confidenceMediumText = Color(0xFF536D79);
  static const Color confidenceLowText = Color(0xFF9E5E00);

  /// Texto de "Periodo atrasado" sobre el tinte rojo al 10 %.
  static const Color lateText = Color(0xFFD4190C);

  /// Marcas de ventana fertil y ovulacion del Calendario (HU-05, CP5d-2):
  /// azul de la familia de [primary] (mismo tono, mas oscuro) con
  /// contraste de al menos 3:1 sobre [background] y sobre blanco (ver
  /// test/utils/colors_test.dart). El azul fertil no se mueve: no debe
  /// confundirse ni con el rosado del periodo ni con el lila.
  static const Color fertile = Color(0xFF3A8BAA);

  /// Borde de la pildora de la pestaña seleccionada (barra inferior):
  /// lila de la familia del primario, >= 3:1 sobre el fondo de la barra
  /// clara y sobre la oscura. El relleno de la pildora no cambia.
  static const Color navIndicatorBorder = Color(0xFF9668CE);

  /// Degradado aurora del fondo de Inicio (solo tema claro), de arriba a
  /// abajo en los stops 0 / 0,45 / 1. Con el color de la maqueta; el
  /// contraste lo sostiene [textSecondary]. Ver test/utils/colors_test.dart.
  static const Color auroraTop = Color(0xFFF6D9E3);
  static const Color auroraMid = Color(0xFFE9DFF5);
  static const Color auroraBottom = Color(0xFFFBF6EF);

  /// Grosor de los bordes finos (periodo registrado, rango elegido,
  /// barras de sintomas).
  static const double thinBorderWidth = 1.5;
}

/// Los colores que cambian con el tema oscuro. El claro son los mismos de
/// [AppColors]; los pasteles y acentos no cambian, y el texto sobre un
/// relleno pastel sigue siendo [AppColors.textPrimary] en los dos temas.
/// Contrastes en test/utils/colors_test.dart.
@immutable
class AuraColors extends ThemeExtension<AuraColors> {
  const AuraColors({
    required this.background,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.chip,
    required this.chipBorder,
    required this.confidenceHighText,
    required this.confidenceMediumText,
    required this.confidenceLowText,
    required this.lateText,
    required this.phaseMenstrual,
    required this.phaseFolicular,
    required this.phaseOvulatoria,
    required this.phaseLutea,
    required this.phaseAnticonceptivo,
    required this.phaseMenstrualStrong,
    required this.phaseFolicularStrong,
    required this.phaseOvulatoriaStrong,
    required this.phaseLuteaStrong,
    required this.phaseAnticonceptivoStrong,
  });

  final Color background;

  /// Tarjetas, campos de texto y la barra de los graficos (blanco en el
  /// tema claro).
  final Color card;
  final Color textPrimary;
  final Color textSecondary;

  /// Relleno y borde de un chip de sintoma sin marcar.
  final Color chip;
  final Color chipBorder;
  final Color confidenceHighText;
  final Color confidenceMediumText;
  final Color confidenceLowText;
  final Color lateText;

  /// Colores de fase del ciclo (anillo y leyenda). Mismo valor visual en
  /// ambos temas salvo ajuste de claridad para que no se hundan en el
  /// oscuro. Valores tomados de cycle_phase_ring.dart (Fase 1).
  final Color phaseMenstrual;
  final Color phaseFolicular;
  final Color phaseOvulatoria;
  final Color phaseLutea;
  final Color phaseAnticonceptivo;

  /// Versión FUERTE del color de fase para el día de hoy en la rueda de
  /// días. Blancco sobre cada uno de estos tokens claro da al menos 3:1.
  final Color phaseMenstrualStrong;
  final Color phaseFolicularStrong;
  final Color phaseOvulatoriaStrong;
  final Color phaseLuteaStrong;
  final Color phaseAnticonceptivoStrong;

  static const light = AuraColors(
    background: AppColors.background,
    card: Colors.white,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    chip: Color(0xFFF5EEF3),
    chipBorder: Color(0xFFE7D8E4),
    confidenceHighText: AppColors.confidenceHighText,
    confidenceMediumText: AppColors.confidenceMediumText,
    confidenceLowText: AppColors.confidenceLowText,
    lateText: AppColors.lateText,
    phaseMenstrual: Color(0xFFE59AAE),
    phaseFolicular: Color(0xFFD9C8EE),
    phaseOvulatoria: Color(0xFFB391DC),
    phaseLutea: Color(0xFFEBB9D3),
    phaseAnticonceptivo: Color(0xFFC4C9CD),
    phaseMenstrualStrong: Color(0xFFD16A86),
    phaseFolicularStrong: Color(0xFF9B7ED0),
    phaseOvulatoriaStrong: Color(0xFF8A5FC0),
    phaseLuteaStrong: Color(0xFFCE6B9C),
    phaseAnticonceptivoStrong: Color(0xFF7E8891),
  );

  static const dark = AuraColors(
    background: Color(0xFF191419),
    card: Color(0xFF271E27),
    textPrimary: Color(0xFFE6E6E6),
    textSecondary: Color(0xFFADB3B8),
    chip: Color(0xFF33262F),
    chipBorder: Color(0xFF4E3A47),
    confidenceHighText: Color(0xFF8BD18E),
    confidenceMediumText: Color(0xFFB4C6CF),
    confidenceLowText: Color(0xFFFFB75E),
    lateText: Color(0xFFFF8A80),
    phaseMenstrual: Color(0xFFE8A0B4),
    phaseFolicular: Color(0xFFC9B6E4),
    phaseOvulatoria: Color(0xFFB08FD8),
    phaseLutea: Color(0xFFD9A7C7),
    phaseAnticonceptivo: Color(0xFF8E959B),
    phaseMenstrualStrong: Color(0xFFC96A84),
    phaseFolicularStrong: Color(0xFFA98BDB),
    phaseOvulatoriaStrong: Color(0xFF9A76CC),
    phaseLuteaStrong: Color(0xFFCE82AC),
    phaseAnticonceptivoStrong: Color(0xFF9AA3AB),
  );

  @override
  AuraColors copyWith() => this;

  @override
  AuraColors lerp(AuraColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension AuraColorsContext on BuildContext {
  /// Colores del tema actual; sin [auraTheme] (algunos tests), los claros.
  AuraColors get aura =>
      Theme.of(this).extension<AuraColors>() ?? AuraColors.light;
}
