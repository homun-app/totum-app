import 'package:flutter/widgets.dart';

/// Vero quando la tastiera lascia così poco spazio che testate, barre
/// e testo non ci stanno insieme: resta il testo. Il resto torna quando la
/// tastiera si chiude.
class ShortKeyboard extends InheritedWidget {
  const ShortKeyboard({super.key, required this.active, required super.child});

  /// Da usare sopra lo `Scaffold`, che toglie la tastiera dalle misure.
  factory ShortKeyboard.fromWindow(
    BuildContext context, {
    required Widget child,
  }) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final left = MediaQuery.sizeOf(context).height - keyboard;
    return ShortKeyboard(active: keyboard > 0 && left < 320, child: child);
  }

  final bool active;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShortKeyboard>()?.active ??
      false;

  @override
  bool updateShouldNotify(ShortKeyboard oldWidget) =>
      active != oldWidget.active;
}
