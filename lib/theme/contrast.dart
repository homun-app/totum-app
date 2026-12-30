// Il contrasto di WCAG 2.2 (1.4.3 per il testo, 1.4.11 per ciò che non è
// testo), calcolato sui colori del tema. Lo usa `agentMarkColor` per scegliere
// la tinta di un marchio sull'uno o sull'altro fondo, e la prova
// `test/theme/contrast_test.dart` per verificare che ogni testo del tema stia
// sopra il suo fondo.

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Luminanza relativa di un colore (WCAG 2.2): i tre canali sRGB riportati
/// lineari e pesati come l'occhio, da 0 (nero) a 1 (bianco).
double relativeLuminance(Color color) {
  double linearize(int channel) {
    final v = channel / 255.0;
    return v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  final argb = color.toARGB32();
  final r = linearize((argb >> 16) & 0xFF);
  final g = linearize((argb >> 8) & 0xFF);
  final b = linearize(argb & 0xFF);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/// Rapporto di contrasto fra due colori, da 1 a 21.
double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  return la < lb ? (lb + 0.05) / (la + 0.05) : (la + 0.05) / (lb + 0.05);
}

/// [tone] steso con la sua [alpha] sopra [surface], com'è il fondo di una
/// ricevuta colorata o di un tasto tonale: la stessa composizione che fa
/// Flutter, nello spazio sRGB.
Color tintedOver(Color tone, Color surface, double alpha) =>
    Color.alphaBlend(tone.withValues(alpha: alpha), surface);
