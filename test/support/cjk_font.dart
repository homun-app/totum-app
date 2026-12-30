// Il font delle lingue asiatiche nelle prove. Geist e Nunito non hanno i
// caratteri cinesi, giapponesi e coreani: sull'app ci pensano i font del
// telefono, che il tema cerca per nome (`fontFallbackFor`). Nella finestra di
// prova quei font non ci sono, e senza un font ogni carattere sarebbe un
// quadrato vuoto.
//
// Se sul computer c'è un font che li copre — macOS porta Arial Unicode, Linux
// di solito Noto CJK — lo si registra sotto *tutti* i nomi che il tema cerca,
// non solo il suo: un font registrato vince su quello di sistema che porta lo
// stesso nome, e così i glifi non dipendono da ciò che è installato sul
// computer (su alcuni macOS, «Hiragino Sans» è uno stub che disegna quadrati).
// Senza un font le golden in quelle lingue si saltano: sarebbero quadrati.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:totum_flutter/theme/totum_theme.dart';

/// Dove stanno di solito i font che coprono le tre lingue.
const List<String> _paths = <String>[
  '/System/Library/Fonts/Supplemental/Arial Unicode.ttf',
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
  '/usr/share/fonts/truetype/noto/NotoSansCJK-Regular.ttc',
  '/usr/share/fonts/noto-cjk/NotoSansCJK-Regular.ttc',
];

/// Il motivo per cui una prova in cinese, giapponese o coreano si salta.
const String noCjkFont =
    'su questo computer non c’è un font per le lingue asiatiche';

bool _loaded = false;
bool _available = false;

/// I nomi sotto cui registrare il font: ogni famiglia di riserva del tema per
/// le tre lingue.
final Set<String> _families = <String>{
  for (final language in const <String>['ja', 'zh', 'ko'])
    ...fontFallbackFor(Locale(language)),
};

/// Registra il primo font che trova. Vero se da ora i caratteri asiatici si
/// disegnano; falso se su questo computer non c'è nessuno.
Future<bool> loadCjkFont() async {
  if (_loaded) return _available;
  for (final path in _paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    final data = ByteData.view(bytes.buffer);
    for (final family in _families) {
      await (FontLoader(family)..addFont(Future<ByteData>.value(data))).load();
    }
    _loaded = true;
    _available = true;
    return true;
  }
  _loaded = true;
  return false;
}
