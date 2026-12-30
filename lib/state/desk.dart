// Il telefono chiuso e in carica è un display da scrivania: qui si sa se è in
// carica e si tiene acceso lo schermo.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const MethodChannel deskChannel = MethodChannel('app.totum.totum_flutter/desk');

/// Vero se il telefono è in carica. Falso anche dove non lo si sa.
final chargingProvider = NotifierProvider<Charging, bool>(Charging.new);

class Charging extends Notifier<bool> {
  @override
  bool build() {
    deskChannel.setMethodCallHandler((call) async {
      if (call.method == 'charging') state = call.arguments == true;
    });
    ref.onDispose(() => deskChannel.setMethodCallHandler(null));
    return false;
  }
}

/// Lo schermo esterno: la barra dei gesti lascia il posto e, in carica, il
/// telefono non lo spegne.
class DeskAwake extends StatefulWidget {
  const DeskAwake({super.key, required this.keepOn, required this.child});

  /// In carica lo schermo non si spegne.
  final bool keepOn;

  final Widget child;

  @override
  State<DeskAwake> createState() => _DeskAwakeState();
}

class _DeskAwakeState extends State<DeskAwake> {
  @override
  void initState() {
    super.initState();
    if (widget.keepOn) _keep(true);
    _fill(true);
  }

  @override
  void didUpdateWidget(covariant DeskAwake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.keepOn != widget.keepOn) _keep(widget.keepOn);
  }

  @override
  void dispose() {
    if (widget.keepOn) _keep(false);
    _fill(false);
    super.dispose();
  }

  void _keep(bool on) => unawaited(_ask(deskChannel, 'keepOn', on));

  /// La barra in alto resta: porta gli avvisi delle altre app.
  void _fill(bool on) => unawaited(_ask(deskChannel, 'fills', on));

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<void> _ask(MethodChannel channel, String method, [Object? value]) async {
  try {
    await channel.invokeMethod<void>(method, value);
  } on MissingPluginException {
    // Non è un telefono Android: non c'è nulla da fare.
  }
}
