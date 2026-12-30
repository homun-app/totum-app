// Quanto una chat fa senza chiedere (AD-112): si legge sempre nello stesso
// posto, sopra il campo, e si cambia da un foglio.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/session_mapping.dart';
import '../logic/user_messages.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart' show Autonomy;
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'page_key.dart';

/// Vero se di questa chat si sa, o si sa dove si decide, quanto chiede.
bool showsMode(Session s) => s.autonomy != null || s.passage != null;

/// La modalità accanto al nome dell'agente, in testata: si legge sempre.
/// `null` se non si sa qual è: allora lo dice la riga sopra il campo.
String? modeBrief(AppLocalizations l10n, Session s) {
  final autonomy = s.autonomy;
  if (autonomy == null || autonomy.isUnknown) return null;
  final label = modeWords(l10n, autonomy.now, agent: s.agent).$1;
  // «Un'altra», da sola, non direbbe di che cosa.
  return autonomy.now == null ? l10n.modeNow(label) : label;
}

/// Nel riquadro chiuso resta il solo segno; che modalità è lo dice la testata.
class ModeIcon extends ConsumerWidget {
  const ModeIcon({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = session;
    return PageKey(
      key: const Key('detail.mode'),
      semanticLabel: switch (modeBrief(l10n, s)) {
        final brief? when s.autonomy?.now != null => l10n.modeNow(brief),
        final brief? => brief,
        null => l10n.modeUnknown,
      },
      icon: Icons.tune_rounded,
      iconSize: 22,
      color: Colors.transparent,
      ink: context.totum.mutedForeground,
      width: 48,
      radius: 24,
      target: s.id,
      onTap: () => ref.read(totumProvider.notifier).askMode(s.id),
    );
  }
}

/// La riga con le parole: «Modalità: Chiede prima».
class ModeLine extends ConsumerWidget {
  const ModeLine({super.key, required this.session, this.brief = false});

  final Session session;

  /// Solo il nome della modalità, su una riga: sta fra altri tasti.
  final bool brief;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.totum;
    final s = session;
    final autonomy = s.autonomy;
    final full = autonomy == null
        ? l10n.modeOnComputer
        : autonomy.isUnknown
        ? l10n.modeUnknown
        : l10n.modeNow(modeWords(l10n, autonomy.now, agent: s.agent).$1);
    final label = brief ? modeBrief(l10n, s) ?? full : full;
    const key = Key('detail.mode');
    // Il testo resta allo stesso posto anche quando non è un tasto.
    if (!s.canSetAutonomy) {
      return Container(
        key: key,
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(vertical: 6),
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          maxLines: brief ? 2 : null,
          overflow: brief ? TextOverflow.ellipsis : null,
          style: TotumFonts.sans(
            fontSize: context.type.small,
            height: 1.2,
            color: colors.mutedForeground,
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: PageKey(
        key: key,
        label: label,
        semanticLabel: full,
        oneLine: brief,
        icon: Icons.tune_rounded,
        iconSize: 20,
        color: Colors.transparent,
        inset: brief ? 13 : 4,
        radius: 22,
        minHeight: brief ? 48 : 44,
        weight: FontWeight.w500,
        target: s.id,
        onTap: () => ref.read(totumProvider.notifier).askMode(s.id),
      ),
    );
  }
}

class ModeSheetBody extends ConsumerWidget {
  const ModeSheetBody({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.totum;
    final type = context.type;
    final s = ref.watch(
      totumProvider.select(
        (st) => st.sessions.where((s) => s.id == id).firstOrNull,
      ),
    );
    final autonomy = s?.autonomy;
    if (s == null || autonomy == null) return const SizedBox.shrink();
    TextStyle small() => TotumFonts.sans(
      fontSize: type.small,
      height: 1.35,
      color: colors.mutedForeground,
    );
    Widget choice(Autonomy mode) {
      final now = mode == autonomy.now && !autonomy.uncertain;
      final (label, detail) = modeWords(l10n, mode, agent: s.agent);
      return Semantics(
        button: true,
        selected: now,
        child: Material(
          color: now ? colors.accent : colors.secondary,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('mode.${mode.name}'),
            onTap: () {
              final notifier = ref.read(totumProvider.notifier);
              notifier.closeSheet();
              unawaited(notifier.setAutonomy(id, mode));
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                spacing: 12,
                children: [
                  Icon(
                    now
                        ? Icons.radio_button_checked_rounded
                        : autonomy.widens(mode)
                        ? Icons.fingerprint_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 22,
                    color: colors.foreground,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TotumFonts.sans(
                            fontSize: type.body,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            color: colors.foreground,
                          ),
                        ),
                        if (detail != null) Text(detail, style: small()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            l10n.modeTitle(sessionAgentName(s)),
            style: TotumFonts.sans(
              fontSize: type.title,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: colors.foreground,
            ),
          ),
          for (final mode in autonomy.choices) choice(mode),
          Text(l10n.modeWider, style: small()),
        ],
      ),
    );
  }
}
