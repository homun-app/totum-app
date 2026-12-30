// Lo schermo esterno: scuro, a grandi lettere, con i tasti in fondo a sinistra
// perché a destra ci sono le fotocamere.

import 'dart:ui' show DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/later.dart' show reminderClock;
import '../state/app_settings.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'connection_states.dart' show Tick;

/// Ciò che sta qui sotto si legge da lontano.
class Desk extends InheritedWidget {
  const Desk({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Desk>() != null;

  @override
  bool updateShouldNotify(Desk oldWidget) => false;
}

class DeskTheme extends ConsumerWidget {
  const DeskTheme({super.key, this.type, required this.child});

  /// Le lettere di chi si legge da lontano; senza, quelle scelte dalla
  /// persona.
  final TotumType? type;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = ref.watch(appSettingsProvider.select((st) => st.accent));
    final colors = accent.on(TotumColors.dark);
    final type = this.type;
    final content = ColoredBox(color: colors.background, child: child);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Anche se l'app è chiara, qui sotto è scuro.
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: buildTotumTheme(
          colors,
          locale: Localizations.localeOf(context),
        ).copyWith(extensions: [colors, type ?? context.type]),
        // Già grandi, oltre un po' non entrerebbero più.
        child: type == null
            ? content
            : MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Desk(child: content),
              ),
      ),
    );
  }
}

/// Quanto è alta la fascia delle fotocamere, in fondo allo schermo esterno, e
/// quanto ne resta libero a sinistra. Se il telefono dice dove stanno vale
/// quello; se no, le proporzioni dello schermo del Flip.
({double height, double free}) coverStrip(MediaQueryData media) {
  final size = media.size;
  const least = 52.0;
  double tall(double height) => height < least ? least : height;
  final holes = media.displayFeatures.where(
    (f) =>
        f.type == DisplayFeatureType.cutout &&
        f.bounds.center.dy > size.height / 2 &&
        f.bounds.center.dx > size.width / 2,
  );
  if (holes.isNotEmpty) {
    final area = holes
        .map((f) => f.bounds)
        .reduce((a, b) => a.expandToInclude(b));
    // La finestra finisce sopra le fotocamere: la riga è tutta libera.
    if (area.top > size.height - 2) {
      return (height: least, free: size.width);
    }
    if (area.left > size.width * 0.35 && area.top > size.height * 0.6) {
      return (height: tall(size.height - area.top + 6), free: area.left - 6);
    }
  }
  // Più larga che alta: il sistema ha già lasciato fuori le fotocamere.
  if (size.width > size.height * 1.25) {
    return (height: least, free: size.width);
  }
  return (height: tall(size.height * 0.225), free: size.width * 0.49);
}

/// La riga dei tasti accanto alle fotocamere.
class CoverStrip extends StatelessWidget {
  const CoverStrip({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final strip = coverStrip(MediaQuery.of(context));
    return Container(
      height: strip.height,
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: strip.free,
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: Row(children: children),
        ),
      ),
    );
  }
}

/// L'ora che il display mostra.
final deskClockProvider = Provider<int Function()>(
  (ref) => ref.watch(commandClockProvider),
);

/// L'ora com'è uso nella lingua dell'app.
class DeskClock extends ConsumerWidget {
  const DeskClock({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clock = ref.read(deskClockProvider);
    return Tick(
      interval: const Duration(seconds: 5),
      builder: (context, _) => Text(
        reminderClock(context.l10n, clock()),
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: TotumFonts.sans(
          fontSize: size,
          height: 1,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.045 * size,
          color: context.totum.foreground,
        ),
      ),
    );
  }
}

/// L'ora nella riga dei tasti.
class StripClock extends StatelessWidget {
  const StripClock({super.key});

  @override
  Widget build(BuildContext context) => const Expanded(
    child: Padding(
      padding: EdgeInsets.only(left: 12, right: 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: DeskClock(size: 28),
      ),
    ),
  );
}
