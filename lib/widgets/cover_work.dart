// Un lavoro aperto sullo schermo esterno: ciò che l'agente ha detto, o sta
// facendo, a tutto schermo; si risponde a voce. Lasciato lì, si torna alla
// pagina di prima.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../voice/dictation_controller.dart';
import 'desk_theme.dart';
import 'page_key.dart';
import 'short_keyboard.dart';
import 'toast_bar.dart';
import 'ui.dart' show FadedEnd;
import 'work_page.dart';

class CoverWork extends ConsumerStatefulWidget {
  const CoverWork({super.key, required this.id});

  final String id;

  @override
  ConsumerState<CoverWork> createState() => _CoverWorkState();
}

class _CoverWorkState extends ConsumerState<CoverWork> {
  static const Duration _rest = Duration(minutes: 1);

  Timer? _back;

  /// La bozza com'era aprendo il lavoro: «Annulla» torna lì.
  String _base = '';

  /// Vero dopo «Annulla», finché non si riprende il microfono o non cambia il
  /// testo.
  bool _aside = false;

  @override
  void initState() {
    super.initState();
    _begin();
  }

  @override
  void didUpdateWidget(covariant CoverWork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _begin();
  }

  @override
  void dispose() {
    _back?.cancel();
    super.dispose();
  }

  void _begin() {
    final state = ref.read(totumProvider);
    final s = state.sessions.where((s) => s.id == widget.id).firstOrNull;
    _base = s == null ? '' : state.drafts[replyTargetOf(s).draftKey] ?? '';
    _aside = false;
    _wait();
  }

  /// Ciò che si è detto resta in bozza, e riaprendo si ritrova.
  void _wait() {
    _back?.cancel();
    _back = Timer(_rest, () {
      if (!mounted) return;
      final sheet = ref.read(totumProvider).sheet;
      final phase = ref.read(dictationProvider).phase;
      // Chi sta parlando o confermando non viene interrotto.
      if (phase == DictationPhase.listening ||
          phase == DictationPhase.preparing ||
          sheet is! DetailSheet ||
          sheet.id != widget.id) {
        return _wait();
      }
      ref.read(totumProvider.notifier).closeSheet();
    });
  }

  void _speak(Session s) {
    ref.read(totumProvider.notifier).buzz();
    setState(() => _aside = false);
    unawaited(ref.read(dictationProvider.notifier).dictate(replyTargetOf(s)));
  }

  void _cancel(Session s) {
    ref.read(dictationProvider.notifier).end();
    ref
        .read(totumProvider.notifier)
        .updateDraft(replyTargetOf(s).draftKey, _base);
    setState(() => _aside = true);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(
      totumProvider.select(
        (st) => st.sessions.where((s) => s.id == widget.id).firstOrNull,
      ),
    );
    final speaks = s != null && speaksTo(s);
    final target = speaks ? replyTargetOf(s) : null;
    final draft = ref.watch(
      totumProvider.select((st) => st.drafts[target?.draftKey] ?? ''),
    );
    if (draft != _base) _aside = false;
    final talks =
        target != null &&
        ref.watch(dictationProvider.select((it) => it.target)) == target;
    // Una bozza, anche scritta a telefono aperto, si rilegge e si manda da qui.
    final speaking =
        target != null && !_aside && (talks || draft.trim().isNotEmpty);
    final l10n = context.l10n;
    return DeskTheme(
      type: const TotumType(title: 24, body: 24, small: 19),
      child: Listener(
        onPointerDown: (_) => _wait(),
        child: Column(
          children: [
            if (speaking)
              Expanded(
                child: SpokenReply(session: s!, onCancel: () => _cancel(s)),
              )
            else ...[
              Expanded(
                child: FadedEnd(child: WorkTranscript(id: widget.id)),
              ),
              const ToastBar(),
              if (s != null) WorkComposer(id: widget.id),
              if (!ShortKeyboard.of(context))
                Builder(
                  builder: (context) => CoverStrip(
                    children: [
                      PageKey(
                        key: const Key('detail.back'),
                        icon: Icons.arrow_back_rounded,
                        semanticLabel: l10n.semanticCloseDetails,
                        width: 48,
                        radius: 24,
                        onTap: ref.read(totumProvider.notifier).closeSheet,
                      ),
                      if (speaks) ...[
                        const SizedBox(width: 10),
                        PageKey(
                          key: const Key('detail.mic'),
                          icon: Icons.mic_none_rounded,
                          semanticLabel: l10n.semanticDictateReply,
                          width: 48,
                          radius: 24,
                          ink: context.totum.accentInk,
                          target: '${s.id}/${s.questionRequestId}',
                          onTap: () => _speak(s),
                        ),
                      ],
                      const StripClock(),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
