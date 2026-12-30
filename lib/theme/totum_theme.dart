import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n/l10n.dart';
import '../state/app_settings.dart';

/// Tema dell'app scelto dalla persona.
enum AppTheme {
  light,
  dark,
  system;

  /// Nome dell'opzione nelle impostazioni.
  String label(AppLocalizations l10n) => switch (this) {
        AppTheme.light => l10n.themeLight,
        AppTheme.dark => l10n.themeDark,
        AppTheme.system => l10n.themeSystem,
      };

  ThemeMode get themeMode => switch (this) {
        AppTheme.light => ThemeMode.light,
        AppTheme.dark => ThemeMode.dark,
        AppTheme.system => ThemeMode.system,
      };
}

/// Tema corrente dell'app, dalle impostazioni salvate.
final appThemeProvider = NotifierProvider<AppThemeNotifier, AppTheme>(
  AppThemeNotifier.new,
);

class AppThemeNotifier extends Notifier<AppTheme> {
  @override
  AppTheme build() =>
      ref.watch(appSettingsProvider.select((settings) => settings.theme));
}

/// Il fondo delle icone dell'app e della fascia dei comandi nel tema chiaro.
const Color totumBand = Color(0xFF161616);

/// Il verde di Totum e il suo inchiostro. Il logo resta sempre così, anche
/// quando la persona sceglie un altro colore per i pulsanti.
const Color totumLime = Color(0xFFC6F91F);
const Color totumLimeInk = Color(0xFF0B0F0E);

/// Il colore dei pulsanti, degli interruttori e delle scelte.
enum AccentChoice {
  lime(totumLime, totumLimeInk, onDark: totumLime, onLight: Color(0xFF435800)),
  blue(
    Color(0xFF6AA8FF),
    Color(0xFF07162B),
    onDark: Color(0xFF8FBDFF),
    onLight: Color(0xFF1A56B8),
  ),
  violet(
    Color(0xFFB79BFF),
    Color(0xFF170B33),
    onDark: Color(0xFFC4ADFF),
    onLight: Color(0xFF6338C9),
  ),
  mint(
    Color(0xFF5FE0B0),
    Color(0xFF06231A),
    onDark: Color(0xFF6FE5B9),
    onLight: Color(0xFF0B6547),
  ),
  coral(
    Color(0xFFFF9076),
    Color(0xFF2B0D05),
    onDark: Color(0xFFFF9F88),
    onLight: Color(0xFFA8361A),
  ),
  pink(
    Color(0xFFFF9CC9),
    Color(0xFF2F0A1C),
    onDark: Color(0xFFFFAAD1),
    onLight: Color(0xFFA82A69),
  ),

  /// Bianco o nero, secondo il tema.
  neutral(null, null);

  const AccentChoice(this._fill, this._ink, {Color? onDark, Color? onLight})
    : _onDark = onDark,
      _onLight = onLight;

  final Color? _fill;
  final Color? _ink;
  final Color? _onDark;
  final Color? _onLight;

  /// Il fondo di un tasto con i colori [colors].
  Color fill(TotumColors colors) => _fill ?? colors.foreground;

  /// Gli stessi colori con questo accento.
  TotumColors on(TotumColors colors) => colors.copyWith(
    primary: fill(colors),
    primaryForeground:
        _ink ?? (colors.isDark ? colors.background : const Color(0xFFFFFFFF)),
    accentInk: (colors.isDark ? _onDark : _onLight) ?? colors.foreground,
  );
}

