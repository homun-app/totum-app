// Il blocco dell'app: chiusa all'apertura e ogni volta che la si lascia.

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../identity/device_unlock.dart';
import '../l10n/l10n.dart';
import '../notifications/app_lifecycle.dart';
import 'app_settings.dart';
import 'totum_store.dart' show deviceUnlockProvider;

/// Vero finché la persona non dà l'impronta.
final appLockedProvider = NotifierProvider<AppLock, bool>(AppLock.new);

final class AppLock extends Notifier<bool> {
  bool _asking = false;

  bool get _wanted => ref.read(appSettingsProvider).lock;

  @override
  bool build() {
    // `inactive` non basta: è anche l'app coperta un istante da una finestra
    // del telefono, compresa quella dell'impronta.
    ref.listen(appLifecycleProvider, (_, next) {
      if (!_wanted) return;
      if (next == AppLifecycleState.hidden ||
          next == AppLifecycleState.paused) {
        state = true;
      }
    });
    return _wanted;
  }

  /// Chiede l'impronta; vero se l'app si è aperta.
  Future<bool> open() async {
    if (!state) return true;
    if (_asking) return false;
    _asking = true;
    try {
      final outcome = await ref.read(deviceUnlockProvider).unlock(
        reason: ref.read(appLocalizationsProvider).biometricConfirmReason,
      );
      if (!ref.mounted || outcome != UnlockOutcome.success) return false;
      state = false;
      return true;
    } finally {
      _asking = false;
    }
  }
}
