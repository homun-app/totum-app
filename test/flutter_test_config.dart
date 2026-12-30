import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Prima di ogni file di prove, i caratteri dell'app sono già pronti, come
/// all'avvio vero (`TotumFonts.load`). Senza, `google_fonts` li porta quando
/// capita: a computer carico arrivano fra l'impaginazione e il disegno, il testo
/// cambia misura e Flutter dà errore (`debugSize == size`).
///
/// Si leggono dai file, senza `TestWidgetsFlutterBinding`: accenderlo qui
/// toglierebbe la rete vera alle prove che ne hanno bisogno.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // I nomi con cui `google_fonts` li chiama.
  const fonts = {
    'Geist_regular': 'Geist-Regular',
    'Geist_500': 'Geist-Medium',
    'Geist_600': 'Geist-SemiBold',
    'Geist_700': 'Geist-Bold',
    'GeistMono_regular': 'GeistMono-Regular',
    'GeistMono_600': 'GeistMono-SemiBold',
    'Nunito_900': 'Nunito-Black',
  };
  for (final MapEntry(key: name, value: file) in fonts.entries) {
    final bytes = File('assets/google_fonts/$file.ttf').readAsBytesSync();
    await (FontLoader(
      name,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
  await testMain();
}
