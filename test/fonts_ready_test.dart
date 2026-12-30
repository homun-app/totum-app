import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/theme/totum_theme.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // Il carattere di ripiego delle prove fa ogni lettera larga quanto è alta.
  testWidgets('i caratteri ci sono già alla prima impaginazione', (
    tester,
  ) async {
    for (final style in [
      for (final weight in [
        FontWeight.w400,
        FontWeight.w500,
        FontWeight.w600,
        FontWeight.w700,
      ])
        TotumFonts.sans(fontSize: 20, fontWeight: weight),
      TotumFonts.mono(fontSize: 20),
      TotumFonts.mono(fontSize: 20, fontWeight: FontWeight.w600),
      TotumFonts.brand(fontSize: 20),
    ]) {
      final text = TextPainter(
        text: TextSpan(text: 'iiiiiiiiii', style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      expect(text.width, isNot(200), reason: style.fontFamily);
    }
  });
}
