// L'immagine che la persona mette al posto del simbolo di un agente. La sceglie
// nella finestra del telefono, quindi l'app vede solo quella e non chiede
// l'accesso alle foto. Resta su questo telefono, rimpicciolita.

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../pairing/controller_name.dart' show deviceNameChannel;
import '../storage/app_settings_store.dart';

/// Il lato più lungo dell'immagine salvata: basta al segno più grande.
const int agentPictureSide = 192;

enum PictureChange { saved, cancelled, failed }

final agentPicturesProvider =
    NotifierProvider<AgentPictures, Map<String, Uint8List>>(AgentPictures.new);

/// Le immagini, per nome dell'agente.
final class AgentPictures extends Notifier<Map<String, Uint8List>> {
  Future<void> _saving = Future<void>.value();

  @override
  Map<String, Uint8List> build() => const <String, Uint8List>{};

  void adopt(Map<String, Uint8List> saved) => state = saved;

  /// Apre la finestra del telefono e mette l'immagine scelta ad [name].
  Future<PictureChange> choose(String name) async {
    final Uint8List small;
    try {
      final chosen = await deviceNameChannel.invokeMethod<Uint8List>(
        'pickPicture',
      );
      if (chosen == null) return PictureChange.cancelled;
      small = await shrinkPicture(chosen);
    } on Object {
      return PictureChange.failed;
    }
    if (!ref.mounted) return PictureChange.cancelled;
    return await _keep(<String, Uint8List>{...state, name: small})
        ? PictureChange.saved
        : PictureChange.failed;
  }

  Future<void> remove(String name) async {
    if (!state.containsKey(name)) return;
    await _keep(<String, Uint8List>{...state}..remove(name));
  }

  /// Vero se è anche salvata: altrimenti vale fino alla chiusura dell'app.
  Future<bool> _keep(Map<String, Uint8List> next) async {
    state = next;
    final store = ref.read(appSettingsStoreProvider);
    final saved = _saving.then((_) async {
      try {
        await store.savePictures(next);
        return true;
      } on Object {
        return false;
      }
    });
    _saving = saved;
    return saved;
  }
}

/// Rimpicciolisce un'immagine intera, senza tagliarla, e la riscrive in PNG:
/// così perde anche i dati nascosti, come il luogo dello scatto.
Future<Uint8List> shrinkPicture(
  Uint8List picture, {
  int side = agentPictureSide,
}) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(picture);
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (width, height) => width <= side &&
            height <= side
        ? const ui.TargetImageSize()
        : width >= height
        ? ui.TargetImageSize(width: side)
        : ui.TargetImageSize(height: side),
  );
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      return png!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
