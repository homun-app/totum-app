// Le icone e l'avvio: ciò che il telefono mostra prima di Flutter e fuori da
// Flutter. Tutto nasce da assets/brand/totum-mascot.svg con tool/icons.sh:
// qui si controlla che nessun file sia rimasto quello del modello di Flutter
// (per impronta SHA-256), che i cataloghi di Xcode nominino file che esistono e
// della misura giusta, che l'XML di Android porti la stessa geometria della
// SVG, e che i colori siano quelli del tema — il lime e il suo inchiostro del
// sito di Totum, la banda del sito per il fondo delle icone, i neutri del sito
// per l'avvio. La SVG, poi, deve essere la mascotte che l'app disegna: lo si
// vede rendendole entrambe.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/widgets/brand.dart';

const _brand = 'assets/brand';
const _iosAssets = 'ios/Runner/Assets.xcassets';
const _iosIcons = '$_iosAssets/AppIcon.appiconset';
const _iosLaunch = '$_iosAssets/LaunchImage.imageset';
const _iosColor = '$_iosAssets/TotumBackground.colorset';
const _macosIcons = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';
const _res = 'android/app/src/main/res';
const _densities = <String, int>{
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};

/// Le cartelle che il modello di Flutter riempiva col suo logo.
const _templateDirs = <String>[
  _iosIcons,
  _iosLaunch,
  '$_res/mipmap-mdpi',
  '$_res/mipmap-hdpi',
  '$_res/mipmap-xhdpi',
  '$_res/mipmap-xxhdpi',
  '$_res/mipmap-xxxhdpi',
  'web',
  _macosIcons,
  'windows/runner/resources',
];

/// Le impronte SHA-256 dei file del modello, com'erano prima dell'icona di
/// Totum (il logo blu di Flutter): le 15 icone di iOS, le sue tre immagini
/// d'avvio, i PNG di Android, il favicon e le icone web, l'icona di macOS e
/// quella di Windows. Erano 36 file ma 32 impronte: alcune misure di iOS e i
/// tre file d'avvio erano lo stesso file ripetuto. Il modello non ha un'icona
/// per Linux.
const _templateHashes = <String>{
  // iOS, AppIcon.appiconset
  '7770183009e914112de7d8ef1d235a6a30c5834424858e0d2f8253f6b8d31926',
  'cab10a0d391ec5bc09ef50ce49e8ad401cee7ef03707ec0923a222c5c2b3d212',
  'b9ad02cf6576a04d1b6806ac02a2431481b448dd0c2e505ce25842d1f7c4730b',
  'c6e6d3b215ae744a9c391f4c4d44157eff5e739d6ad6c39f9bfa5df66dddd267',
  '5dee24dc104ac76dc162e42ae0beb163d426bf365562ee28ba7b3ad368559a60',
  'a9b21eb6f4271385655a8771f76e29eef8c1107d7879cbcfc567e6619d1f716a',
  'e677d701ffe4af7bc2935098d6b3984cc9ab7ace573e6900955a5535b12410cf',
  '7c61c42fc7b657d9cf314d32a4ec458f0647c3aaf360be1b9377857266ec2499',
  '19be171481dc71a0b2803ebcd01dd8b0c5fd5778dee34c0a3cabc948c225f24e',
  '4209a49e44a92ec40a327d3455eb1b1c153ee83d75de1c2be0a12ab18b2ff9de',
  '836c918cb613249eba0483a6b02fa3df3c1c0a89a315ee4d3b88509b83c7ab73',
  '41c7d42f6e61f8fe7f30b1ffa2256aecbc9682be06d18c4a3062043e1a2e547c',
  '5d7e5bdf01b93802bc973345b3a78c038907147625035952a08a115a563b7f81',
  // iOS, LaunchImage.imageset (tre file da 1×1)
  '93ae7d494fad0fb30cbf3ae746a39c4bc7a0f8bbf87fbb587a3f3c01f3c5ce20',
  // Android, mipmap-*/ic_launcher.png
  '6a7c8f0d703e3682108f9662f813302236240d3f8f638bb391e32bfb96055fef',
  'c7c0c0189145e4e32a401c61c9bdc615754b0264e7afae24e834bb81049eaf81',
  'e14aa40904929bf313fded22cf7e7ffcbf1d1aac4263b5ef1be8bfce650397aa',
  '4d470bf22d5c17d84edc5f82516d1ba8a1c09559cd761cefb792f86d9f52b540',
  '3c34e1f298d0c9ea3455d46db6b7759c8211a49e9ec6e44b635fc5c87dfb4180',
  // web
  '7ab2525f4b86b65d3e4c70358a17e5a1aaf6f437f99cbcc046dad73d59bb9015',
  '3dce99077602f70421c1c6b2a240bc9b83d64d86681d45f2154143310c980be3',
  'baccb205ae45f0b421be1657259b4943ac40c95094ab877f3bcbe12cd544dcbe',
  'd2c842e22a9f4ec9d996b23373a905c88d9a203b220c5c151885ad621f974b5c',
  '6aee06cdcab6b2aef74b1734c4778f4421d2da100b0ff9e52b21b55240202929',
  // macOS, AppIcon.appiconset
  '6232e5815af17e25e0268b2fec7aea9e068cc92ec709e9605c2b31df4ff2a313',
  '15591f03f31313af6fd644ed0512106cc04365130b8b73244f1cfa6dddfb4400',
  'cc6928b5adfc00dbf526192e2705dd9af641cdf20ab4c6c7ca7cd4936dca59f0',
  '416efd77cde932d42ef34168da24dd428a495b1f4f34bbbd125a18d2add186a2',
  'ae8c4458e41f1e28b1e851ed87d3268d4a0351ceea427fa2a84cc94ddfb6d4c5',
  '0a91c6c1bf242e54ee179e34629e9ef3e8a6d286c0fce01e302280a8be9277e6',
  '6ad229623498e5f1277800db3ab7cb11faf85eb2569e1213f7d8e55003c07b42',
  // Windows
  'c098d3fc85cacff98b8e69811b48e9f0d852fcee278132d794411d978869cbf8',
};

