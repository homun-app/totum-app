import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/licenses.dart';
import 'demo/demo.dart';
import 'l10n/l10n.dart';
import 'state/app_settings.dart';
import 'theme/totum_theme.dart';
import 'views/mobile_home.dart';
import 'widgets/lock_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicenses();
  await TotumFonts.load();
  runApp(DemoSwitch(first: await openContainer(), child: const TotumApp()));
}

/// L'app: il `MaterialApp` con la lingua e il tema scelti.
///
/// Le prove la montano con una `home` e un `builder` propri, così la lingua
/// passa dallo stesso stato dell'app vera e non da un `MaterialApp` scritto a
/// mano.
class TotumApp extends ConsumerStatefulWidget {
  const TotumApp({super.key, this.home = const MobileHome(), this.builder});

  final Widget home;

  /// Come il `builder` di [MaterialApp]: sta sopra il navigatore e sotto tema
  /// e localizzazioni.
  final TransitionBuilder? builder;

  @override
  ConsumerState<TotumApp> createState() => _TotumAppState();
}

class _TotumAppState extends ConsumerState<TotumApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Il telefono ha cambiato lingua, o la persona ha scelto la lingua di
  /// quest'app nelle impostazioni del telefono: con «Sistema» l'app segue.
  @override
  void didChangeLocales(List<Locale>? locales) {
    ref
        .read(deviceLocalesProvider.notifier)
        .update(locales ?? PlatformDispatcher.instance.locales);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(appThemeProvider);
    final locale = ref.watch(appLocaleProvider);
    final (accent, textSize) = ref.watch(
      appSettingsProvider.select((st) => (st.accent, st.textSize)),
    );
    ThemeData themed(TotumColors colors) => buildTotumTheme(
      accent.on(colors),
      locale: locale,
      textSize: textSize,
    );
    return MaterialApp(
      // Il titolo che il sistema mostra dove chiede un titolo all'app (il
      // cambio di attività, le finestre): nella lingua corrente.
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: themed(TotumColors.light),
      darkTheme: themed(TotumColors.dark),
      // Di default segue il sistema; la scelta sta nelle impostazioni.
      themeMode: theme.themeMode,
      // La lingua dell'app: il telefono, o quella scelta nelle impostazioni.
      locale: ref.watch(appLocaleProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Le prove passano qui il loro `MediaQuery`: sotto tema e lingua, sopra
      // il navigatore, come in un `MaterialApp`.
      builder: (context, child) {
        final gate = DemoFrame(child: LockGate(child: child!));
        return widget.builder?.call(context, gate) ?? gate;
      },
      home: widget.home,
    );
  }
}
