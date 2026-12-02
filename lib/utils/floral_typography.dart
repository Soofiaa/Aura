import 'package:flutter/material.dart';

/// Tipografía serif floral usada solo en Inicio (centro de la rueda,
/// títulos de las tarjetas de predicción y consejos). La fuente es
/// variable: el peso se fija por el eje wght (400, 500 o 600).
TextStyle floralSerifStyle({
  double fontSize = 18,
  FontWeight fontWeight = FontWeight.w600,
  Color? color,
}) =>
    TextStyle(
      fontFamily: 'Cormorant Garamond',
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontVariations: [FontVariation('wght', fontWeight.value.toDouble())],
      color: color,
    );