/// La geometria della mascotte nel mockup
/// (totum-design, src/components/totum/brand.tsx, `Mascot`).
const _bodyPath =
    'M32 9c13.5 0 23 9.3 23 22.4C55 45 45.3 55 32 55S9 45 9 31.4C9 18.3 18.5 9 32 9z';

String _read(String path) => File(path).readAsStringSync();

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).toUpperCase().padLeft(6, '0')}';

/// Un numero come lo scrive lo script (`%g`): intero se è intero.
String _g(num value) =>
    value == value.round() ? value.toInt().toString() : '$value';

/// L'occhio della SVG, un `<rect>` con gli angoli a semicerchio, come lo
/// scrive tool/icons.sh per Android (che non ha `<rect>`): una pastiglia.
String _pill(String rect) {
  double attr(String name) =>
      double.parse(RegExp(' $name="([0-9.]+)"').firstMatch(rect)!.group(1)!);
  final x = attr('x'),
      y = attr('y'),
      w = attr('width'),
      h = attr('height'),
      r = attr('rx');
  return 'M${_g(x)},${_g(y + r)}a${_g(r)},${_g(r)} 0 0 1 ${_g(w)},0'
      'v${_g(h - 2 * r)}a${_g(r)},${_g(r)} 0 0 1 -${_g(w)},0z';
}

/// Il tag `<rect>` dell'occhio con quell'id, nella mascotte.
String _eyeTag(String mascot, String id) =>
    RegExp('<rect id="$id"[^>]*>').firstMatch(mascot)!.group(0)!;

({int width, int height, int colorType}) _png(Uint8List bytes) {
  expect(bytes.sublist(0, 8), <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ], reason: 'non è un PNG');
  expect(String.fromCharCodes(bytes.sublist(12, 16)), 'IHDR');
  final data = ByteData.sublistView(bytes);
  return (
    width: data.getUint32(16),
    height: data.getUint32(20),
    // Dopo larghezza e altezza: la profondità (24) e il tipo (25).
    colorType: bytes[25],
  );
}

/// Il lato di un'immagine PNG, che deve essere quadrata.
int _side(File file) {
  final png = _png(file.readAsBytesSync());
  expect(png.width, png.height, reason: file.path);
  return png.width;
}

/// Un `<color>` di Android, col suo `#`.
String? _androidColor(String xml, String name) => RegExp(
  '<color name="$name">(#[0-9A-Fa-f]{6})</color>',
).firstMatch(xml)?.group(1);

/// I componenti di un colore del catalogo di Xcode (`0xF4`), com'è in Android
/// e nelle SVG: `#F4F3F0`.
String _components(Map<String, dynamic> components) =>
    '#${[
      for (final channel in <String>['red', 'green', 'blue']) components[channel]!.substring(2),
    ].join()}';

