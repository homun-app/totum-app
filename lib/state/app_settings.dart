// Le scelte delle impostazioni, in un solo posto: chi le usa le legge da qui,
// e restano salvate nella custodia del telefono. Nessun contenuto (TB-15):
// soltanto preferenze.
//
// Togliere una protezione vuole l'impronta, e la regola sta qui perché nessuna
// schermata possa saltarla.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/agent_looks.dart';
import '../identity/device_unlock.dart';
import '../l10n/l10n.dart';
import '../logic/work_filter.dart';
import '../models/models.dart';
import '../storage/app_settings_store.dart';
import '../theme/totum_theme.dart';
import 'agent_pictures.dart';
import 'send_confirmation.dart';
import 'totum_store.dart' show deviceUnlockProvider;

/// Quando approvare un permesso vuole pressione e impronta. Il rischio lo dice
/// sempre il computer.
enum PermissionConfirmation { risky, always }

@immutable
class AppSettings {
  const AppSettings({
    this.theme = AppTheme.system,
    this.accent = AccentChoice.lime,
    this.textSize = TextSizeChoice.normal,
    this.notices = const <NoticeKind>{
      NoticeKind.authorization,
      NoticeKind.answer,
      NoticeKind.finished,
      NoticeKind.failed,
    },
    this.quietNights = false,
    this.permissions = PermissionConfirmation.risky,
    this.sends = SendConfirmation.start,
    this.lock = false,
    this.dictationLanguage,
    this.dictationService = false,
    this.order = WorkOrder.recent,
    this.passageExplained = false,
    this.away = true,
    this.agentLooks = const <String, AgentLook>{},
    this.agentLooksAt = const <String, int>{},
  });

  /// Quando non si sa che cosa la persona aveva scelto: le protezioni più
  /// alte, e il resto come la prima volta.
  static const AppSettings guarded = AppSettings(
    permissions: PermissionConfirmation.always,
    sends: SendConfirmation.all,
    lock: true,
  );

  final AppTheme theme;
  final AccentChoice accent;
  final TextSizeChoice textSize;

  /// Di che cosa avvisare quando l'app non è in primo piano.
  final Set<NoticeKind> notices;

  /// Dalle 22 alle 8 avvisa solo dei permessi.
  final bool quietNights;
  final PermissionConfirmation permissions;
  final SendConfirmation sends;

  /// L'impronta a ogni apertura.
  final bool lock;

  /// La lingua della dettatura, come la nomina il telefono; `null` segue
  /// quella dell'app.
  final String? dictationLanguage;

  /// Vero se la persona ha detto sì al servizio vocale del telefono, che può
  /// mandare l'audio ad Apple o Google.
  final bool dictationService;

  /// L'ordine dell'elenco.
  final WorkOrder order;

  /// Vero se la persona ha già portato in Totum una chat aperta sul computer:
  /// ciò che non è ancora provato si dice una volta sola.
  final bool passageExplained;

  /// Vero se questo telefono può usare il ponte scelto sul computer (AD-106).
  /// Acceso di base: senza una scelta sul computer non c'è nessun ponte.
  final bool away;

  /// Il simbolo e il colore scelti dalla persona, per nome dell'agente. Chi
  /// non c'è ha quelli di partenza.
  final Map<String, AgentLook> agentLooks;

  /// Quando la persona ha scelto, per nome dell'agente, anche di tornare
  /// all'inizio: fra due telefoni il computer tiene l'ultima scelta. Chi non
  /// c'è è di prima che si segnasse l'ora.
  final Map<String, int> agentLooksAt;

  /// Vero se passare a queste scelte da [current] vuole l'impronta: tolgono
  /// una protezione, o accendono il blocco, che deve potersi riaprire.
  bool needsProof(AppSettings current) =>
      sends.weakens(current.sends) ||
      permissions.index < current.permissions.index ||
      lock != current.lock;