/// I token cromatici dell'app, dal disegno approvato il 24 dicembre 2026.
///
/// Tre regole valgono per tutti:
///
/// - ogni colore che si usa come testo sta sopra ogni fondo del suo tema con
///   un contrasto di almeno 4,5:1 (AA), anche dentro la propria tinta — le
///   ricevute colorate — e lo prova `test/theme/contrast_test.dart`;
/// - l'accento ([primary]) riempie pulsanti, interruttori e scelte, e sopra ci
///   sta solo [primaryForeground]; come testo o tratto si scrive con
///   [accentInk], che si legge su ogni fondo;
/// - i colori degli stati non dipendono dall'accento.
@immutable
class TotumColors extends ThemeExtension<TotumColors> {
  const TotumColors({
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.destructive,
    required this.destructiveForeground,
    required this.border,
    required this.input,
    required this.ring,
    required this.accentInk,
    required this.hinge,
    required this.stage,
    required this.device,
    required this.onDevice,
    required this.waitCard,
    required this.stWorking,
    required this.stApproval,
    required this.stInput,
    required this.stDone,
    required this.stError,
    required this.stPaused,
    required this.stOffline,
    required this.dotWaiting,
    required this.dotWaitingEdge,
    required this.dotTrouble,
    required this.dotUnknown,
    required this.isDark,
  });

  /// Il fondo dell'app.
  final Color background;

  /// Il testo.
  final Color foreground;

  /// Una superficie rialzata: un campo, una scelta, un gruppo di voci.
  final Color card;
  final Color cardForeground;

  /// Il fondo dei fogli, la superficie più rialzata.
  final Color popover;
  final Color popoverForeground;

  /// L'accento.
  final Color primary;

  /// Il testo sopra l'accento.
  final Color primaryForeground;

  /// Una superficie di secondo livello (tasti quieti, campi, scheletri).
  final Color secondary;
  final Color secondaryForeground;

  /// Una superficie ancora più quieta.
  final Color muted;

  /// Il testo attenuato.
  final Color mutedForeground;

  /// Un tasto quieto mentre lo si preme.
  final Color accent;
  final Color accentForeground;

  /// Il rosso degli errori e dei tasti distruttivi.
  final Color destructive;
  final Color destructiveForeground;

  /// Le linee.
  final Color border;

  /// Il bordo di un campo.
  final Color input;

  /// L'anello del fuoco.
  final Color ring;

  /// L'accento come testo o tratto.
  final Color accentInk;

  /// La cerniera di un pieghevole.
  final Color hinge;
  final Color stage;

  /// La fascia scura su cui si legge un comando.
  final Color device;

  /// Il testo attenuato sopra [device].
  final Color onDevice;

  /// La scheda di un lavoro che aspetta la persona.
  final Color waitCard;

  /// Gli stati. Ogni colore vale come glifo e come testo: chi aspetta la
  /// persona ne ha uno solo, e così chi è in pausa o non si sa.
  final Color stWorking;
  final Color stApproval;
  final Color stInput;
  final Color stDone;
  final Color stError;
  final Color stPaused;
  final Color stOffline;

  /// I pallini di stato, che non hanno parole accanto: si distinguono fra loro
  /// e dal fondo da soli. Chi lavora usa [stWorking].
  final Color dotWaiting;
  final Color dotWaitingEdge;
  final Color dotTrouble;
  final Color dotUnknown;

  final bool isDark;

