// L'app dell'agente su questo telefono: dove si scrive in una chat che Totum
// segue soltanto (AD-120). Si apre come dalla schermata delle app, e non le si
// passa nulla della chat.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/session_mapping.dart';
import '../models/models.dart';

const MethodChannel otherAppChannel = MethodChannel(
  'app.totum.totum_flutter/apps',
);

/// Le app degli agenti che ne hanno una per telefono.
String? _appOf(String productId) => switch (mapProductIdToAgentId(productId)) {
  AgentId.claude => 'com.anthropic.claude',
  _ => null,
};

/// Vero se l'app dell'agente è installata: senza, il tasto non c'è.
final otherAppProvider = FutureProvider.autoDispose.family<bool, String>((
  ref,
  productId,
) async {
  final app = _appOf(productId);
  if (app == null) return false;
  try {
    return await otherAppChannel.invokeMethod<bool>('canOpen', app) ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
});

Future<void> openOtherApp(String productId) async {
  try {
    await otherAppChannel.invokeMethod<bool>('open', _appOf(productId));
  } on MissingPluginException {
    return;
  } on PlatformException {
    return;
  }
}
