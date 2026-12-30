// Un agente nelle impostazioni: il simbolo e il colore con cui si riconosce, e
// la strada per i suoi lavori. Ogni scelta vale subito.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/agent_looks.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/agent_pictures.dart';
import '../state/app_settings.dart';
import '../state/totum_store.dart' show commandClockProvider;
import '../theme/totum_theme.dart';
import 'agent_logo.dart';
import 'page_key.dart';
import 'pick_page.dart';
import 'settings_section.dart';

class AgentLookPage extends ConsumerStatefulWidget {
  const AgentLookPage({
    super.key,
    required this.agent,
    required this.name,
    required this.onWorks,
  });

  final AgentId agent;
  final String name;

  /// Mostra i lavori dell'agente.
  final VoidCallback onWorks;

  @override
  ConsumerState<AgentLookPage> createState() => _AgentLookPageState();
}

class _AgentLookPageState extends ConsumerState<AgentLookPage> {
  bool _picking = false;
  bool _failed = false;

  Future<void> _pickPicture() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _failed = false;
    });
    final outcome = await ref
        .read(agentPicturesProvider.notifier)
        .choose(widget.name);
    if (!mounted) return;
    setState(() {
      _picking = false;
      _failed = outcome == PictureChange.failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AgentLookPage(:agent, :name, :onWorks) = widget;
    final colors = context.totum;
    final l10n = context.l10n;
    final look = watchAgentLook(ref, agent, name);
    final first = firstLook(agent);
    final picture = ref.watch(agentPicturesProvider.select((it) => it[name]));
    final pictures = ref.read(agentPicturesProvider.notifier);

    // Scegliere un simbolo o un colore toglie l'immagine.
    void choose(AgentLook next) {
      final at = ref.read(commandClockProvider)();
      unawaited(pictures.remove(name));
      unawaited(
        ref.read(appSettingsProvider.notifier).change((now) {
          final looks = <String, AgentLook>{...now.agentLooks}..remove(name);
          if (next != first) looks[name] = next;
          return now.copyWith(
            agentLooks: looks,
            agentLooksAt: <String, int>{...now.agentLooksAt, name: at},
          );
        }),
      );
    }

    final sign = look.sign;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageTitle(
                  title: name,
                  onClose: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ExcludeSemantics(
                          child: Center(
                            child: AgentMark(
                              agent: agent,
                              look: look,
                              picture: picture,
                              size: 64,
                            ),
                          ),
                        ),
                        _Choices(
                          title: l10n.agentSymbol,
                          chosen: picture != null
                              ? l10n.agentPicture
                              : sign == null
                              ? l10n.agentOwnLogo
                              : _signName(l10n, sign),
                          children: [
                            if (hasOwnLogo(agent))
                              _Choice(
                                key: const Key('look.logo'),
                                label: l10n.agentOwnLogo,
                                chosen: picture == null && sign == null,
                                onTap: () => choose(first),
                                child: AgentMark(agent: agent, look: first),
                              ),
                            for (final it in AgentSign.values)
                              _Choice(
                                key: Key('look.sign.${it.name}'),
                                label: _signName(l10n, it),
                                chosen: picture == null && it == sign,
                                onTap: () => choose(AgentLook(it, look.tint)),
                                child: SignMark(
                                  it,
                                  size: 28,
                                  color: picture == null && it == sign
                                      ? look.tint.on(colors)
                                      : colors.foreground,
                                ),
                              ),
                          ],
                        ),
                        // Un logo e un'immagine tengono i loro colori.
                        if (picture == null && sign != null)
                          _Choices(
                            title: l10n.agentColor,
                            chosen: _tintName(l10n, look.tint),
                            children: [
                              for (final it in AgentTint.values)
                                _Choice(
                                  key: Key('look.tint.${it.name}'),
                                  label: _tintName(l10n, it),
                                  chosen: it == look.tint,
                                  onTap: () => choose(AgentLook(sign, it)),
                                  child: Icon(
                                    Icons.circle,
                                    size: 30,
                                    color: it.on(colors),
                                  ),
                                ),
                            ],
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(6, 12, 6, 16),
                          child: Text(
                            l10n.agentLookNote,
                            style: settingsNote(context),
                          ),
                        ),
                        SettingsGroup(
                          title: l10n.agentPicture,
                          children: [
                            SettingsInfo(
                              label: _failed
                                  ? l10n.agentPictureFailed
                                  : l10n.agentPictureNote,
                              actionKey: const Key('look.picture'),
                              actionLabel: picture == null
                                  ? l10n.agentPicturePick
                                  : l10n.agentPictureChange,
                              onAction: () => unawaited(_pickPicture()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        PageKey(
                          key: const Key('look.works'),
                          label: l10n.agentShowWorks,
                          onTap: () {
                            Navigator.of(context).pop();
                            onWorks();
                          },
                        ),
                        if (picture != null || look != first) ...[
                          const SizedBox(height: 8),
                          PageKey(
                            key: const Key('look.reset'),
                            label: l10n.agentLookReset,
                            onTap: () => choose(first),
                          ),
                        ],
                      ],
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

/// Un gruppo di scelte: il titolo dice per nome quella in uso, perché un
/// simbolo o un colore da soli non bastano.
class _Choices extends StatelessWidget {
  const _Choices({
    required this.title,
    required this.chosen,
    required this.children,
  });

  final String title;
  final String chosen;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
          child: Text.rich(
            TextSpan(
              text: title,
              children: [
                TextSpan(
                  text: '  $chosen',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ),
            style: TotumFonts.sans(
              fontSize: context.type.body,
              fontWeight: FontWeight.w600,
              color: colors.foreground,
            ),
          ),
        ),
        Material(
          color: colors.card,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.chosen,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool chosen;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: chosen,
    label: label,
    onTap: onTap,
    excludeSemantics: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            width: 2,
            color: chosen ? context.totum.foreground : Colors.transparent,
          ),
        ),
        child: child,
      ),
    ),
  );
}

String _signName(AppLocalizations l10n, AgentSign sign) => switch (sign) {
  AgentSign.terminal => l10n.signTerminal,
  AgentSign.code => l10n.signCode,
  AgentSign.binary => l10n.signBinary,
  AgentSign.cursor => l10n.signCursor,
  AgentSign.branch => l10n.signBranch,
  AgentSign.circuits => l10n.signCircuits,
  AgentSign.braces => l10n.signBraces,
  AgentSign.laptop => l10n.signLaptop,
  AgentSign.robot => l10n.signRobot,
  AgentSign.chip => l10n.signChip,
  AgentSign.at => l10n.signAt,
  AgentSign.network => l10n.signNetwork,
  AgentSign.dialog => l10n.signDialog,
  AgentSign.file => l10n.signFile,
  AgentSign.folder => l10n.signFolder,
  AgentSign.window => l10n.signWindow,
  AgentSign.columns => l10n.signColumns,
  AgentSign.pullRequest => l10n.signPullRequest,
  AgentSign.merge => l10n.signMerge,
  AgentSign.search => l10n.signSearch,
  AgentSign.brackets => l10n.signBrackets,
  AgentSign.regex => l10n.signRegex,
  AgentSign.hash => l10n.signHash,
  AgentSign.bug => l10n.signBug,
  AgentSign.package => l10n.signPackage,
  AgentSign.workflow => l10n.signWorkflow,
  AgentSign.blocks => l10n.signBlocks,
  AgentSign.keyboard => l10n.signKeyboard,
  AgentSign.mouse => l10n.signMouse,
  AgentSign.database => l10n.signDatabase,
  AgentSign.server => l10n.signServer,
  AgentSign.cloud => l10n.signCloud,
  AgentSign.wifi => l10n.signWifi,
  AgentSign.plug => l10n.signPlug,
  AgentSign.key => l10n.signKey,
  AgentSign.monitor => l10n.signMonitor,
  AgentSign.phone => l10n.signPhone,
  AgentSign.disk => l10n.signDisk,
  AgentSign.router => l10n.signRouter,
  AgentSign.gamepad => l10n.signGamepad,
  AgentSign.bolt => l10n.signBolt,
  AgentSign.compare => l10n.signCompare,
};

String _tintName(AppLocalizations l10n, AgentTint tint) => switch (tint) {
  AgentTint.coral => l10n.accentCoral,
  AgentTint.orange => l10n.tintOrange,
  AgentTint.brown => l10n.tintBrown,
  AgentTint.olive => l10n.tintOlive,
  AgentTint.green => l10n.tintGreen,
  AgentTint.teal => l10n.tintTeal,
  AgentTint.sky => l10n.tintSky,
  AgentTint.blue => l10n.accentBlue,
  AgentTint.indigo => l10n.tintIndigo,
  AgentTint.violet => l10n.accentViolet,
  AgentTint.pink => l10n.accentPink,
  AgentTint.neutral => l10n.accentNeutral,
};
