// Il contrasto dei colori del tema, calcolato come WCAG 2.2. Ogni colore che
// si usa come testo sta sopra ogni fondo del suo tema con almeno 4,5:1 (AA),
// anche dentro la propria tinta — le ricevute colorate, il tasto distruttivo —
// e sopra il lime sta solo l'inchiostro del lime. I colori degli stati restano
// poi distinguibili a coppie, in ciascun tema: qui sotto la soglia c'è la
// palette di prima, che li teneva a due passi l'uno dall'altro.
//
// Il calcolo segue la composizione di Flutter: una tinta al 12% sopra una
// superficie è `Color.alphaBlend`, nello spazio sRGB.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/theme/contrast.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/data/agent_looks.dart';
import 'package:totum_flutter/widgets/brand.dart';

/// Il lime di Totum e il suo inchiostro, fissati: sono la sua identità.
const Color _lime = Color(0xFFC6F91F);
const Color _limeInk = Color(0xFF0B0F0E);

/// L'alfa vera delle ricevute colorate (`NoticeCard`, `StartNoticeCard`).
const double _noticeTint = 0.12;

/// L'alfa vera dell'avviso del collegamento (`ConnectionBanner`).
const double _bannerTint = 0.14;

/// L'alfa vera del tasto distruttivo a riposo (`TotumKeyVariant.danger`).
const double _dangerTint = 0.15;

const double _aa = 4.5;

/// I tre fondi su cui si scrive, con il loro nome per i messaggi.
Map<String, Color> _surfaces(TotumColors c) => <String, Color>{
      'background': c.background,
      'card': c.card,
      'popover': c.popover,
      'waitCard': c.waitCard,
    };

Map<String, Color> _textColors(TotumColors c) => <String, Color>{
      'foreground': c.foreground,
      'mutedForeground': c.mutedForeground,
      'accentInk': c.accentInk,
      'destructive': c.destructive,
      'stWorking': c.stWorking,
      'stApproval': c.stApproval,
      'stInput': c.stInput,
      'stDone': c.stDone,
      'stError': c.stError,
      'stPaused': c.stPaused,
      'stOffline': c.stOffline,
    };

Map<String, Color> _states(TotumColors c) => <String, Color>{
      for (final status in Status.values) status.name: statusColor(status, c),
    };

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

void _expectAtLeast(double ratio, double minimum, String because) {
  expect(
    ratio,
    greaterThanOrEqualTo(minimum),
    reason: '$because: $ratio è sotto $minimum',
  );
}

/// Le coppie di una mappa, nell'ordine: per i confronti a due a due.
List<(String, String, Color, Color)> _pairs(Map<String, Color> colors) {
  final names = colors.keys.toList();
  return <(String, String, Color, Color)>[
    for (var i = 0; i < names.length; i++)
      for (var j = i + 1; j < names.length; j++)
        (names[i], names[j], colors[names[i]]!, colors[names[j]]!),
  ];
}

