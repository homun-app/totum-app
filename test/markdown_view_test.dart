// Il Markdown reso nel dettaglio: niente immagini remote, niente collegamenti
// che si aprono.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/widgets/markdown_view.dart';

Future<void> _pump(WidgetTester tester, String text) => tester.pumpWidget(
      MaterialApp(
        theme: buildTotumTheme(TotumColors.dark),
        home: Scaffold(
          body: SingleChildScrollView(child: MarkdownView(text)),
        ),
      ),
    );

String _all(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .map((w) => w.text.toPlainText())
    .join('\n');

void main() {
  testWidgets('titoli, elenchi, codice e tabelle si vedono', (tester) async {
    await _pump(
      tester,
      '# Titolo\n\nUn **testo**.\n\n1. primo\n2. secondo\n   - dentro\n\n'
      '```\nlet x = 1;\n    let y = 2;\n```\n\n| a | b |\n|--|--|\n| 1 | 2 |\n\n> nota',
    );
    final all = _all(tester);
    for (final part in <String>[
      'Titolo',
      'Un testo.',
      '1.',
      'primo',
      'secondo',
      'dentro',
      'let x = 1;\n    let y = 2;',
      'nota',
    ]) {
      expect(all, contains(part));
    }
    expect(find.byType(Table), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('il testo è almeno 16', (tester) async {
    await _pump(tester, 'ciao');
    final text = tester
        .widgetList<RichText>(find.byType(RichText))
        .firstWhere((t) => t.text.toPlainText().contains('ciao'));
    double? size;
    text.text.visitChildren((span) {
      size = span.style?.fontSize ?? size;
      return true;
    });
    expect(size, greaterThanOrEqualTo(16));
  });

  testWidgets('un collegamento mostra dove porta e non si apre', (tester) async {
    await _pump(tester, '[qui](https://example.com/x)');
    expect(_all(tester), contains('qui (https://example.com/x)'));
    expect(find.byType(GestureDetector), findsNothing);
  });

  testWidgets('un\'immagine remota non si carica', (tester) async {
    await _pump(tester, '![schema](https://example.com/x.png)');
    expect(find.byType(Image), findsNothing);
    expect(_all(tester), contains('schema'));
  });

  testWidgets('l\'HTML resta testo', (tester) async {
    await _pump(tester, '<img src="https://example.com/x.png"> <b>a</b>');
    expect(find.byType(Image), findsNothing);
    expect(_all(tester), contains('<b>a</b>'));
  });
}