  AppSettings copyWith({
    AppTheme? theme,
    AccentChoice? accent,
    TextSizeChoice? textSize,
    Set<NoticeKind>? notices,
    bool? quietNights,
    PermissionConfirmation? permissions,
    SendConfirmation? sends,
    bool? lock,
    String? Function()? dictationLanguage,
    bool? dictationService,
    WorkOrder? order,
    bool? passageExplained,
    bool? away,
    Map<String, AgentLook>? agentLooks,
    Map<String, int>? agentLooksAt,
  }) => AppSettings(
    theme: theme ?? this.theme,
    accent: accent ?? this.accent,
    textSize: textSize ?? this.textSize,
    notices: notices ?? this.notices,
    quietNights: quietNights ?? this.quietNights,
    permissions: permissions ?? this.permissions,
    sends: sends ?? this.sends,
    lock: lock ?? this.lock,
    dictationLanguage: dictationLanguage == null
        ? this.dictationLanguage
        : dictationLanguage(),
    dictationService: dictationService ?? this.dictationService,
    order: order ?? this.order,
    passageExplained: passageExplained ?? this.passageExplained,
    away: away ?? this.away,
    agentLooks: agentLooks ?? this.agentLooks,
    agentLooksAt: agentLooksAt ?? this.agentLooksAt,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.theme == theme &&
      other.accent == accent &&
      other.textSize == textSize &&
      setEquals(other.notices, notices) &&
      other.quietNights == quietNights &&
      other.permissions == permissions &&
      other.sends == sends &&
      other.lock == lock &&
      other.dictationLanguage == dictationLanguage &&
      other.dictationService == dictationService &&
      other.order == order &&
      other.passageExplained == passageExplained &&
      other.away == away &&
      mapEquals(other.agentLooks, agentLooks) &&
      mapEquals(other.agentLooksAt, agentLooksAt);

  @override
  int get hashCode => Object.hash(
    theme,
    accent,
    textSize,
    Object.hashAllUnordered(notices),
    quietNights,
    permissions,
    sends,
    lock,
    dictationLanguage,
    dictationService,
    order,
    passageExplained,
    away,
    Object.hashAllUnordered(
      agentLooks.entries.map((it) => Object.hash(it.key, it.value)),
    ),
    Object.hashAllUnordered(
      agentLooksAt.entries.map((it) => Object.hash(it.key, it.value)),
    ),
  );
}

/// Com'è andata una scelta.
enum SettingChange {
  saved,

  /// La persona non ha dato l'impronta.
  refused,

  /// Il telefono non la può chiedere.
  unavailable,
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

final class AppSettingsNotifier extends Notifier<AppSettings> {
  Future<void> _saving = Future<void>.value();

  @override
  AppSettings build() => const AppSettings();

  /// Prende le scelte salvate, all'avvio.
  void adopt(AppSettings saved) => state = saved;

  /// Cambia una scelta. [edit] parte da ciò che vale in quel momento: mentre
  /// il telefono chiede l'impronta qualcos'altro può essere cambiato.
  Future<SettingChange> change(AppSettings Function(AppSettings) edit) async {
    if (edit(state).needsProof(state)) {
      final outcome = await ref.read(deviceUnlockProvider).unlock(
        reason: ref.read(appLocalizationsProvider).biometricConfirmReason,
      );
      if (!ref.mounted) return SettingChange.refused;
      switch (outcome) {
        case UnlockOutcome.success:
          break;
        case UnlockOutcome.cancelled:
          return SettingChange.refused;
        case UnlockOutcome.unavailable || UnlockOutcome.error:
          return SettingChange.unavailable;
      }
    }
    final next = edit(state);
    if (next == state) return SettingChange.saved;
    state = next;
    final store = ref.read(appSettingsStoreProvider);
    // Una scrittura alla volta: vince l'ultima scelta.
    _saving = _saving.then((_) => store.save(next)).catchError((Object _) {
      // La custodia non ha risposto: per questa esecuzione vale lo stesso.
    });
    await _saving;
    return SettingChange.saved;
  }

  /// La persona ha portato in Totum la prima chat. Non è una sua scelta: se
  /// all'avvio le scelte non si erano lette, non si scrive sopra a quelle vere.
  Future<void> explainPassage() async {
    if (state.passageExplained) return;
    state = state.copyWith(passageExplained: true);
    final store = ref.read(appSettingsStoreProvider);
    _saving = _saving
        .then((_) async {
          final saved = await store.load();
          if (saved == AppSettings.guarded) return;
          await store.save(saved.copyWith(passageExplained: true));
        })
        .catchError((Object _) {
          // Al prossimo avvio lo si dirà ancora.
        });
    await _saving;
  }
}

/// Legge le scelte prima del primo fotogramma: l'app non lampeggia in un altro
/// colore, e un'app bloccata non si vede aperta nemmeno per un istante.
Future<void> loadSettingsBeforeFirstFrame(ProviderContainer container) async {
  final store = container.read(appSettingsStoreProvider);
  const patience = Duration(seconds: 2);
  final (settings, pictures) = await (
    store.load().timeout(patience, onTimeout: () => AppSettings.guarded),
    store.loadPictures().timeout(
      patience,
      onTimeout: () => const <String, Uint8List>{},
    ),
  ).wait;
  container.read(appSettingsProvider.notifier).adopt(settings);
  container.read(agentPicturesProvider.notifier).adopt(pictures);
}