/// I file con una di quelle estensioni nelle cartelle (e sottofile).
List<File> _files(Iterable<String> roots, Iterable<String> extensions) =>
    <File>[
      for (final root in roots)
        if (Directory(root).existsSync())
          for (final file in Directory(
            root,
          ).listSync(recursive: true).whereType<File>())
            if (extensions.any(file.path.endsWith)) file,
    ];

/// L'apparenza di una voce del catalogo: `null` per quella normale.
String? _appearance(Map<String, dynamic> entry) =>
    ((entry['appearances'] as List?)?.single as Map<String, dynamic>?)?['value']
        as String?;

void main() {
  group('Nessun file del modello di Flutter', () {
    test('è rimasto com\'era: tutte le impronte sono cambiate', () {
      final files = _files(_templateDirs, <String>['.png', '.ico']);
      // Le icone che ci sono oggi: se l'elenco si svuotasse, la prova non
      // guarderebbe nulla.
      expect(files, hasLength(25));
      expect(_templateHashes, hasLength(32));
      for (final file in files) {
        expect(
          sha256.convert(file.readAsBytesSync()).toString(),
          isNot(isIn(_templateHashes)),
          reason: file.path,
        );
      }
    });

    test('su ogni piattaforma c\'è un\'icona di Totum', () {
      for (final density in _densities.entries) {
        final file = File('$_res/mipmap-${density.key}/ic_launcher.png');
        expect(_side(file), density.value, reason: file.path);
      }
      const sides = <String, int>{
        'web/favicon.png': 32,
        'web/icons/Icon-192.png': 192,
        'web/icons/Icon-512.png': 512,
        'web/icons/Icon-maskable-192.png': 192,
        'web/icons/Icon-maskable-512.png': 512,
        'web/icons/Icon-180.png': 180,
        'linux/runner/resources/app_icon.png': 256,
      };
      for (final entry in sides.entries) {
        expect(_side(File(entry.key)), entry.value, reason: entry.key);
      }
    });
  });

  group('Le sorgenti in assets/brand', () {
    final mascot = _read('$_brand/totum-mascot.svg');
    final icon = _read('$_brand/totum-icon.svg');

    test('la mascotte è quella del mockup, coi colori del tema', () {
      expect(mascot, contains('viewBox="0 0 64 64"'));
      expect(
        mascot,
        contains(
          'id="body" fill="${_hex(TotumColors.dark.primary)}" d="$_bodyPath"',
        ),
      );
      // Gli occhi: due pastiglie verticali, 5 per 11, con gli angoli a
      // semicerchio, a 23 e a 36.
      expect(
        _eyeTag(mascot, 'eye-left'),
        '<rect id="eye-left" fill="${_hex(TotumColors.dark.primaryForeground)}" x="23" y="23" width="5" height="11" rx="2.5"/>',
      );
      expect(
        _eyeTag(mascot, 'eye-right'),
        '<rect id="eye-right" fill="${_hex(TotumColors.dark.primaryForeground)}" x="36" y="23" width="5" height="11" rx="2.5"/>',
      );
      // Il lime e i suoi occhi sono gli stessi nei due temi.
      expect(TotumColors.dark.primary, TotumColors.light.primary);
      expect(
        TotumColors.dark.primaryForeground,
        TotumColors.light.primaryForeground,
      );
    });

    test('l\'icona è la mascotte sulla banda del sito, e non la ripete', () {
      expect(icon, contains('viewBox="0 0 1024 1024"'));
      // Il fondo è la banda scura del sito (`--term`), non il `background` del
      // tema scuro: le icone sono uguali nel chiaro e nello scuro, e il lime
      // sulla banda ha il contrasto che il sito gli dà.
      expect(
        icon,
        contains(
          '<rect width="1024" height="1024" fill="${_hex(totumBand)}"/>',
        ),
      );
      expect(totumBand, isNot(TotumColors.dark.background));
      expect(totumBand, isNot(TotumColors.light.background));
      // La sorgente resta una sola: l'icona cita la mascotte.
      expect(icon, contains('<use href="totum-mascot.svg#mascot"'));
      expect(icon, isNot(contains(_bodyPath)));
      expect(icon, isNot(contains('<path')));
    });
  });

  group('iOS', () {
    test('l\'icona è a dimensione singola, nelle tre apparenze', () {
      final catalog =
          jsonDecode(_read('$_iosIcons/Contents.json')) as Map<String, dynamic>;
      expect(catalog['info'], <String, dynamic>{
        'author': 'xcode',
        'version': 1,
      });
      final images = (catalog['images']! as List).cast<Map<String, dynamic>>();
      // Normale, scura e tinted (iOS 18+). Nel formato multi-dimensione del
      // modello actool le varianti le ignora in silenzio: le misure minori le
      // ricava Xcode da queste.
      expect(
        {
          _appearance(images[0]),
          _appearance(images[1]),
          _appearance(images[2]),
        },
        <String?>{null, 'dark', 'tinted'},
      );
      expect(images, hasLength(3));
      for (final image in images) {
        for (final appearance
            in (image['appearances'] as List?) ?? const <Never>[]) {
          expect(appearance['appearance'], 'luminosity');
        }
        expect(image['idiom'], 'universal');
        expect(image['platform'], 'ios');
        expect(image['size'], '1024x1024');
        final file = File('$_iosIcons/${image['filename']}');
        expect(file.existsSync(), isTrue, reason: file.path);
        final png = _png(file.readAsBytesSync());
        expect((png.width, png.height), (1024, 1024), reason: file.path);
        // Senza canale alfa, com'è l'icona da 1024 che l'App Store accetta
        // (2 = RGB, 6 = RGBA).
        expect(png.colorType, 2, reason: '${file.path} ha la trasparenza');
      }
      // Nessun file fuori catalogo: actool lo segnalerebbe come non assegnato.
      final pngs = Directory(_iosIcons)
          .listSync()
          .where((entry) => entry.path.endsWith('.png'))
          .map((entry) => entry.uri.pathSegments.last)
          .toSet();
      expect(pngs, {for (final image in images) image['filename']});
    });

    test('l\'immagine d\'avvio è la mascotte, in tre misure', () {
      final catalog =
          jsonDecode(_read('$_iosLaunch/Contents.json'))
              as Map<String, dynamic>;
      final images = (catalog['images']! as List).cast<Map<String, dynamic>>();
      expect(
        {for (final image in images) image['scale']},
        <String>{'1x', '2x', '3x'},
      );
      for (final image in images) {
        final file = File('$_iosLaunch/${image['filename']}');
        // 200 pt di lato: il corpo della mascotte è 143,75 pt.
        expect(
          _side(file),
          200 * int.parse((image['scale'] as String)[0]),
          reason: file.path,
        );
        expect(
          _png(file.readAsBytesSync()).colorType,
          6,
          reason: 'ha lo sfondo trasparente',
        );
      }
    });

    test('lo storyboard la mette al centro, sul colore del tema', () {
      final storyboard = _read('ios/Runner/Base.lproj/LaunchScreen.storyboard');
      expect(storyboard, contains('launchScreen="YES"'));
      expect(
        storyboard,
        contains('<color key="backgroundColor" name="TotumBackground"/>'),
      );
      expect(storyboard, contains('image="LaunchImage"'));
      // Al centro, in orizzontale e in verticale.
      expect(
        storyboard,
        contains(
          'firstAttribute="centerX" secondItem="Ze5-6b-2t3" secondAttribute="centerX"',
        ),
      );
      expect(
        storyboard,
        contains(
          'firstAttribute="centerY" secondItem="Ze5-6b-2t3" secondAttribute="centerY"',
        ),
      );
      expect(
        storyboard,
        contains('<image name="LaunchImage" width="200" height="200"/>'),
      );
      // È la schermata d'avvio dell'app.
      final plist = _read('ios/Runner/Info.plist');
      expect(
        plist,
        contains(
          '<key>UILaunchStoryboardName</key>\n\t<string>LaunchScreen</string>',
        ),
      );
    });

    test('il colore d\'avvio è il `background` del tema, chiaro e scuro', () {
      final catalog =
          jsonDecode(_read('$_iosColor/Contents.json')) as Map<String, dynamic>;
      final colors = (catalog['colors']! as List).cast<Map<String, dynamic>>();
      expect(
        {
          for (final color in colors)
            _appearance(color): _components(
              color['color']['components'] as Map<String, dynamic>,
            ),
        },
        <String?, String>{
          null: _hex(TotumColors.light.background),
          'dark': _hex(TotumColors.dark.background),
        },
      );
      for (final color in colors) {
        expect(color['color']['color-space'], 'srgb');
        expect(color['idiom'], 'universal');
      }
    });
  });

  group('macOS', () {
    test('il catalogo nomina file che esistono, della misura giusta', () {
      final catalog =
          jsonDecode(_read('$_macosIcons/Contents.json'))
              as Map<String, dynamic>;
      final images = (catalog['images']! as List).cast<Map<String, dynamic>>();
      expect(images, hasLength(10));
      for (final image in images) {
        expect(image['idiom'], 'mac');
        final file = File('$_macosIcons/${image['filename']}');
        expect(file.existsSync(), isTrue, reason: file.path);
        final side = double.parse((image['size'] as String).split('x').first);
        final scale = int.parse((image['scale'] as String)[0]);
        expect(_side(file), side * scale, reason: file.path);
      }
    });
  });

  group('Android', () {
    final mascot = _read('$_brand/totum-mascot.svg');
    final eyeLeft = _pill(_eyeTag(mascot, 'eye-left'));
    final eyeRight = _pill(_eyeTag(mascot, 'eye-right'));

    test(
      'l\'icona adattiva ha il fondo, il primo piano e la monocromatica',
      () {
        final adaptive = _read('$_res/mipmap-anydpi-v26/ic_launcher.xml');
        expect(
          adaptive,
          contains(
            '<background android:drawable="@color/ic_launcher_background"',
          ),
        );
        expect(
          adaptive,
          contains(
            '<foreground android:drawable="@drawable/ic_launcher_foreground"',
          ),
        );
        // Android 13+: l'icona a tema del launcher.
        expect(
          adaptive,
          contains(
            '<monochrome android:drawable="@drawable/ic_launcher_monochrome"',
          ),
        );
        for (final drawable in <String>[
          'ic_launcher_foreground',
          'ic_launcher_monochrome',
        ]) {
          expect(File('$_res/drawable/$drawable.xml').existsSync(), isTrue);
        }
        expect(
          _read('android/app/src/main/AndroidManifest.xml'),
          contains('android:icon="@mipmap/ic_launcher"'),
        );
      },
    );

    test('i vettori portano la geometria e i colori della SVG', () {
      final foreground = _read('$_res/drawable/ic_launcher_foreground.xml');
      // Il livello è 108 e la mascotte sta al centro (translate 22): il corpo
      // occupa 46 dei 72 dp visibili, come nell'icona di iOS.
      expect(foreground, contains('android:viewportWidth="108"'));
      expect(foreground, contains('android:translateX="22"'));
      expect(
        foreground,
        contains(
          'android:fillColor="#FF${_hex(TotumColors.dark.primary).substring(1)}"',
        ),
      );
      expect(
        foreground,
        contains(
          'android:fillColor="#FF${_hex(TotumColors.dark.primaryForeground).substring(1)}"',
        ),
      );
      expect(foreground, contains('android:pathData="$_bodyPath"'));
      expect(foreground, contains('android:pathData="$eyeLeft"'));
      expect(foreground, contains('android:pathData="$eyeRight"'));

      // Una sola silhouette, con gli occhi come buchi.
      final monochrome = _read('$_res/drawable/ic_launcher_monochrome.xml');
      expect(monochrome, contains('android:fillType="evenOdd"'));
      expect(
        monochrome,
        contains('android:pathData="$_bodyPath $eyeLeft $eyeRight"'),
      );
      expect(
        RegExp(
          'fillColor="#([0-9A-F]+)"',
        ).allMatches(monochrome).map((m) => m.group(1)).toSet(),
        hasLength(1),
      );
    });

    test(
      'l\'icona d\'avvio di Android 12+ è la mascotte, entro il cerchio di 192',
      () {
        final splash = _read('$_res/drawable/ic_splash.xml');
        expect(splash, contains('android:width="288dp"'));
        expect(splash, contains('android:viewportWidth="288"'));
        expect(splash, contains('android:pathData="$_bodyPath"'));
        expect(splash, contains('android:pathData="$eyeLeft"'));
        // Il corpo (46 unità, scalato) sta nei 192 dp che il sistema mostra.
        final scale = double.parse(
          RegExp('android:scaleX="([0-9.]+)"').firstMatch(splash)!.group(1)!,
        );
        expect(46 * scale, lessThan(192));
      },
    );

    test('lo sfondo d\'avvio è il `background` del tema, chiaro e scuro', () {
      expect(
        _androidColor(
          _read('$_res/values/colors.xml'),
          'totum_splash_background',
        ),
        _hex(TotumColors.light.background),
      );
      expect(
        _androidColor(
          _read('$_res/values-night/colors.xml'),
          'totum_splash_background',
        ),
        _hex(TotumColors.dark.background),
      );
      // Il fondo dell'icona non cambia col tema del telefono: è la banda del
      // sito, uguale nel chiaro e nello scuro.
      expect(
        _androidColor(
          _read('$_res/values/colors.xml'),
          'ic_launcher_background',
        ),
        _hex(totumBand),
      );
    });

    test('Android 12+ legge sfondo e icona dal tema, col chiaro e con lo scuro', () {
      // Fra values-night e values-v31 il sistema sceglie values-night: senza la
      // copia in values-night-v31, al buio questi attributi non si leggerebbero.
      for (final folder in <String>['values-v31', 'values-night-v31']) {
        final styles = _read('$_res/$folder/styles.xml');
        expect(
          styles,
          contains(
            '<item name="android:windowSplashScreenBackground">@color/totum_splash_background</item>',
          ),
          reason: folder,
        );
        expect(
          styles,
          contains(
            '<item name="android:windowSplashScreenAnimatedIcon">@drawable/ic_splash</item>',
          ),
          reason: folder,
        );
        expect(
          styles,
          contains(
            '<item name="android:windowBackground">@drawable/launch_background</item>',
          ),
          reason: folder,
        );
      }
      // Prima di Android 12, e appena la finestra dell'attività appare, lo
      // sfondo è lo stesso colore con la stessa mascotte al centro.
      for (final file in <String>[
        'drawable/launch_background.xml',
        'drawable-v21/launch_background.xml',
      ]) {
        final background = _read('$_res/$file');
        expect(
          background,
          contains('<item android:drawable="@color/totum_splash_background"'),
          reason: file,
        );
        // Senza gravity il vettore si stenderebbe a tutta la finestra.
        expect(background, contains('android:drawable="@drawable/ic_splash"'));
        expect(background, contains('android:gravity="center"'), reason: file);
      }
      for (final folder in <String>['values', 'values-night']) {
        final styles = _read('$_res/$folder/styles.xml');
        expect(
          styles,
          contains(
            '<item name="android:windowBackground">@drawable/launch_background</item>',
          ),
          reason: folder,
        );
        expect(
          styles,
          contains(
            '<item name="android:windowBackground">@color/totum_splash_background</item>',
          ),
          reason: folder,
        );
      }
    });
  });

  group('web', () {
    test('il manifest dice Totum, coi colori del tema, e le icone ci sono', () {
      final manifest =
          jsonDecode(_read('web/manifest.json')) as Map<String, dynamic>;
      expect(manifest['name'], 'Totum');
      expect(manifest['short_name'], 'Totum');
      // Il fondo dell'icona; la barra del browser segue il tema in index.html.
      expect(
        (manifest['theme_color'] as String).toUpperCase(),
        _hex(TotumColors.dark.background),
      );
      expect(
        (manifest['background_color'] as String).toUpperCase(),
        _hex(TotumColors.dark.background),
      );
      expect(
        _read('web/manifest.json').toLowerCase(),
        isNot(contains('flutter')),
      );

      final icons = (manifest['icons']! as List).cast<Map<String, dynamic>>();
      expect(icons, isNotEmpty);
      for (final icon in icons) {
        final file = File('web/${icon['src']}');
        expect(
          _side(file),
          int.parse((icon['sizes'] as String).split('x').first),
          reason: file.path,
        );
        expect(icon['type'], 'image/png');
      }
      expect(icons.map((icon) => icon['purpose']), contains('maskable'));
    });

    test('la pagina nomina Totum, le icone e i colori del tema', () {
      final page = _read('web/index.html');
      expect(page, contains('<title>Totum</title>'));
      expect(page, contains('apple-mobile-web-app-title" content="Totum"'));
      expect(page, contains('href="favicon.png"'));
      expect(page, contains('rel="manifest" href="manifest.json"'));
      expect(
        page,
        contains('rel="apple-touch-icon" href="icons/Icon-180.png"'),
      );
      expect(page, contains('content="${_hex(TotumColors.light.background)}"'));
      expect(page, contains('content="${_hex(TotumColors.dark.background)}"'));
      expect(page, isNot(contains('totum_flutter')));
      expect(page, isNot(contains('A new Flutter project')));
    });
  });

  group('Windows e Linux', () {
    test('il .ico di Windows ha le misure da 16 a 256', () {
      final sides = [
        for (final frame in _icoFrames(
          File('windows/runner/resources/app_icon.ico').readAsBytesSync(),
        ))
          frame.side,
      ];
      expect(sides, containsAll(<int>[16, 32, 48, 256]));
    });

    test('Linux dà l\'icona alla finestra e la porta nel bundle', () {
      expect(
        _read('linux/CMakeLists.txt'),
        contains('install(FILES "runner/resources/app_icon.png"'),
      );
      expect(
        _read('linux/runner/my_application.cc'),
        contains('gtk_window_set_icon_from_file('),
      );
    });
  });

  testWidgets('ogni icona ha dentro la mascotte', (tester) async {
    // Le misure giuste non bastano: una piastrella scura senza mascotte avrebbe
    // la misura giusta (è successo, con un riferimento che il rasterizzatore non
    // caricava). Si decodificano le immagini e si contano i pixel di lime: il
    // corpo occupa fra un decimo e la metà di ogni icona.
    final ico = File('windows/runner/resources/app_icon.ico').readAsBytesSync();
    final images = <String, Uint8List>{
      '$_iosIcons/AppIcon.png': File(
        '$_iosIcons/AppIcon.png',
      ).readAsBytesSync(),
      '$_iosIcons/AppIcon-dark.png': File(
        '$_iosIcons/AppIcon-dark.png',
      ).readAsBytesSync(),
      for (final size in <int>[16, 32, 64, 512, 1024])
        '$_macosIcons/app_icon_$size.png': File(
          '$_macosIcons/app_icon_$size.png',
        ).readAsBytesSync(),
      for (final density in _densities.keys)
        '$_res/mipmap-$density/ic_launcher.png': File(
          '$_res/mipmap-$density/ic_launcher.png',
        ).readAsBytesSync(),
      'web/favicon.png': File('web/favicon.png').readAsBytesSync(),
      'web/icons/Icon-192.png': File(
        'web/icons/Icon-192.png',
      ).readAsBytesSync(),
      'web/icons/Icon-maskable-512.png': File(
        'web/icons/Icon-maskable-512.png',
      ).readAsBytesSync(),
      'linux/runner/resources/app_icon.png': File(
        'linux/runner/resources/app_icon.png',
      ).readAsBytesSync(),
    };
    for (final entry in images.entries) {
      final rgba = await _decode(tester, entry.value);
      final lime = _share(rgba, _isLime);
      expect(lime, greaterThan(0.10), reason: entry.key);
      expect(lime, lessThan(0.50), reason: entry.key);
    }
    // I fotogrammi dell'.ico: bitmap BGRA non compresse, dal fondo in su.
    final frames = _icoFrames(ico);
    expect(frames, hasLength(6));
    for (final frame in frames) {
      final rgba = _bmpRgba(frame.bytes);
      final lime = _share(rgba, _isLime);
      expect(lime, greaterThan(0.10), reason: 'fotogramma da ${frame.side}');
      expect(lime, lessThan(0.50), reason: 'fotogramma da ${frame.side}');
      // Gli angoli sono trasparenti: è una piastrella, non un quadrato pieno.
      expect(rgba[3], 0, reason: 'fotogramma da ${frame.side}');
      expect(
        rgba[(rgba.length - 4) + 3],
        0,
        reason: 'fotogramma da ${frame.side}',
      );
    }

    // L'immagine d'avvio è la mascotte da sola: il corpo è un cerchio di raggio
    // 23 in un quadrato da 64 (40%, meno gli occhi), e fuori è trasparente.
    for (final scale in <String>['', '@2x', '@3x']) {
      final rgba = await _decode(
        tester,
        File('$_iosLaunch/LaunchImage$scale.png').readAsBytesSync(),
      );
      expect(
        _share(rgba, _isLime),
        greaterThan(0.30),
        reason: 'LaunchImage$scale',
      );
      expect(
        _share(rgba, _isEye),
        greaterThan(0.015),
        reason: 'LaunchImage$scale',
      );
      expect(
        _share(rgba, (r, g, b, a) => a < 128),
        greaterThan(0.50),
        reason: 'LaunchImage$scale',
      );
    }

    // La tinted è in scala di grigi: il corpo è chiaro, il fondo scuro.
    final tinted = await _decode(
      tester,
      File('$_iosIcons/AppIcon-tinted.png').readAsBytesSync(),
    );
    expect(
      _share(
        tinted,
        (r, g, b, a) =>
            a > 200 && r > 200 && (r - g).abs() < 4 && (r - b).abs() < 4,
      ),
      greaterThan(0.20),
    );
    expect(_share(tinted, _isLime), 0);
  });

  testWidgets('la SVG è la mascotte che l\'app disegna', (tester) async {
    const side = 256;
    final painter = await _render(tester, Mascot(size: side.toDouble()));
    final svg = await _render(
      tester,
      SvgPicture.string(
        File('$_brand/totum-mascot.svg').readAsStringSync(),
        width: side.toDouble(),
        height: side.toDouble(),
      ),
    );
    // Ogni pixel in una classe: fuori, corpo, occhio. I due rasterizzatori
    // sfumano i bordi in modo diverso, quindi si contano i pixel d'accordo
    // invece di pretendere la perfezione.
    var agree = 0;
    var eyes = 0;
    for (var pixel = 0; pixel < side * side; pixel++) {
      final a = _classOf(painter, pixel * 4);
      if (a == _classOf(svg, pixel * 4)) agree++;
      if (a == 2) eyes++;
    }
    // Gli occhi ci sono, e sono due pastiglie di 5 × 11 su 64: circa 110
    // pixel per 256 di lato.
    expect(eyes, greaterThan(60));
    expect(agree / (side * side), greaterThan(0.97));
  });
}

