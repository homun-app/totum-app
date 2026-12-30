// Le impostazioni a tutta pagina. Ogni scelta vale subito e resta salvata.
// Gli strumenti di sviluppo compaiono soltanto nelle build di debug.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/licenses.dart';
import '../demo/demo.dart';
import '../app_info.dart';
import '../identity/device_unlock.dart';
import '../l10n/l10n.dart';
import '../logic/connection_status.dart';
import '../logic/start_session.dart';
import '../logic/work_filter.dart';
import '../logic/dictation_messages.dart';
import '../models/models.dart';
import '../state/hinge.dart';
import '../state/app_settings.dart';
import '../state/away.dart';
import '../state/send_confirmation.dart';
import '../voice/dictation_controller.dart';
import '../state/channel_binding.dart';
import '../state/demo_mode.dart';
import '../state/dev_tools.dart';
import '../state/mobile_mode.dart';
import '../state/privacy_page.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../transport/away_road.dart' show AwayState;
import '../views/pairing_navigation.dart';
import 'agent_logo.dart';
import 'agent_look_page.dart';
import 'pick_page.dart';
import 'sheet_detail.dart' show TechnicalDetails;
import 'settings_notifications.dart';
import 'settings_section.dart';
import 'ui.dart';

/// Quanti agenti stanno sotto gli occhi prima di «Tutti».
const int _fewAgents = 3;

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  /// Esito dell'ultima prova di sblocco (sviluppo).
  String? _probe;

  Future<void> _probeUnlock() async {
    final outcome = await ref
        .read(deviceUnlockProvider)
        .unlock(reason: context.l10n.devUnlockTestReason);
    if (!mounted) return;
    final l10n = context.l10n;
    setState(() {
      _probe = switch (outcome) {
        UnlockOutcome.success => l10n.devUnlockSuccess,
        UnlockOutcome.cancelled => l10n.devUnlockCancelled,
        UnlockOutcome.unavailable => l10n.devUnlockUnavailable,
        UnlockOutcome.error => l10n.devUnlockFailed,
      };
    });
  }

  @override
  void initState() {
    super.initState();
    // Gli agenti a cui si può affidare un lavoro li sa il computer.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(totumProvider.notifier).refreshProjects());
      }
    });
  }

  /// L'ultima scelta voleva un'impronta che il telefono non può chiedere.
  bool _noProof = false;

  /// Come il telefono chiama le lingue che sa ascoltare.
  Map<String, String> _voices = const <String, String>{};
  String? _voiceProblem;

  Future<void> _change(AppSettings Function(AppSettings) edit) async {
    final outcome = await ref.read(appSettingsProvider.notifier).change(edit);
    if (!mounted) return;
    setState(() => _noProof = outcome == SettingChange.unavailable);
  }

  void _pick({
    required String title,
    required List<PickItem> items,
    Set<String> chosen = const <String>{},
    required ValueChanged<String> onPick,
  }) => unawaited(
    PickPage.open(
      context,
      PickPage(title: title, items: items, chosen: chosen, onPick: onPick),
    ),
  );

  void _pickLanguage() {
    final l10n = context.l10n;
    final system = ref.read(systemAppLanguageProvider);
    _pick(
      title: l10n.appLanguageLabel,
      chosen: <String>{ref.read(appLanguageProvider).name},
      items: [
        for (final option in AppLanguage.values)
          PickItem(
            id: option.name,
            label: option.nativeName(l10n),
            detail: option != AppLanguage.system
                ? null
                : system == null
                ? l10n.languageSystemMissing
                : l10n.languageSystemInUse(system.nativeName(l10n)),
          ),
      ],
      onPick: (name) => unawaited(
        ref
            .read(appLanguageProvider.notifier)
            .select(AppLanguage.values.byName(name)),
      ),
    );
  }

  Future<void> _pickVoice() async {
    final heard = await ref.read(dictationProvider.notifier).languages();
    if (!mounted) return;
    final l10n = context.l10n;
    setState(() {
      _voices = heard.localeNames;
      _voiceProblem = heard.available
          ? null
          : dictationBlockedMessage(heard.reason!).title(l10n);
    });
    if (!heard.available) return;
    const likeApp = 'app';
    final chosen = ref.read(appSettingsProvider).dictationLanguage;
    final names = <PickItem>[
      for (final tag in heard.supportedLocales)
        PickItem(id: tag, label: _voices[tag] ?? tag),
    ]..sort((a, b) => a.label.compareTo(b.label));
    _pick(
      title: l10n.dictationLanguage,
      chosen: <String>{chosen ?? likeApp},
      items: [PickItem(id: likeApp, label: l10n.likeTheApp), ...names],
      onPick: (tag) => unawaited(
        _change(
          (now) => now.copyWith(
            dictationLanguage: () => tag == likeApp ? null : tag,
          ),
        ),
      ),
    );
  }

  /// Chiude le impostazioni sull'elenco dei lavori di [name].
  void _showWorksOf(String name) {
    ref.read(totumProvider.notifier).setFilter(
      WorkFilter(
        agents: <String>{name},
        order: ref.read(totumProvider).filter.order,
      ),
    );
    widget.onClose();
  }

  void _openAgent(({String name, AgentId mark, int works}) agent) => unawaited(
    openPage(
      context,
      AgentLookPage(
        agent: agent.mark,
        name: agent.name,
        onWorks: () => _showWorksOf(agent.name),
      ),
    ),
  );

  /// Gli agenti collegati davvero: quelli che hanno lavori, prima gli ultimi
  /// usati, e quelli a cui se ne può affidare uno.
  static List<({String name, AgentId mark, int works})> _agentsOf(
    TotumState state,
  ) {
    final marks = <String, AgentId>{
      for (final name in agentsIn(state.sessions))
        name: state.sessions.firstWhere((s) => s.sessionName == name).agent,
    };
    for (final id in startableAgents(state.projects)) {
      marks.putIfAbsent(
        agentDisplayName(id),
        () => logoForProductId(id),
      );
    }
    return [
      for (final MapEntry(:key, :value) in marks.entries)
        (
          name: key,
          mark: value,
          works: state.sessions.where((s) => s.sessionName == key).length,
        ),
    ];
  }

  /// La prova fuori casa: in corso, o com'è andata l'ultima.
  bool _trying = false;
  AwayTrial? _trial;

  Future<void> _changeAway(bool on) async {
    setState(() => _trial = null);
    await _change((now) => now.copyWith(away: on));
  }

  Future<void> _tryAway() async {
    if (_trying) return;
    setState(() {
      _trying = true;
      _trial = null;
    });
    final trial = await ref.read(awayTrialProvider)();
    if (!mounted) return;
    setState(() {
      _trying = false;
      _trial = trial;
    });
  }

  Future<void> _forgetComputer(String name) async {
    final l10n = context.l10n;
    final forget = await confirmRemoval(
      context,
      title: l10n.forgetComputerTitle,
      detail: l10n.forgetComputerDetail(name),
      confirmLabel: l10n.actionForget,
    );
    if (!forget || !mounted) return;
    await ref.read(totumProvider.notifier).forgetComputer();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final state = ref.watch(totumProvider);
    final custody = ref.watch(custodyProvider).value;
    final settings = ref.watch(appSettingsProvider);
    final agents = _agentsOf(state);
    final language = ref.watch(appLanguageProvider);
    final dev = ref.watch(devToolsProvider);
    final manualMode = dev ? ref.watch(manualModeProvider) : null;
    final connection = describeConnection(
      l10n,
      state: state.connectionState,
      hubMissing: state.hubMissing,
      identityLost: state.identityLost,
      hasSessions: state.sessions.isNotEmpty,
      hubName: state.hubName,
      vpnKnown: state.vpnKnown,
      away: state.away,
      asleepSinceMs: state.asleepSinceMs,
    );
    final record = custody is CustodyPaired ? custody.hub : null;
    final name = record?.name ?? state.hubName?.trim();
    final hasComputer = (name != null && name.isNotEmpty) || record != null;
    final computer = hasComputer ? computerName(l10n, name) : null;
    final connected = connection.face == ConnectionFace.live;

    final body = <Widget>[
      if (ref.watch(demoModeProvider))
        SettingsGroup(
          key: const Key('settings.demo'),
          title: l10n.sectionComputer,
          children: [
            SettingsInfo(
              label: l10n.demoStrip,
              detail: l10n.demoNote,
              leading: Icon(Icons.science_outlined, color: colors.foreground),
              actionKey: const Key('settings.demo.exit'),
              actionLabel: l10n.demoExit,
              onAction: () => unawaited(DemoSwitch.of(context)?.leave()),
            ),
          ],
        )
      else
        SettingsGroup(
          key: const Key('settings.computer'),
          title: l10n.sectionComputer,
          children: [
            SettingsInfo(
              label: computer ?? l10n.noComputerPaired,
              detail: computer == null ? null : connection.label,
              leading: Icon(
                Icons.computer_rounded,
                color: connected ? colors.stDone : colors.stOffline,
              ),
              actionKey: const Key('settings.pair'),
              actionLabel: hasComputer
                  ? l10n.actionPairAgain
                  : l10n.actionPairComputer,
              accent: !hasComputer,
              onAction: () => unawaited(pairComputer(context, ref)),
            ),
            if (record != null && ref.watch(awayRoadProvider).available) ...[
              if (record.away == null)
                SettingsInfo(label: l10n.awayTitle, detail: l10n.awayNeedsComputer)
              else
                SettingsToggle(
                  key: const Key('settings.away.on'),
                  label: l10n.awayTitle,
                  detail: l10n.awayDetail(record.away!.host),
                  value: settings.away,
                  onChanged: (on) => unawaited(_changeAway(on)),
                ),
              if (settings.away && record.away != null)
                SettingsInfo(
                  label: l10n.awayTest,
                  detail: _trying
                      ? l10n.awayTesting
                      : switch (_trial) {
                          null => l10n.awayTestHint,
                          AwayWorks(:final took) => l10n.awayTestWorks(
                            (took.inMilliseconds / 1000).ceil(),
                          ),
                          AwayFails(why: AwayState.unreachable) =>
                            l10n.awayUnreachableDetail,
                          AwayFails(why: AwayState.refused) =>
                            l10n.awayRefusedDetail,
                          AwayFails() => l10n.awayTestMissing,
                        },
                  actionKey: const Key('settings.away.try'),
                  actionLabel: _trying ? null : l10n.awayTry,
                  onAction: () => unawaited(_tryAway()),
                ),
            ],
            if (hasComputer)
              SettingsInfo(
                label: l10n.actionForgetComputer,
                detail: l10n.forgetComputerHint,
                actionKey: const Key('settings.forget'),
                actionLabel: l10n.actionForget,
                actionInk: colors.destructive,
                onAction: () => _forgetComputer(computer ?? l10n.computerGeneric),
              ),
          ],
        ),
      if (agents.isNotEmpty)
        SettingsGroup(
          key: const Key('settings.agents'),
          title: l10n.sectionAgents,
          children: [
            for (final agent in agents.take(_fewAgents))
              SettingsSelect(
                key: Key('settings.agent.${agent.name}'),
                label: agent.name,
                value: l10n.worksCount(agent.works),
                leading: AgentLogo(
                  agent: agent.mark,
                  name: agent.name,
                  size: 26,
                ),
                onTap: () => _openAgent(agent),
              ),
            if (agents.length > _fewAgents)
              SettingsSelect(
                key: const Key('settings.agent.all'),
                label: l10n.allCount(agents.length),
                value: '',
                onTap: () => _pick(
                  title: l10n.sectionAgents,
                  items: [
                    for (final agent in agents)
                      PickItem(
                        id: agent.name,
                        label: agent.name,
                        detail: l10n.worksCount(agent.works),
                        leading: AgentLogo(agent: agent.mark, name: agent.name),
                      ),
                  ],
                  onPick: (name) => WidgetsBinding.instance
                      .addPostFrameCallback((_) {
                        if (!mounted) return;
                        _openAgent(agents.firstWhere((it) => it.name == name));
                      }),
                ),
              ),
          ],
        ),
      const NotificationsSettingsSection(),
      SettingsGroup(
        key: const Key('settings.security'),
        title: l10n.sectionSecurity,
        children: [
          SettingsChoice<PermissionConfirmation>(
            name: 'permissions',
            label: l10n.confirmPermissions,
            values: PermissionConfirmation.values,
            chosen: settings.permissions,
            labelOf: (value) => switch (value) {
              PermissionConfirmation.risky => l10n.confirmIfRisky,
              PermissionConfirmation.always => l10n.confirmAlways,
            },
            onChosen: (value) =>
                _change((now) => now.copyWith(permissions: value)),
          ),
          SettingsChoice<SendConfirmation>(
            name: 'sends',
            label: l10n.confirmSends,
            values: SendConfirmation.values,
            chosen: settings.sends,
            labelOf: (value) => switch (value) {
              SendConfirmation.start => l10n.sendsStart,
              SendConfirmation.none => l10n.sendsNone,
              SendConfirmation.all => l10n.sendsAll,
            },
            onChosen: (value) => _change((now) => now.copyWith(sends: value)),
          ),
          SettingsToggle(
            key: const Key('settings.lock'),
            label: l10n.lockApp,
            detail: l10n.lockAppHint,
            value: settings.lock,
            onChanged: (on) => _change((now) => now.copyWith(lock: on)),
          ),
          if (_noProof)
            SettingsNote(
              l10n.proofUnavailable,
              key: const Key('settings.security.problem'),
              color: colors.stError,
            ),
        ],
      ),
      SettingsGroup(
        title: l10n.sectionVoice,
        children: [
          SettingsSelect(
            key: const Key('settings.dictation'),
            label: l10n.dictationLanguage,
            value: settings.dictationLanguage == null
                ? l10n.likeTheApp
                : _voices[settings.dictationLanguage] ??
                      settings.dictationLanguage!,
            onTap: _pickVoice,
          ),
          if (_voiceProblem != null)
            SettingsNote(
              _voiceProblem!,
              key: const Key('settings.dictation.problem'),
              color: colors.stError,
            ),
          SettingsToggle(
            key: const Key('settings.dictation.service'),
            label: l10n.dictationUseService,
            detail: l10n.dictationServiceSettingNote,
            value: settings.dictationService,
            onChanged: (on) =>
                _change((now) => now.copyWith(dictationService: on)),
          ),
        ],
      ),
      SettingsGroup(
        title: l10n.sectionLook,
        children: [
          SettingsSelect(
            key: const Key('settings.language'),
            label: l10n.appLanguageLabel,
            value: language.nativeName(l10n),
            onTap: _pickLanguage,
          ),
          _Accents(
            chosen: settings.accent,
            onChosen: (value) => _change((now) => now.copyWith(accent: value)),
          ),
          SettingsChoice<AppTheme>(
            name: 'theme',
            label: l10n.sectionTheme,
            values: const [AppTheme.system, AppTheme.dark, AppTheme.light],
            chosen: settings.theme,
            labelOf: (value) => value.label(l10n),
            onChosen: (value) => _change((now) => now.copyWith(theme: value)),
          ),
          SettingsChoice<TextSizeChoice>(
            name: 'textSize',
            label: l10n.textSizeLabel,
            values: TextSizeChoice.values,
            chosen: settings.textSize,
            labelOf: (value) => switch (value) {
              TextSizeChoice.normal => l10n.textSizeNormal,
              TextSizeChoice.large => l10n.textSizeLarge,
              TextSizeChoice.largest => l10n.textSizeLargest,
            },
            onChosen: (value) =>
                _change((now) => now.copyWith(textSize: value)),
          ),
        ],
      ),
      SettingsGroup(
        title: l10n.sectionInfo,
        children: [
          SettingsInfo(label: l10n.privacyTitle, detail: l10n.privacyNote),
          SettingsInfo(
            label: l10n.privacyPolicy,
            detail: privacyPage,
            actionKey: const ValueKey('settings.privacy'),
            actionLabel: l10n.privacyRead,
            onAction: openPrivacyPage,
          ),
          SettingsInfo(
            label: l10n.licenseTitle,
            detail: l10n.licenseNote(sourceCode),
            actionKey: const ValueKey('settings.licenses'),
            actionLabel: l10n.privacyRead,
            onAction: () => showLicensePage(
              context: context,
              applicationName: l10n.appName,
            ),
          ),
          SettingsInfo(
            label: l10n.sectionVersion,
            detail: <String>[
              shownVersion(l10n.localeName),
              if (!ref.watch(awayRoadProvider).available) l10n.versionNoAway,
            ].join('\n'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: TechnicalDetails(
            title: l10n.technicalDetailsTitle,
            rows: <(String, String)>[
              (l10n.techChannelState, connection.label),
              (l10n.infoComputer, computer ?? l10n.techNone),
              (
                l10n.techComputerFingerprint,
                record?.certificateSha256 ??
                    state.hubFingerprintCorrelation ??
                    l10n.techNotAvailable,
              ),
              (
                l10n.techPhoneId,
                state.controllerId ?? l10n.techUnknownValue,
              ),
              (
                l10n.techPermissions,
                l10n.techPermissionsValue(
                  state.grants.destinations.isEmpty
                      ? l10n.techNone
                      : state.grants.destinations.join(', '),
                  state.grants.maxClass.wireName,
                  state.grants.allowedKinds.isEmpty
                      ? l10n.techNone
                      : state.grants.allowedKinds.map((k) => k.wireName).join(','),
                  state.grants.actions.isEmpty
                      ? l10n.techNone
                      : state.grants.actions.map((a) => a.wireName).join(','),
                ),
              ),
              (
                l10n.techCustody,
                switch (custody) {
                  CustodyUnknown() => l10n.techCustodyUnreadable,
                  CustodyEmpty() => l10n.noComputerPaired,
                  CustodyPaired() => l10n.techCustodyPaired,
                  CustodyIdentityLost() => l10n.techCustodyIdentityLost,
                  null => l10n.techCustodyReading,
                },
              ),
              (
                l10n.techChannel,
                l10n.techChannelValue,
              ),
              // Solo dove c'è una cerniera: che cosa ne dice il telefono.
              if (ref.watch(hingeAngleProvider) case final angle?)
                ('Flip', describeFold(context, angle)),
            ],
          ),
          ),
        ],
      ),
      if (dev) ...[
            const SizedBox(height: 24),
            Text(l10n.sectionDevelopment, style: settingsNote(context)),
            Text(
              l10n.devOnlyInDebug,
              style: TotumFonts.sans(
                fontSize: 11.5,
                color: colors.mutedForeground,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final (index, mode) in MobileMode.values.indexed) ...[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _ModeKey(
                      mode: mode,
                      active: manualMode == mode,
                      label: switch (mode) {
                        // I nomi delle modalità forzate sono nomi propri
                        // del prodotto, uguali in ogni lingua.
                        MobileMode.full => l10n.devModeNormal,
                        MobileMode.cover => 'Flip · Cover',
                        MobileMode.flex => 'Flip · Flex',
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            TotumKey(
              key: const Key('dev.simulate'),
              size: TotumKeySize.md,
              variant: TotumKeyVariant.lime,
              onPressed: () => ref.read(totumProvider.notifier).simulateEvent(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.notifications_active_outlined, size: 16),
                  const SizedBox(width: 8),
                  Text(l10n.devSimulateRequest),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TotumKey(
              key: const Key('dev.unlock'),
              size: TotumKeySize.md,
              variant: TotumKeyVariant.outline,
              onPressed: _probeUnlock,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.fingerprint, size: 16),
                  const SizedBox(width: 8),
                  Text(l10n.devTestUnlock),
                ],
              ),
            ),
            if (_probe != null) ...[
              const SizedBox(height: 6),
              Text(
                _probe!,
                key: const Key('dev.unlock.result'),
                style: TotumFonts.sans(
                  fontSize: 12,
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ],
    ];

    return Material(
      color: colors.background,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageTitle(title: l10n.settingsTitle, onClose: widget.onClose),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      14,
                      0,
                      14,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: body,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// I colori dei pulsanti: sette campioni, con accanto il nome di quello in
/// uso. Un colore da solo non basta a dire quale sia.
class _Accents extends StatelessWidget {
  const _Accents({required this.chosen, required this.onChosen});

  final AccentChoice chosen;
  final ValueChanged<AccentChoice> onChosen;

  static String _name(AppLocalizations l10n, AccentChoice accent) =>
      switch (accent) {
        AccentChoice.lime => l10n.accentLime,
        AccentChoice.blue => l10n.accentBlue,
        AccentChoice.violet => l10n.accentViolet,
        AccentChoice.mint => l10n.accentMint,
        AccentChoice.coral => l10n.accentCoral,
        AccentChoice.pink => l10n.accentPink,
        AccentChoice.neutral => l10n.accentNeutral,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text.rich(
            TextSpan(
              text: l10n.accentLabel,
              children: [
                TextSpan(
                  text: '  ${_name(l10n, chosen)}',
                  style: TextStyle(color: colors.mutedForeground),
                ),
              ],
            ),
            style: TotumFonts.sans(
              fontSize: context.type.body,
              fontWeight: FontWeight.w500,
              color: colors.foreground,
            ),
          ),
          Wrap(
            children: [
              for (final accent in AccentChoice.values)
                Semantics(
                  button: true,
                  selected: accent == chosen,
                  label: _name(l10n, accent),
                  onTap: () => onChosen(accent),
                  excludeSemantics: true,
                  child: InkResponse(
                    key: Key('settings.accent.${accent.name}'),
                    radius: 24,
                    onTap: () => onChosen(accent),
                    child: SizedBox.square(
                      dimension: 48,
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 36,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              width: 2,
                              color: accent == chosen
                                  ? colors.foreground
                                  : Colors.transparent,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent.fill(colors),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tasto della modalità forzata (sviluppo).
class _ModeKey extends ConsumerWidget {
  const _ModeKey({
    required this.mode,
    required this.active,
    required this.label,
  });

  final MobileMode mode;
  final bool active;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TotumKey(
      size: TotumKeySize.md,
      variant: active ? TotumKeyVariant.solid : TotumKeyVariant.ghost,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      semanticLabel: context.l10n.semanticMode(label),
      pressed: active,
      onPressed: () => ref
          .read(manualModeProvider.notifier)
          .set(active ? null : mode),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