void main() {
  test('il simbolo di un agente, di ogni colore, si vede sul fondo e sulle '
      'schede', () {
    for (final theme in <TotumColors>[TotumColors.light, TotumColors.dark]) {
      for (final tint in AgentTint.values) {
        final mark = tint.on(theme);
        for (final under in <Color>[
          theme.background,
          theme.card,
          theme.waitCard,
        ]) {
          expect(contrastRatio(mark, under), greaterThanOrEqualTo(3),
              reason: '${tint.name}, tema scuro: ${theme.isDark}');
        }
      }
    }
  });

  for (final (String name, TotumColors colors) in <(String, TotumColors)>[
    ('chiaro', TotumColors.light),
    ('scuro', TotumColors.dark),
  ]) {
    final surfaces = _surfaces(colors);

    group('tema $name', () {
      for (final accent in AccentChoice.values) {
        test('l\'accento ${accent.name} si legge, e non tocca gli stati', () {
          final chosen = accent.on(colors);
          _expectAtLeast(
            contrastRatio(chosen.primaryForeground, chosen.primary),
            _aa,
            'testo sul tasto',
          );
          for (final surface in <String, Color>{
            ..._surfaces(chosen),
            'secondary': chosen.secondary,
          }.entries) {
            // Come testo, e come bordo di ciò che è scelto.
            _expectAtLeast(
              contrastRatio(chosen.accentInk, surface.value),
              _aa,
              'accentInk su ${surface.key}',
            );
          }
          expect(_states(chosen), _states(colors));
        });
      }

      test('ogni colore che si usa come testo sta sopra ogni fondo (AA)', () {
        for (final entry in _textColors(colors).entries) {
          for (final surface in surfaces.entries) {
            _expectAtLeast(
              contrastRatio(entry.value, surface.value),
              _aa,
              '${entry.key} (${_hex(entry.value)}) su ${surface.key}',
            );
          }
        }
      });

      test('il testo attenuato sta anche sulle superfici di secondo livello',
          () {
        for (final (String surface, Color value) in <(String, Color)>[
          ('secondary', colors.secondary),
          ('accent', colors.accent),
        ]) {
          _expectAtLeast(
            contrastRatio(colors.mutedForeground, value),
            _aa,
            'mutedForeground su $surface',
          );
          _expectAtLeast(
            contrastRatio(colors.secondaryForeground, value),
            _aa,
            'secondaryForeground su $surface',
          );
          _expectAtLeast(
            contrastRatio(colors.accentForeground, value),
            _aa,
            'accentForeground su $surface',
          );
        }
      });

      test('sopra il lime sta il suo inchiostro, e null\'altro', () {
        _expectAtLeast(
          contrastRatio(colors.primaryForeground, colors.primary),
          _aa,
          'primaryForeground su primary',
        );
        // Nel tema chiaro il lime come testo non si legge su nessun fondo:
        // è il motivo di `accentInk`. Nello scuro si legge, e l'inchiostro
        // d'accento è il lime più chiaro che il sito usa sulla banda scura.
        for (final surface in surfaces.values) {
          if (!colors.isDark) {
            expect(
              contrastRatio(colors.primary, surface),
              lessThan(3),
              reason: 'il lime su ${_hex(surface)} si legge: accentInk non serve',
            );
          }
          _expectAtLeast(
            contrastRatio(colors.accentInk, surface),
            _aa,
            'accentInk su ${_hex(surface)}',
          );
        }
        _expectAtLeast(
          contrastRatio(colors.destructiveForeground, colors.destructive),
          _aa,
          'destructiveForeground su destructive',
        );
      });

      test('le ricevute colorate: il testo nella propria tinta resta AA', () {
        // `NoticeCard` e `StartNoticeCard`: errore, incerto e riuscito.
        for (final (String tone, Color value) in <(String, Color)>[
          ('errore', colors.stError),
          ('incerto', colors.stApproval),
          ('riuscito', colors.stDone),
        ]) {
          for (final surface in surfaces.entries) {
            _expectAtLeast(
              contrastRatio(
                value,
                tintedOver(value, surface.value, _noticeTint),
              ),
              _aa,
              'ricevuta $tone dentro la sua tinta su ${surface.key}',
            );
          }
        }
      });

      test('l\'avviso del collegamento e il tasto distruttivo a riposo', () {
        // `ConnectionBanner`: attenzione, oppure l'errore quando serve
        // associare di nuovo.
        for (final (String tone, Color value) in <(String, Color)>[
          ('attenzione', colors.stApproval),
          ('errore', colors.stError),
        ]) {
          for (final surface in surfaces.entries) {
            _expectAtLeast(
              contrastRatio(
                value,
                tintedOver(value, surface.value, _bannerTint),
              ),
              _aa,
              'avviso $tone dentro la sua tinta su ${surface.key}',
            );
          }
        }
        for (final surface in surfaces.entries) {
          _expectAtLeast(
            contrastRatio(
              colors.destructive,
              tintedOver(colors.destructive, surface.value, _dangerTint),
            ),
            _aa,
            'tasto distruttivo su ${surface.key}',
          );
        }
      });

      test('la fascia scura dei comandi, in entrambi i temi', () {
        // Il comando, il testo attenuato che lo precede e le tinte
        // del rischio: sopra `device` valgono i colori del tema scuro.
        _expectAtLeast(
          contrastRatio(bandColors.foreground, colors.device),
          _aa,
          'il comando sulla fascia',
        );
        _expectAtLeast(
          contrastRatio(colors.onDevice, colors.device),
          _aa,
          'il testo attenuato sulla fascia',
        );
        _expectAtLeast(
          contrastRatio(bandColors.stDone, colors.device),
          _aa,
          'rischio basso sulla fascia',
        );
        _expectAtLeast(
          contrastRatio(bandColors.stApproval, colors.device),
          _aa,
          'rischio medio sulla fascia',
        );
        // Le tinte di stato del tema chiaro, sul fondo scuro della fascia,
        // non arrivano al contrasto da testo: per questo `bandColors`.
        if (!colors.isDark) {
          expect(
            contrastRatio(colors.stDone, colors.device),
            lessThan(_aa),
            reason: 'le tinte del tema chiaro si leggono sulla fascia: '
                'bandColors non servirebbe',
          );
          expect(
            contrastRatio(colors.stApproval, colors.device),
            lessThan(_aa),
            reason: 'l\'ambra del tema chiaro si legge sulla fascia',
          );
        }
      });

      test('i glifi degli stati si vedono su ogni fondo (3:1) e sono distinguibili',
          () {
        final states = _states(colors);
        for (final entry in states.entries) {
          for (final surface in surfaces.entries) {
            _expectAtLeast(
              contrastRatio(entry.value, surface.value),
              3,
              'glifo ${entry.key} su ${surface.key}',
            );
          }
        }
        // Chi aspetta la persona ha un colore solo, e così chi non dice nulla:
        // la differenza la fa la parola. Fra gruppi diversi la distanza
        // percepita (CIEDE2000) sta sopra 6.
        expect(colors.stInput, colors.stApproval);
        expect(colors.stOffline, colors.stPaused);
        final groups = <String, Color>{
          for (final status in <Status>[
            Status.approval,
            Status.working,
            Status.completed,
            Status.error,
            Status.paused,
          ])
            status.name: states[status.name]!,
        };
        for (final (a, b, ca, cb) in _pairs(groups)) {
          expect(
            _deltaE2000(ca, cb),
            greaterThanOrEqualTo(6),
            reason: '$a (${_hex(ca)}) e $b (${_hex(cb)}) si assomigliano',
          );
        }
        // I colori degli stati non sono gli stessi nei due temi.
        final other = colors.isDark ? TotumColors.light : TotumColors.dark;
        expect(colors.stWorking, isNot(other.stWorking));
        expect(colors.stApproval, isNot(other.stApproval));
      });
    });
  }

  test('la palette è quella del disegno approvato il 24 dicembre 2026', () {
    for (final colors in <TotumColors>[TotumColors.light, TotumColors.dark]) {
      expect(colors.primary, _lime);
      expect(colors.primaryForeground, _limeInk);
    }
    expect(totumLime, _lime, reason: 'il logo resta sempre verde');
    const light = TotumColors.light;
    const dark = TotumColors.dark;
    final expected = <(String, Color, int)>[
      ('fondo', light.background, 0xF3F4F2),
      ('scheda', light.card, 0xFFFFFF),
      ('secondario', light.secondary, 0xE4E8E3),
      ('bordo', light.border, 0xD3D9D3),
      ('testo', light.foreground, 0x0F1513),
      ('tenue', light.mutedForeground, 0x4D5953),
      ('ambra', light.stApproval, 0x835500),
      ('in attesa', light.waitCard, 0xFFF3D4),
      ('al lavoro', light.stWorking, 0x1A5AA6),
      ('finito', light.stDone, 0x1C6E31),
      ('fermo', light.stError, 0xAB2F1D),
      ('accento come testo', light.accentInk, 0x435800),
      ('fondo', dark.background, 0x0E1110),
      ('scheda', dark.card, 0x1B201E),
      ('secondario', dark.secondary, 0x2A312E),
      ('bordo', dark.border, 0x333B37),
      ('testo', dark.foreground, 0xF5F7F5),
      ('tenue', dark.mutedForeground, 0xB3BCB7),
      ('ambra', dark.stApproval, 0xFFC857),
      ('in attesa', dark.waitCard, 0x28241A),
      ('al lavoro', dark.stWorking, 0x8CC4FF),
      ('finito', dark.stDone, 0x8BE394),
      ('fermo', dark.stError, 0xFF9F90),
      ('accento come testo', dark.accentInk, 0xC6F91F),
    ];
    for (final (name, color, rgb) in expected) {
      expect(color, Color(0xFF000000 | rgb), reason: name);
    }
    expect(light.isDark, isFalse);
    expect(dark.isDark, isTrue);
  });

  test('i testi hanno tre grandezze, e tre misure fra cui scegliere', () {
    expect(
      <(double, double, double)>[
        for (final size in TextSizeChoice.values)
          (size.type.title, size.type.body, size.type.small),
      ],
      <(double, double, double)>[(16, 15, 13), (20, 18, 15), (23, 21, 17)],
    );
  });

  test('CIEDE2000 dà i valori di riferimento di Sharma, Wu e Dalal', () {
    // Le prime coppie della tabella del documento complementare, con le
    // etichette della distanza attesa.
    const cases = <(List<double>, List<double>, double)>[
      ([50.0000, 2.6772, -79.7751], [50.0000, 0.0000, -82.7485], 2.0425),
      ([50.0000, 3.1571, -77.2803], [50.0000, 0.0000, -82.7485], 2.8615),
      ([50.0000, 2.8361, -74.0200], [50.0000, 0.0000, -82.7485], 3.4412),
      ([50.0000, -1.3802, -84.2814], [50.0000, 0.0000, -82.7485], 1.0000),
      ([50.0000, 2.5000, 0.0000], [73.0000, 25.0000, -18.0000], 27.1492),
      ([50.0000, 2.5000, 0.0000], [61.0000, -5.0000, 29.0000], 22.8977),
      ([50.0000, 2.5000, 0.0000], [56.0000, -27.0000, -3.0000], 31.9030),
      ([50.0000, 2.5000, 0.0000], [58.0000, 24.0000, 15.0000], 19.4535),
      ([2.0776, 0.0795, -1.1350], [0.9033, -0.0636, -0.5514], 0.9082),
    ];
    for (final (a, b, expected) in cases) {
      expect(
        _deltaE2000Lab(a[0], a[1], a[2], b[0], b[1], b[2]),
        closeTo(expected, 0.0001),
        reason: '$a e $b',
      );
    }
  });

  test('lerp e copyWith portano anche i token nuovi', () {
    const c = TotumColors.light;
    expect(c.copyWith(accentInk: _lime).accentInk, _lime);
    expect(c.copyWith(onDevice: _lime).onDevice, _lime);
    final mid = c.lerp(TotumColors.dark, 0.5);
    expect(mid.accentInk, Color.lerp(c.accentInk, TotumColors.dark.accentInk, 0.5));
    expect(mid.onDevice, Color.lerp(c.onDevice, TotumColors.dark.onDevice, 0.5));
    expect(mid.device, Color.lerp(c.device, TotumColors.dark.device, 0.5));
    // Senza l'estensione si resta dov'eravamo.
    expect(identical(c.lerp(null, 0.5), c), isTrue);
  });
}