/// I fotogrammi di un `.ico`: il lato (lo zero vale 256) e i byte dell'immagine.
List<({int side, Uint8List bytes})> _icoFrames(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  expect(data.getUint16(0, Endian.little), 0, reason: 'riservato');
  expect(data.getUint16(2, Endian.little), 1, reason: 'non è un .ico');
  final count = data.getUint16(4, Endian.little);
  return <({int side, Uint8List bytes})>[
    for (var i = 0; i < count; i++)
      (
        side: bytes[6 + 16 * i] == 0 ? 256 : bytes[6 + 16 * i],
        bytes: Uint8List.sublistView(
          bytes,
          data.getUint32(18 + 16 * i, Endian.little),
          data.getUint32(18 + 16 * i, Endian.little) +
              data.getUint32(14 + 16 * i, Endian.little),
        ),
      ),
  ];
}

/// Un fotogramma BMP a 32 bit di un `.ico`, come RGBA dal fondo in su.
Uint8List _bmpRgba(Uint8List bmp) {
  final header = ByteData.sublistView(bmp);
  final headerSize = header.getUint32(0, Endian.little);
  final width = header.getInt32(4, Endian.little);
  // In un `.ico` l'altezza è raddoppiata: bitmap più la maschera.
  final height = header.getInt32(8, Endian.little) ~/ 2;
  expect(header.getUint16(14, Endian.little), 32, reason: 'BGRA a 32 bit');
  expect(bmp.length, greaterThanOrEqualTo(headerSize + width * height * 4));
  final rgba = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    final src = headerSize + (height - 1 - y) * width * 4;
    final dst = y * width * 4;
    for (var x = 0; x < width; x++) {
      rgba[dst + 4 * x] = bmp[src + 4 * x + 2];
      rgba[dst + 4 * x + 1] = bmp[src + 4 * x + 1];
      rgba[dst + 4 * x + 2] = bmp[src + 4 * x];
      rgba[dst + 4 * x + 3] = bmp[src + 4 * x + 3];
    }
  }
  return rgba;
}

