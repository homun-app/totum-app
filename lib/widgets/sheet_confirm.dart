// Conferma esplicita (AD-019) per una decisione sensibile: la pressione prolungata riempie la barra e solo allora conferma.
// Con un lettore di schermo la conferma è un'azione semantica esplicita che
// mantiene due passi: la prima attivazione prepara, la seconda invia.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/session_mapping.dart';
import '../logic/user_messages.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'agent_logo.dart';
import 'brand.dart';
import 'sheet_detail.dart' show AutonomyNote, agentSays;
import 'page_key.dart';
import 'ui.dart';

/// Quanto resta armata una conferma accessibile prima di tornare a due passi.
const Duration confirmArmWindow = Duration(seconds: 10);

class HoldToConfirmKey extends StatefulWidget {
  const HoldToConfirmKey({
    super.key,
    required this.hold,
    required this.actionVerb,
    required VoidCallback onConfirm,
  }) : _onConfirm = onConfirm;

  final AnimationController hold;
  final String actionVerb;
  final VoidCallback _onConfirm;

  @override
  State<HoldToConfirmKey> createState() => _HoldToConfirmKeyState();
}

class _HoldToConfirmKeyState extends State<HoldToConfirmKey> {
  bool _armed = false;
  Timer? _disarm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Cambia il modo di navigazione (lettore di schermo acceso o spento):
    // la conferma ricomincia da due passi.
    _disarmNow();
  }

  @override
  void dispose() {
    _disarm?.cancel();
    super.dispose();
  }

  void _disarmNow() {
    _disarm?.cancel();
    _disarm = null;
    if (_armed && mounted) setState(() => _armed = false);
  }

  /// Azione esplicita, in due passi: la prima attivazione prepara la
  /// conferma, la seconda la invia.
  void _tap() {
    if (_armed) {
      _disarmNow();
      widget._onConfirm();
      return;
    }
    setState(() => _armed = true);
    _disarm = Timer(confirmArmWindow, () {
      if (mounted) setState(() => _armed = false);
      _disarm = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final verb = widget.actionVerb;
    final accessible = MediaQuery.accessibleNavigationOf(context);
    final armed = _armed;
    final text = accessible
        ? (armed ? l10n.tapAgainToVerb(verb) : l10n.tapTwiceToVerb(verb))
        : l10n.holdToVerb(verb);
    final hold = widget.hold;
    return Semantics(
      button: true,
      label: l10n.semanticExplicitConfirmFor(verb),
      hint: armed
          ? l10n.semanticActivateAgainToConfirm
          : (accessible
              ? l10n.semanticTwoActivationsHint
              : l10n.semanticHoldHint(verb)),
      onTap: _tap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Con la navigazione accessibile ogni tocco vale come un'attivazione.
        onTap: accessible ? _tap : null,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: accessible ? null : (_) => hold.forward(),
          onPointerUp: accessible
              ? null
              : (_) {
                  if (hold.status != AnimationStatus.completed) hold.reverse();
                },
          onPointerCancel: accessible
              ? null
              : (_) {
                  if (hold.status != AnimationStatus.completed) hold.reverse();
                },
          child: AnimatedContainer(
            duration: totumMotionDuration(
              context,
              const Duration(milliseconds: 160),
            ),
            constraints: const BoxConstraints(minHeight: 56),
            decoration: BoxDecoration(
              color: armed ? colors.primary.withValues(alpha: 0.22) : colors.secondary,
              borderRadius: BorderRadius.circular(16),
              border: armed
                  ? Border.all(color: colors.primary.withValues(alpha: 0.6))
                  : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: hold,
                    builder: (context, _) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: hold.value,
                      heightFactor: 1.0,
                      child: Container(color: colors.primary),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: AnimatedBuilder(
                    animation: hold,
                    builder: (context, _) {
                      final holding = hold.value > 0.05;
                      return Text(
                        text,
                        textAlign: TextAlign.center,
                        style: TotumFonts.sans(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: holding
                              ? colors.primaryForeground
                              : colors.foreground,
                        ),
                      );
                    },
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

class ConfirmSheetBody extends ConsumerStatefulWidget {
  const ConfirmSheetBody({
    super.key,
    required this.id,
    this.decision = 'approve',
    this.replyText,
    this.requestId,
    this.answers = const <QuestionAnswer>[],
  });

  final String id;
  final String decision;
  final String? replyText;

  /// La richiesta mostrata: se nel frattempo ne arriva un'altra non si
  /// conferma più nulla.
  final String? requestId;

  /// Le risposte da confermare, una per domanda.
  final List<QuestionAnswer> answers;

  @override
  ConsumerState<ConfirmSheetBody> createState() => _ConfirmSheetBodyState();
}

class _ConfirmSheetBodyState extends ConsumerState<ConfirmSheetBody>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _holdCtrl;
  String? _layoutSignature;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _holdCtrl =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 900),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _confirmExplicitly();
          }
        });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.of(context);
    final features = media.displayFeatures
        .map(
          (f) =>
              '${f.type.name}:${f.state.name}:'
              '${f.bounds.left},${f.bounds.top},'
              '${f.bounds.width},${f.bounds.height}',
        )
        .join('|');
    final signature =
        '${media.size.width}x${media.size.height}:'
        '${media.viewInsets.bottom}:${media.padding.top}:$features';
    if (_layoutSignature != null && _layoutSignature != signature) {
      _cancelHold();
    }
    _layoutSignature = signature;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _cancelHold();
  }

  void _cancelHold() {
    if (_holdCtrl.isAnimating || _holdCtrl.value > 0) {
      _holdCtrl.stop();
      _holdCtrl.value = 0;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _holdCtrl.dispose();
    super.dispose();
  }

  void _confirmExplicitly() {
    final notifier = ref.read(totumProvider.notifier);
    notifier.closeSheet();
    switch (widget.decision) {
      case 'answer':
        notifier.answer(
          widget.id,
          requestId: widget.requestId,
          answers: widget.answers,
          confirmed: true,
        );
        return;
      case 'instruct':
        notifier.instruct(widget.id, widget.replyText!, confirmed: true);
        return;
      case 'stop':
        notifier.stop(widget.id, confirmed: true);
        return;
    }
    if (widget.decision == 'reply' && widget.replyText != null) {
      notifier.reply(
        widget.id,
        widget.replyText!,
        confirmed: true,
        requestId: widget.requestId,
      );
    } else {
      notifier.decide(
        widget.id,
        widget.decision,
        confirmed: true,
        requestId: widget.requestId,
      );
    }
  }

  /// Intestazione della conferma, come nel mockup: scudo e «Operazione
  /// sensibile», senza classe, base della classe né revisione.
  Widget _sensitiveHeader(BuildContext context) {
    final colors = context.totum;
    return Row(
      children: [
        Icon(Icons.shield_outlined, size: 16, color: colors.stApproval),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.l10n.sensitiveOperation.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TotumFonts.sans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: colors.stApproval,
            ),
          ),
        ),
      ],
    );
  }

  /// Ciò che si stava per fare non vale più: si dice perché e si chiude, senza
  /// tasti che decidano altro.
  Widget _gone(BuildContext context, String reason) {
    final l10n = context.l10n;
    return Padding(
      key: const Key('confirm.gone'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            reason,
            style: TotumFonts.sans(
              fontSize: 16,
              height: 1.4,
              color: context.totum.foreground,
            ),
          ),
          const SizedBox(height: 16),
          TotumKey(
            size: TotumKeySize.lg,
            height: 56,
            onPressed: ref.read(totumProvider.notifier).closeSheet,
            child: Text(l10n.actionClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final sessions = ref.watch(totumProvider.select((st) => st.sessions));
    final notifier = ref.read(totumProvider.notifier);
    final idx = sessions.indexWhere((x) => x.id == widget.id);
    if (idx < 0) return const SizedBox.shrink();
    final s = sessions[idx];
    final activeReq = notifier.activeRequestForSession(
      s.id,
      kind: switch (widget.decision) {
        'reply' || 'answer' => RequestKind.input,
        _ => RequestKind.approval,
      },
    );
    final seen = widget.requestId;
    // Un'azione che la persona comincia non ha una richiesta: vale finché la
    // sessione la accetta ancora.
    final stands = switch (widget.decision) {
      'instruct' =>
        s.textUse == TextUse.instruct || s.textUse == TextUse.takeOver,
      'stop' => s.canStop,
      'approveAlways' =>
        activeReq != null &&
            s.lasting?.requestId == activeReq.request.requestId &&
            (seen == null || seen == activeReq.request.requestId),
      _ =>
        activeReq != null &&
            (seen == null || seen == activeReq.request.requestId),
    };
    if (!stands) {
      return _gone(context, switch (widget.decision) {
        'instruct' =>
          s.replyUnavailableReason?.text(l10n) ?? l10n.requestChanged,
        'stop' => l10n.nothingToInterrupt,
        _ => l10n.requestChanged,
      });
    }

    final desc = activeReq?.request;
    // Ciò che la riga non dice tutto si legge qui, e si approva in fondo
    // (AD-118).
    final approves =
        widget.decision == 'approve' || widget.decision == 'approveAlways';
    final asked = s.request?.requestId == desc?.requestId ? s.request : null;
    final reads = approves && desc != null && !saysAll(desc.action.description);
    final whole = reads ? asked?.whole : null;
    if (reads && whole == null) return _gone(context, l10n.onlyRefuse);
    // La pressione resta per ciò che la chiede.
    final holds =
        !reads ||
        widget.decision == 'approveAlways' ||
        (asked?.sensitive ?? true);
    final agentName = sessionAgentName(s);
    final title = switch (widget.decision) {
      'stop' => l10n.interruptTitle(agentName),
      'instruct' || 'answer' => s.headline(l10n),
      _ when reads => s.headline(l10n),
      _ => shownAction(desc!.action.description),
    };
    final explanation = switch (widget.decision) {
      'stop' when s.passage != null => l10n.interruptThereDetail,
      'stop' => l10n.interruptDetail,
      'instruct' when s.textUse == TextUse.takeOver =>
        passageText(l10n, s.passage, agentName),
      'instruct' when s.suggestion != null => l10n.suggestDetail(agentName),
      'instruct' || 'answer' => null,
      _ => switch (desc!.explanation) {
        final said? => agentSays(agentName, said),
        null => null,
      },
    };
    final actionVerb = switch (widget.decision) {
      'approveAlways' => l10n.verbAlways,
      'reject' => l10n.verbReject,
      'reply' || 'answer' => l10n.verbSendReply,
      'instruct' when s.suggestion != null => l10n.verbSendSuggestion,
      'instruct' when s.textUse == TextUse.takeOver =>
        passageVerb(l10n, s.passage),
      'instruct' => l10n.verbSendInstruction,
      'stop' => l10n.verbInterrupt,
      _ => l10n.verbApprove,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (holds) ...[
            _sensitiveHeader(context),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              AgentLogo(agent: s.agent, name: s.sessionName, size: 28),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TotumFonts.sans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                    Text(
                      '$agentName · ${s.place}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TotumFonts.sans(
                        fontSize: 13,
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (whole != null) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('confirm.whole'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.device,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                whole.text,
                style: TotumFonts.mono(
                  fontSize: 15,
                  height: 1.45,
                  color: bandColors.foreground,
                ),
              ),
            ),
            if (whole.covered) ...[
              const SizedBox(height: 10),
              Text(
                l10n.secretsCovered,
                key: const Key('confirm.covered'),
                style: TotumFonts.sans(
                  fontSize: 15,
                  height: 1.4,
                  color: colors.stApproval,
                ),
              ),
            ],
          ],
          if (widget.decision == 'approveAlways') ...[
            const SizedBox(height: 12),
            Text(
              l10n.alwaysAllowFor(agentName),
              style: TotumFonts.sans(fontSize: 15, color: colors.foreground),
            ),
            const SizedBox(height: 8),
            Container(
              key: const Key('confirm.rules'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.device,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  for (final rule in s.lasting!.rules)
                    Text(
                      rule,
                      style: TotumFonts.mono(
                        fontSize: 15,
                        color: bandColors.foreground,
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (widget.answers.isNotEmpty) ...[
            const SizedBox(height: 12),
            _AnswersCard(questions: s.questions, answers: widget.answers),
          ],
          if (widget.replyText != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.device,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.replyText!,
                style: TotumFonts.mono(fontSize: 15, color: bandColors.foreground),
              ),
            ),
          ],
          if (widget.decision == 'instruct')
            if (autonomyWarning(l10n, s.suggestion, agentName)
                case final warning?) ...[
              const SizedBox(height: 12),
              AutonomyNote(warning, key: const Key('confirm.autonomy')),
            ],
          if (explanation != null) ...[
            const SizedBox(height: 10),
            Text(
              explanation,
              style: TotumFonts.sans(
                fontSize: 15,
                color: colors.mutedForeground,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              TotumKey(
                size: TotumKeySize.lg,
                semanticLabel: l10n.semanticCancelConfirmation,
                onPressed: notifier.closeSheet,
                height: 56,
                child: Text(l10n.actionCancel),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: holds
                    ? HoldToConfirmKey(
                        key: const Key('confirm.hold'),
                        hold: _holdCtrl,
                        actionVerb: actionVerb,
                        onConfirm: _confirmExplicitly,
                      )
                    : PageKey(
                        key: const Key('confirm.yes'),
                        label: l10n.actionApprove,
                        minHeight: 56,
                        accent: true,
                        target: '${s.id}/${desc.requestId}',
                        onTap: _confirmExplicitly,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Le risposte com'erano quando si è premuto «Invia», ognuna sotto la sua
/// domanda.
class _AnswersCard extends StatelessWidget {
  const _AnswersCard({required this.questions, required this.answers});

  final List<SessionQuestion> questions;
  final List<QuestionAnswer> answers;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final style = TotumFonts.sans(
      fontSize: 16,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: colors.primary,
    );
    return Container(
      key: const Key('confirm.answers'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.device,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, answer) in answers.indexed)
            if (index < questions.length) ...[
              if (index > 0) const SizedBox(height: 12),
              Text(
                questions[index].text,
                style: TotumFonts.sans(
                  fontSize: 14,
                  height: 1.35,
                  color: colors.primary.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 2),
              for (final option in answer.options)
                if (option < questions[index].options.length)
                  Text(questions[index].options[option].label, style: style),
              if (answer.text != null) Text(answer.text!, style: style),
            ],
        ],
      ),
    );
  }
}