/// La distanza percepita fra due colori, CIEDE2000 (Sharma, Wu e Dalal, 2005).
double _deltaE2000(Color first, Color second) {
  final (l1, a1, b1) = _lab(first);
  final (l2, a2, b2) = _lab(second);
  return _deltaE2000Lab(l1, a1, b1, l2, a2, b2);
}

double _deltaE2000Lab(
  double l1,
  double a1,
  double b1,
  double l2,
  double a2,
  double b2,
) {
  final c1 = math.sqrt(a1 * a1 + b1 * b1);
  final c2 = math.sqrt(a2 * a2 + b2 * b2);
  final cBar = (c1 + c2) / 2;
  final c7 = math.pow(cBar, 7).toDouble();
  final g = 0.5 * (1 - math.sqrt(c7 / (c7 + math.pow(25, 7))));
  final a1p = (1 + g) * a1;
  final a2p = (1 + g) * a2;
  final c1p = math.sqrt(a1p * a1p + b1 * b1);
  final c2p = math.sqrt(a2p * a2p + b2 * b2);
  double hue(double a, double b) =>
      (a == 0 && b == 0) ? 0 : _degrees(math.atan2(b, a)) % 360;
  final h1p = hue(a1p, b1);
  final h2p = hue(a2p, b2);
  final dLp = l2 - l1;
  final dCp = c2p - c1p;
  double dhp = 0;
  if (c1p * c2p != 0) {
    dhp = h2p - h1p;
    if (dhp > 180) {
      dhp -= 360;
    } else if (dhp < -180) {
      dhp += 360;
    }
  }
  final dHp = 2 * math.sqrt(c1p * c2p) * _sin(dhp / 2);
  final lBarP = (l1 + l2) / 2;
  final cBarP = (c1p + c2p) / 2;
  final double hBarP;
  if (c1p * c2p == 0) {
    hBarP = h1p + h2p;
  } else if ((h1p - h2p).abs() <= 180) {
    hBarP = (h1p + h2p) / 2;
  } else if (h1p + h2p < 360) {
    hBarP = (h1p + h2p + 360) / 2;
  } else {
    hBarP = (h1p + h2p - 360) / 2;
  }
  final t = 1 -
      0.17 * _cos(hBarP - 30) +
      0.24 * _cos(2 * hBarP) +
      0.32 * _cos(3 * hBarP + 6) -
      0.20 * _cos(4 * hBarP - 63);
  final dTheta = 30 * math.exp(-math.pow((hBarP - 275) / 25, 2));
  final cBarP7 = math.pow(cBarP, 7).toDouble();
  final rc = 2 * math.sqrt(cBarP7 / (cBarP7 + math.pow(25, 7)));
  final sl = 1 +
      0.015 * math.pow(lBarP - 50, 2) / math.sqrt(20 + math.pow(lBarP - 50, 2));
  final sc = 1 + 0.045 * cBarP;
  final sh = 1 + 0.015 * cBarP * t;
  final rt = -_sin(2 * dTheta) * rc;
  return math.sqrt(
    math.pow(dLp / sl, 2) +
        math.pow(dCp / sc, 2) +
        math.pow(dHp / sh, 2) +
        rt * (dCp / sc) * (dHp / sh),
  );
}

double _degrees(double radians) => radians * 180 / math.pi;
double _sin(double degrees) => math.sin(degrees * math.pi / 180);
double _cos(double degrees) => math.cos(degrees * math.pi / 180);

/// Il colore in CIELAB (D65), come una terna (L, a, b).
(double, double, double) _lab(Color c) {
  final argb = c.toARGB32();
  final r = _linearize((argb >> 16) & 0xFF);
  final g = _linearize((argb >> 8) & 0xFF);
  final b = _linearize(argb & 0xFF);
  final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
  final y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final z = (0.0193 * r + 0.1193 * g + 0.9505 * b) / 1.08883;
  final fx = _f(x);
  final fy = _f(y);
  final fz = _f(z);
  return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
}

double _linearize(int channel) {
  final v = channel / 255.0;
  return v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
}

double _f(double t) => t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