/// Decodifica un'immagine (PNG) in RGBA.
Future<Uint8List> _decode(WidgetTester tester, Uint8List bytes) async =>
    (await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData();
      frame.image.dispose();
      return data!.buffer.asUint8List();
    }))!;

typedef _Pixel = bool Function(int r, int g, int b, int a);

/// La frazione di pixel che soddisfano [pixel].
double _share(Uint8List rgba, _Pixel pixel) {
  var count = 0;
  final total = rgba.length ~/ 4;
  for (var i = 0; i < total; i++) {
    if (pixel(rgba[4 * i], rgba[4 * i + 1], rgba[4 * i + 2], rgba[4 * i + 3])) {
      count++;
    }
  }
  return count / total;
}

/// Il lime del corpo (#C6F91F).
bool _isLime(int r, int g, int b, int a) =>
    a > 200 && r > 170 && g > 190 && b < 130;

/// Il quasi-nero degli occhi (#161616), su fondo trasparente.
bool _isEye(int r, int g, int b, int a) =>
    a > 200 && r < 40 && g < 40 && b < 40;

/// Rende un widget quadrato, di [side] pixel, in un'immagine RGBA senza lo
/// sfondo: il colore del tema è quello scuro, com'è l'icona.
Future<Uint8List> _render(
  WidgetTester tester,
  Widget widget, {
  int side = 256,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTotumTheme(TotumColors.dark),
      home: Scaffold(
        body: Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: side.toDouble(),
              height: side.toDouble(),
              child: widget,
            ),
          ),
        ),
      ),
    ),
  );
  for (var i = 0; i < 5; i++) {
    await tester.pump();
  }
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = (await tester.runAsync(() => boundary.toImage(pixelRatio: 1)))!;
  final data = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  return data!.buffer.asUint8List();
}

/// 0 fuori, 1 corpo (lime), 2 occhio (scuro).
int _classOf(Uint8List rgba, int i) {
  if (rgba[i + 3] < 128) return 0;
  return rgba[i + 1] > 128 ? 1 : 2;
}
