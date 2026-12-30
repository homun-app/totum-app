// «Prova senza computer»: l'app vera, con un computer finto. Tutto ciò che
// lascerebbe un segno (rete, dati salvati, orologio, collegamento in
// background) qui è sostituito, così un'associazione vera non si tocca.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../identity/device_unlock.dart';
import '../l10n/l10n.dart';
import '../notifications/local_notification_center.dart';
import '../notifications/notification_center.dart';
import '../state/app_settings.dart';
import '../state/away.dart';
import '../state/channel_binding.dart';
import '../state/demo_mode.dart';
import '../state/network_changes.dart';
import '../state/new_devices.dart';
import '../state/totum_store.dart';
import '../storage/app_settings_store.dart';
import '../storage/device_identity_repository.dart';
import '../storage/language_preference_store.dart';
import '../storage/later_store.dart';
import '../storage/outbox_store.dart';
import '../storage/replies_seen_store.dart';
import '../storage/secure_records.dart';
import '../theme/totum_theme.dart';
import '../transport/away_road.dart';
import 'demo_hub.dart';

/// Lo stato dell'app, pronto per il primo fotogramma.
Future<ProviderContainer> openContainer([
  List<Override> overrides = const <Override>[],
]) async {
  final container = ProviderContainer(overrides: overrides);
  // La lingua si sa prima del primo fotogramma: la schermata iniziale del
  // telefono resta finché la custodia non ha detto quale era.
  await Future.wait(<Future<void>>[
    loadLanguageBeforeFirstFrame(container),
    loadSettingsBeforeFirstFrame(container),
  ]);
  return container;
}

/// Ciò che la prova sostituisce. Lingua e aspetto sono quelli di [from].
Future<List<Override>> demoOverrides(ProviderContainer from) async {
  final records = _MemoryRecords();
  final settings = from.read(appSettingsProvider);
  await Future.wait(<Future<void>>[
    CustodyLanguagePreferenceStore(
      records: records,
    ).save(from.read(appLanguageProvider)),
    AppSettingsStore(records: records).save(
      AppSettings(
        theme: settings.theme,
        accent: settings.accent,
        textSize: settings.textSize,
      ),
    ),
  ]);
  return <Override>[
    demoModeProvider.overrideWithValue(true),
    totumTransportProvider.overrideWith((ref) {
      final hub = DemoHub(ref.read(appLocalizationsProvider));
      ref.onDispose(() => unawaited(hub.dispose()));
      return hub;
    }),
    channelRepositoryProvider.overrideWithValue(
      DeviceIdentityRepository(records: records),
    ),
    hubBindingProvider.overrideWith((ref) async => null),
    custodyProvider.overrideWith((ref) async => const CustodyUnknown()),
    awayRoadProvider.overrideWithValue(
      AwayRoad(native: null, keys: records, folder: () async => null),
    ),
    networkChangesProvider.overrideWithValue(const Stream<String>.empty()),
    // Un permesso finto non chiede l'impronta vera.
    deviceUnlockProvider.overrideWithValue(
      DeviceUnlock(
        authenticate:
            ({required localizedReason, required biometricOnly}) async => true,
      ),
    ),
    appSettingsStoreProvider.overrideWithValue(
      AppSettingsStore(records: records),
    ),
    languagePreferenceStoreProvider.overrideWithValue(
      CustodyLanguagePreferenceStore(records: records),
    ),
    laterStoreProvider.overrideWithValue(LaterStore(records: records)),
    outboxStoreProvider.overrideWithValue(OutboxStore(records: records)),
    repliesSeenStoreProvider.overrideWithValue(
      CustodyRepliesSeenStore(records: records),
    ),
    knownDevicesStoreProvider.overrideWithValue(
      CustodyKnownDevicesStore(records: records),
    ),
    notificationCenterProvider.overrideWith((ref) {
      final center = _DemoNotifications(
        LocalNotificationCenter(l10n: ref.read(appLocalizationsProvider)),
      );
      ref.onDispose(center.dispose);
      return center;
    }),
  ];
}

final class _MemoryRecords implements SecureRecords {
  final Map<String, String> _records = <String, String>{};

  @override
  Future<String?> read(String key) async => _records[key];

  @override
  Future<void> write(String key, String value) async => _records[key] = value;

  @override
  Future<void> delete(String key) async => _records.remove(key);
}

/// Gli avvisi arrivano davvero; nessun collegamento da tenere vivo, e quelli
/// messi in conto spariscono con la prova.
final class _DemoNotifications implements NotificationCenter {
  _DemoNotifications(this._real);

  final NotificationCenter _real;
  final Set<int> _reminders = <int>{};

