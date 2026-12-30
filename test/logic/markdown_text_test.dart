// Il Markdown degli agenti nella riga dell'elenco: senza segni.

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/markdown_text.dart';

void main() {
  test('toglie i segni e lascia le parole', () {
    expect(
      plainText('## Fatto\n\nHo **corretto** `main.rs` e *provato* tutto.'),
      'Fatto · Ho corretto main.rs e provato tutto.',
    );
  });

  test('di un collegamento resta il testo, di un\'immagine la descrizione', () {
    expect(
      plainText('Vedi [la guida](https://example.com/a) ![schema](x.png)'),
      'Vedi la guida schema',
    );
  });

  test('una frase già chiusa non prende un segno in più', () {
    expect(plainText('Fatto.\n\nProcedo?\n\nSì'), 'Fatto. Procedo? Sì');
  });

  test('elenchi, codice e tabelle stanno su una riga', () {
    expect(
      plainText('- uno\n- due\n\n```sh\ncargo test\n```\n\n| a | b |\n|---|---|\n| 1 | 2 |'),
      'uno · due · cargo test · a · b · 1 · 2',
    );
  });

  test('un testo senza Markdown resta com\'è, simboli compresi', () {
    expect(plainText('rm -rf *.tmp && a_b_c < 3'), 'rm -rf *.tmp && a_b_c < 3');
    expect(plainText('a & b "c"'), 'a & b "c"');
  });

  test('un testo fatto di soli segni non diventa vuoto', () {
    expect(plainText('---'), '---');
  });
}
