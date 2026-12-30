// L'app vera con dati finti, per guardarla su un pieghevole simulato: nessun
// computer, nessuna impronta. Si lancia a mano:
//
//   flutter run -t tool/flip_demo.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TotumFonts.load();
  runApp(
    ProviderScope(
      overrides: [
        totumTransportProvider.overrideWithValue(FixtureTransport()),
        deviceUnlockProvider.overrideWithValue(
          DeviceUnlock(
            authenticate:
                ({required localizedReason, required biometricOnly}) async =>
                    true,
          ),
        ),
      ],
      child: const TotumApp(),
    ),
  );
}