  @override
  NotificationRuntime get runtime => _real.runtime;
  @override
  bool get keepsConnectionAlive => false;
  @override
  Stream<void> get taps => _real.taps;
  @override
  Stream<int> get reminderTaps => _real.reminderTaps;
  @override
  Future<void> initialize() => _real.initialize();
  @override
  Future<NotificationAuthorization> authorization() => _real.authorization();
  @override
  Future<NotificationAuthorization> requestAuthorization() =>
      _real.requestAuthorization();
  @override
  Future<void> showRequests({required String title, required String body}) =>
      _real.showRequests(title: title, body: body);
  @override
  Future<void> scheduleReminder({
    required int slot,
    required DateTime at,
    required String title,
    required String body,
  }) {
    _reminders.add(slot);
    return _real.scheduleReminder(slot: slot, at: at, title: title, body: body);
  }

  @override
  Future<void> ringReminder({
    required int slot,
    required String title,
    required String body,
  }) {
    _reminders.add(slot);
    return _real.ringReminder(slot: slot, title: title, body: body);
  }

  @override
  Future<void> cancelReminder(int slot) => _real.cancelReminder(slot);
  @override
  Future<void> clearRequests() => _real.clearRequests();
  @override
  Future<bool> keepConnectionAlive({required bool keep}) async => false;
  @override
  Future<bool> openSystemSettings() => _real.openSystemSettings();

  @override
  void dispose() {
    unawaited(_real.clearRequests().catchError((Object _) {}));
    for (final slot in _reminders) {
      unawaited(_real.cancelReminder(slot).catchError((Object _) {}));
    }
    _real.dispose();
  }
}

/// Tiene lo stato dell'app e lo cambia quando si entra nella prova o se ne
/// esce. Uno alla volta: i canali col telefono hanno un solo ascoltatore.
class DemoSwitch extends StatefulWidget {
  const DemoSwitch({
    super.key,
    required this.first,
    required this.child,
    this.reopen = openContainer,
  });

  final ProviderContainer first;
  final Widget child;

  /// Come si riapre l'app vera, uscendo dalla prova.
  final Future<ProviderContainer> Function() reopen;

  static DemoSwitchState? of(BuildContext context) =>
      context.findAncestorStateOfType<DemoSwitchState>();

  @override
  State<DemoSwitch> createState() => DemoSwitchState();
}

class DemoSwitchState extends State<DemoSwitch> {
  late ProviderContainer? _container = widget.first;

  Future<void> enter() async {
    final current = _container;
    if (current == null || current.read(demoModeProvider)) return;
    final overrides = await demoOverrides(current);
    await _change(current, () => openContainer(overrides));
  }

  Future<void> leave() async {
    final current = _container;
    if (current == null || !current.read(demoModeProvider)) return;
    await _change(current, widget.reopen);
  }

  Future<void> _change(
    ProviderContainer current,
    Future<ProviderContainer> Function() open,
  ) async {
    if (!mounted || _container != current) return;
    setState(() => _container = null);
    // Il vecchio si chiude quando nessuno lo guarda più.
    await WidgetsBinding.instance.endOfFrame;
    current.dispose();
    final next = await open();
    if (!mounted) return next.dispose();
    setState(() => _container = next);
  }

  @override
  Widget build(BuildContext context) {
    final container = _container;
    if (container == null) {
      final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      return ColoredBox(
        color: (dark ? TotumColors.dark : TotumColors.light).background,
      );
    }
    return UncontrolledProviderScope(
      key: ObjectKey(container),
      container: container,
      child: widget.child,
    );
  }
}

/// Durante la prova, la striscia in fondo che lo dice, sotto ogni pagina e
/// ogni finestra. Fuori dalla prova non c'è.
class DemoFrame extends ConsumerWidget {
  const DemoFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(demoModeProvider)) return child;
    final colors = context.totum;
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final bottom = media.viewPadding.bottom;
    final height = media.textScaler.scale(20).clamp(20.0, 32.0) + 16 + bottom;
    final style = TotumFonts.sans(
      fontSize: context.type.small,
      fontWeight: FontWeight.w600,
      color: colors.foreground,
    );
    return Column(
      children: [
        Expanded(
          child: MediaQuery(
            data: media.copyWith(
              padding: media.padding.copyWith(bottom: 0),
              viewPadding: media.viewPadding.copyWith(bottom: 0),
              // La tastiera copre prima la striscia.
              viewInsets: media.viewInsets.copyWith(
                bottom: (media.viewInsets.bottom - height).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
            ),
            child: child,
          ),
        ),
        Material(
          color: colors.secondary,
          child: SizedBox(
            key: const Key('demo.strip'),
            height: height,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 4, bottom),
              child: Row(
                children: [
                  Icon(
                    Icons.science_outlined,
                    size: 16,
                    color: colors.foreground,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.demoStrip,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  InkWell(
                    key: const Key('demo.exit'),
                    onTap: () => unawaited(DemoSwitch.of(context)?.leave()),
                    child: Semantics(
                      button: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SizedBox(
                          height: double.infinity,
                          child: Center(
                            child: Text(
                              l10n.demoExit,
                              style: style.copyWith(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
