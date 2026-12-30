// La sezione «Notifiche» delle impostazioni: di che cosa avvisare, il permesso
// quando manca, come riaverlo e i limiti di questo telefono.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../notifications/notification_center.dart';
import '../notifications/notification_controller.dart';
import '../state/app_settings.dart';
import '../state/channel_binding.dart';
import '../state/phone_alerts.dart';
import '../theme/totum_theme.dart';
import 'page_key.dart';
import 'settings_section.dart';

/// Ciò che l'app dice delle notifiche sul telefono, in parole.
@immutable
class NotificationSettingsText {
  const NotificationSettingsText({
    required this.status,
    required this.platform,
    this.enable = false,
    this.openSettings = false,
  });

  /// Perché le notifiche non arrivano; `null` quando il permesso c'è.
  final String? status;

  /// Il limite di questo telefono, detto chiaramente.
  final String? platform;

  /// C'è il tasto «Attiva le notifiche».
  final bool enable;

  /// C'è il tasto «Apri impostazioni di sistema».
  final bool openSettings;
}

/// Le parole della sezione a partire dal permesso, dal telefono e se c'è un
/// computer associato, e se quel computer sa far suonare un iPhone con l'app
/// chiusa (AD-155). Pura: le prove la leggono da qui.
NotificationSettingsText notificationSettingsText(
  AppLocalizations l10n, {
  required NotificationAuthorization authorization,
  required NotificationRuntime runtime,
  required bool hasComputer,
  bool computerRings = false,
}) {
  final status = switch (authorization) {
    NotificationAuthorization.granted => null,
    NotificationAuthorization.unsupported => l10n.notificationUnsupportedHere,
    NotificationAuthorization.unknown => l10n.notificationPermissionUnknown,
    NotificationAuthorization.notDetermined => hasComputer
        ? l10n.notificationNotAskedYet
        : l10n.notificationAskedAtFirstPairing,
    NotificationAuthorization.denied => hasComputer
        ? l10n.notificationDeniedForTotum
        : l10n.notificationAskedWhenPairing,
  };
  // Finché il telefono non ha risposto non c'è nulla da offrire; senza un
  // computer associato il permesso si chiede al primo pairing, non da qui.
  final actionable = hasComputer &&
      authorization != NotificationAuthorization.granted &&
      authorization != NotificationAuthorization.unknown &&
      authorization != NotificationAuthorization.unsupported;
  return NotificationSettingsText(
    status: status,
    platform: switch (runtime) {
      NotificationRuntime.android => l10n.notificationAndroidNote,
      NotificationRuntime.ios => computerRings
          ? l10n.notificationIosClosedNote
          : l10n.notificationIosNote,
      NotificationRuntime.other => null,
    },
    // Su iOS «Attiva» serve finché il permesso non è mai stato chiesto; una
    // volta negato il sistema non chiede più. Android non lo distingue: si
    // offrono entrambi.
    enable: actionable &&
        (authorization == NotificationAuthorization.notDetermined ||
            runtime == NotificationRuntime.android),
    openSettings: actionable &&
        (authorization == NotificationAuthorization.denied ||
            runtime == NotificationRuntime.android),
  );
}

class NotificationsSettingsSection extends ConsumerStatefulWidget {
  const NotificationsSettingsSection({super.key});

  @override
  ConsumerState<NotificationsSettingsSection> createState() =>
      _NotificationsSettingsSectionState();
}

class _NotificationsSettingsSectionState
    extends ConsumerState<NotificationsSettingsSection> {
  /// Le impostazioni del telefono non si sono aperte all'ultimo tentativo.
  bool _settingsFailed = false;

  Future<void> _enable() async {
    setState(() => _settingsFailed = false);
    await ref.read(notificationsProvider.notifier).requestPermission();
  }

  Future<void> _openSettings() async {
    final opened =
        await ref.read(notificationsProvider.notifier).openSystemSettings();
    if (!mounted || opened) return;
    setState(() => _settingsFailed = true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final settings = ref.watch(appSettingsProvider);
    final text = notificationSettingsText(
      l10n,
      authorization: ref.watch(
        notificationsProvider.select((st) => st.authorization),
      ),
      runtime: ref.watch(
        notificationCenterProvider.select((center) => center.runtime),
      ),
      hasComputer: ref.watch(custodyProvider).value is CustodyPaired,
      computerRings: ref.watch(computerRingsProvider),
    );
    void change(AppSettings Function(AppSettings) edit) =>
        unawaited(ref.read(appSettingsProvider.notifier).change(edit));

    return SettingsGroup(
      key: const Key('settings.notifications'),
      title: l10n.sectionNotifications,
      children: <Widget>[
        // Senza il permesso le scelte sotto non hanno effetto: lo si dice
        // per primo.
        if (text.status != null)
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: <Widget>[
                Text(
                  text.status!,
                  key: const Key('settings.notifications.status'),
                  style: settingsNote(context).copyWith(
                    color: colors.foreground,
                  ),
                ),
                if (text.enable || text.openSettings)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      if (text.enable)
                        PageKey(
                          key: const Key('settings.notifications.enable'),
                          label: l10n.actionEnableNotifications,
                          accent: true,
                          onTap: () => unawaited(_enable()),
                        ),
                      if (text.openSettings)
                        PageKey(
                          key: const Key('settings.notifications.settings'),
                          label: l10n.actionOpenSystemSettings,
                          onTap: () => unawaited(_openSettings()),
                        ),
                    ],
                  ),
                if (_settingsFailed)
                  Text(
                    l10n.notificationSettingsFailed,
                    key: const Key('settings.notifications.settings.failed'),
                    style: settingsNote(context).copyWith(
                      color: colors.stError,
                    ),
                  ),
              ],
            ),
          ),
        for (final kind in NoticeKind.values)
          SettingsToggle(
            key: Key('settings.notice.${kind.name}'),
            label: switch (kind) {
              NoticeKind.authorization => l10n.tellAuthorization,
              NoticeKind.answer => l10n.tellAnswer,
              NoticeKind.finished => l10n.tellFinished,
              NoticeKind.failed => l10n.tellFailed,
            },
            value: settings.notices.contains(kind),
            onChanged: (on) => change(
              (now) => now.copyWith(
                notices: on
                    ? <NoticeKind>{...now.notices, kind}
                    : now.notices.difference(<NoticeKind>{kind}),
              ),
            ),
          ),
        SettingsToggle(
          key: const Key('settings.quietNights'),
          label: l10n.quietNights,
          detail: l10n.quietNightsHint,
          value: settings.quietNights,
          onChanged: (on) => change((now) => now.copyWith(quietNights: on)),
        ),
        if (text.platform != null)
          SettingsNote(
            text.platform!,
            key: const Key('settings.notifications.platform'),
          ),
      ],
    );
  }
}