  static const light = TotumColors(
    background: Color(0xFFF3F4F2),
    foreground: Color(0xFF0F1513),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF0F1513),
    popover: Color(0xFFFFFFFF),
    popoverForeground: Color(0xFF0F1513),
    primary: totumLime,
    primaryForeground: totumLimeInk,
    secondary: Color(0xFFE4E8E3),
    secondaryForeground: Color(0xFF0F1513),
    muted: Color(0xFFE4E8E3),
    mutedForeground: Color(0xFF4D5953),
    accent: Color(0xFFD3D9D3),
    accentForeground: Color(0xFF0F1513),
    destructive: Color(0xFFAB2F1D),
    destructiveForeground: Color(0xFFFFFFFF),
    border: Color(0xFFD3D9D3),
    input: Color(0xFFD3D9D3),
    ring: Color(0xFF1A5AA6),
    accentInk: Color(0xFF435800),
    hinge: Color(0xFFC4CBC4),
    stage: Color(0xFFE4E8E3),
    device: totumBand,
    onDevice: Color(0xFFB3BCB7),
    waitCard: Color(0xFFFFF3D4),
    stWorking: Color(0xFF1A5AA6),
    stApproval: Color(0xFF835500),
    stInput: Color(0xFF835500),
    stDone: Color(0xFF1C6E31),
    stError: Color(0xFFAB2F1D),
    stPaused: Color(0xFF4D5953),
    stOffline: Color(0xFF4D5953),
    dotWaiting: Color(0xFFFFD93D),
    dotWaitingEdge: Color(0xFF8A6A00),
    dotTrouble: Color(0xFFDD4214),
    dotUnknown: Color(0xFF808A84),
    isDark: false,
  );

  static const dark = TotumColors(
    background: Color(0xFF0E1110),
    foreground: Color(0xFFF5F7F5),
    card: Color(0xFF1B201E),
    cardForeground: Color(0xFFF5F7F5),
    popover: Color(0xFF1B201E),
    popoverForeground: Color(0xFFF5F7F5),
    primary: totumLime,
    primaryForeground: totumLimeInk,
    secondary: Color(0xFF2A312E),
    secondaryForeground: Color(0xFFF5F7F5),
    muted: Color(0xFF2A312E),
    mutedForeground: Color(0xFFB3BCB7),
    accent: Color(0xFF333B37),
    accentForeground: Color(0xFFF5F7F5),
    destructive: Color(0xFFFF9F90),
    destructiveForeground: Color(0xFF0B0F0E),
    border: Color(0xFF333B37),
    input: Color(0xFF333B37),
    ring: Color(0xFF8CC4FF),
    accentInk: Color(0xFFC6F91F),
    hinge: Color(0xFF060909),
    stage: Color(0xFF060909),
    device: Color(0xFF060909),
    onDevice: Color(0xFFB3BCB7),
    waitCard: Color(0xFF28241A),
    stWorking: Color(0xFF8CC4FF),
    stApproval: Color(0xFFFFC857),
    stInput: Color(0xFFFFC857),
    stDone: Color(0xFF8BE394),
    stError: Color(0xFFFF9F90),
    stPaused: Color(0xFFB3BCB7),
    stOffline: Color(0xFFB3BCB7),
    dotWaiting: Color(0xFFFFE066),
    dotWaitingEdge: Color(0xFFFFE066),
    dotTrouble: Color(0xFFFF6A3D),
    dotUnknown: Color(0xFF76817B),
    isDark: true,
  );

  @override
  TotumColors copyWith({
    Color? background,
    Color? foreground,
    Color? card,
    Color? cardForeground,
    Color? popover,
    Color? popoverForeground,
    Color? primary,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryForeground,
    Color? muted,
    Color? mutedForeground,
    Color? accent,
    Color? accentForeground,
    Color? destructive,
    Color? destructiveForeground,
    Color? border,
    Color? input,
    Color? ring,
    Color? accentInk,
    Color? hinge,
    Color? stage,
    Color? device,
    Color? onDevice,
    Color? waitCard,
    Color? stWorking,
    Color? stApproval,
    Color? stInput,
    Color? stDone,
    Color? stError,
    Color? stPaused,
    Color? stOffline,
    Color? dotWaiting,
    Color? dotWaitingEdge,
    Color? dotTrouble,
    Color? dotUnknown,
    bool? isDark,
  }) {
    return TotumColors(
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      card: card ?? this.card,
      cardForeground: cardForeground ?? this.cardForeground,
      popover: popover ?? this.popover,
      popoverForeground: popoverForeground ?? this.popoverForeground,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      destructive: destructive ?? this.destructive,
      destructiveForeground:
          destructiveForeground ?? this.destructiveForeground,
      border: border ?? this.border,
      input: input ?? this.input,
      ring: ring ?? this.ring,
      accentInk: accentInk ?? this.accentInk,
      hinge: hinge ?? this.hinge,
      stage: stage ?? this.stage,
      device: device ?? this.device,
      onDevice: onDevice ?? this.onDevice,
      waitCard: waitCard ?? this.waitCard,
      stWorking: stWorking ?? this.stWorking,
      stApproval: stApproval ?? this.stApproval,
      stInput: stInput ?? this.stInput,
      stDone: stDone ?? this.stDone,
      stError: stError ?? this.stError,
      stPaused: stPaused ?? this.stPaused,
      stOffline: stOffline ?? this.stOffline,
      dotWaiting: dotWaiting ?? this.dotWaiting,
      dotWaitingEdge: dotWaitingEdge ?? this.dotWaitingEdge,
      dotTrouble: dotTrouble ?? this.dotTrouble,
      dotUnknown: dotUnknown ?? this.dotUnknown,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  TotumColors lerp(ThemeExtension<TotumColors>? other, double t) {
    if (other is! TotumColors) return this;
    return TotumColors(
      background: Color.lerp(background, other.background, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardForeground: Color.lerp(cardForeground, other.cardForeground, t)!,
      popover: Color.lerp(popover, other.popover, t)!,
      popoverForeground:
          Color.lerp(popoverForeground, other.popoverForeground, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryForeground:
          Color.lerp(primaryForeground, other.primaryForeground, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryForeground:
          Color.lerp(secondaryForeground, other.secondaryForeground, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentForeground:
          Color.lerp(accentForeground, other.accentForeground, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      destructiveForeground:
          Color.lerp(destructiveForeground, other.destructiveForeground, t)!,
      border: Color.lerp(border, other.border, t)!,
      input: Color.lerp(input, other.input, t)!,
      ring: Color.lerp(ring, other.ring, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      hinge: Color.lerp(hinge, other.hinge, t)!,
      stage: Color.lerp(stage, other.stage, t)!,
      device: Color.lerp(device, other.device, t)!,
      onDevice: Color.lerp(onDevice, other.onDevice, t)!,
      waitCard: Color.lerp(waitCard, other.waitCard, t)!,
      stWorking: Color.lerp(stWorking, other.stWorking, t)!,
      stApproval: Color.lerp(stApproval, other.stApproval, t)!,
      stInput: Color.lerp(stInput, other.stInput, t)!,
      stDone: Color.lerp(stDone, other.stDone, t)!,
      stError: Color.lerp(stError, other.stError, t)!,
      stPaused: Color.lerp(stPaused, other.stPaused, t)!,
      stOffline: Color.lerp(stOffline, other.stOffline, t)!,
      dotWaiting: Color.lerp(dotWaiting, other.dotWaiting, t)!,
      dotWaitingEdge: Color.lerp(dotWaitingEdge, other.dotWaitingEdge, t)!,
      dotTrouble: Color.lerp(dotTrouble, other.dotTrouble, t)!,
      dotUnknown: Color.lerp(dotUnknown, other.dotUnknown, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

/// Le tre grandezze dei testi.
@immutable
class TotumType extends ThemeExtension<TotumType> {
  const TotumType({
    required this.title,
    required this.body,
    required this.small,
  });

  /// Il titolo di un lavoro.
  final double title;

  /// Ciò che si legge e ciò che si preme.
  final double body;

  /// Stato, tempo, progetto.
  final double small;

  /// I messaggi di una conversazione, letti e scritti: un punto più del resto.
  double get reading => body + 1;

  @override
  TotumType copyWith({double? title, double? body, double? small}) => TotumType(
        title: title ?? this.title,
        body: body ?? this.body,
        small: small ?? this.small,
      );

  @override
  TotumType lerp(ThemeExtension<TotumType>? other, double t) =>
      other is TotumType && t >= 0.5 ? other : this;
}

/// Quanto grandi si vogliono i testi, oltre a ciò che dice il telefono.
enum TextSizeChoice {
  normal(TotumType(title: 16, body: 15, small: 13)),
  large(TotumType(title: 20, body: 18, small: 15)),
  largest(TotumType(title: 23, body: 21, small: 17));

  const TextSizeChoice(this.type);

  final TotumType type;
}

extension TotumThemeContext on BuildContext {
  TotumType get type =>
      Theme.of(this).extension<TotumType>() ?? TextSizeChoice.normal.type;

  TotumColors get totum =>
      Theme.of(this).extension<TotumColors>() ?? TotumColors.dark;

  /// Lo stesso stile con la sola lingua del testo che sta attorno (la lingua
  /// e le famiglie di riserva del tema): il resto — altezza di riga, spaziatura
  /// delle lettere — resta quello del design, così i tasti non cambiano misura
  /// nelle lingue che usano Geist.
  TextStyle withTextLanguage(TextStyle style) {
    final ambient = DefaultTextStyle.of(this).style;
    return style.copyWith(
      locale: ambient.locale,
      fontFamilyFallback: ambient.fontFamilyFallback,
    );
  }
}

/// Gli stili dei caratteri dell'app: Geist per il testo, Geist Mono per gli
/// identificativi, Nunito per il marchio.
///
/// Non portano una lista di famiglie di riserva, di proposito. Quella che
/// mette `google_fonts` (`[«Geist»]`) sostituirebbe, nel `merge` di `Text`,
/// la lista del tema, che sa la lingua: i testi con uno stile esplicito sono
/// la maggioranza, e in cinese, giapponese e coreano resterebbero senza le
/// forme dei caratteri che Geist non ha. Senza lista lo stile eredita quella
/// che sta attorno.
class TotumFonts {
  /// Carica i caratteri dell'app, che sono fra i suoi file. Arrivati a pagina
  /// già disposta, una tabella terrebbe le misure prese con il carattere di
  /// ripiego e spezzerebbe le parole.
  static Future<void> load() async {
    // Uno che manca non si scarica: Google non deve sapere chi apre Totum.
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final weight in <FontWeight>[
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
    ]) {
      GoogleFonts.geist(fontWeight: weight);
    }
    GoogleFonts.geistMono(fontWeight: FontWeight.w400);
    GoogleFonts.geistMono(fontWeight: FontWeight.w600);
    GoogleFonts.nunito(fontWeight: FontWeight.w900);
    try {
      await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 2));
    } on Object {
      // Senza un carattere l'app si apre lo stesso, con quello del telefono.
    }
  }

  static TextStyle sans({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    List<FontFeature>? fontFeatures,
  }) {
    return _withoutFallback(
      GoogleFonts.geist(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      ),
      fontFeatures: fontFeatures,
    );
  }

  static TextStyle mono({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) {
    return _withoutFallback(
      GoogleFonts.geistMono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
      ),
    );
  }

  static TextStyle brand({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return _withoutFallback(
      GoogleFonts.nunito(
        fontSize: fontSize,
        fontWeight: fontWeight ?? FontWeight.w900,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      ),
    );
  }

  /// Lo stesso stile, senza la lista di famiglie di riserva del pacchetto.
  /// `copyWith` non sa togliere una lista: lo si ricompone dai campi che
  /// `google_fonts` riempie (gli stessi che gli si passano, più la famiglia).
  static TextStyle _withoutFallback(
    TextStyle style, {
    List<FontFeature>? fontFeatures,
  }) {
    return TextStyle(
      inherit: style.inherit,
      color: style.color,
      fontSize: style.fontSize,
      fontWeight: style.fontWeight,
      height: style.height,
      letterSpacing: style.letterSpacing,
      fontFamily: style.fontFamily,
      fontFeatures: fontFeatures,
    );
  }
}

/// Le famiglie di riserva per ciò che Geist e Nunito non sanno scrivere —
/// cinese, giapponese, coreano — oppure `null` quando la lingua dell'app non ne
/// ha bisogno e basta quella che il motore trova da sé.
///
/// L'ordine è quello della lingua: lo stesso ideogramma ha forme diverse in
/// giapponese, in cinese e in coreano, e la prima famiglia che lo contiene
/// vince. Prima i font del telefono (iOS e Android), poi quelli dei desktop
/// su cui l'app gira e delle golden (`Arial Unicode MS`, che copre tutte e
/// tre le lingue). Un nome che il telefono non ha viene saltato.
///
/// Anche per le altre lingue c'è una lista: i caratteri asiatici possono
/// comparire lo stesso (i nomi delle lingue nelle impostazioni, ciò che
/// scrive un agente), e senza una lista si dipenderebbe dal solo fallback del
/// sistema, che su ogni piattaforma è un'altra cosa.
List<String> fontFallbackFor(Locale locale) => switch (locale.languageCode) {
      'ja' => const <String>[
          'Hiragino Sans',
          'Noto Sans CJK JP',
          'Noto Sans JP',
          'Arial Unicode MS',
        ],
      'zh' => const <String>[
          'PingFang SC',
          'Noto Sans CJK SC',
          'Noto Sans SC',
          'Hiragino Sans GB',
          'STHeiti',
          'Arial Unicode MS',
        ],
      'ko' => const <String>[
          'Apple SD Gothic Neo',
          'Noto Sans CJK KR',
          'Noto Sans KR',
          'Arial Unicode MS',
        ],
      _ => const <String>[
          'Hiragino Sans',
          'PingFang SC',
          'Apple SD Gothic Neo',
          'Noto Sans CJK JP',
          'Noto Sans CJK SC',
          'Noto Sans CJK KR',
          'Arial Unicode MS',
        ],
    };

const Locale _english = Locale('en');

/// Il tema dell'app. [locale] è la lingua in cui l'app parla: dice al motore
/// del testo quali forme usare per i caratteri che Geist non ha e da quali
/// famiglie prenderli.
ThemeData buildTotumTheme(
  TotumColors colors, {
  Locale locale = _english,
  TextSizeChoice textSize = TextSizeChoice.normal,
}) {
  final brightness = colors.isDark ? Brightness.dark : Brightness.light;
  final fallback = fontFallbackFor(locale);
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: colors.background,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.primaryForeground,
      secondary: colors.secondary,
      onSecondary: colors.secondaryForeground,
      error: colors.destructive,
      onError: colors.destructiveForeground,
      surface: colors.card,
      onSurface: colors.foreground,
    ),
    extensions: [colors, textSize.type],
  );
  final textTheme = GoogleFonts.geistTextTheme(base.textTheme).apply(
    bodyColor: colors.foreground,
    displayColor: colors.foreground,
  );
  return base.copyWith(
    textTheme: _inLanguage(textTheme, locale, fallback),
    primaryTextTheme: _inLanguage(base.primaryTextTheme, locale, fallback),
  );
}

/// Lo stesso tema tipografico con la lingua e le famiglie di riserva su
/// ogni stile: chi eredita lo stile del tema li eredita con sé.
TextTheme _inLanguage(TextTheme theme, Locale locale, List<String> fallback) {
  final patch = TextStyle(locale: locale, fontFamilyFallback: fallback);
  return theme.copyWith(
    displayLarge: theme.displayLarge?.merge(patch),
    displayMedium: theme.displayMedium?.merge(patch),
    displaySmall: theme.displaySmall?.merge(patch),
    headlineLarge: theme.headlineLarge?.merge(patch),
    headlineMedium: theme.headlineMedium?.merge(patch),
    headlineSmall: theme.headlineSmall?.merge(patch),
    titleLarge: theme.titleLarge?.merge(patch),
    titleMedium: theme.titleMedium?.merge(patch),
    titleSmall: theme.titleSmall?.merge(patch),
    bodyLarge: theme.bodyLarge?.merge(patch),
    bodyMedium: theme.bodyMedium?.merge(patch),
    bodySmall: theme.bodySmall?.merge(patch),
    labelLarge: theme.labelLarge?.merge(patch),
    labelMedium: theme.labelMedium?.merge(patch),
    labelSmall: theme.labelSmall?.merge(patch),
  );
}
