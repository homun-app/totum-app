// I testi dell'agente (AD-073) nelle schermate: la domanda con le risposte
// che propone, da toccare dove si risponde da qui, e l'ultimo messaggio.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../theme/totum_theme.dart';
import 'markdown_view.dart';
import 'stable_tap.dart';
import 'voice_lines.dart' show TextTouch;

/// Una domanda e le sue risposte. Con [onChoose] le risposte sono tasti;
/// senza, si leggono soltanto e si risponde sul computer.
class QuestionView extends StatelessWidget {
  const QuestionView({
    super.key,
    required this.question,
    this.index = 0,
    this.chosen = const <int>{},
    this.onChoose,
    this.written,
    this.target = '',
    this.keyPrefix,
    this.shows,
  });

  /// Per le chiavi delle risposte, dove se ne vedono di più lavori insieme.
  final String? keyPrefix;

  /// Quante risposte al più si vedono; senza, tutte.
  final int? shows;

  final SessionQuestion question;

  /// Di quale richiesta è: un tocco non passa alla domanda che ne prende il
  /// posto.
  final Object target;

  /// Il suo posto fra le domande della sessione.
  final int index;
  final Set<int> chosen;
  final ValueChanged<int>? onChoose;

  /// Il campo per una risposta diversa da quelle proposte.
  final Widget? written;

  static String _letter(int position) =>
      String.fromCharCode('A'.codeUnitAt(0) + position);

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final many = question.multiSelect ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          question.text,
          style: TotumFonts.sans(
            fontSize: context.type.body,
            height: 1.48,
            color: colors.foreground,
          ),
        ),
        if (many)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              context.l10n.questionMultiSelect,
              style: TotumFonts.sans(
                fontSize: context.type.small,
                color: colors.mutedForeground,
              ),
            ),
          ),
        for (final (position, option) in question.options.take(shows ?? question.options.length).indexed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: onChoose == null
                ? _OptionText(option: option, letter: _letter(position))
                : _OptionKey(
                    key: Key(
                      '${keyPrefix ?? 'question.$index'}.option.$position',
                    ),
                    option: option,
                    letter: _letter(position),
                    target: target,
                    many: many,
                    chosen: chosen.contains(position),
                    onPressed: () => onChoose!(position),
                  ),
          ),
        if (written != null)
          Padding(padding: const EdgeInsets.only(top: 8), child: written),
      ],
    );
  }
}

/// Una risposta proposta, da toccare: tutta la riga è il tasto.
class _OptionKey extends StatelessWidget {
  const _OptionKey({
    super.key,
    required this.option,
    required this.letter,
    required this.target,
    required this.many,
    required this.chosen,
    required this.onPressed,
  });

  final QuestionOption option;
  final String letter;
  final Object target;
  final bool many;
  final bool chosen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Semantics(
      button: true,
      checked: many ? chosen : null,
      selected: many ? null : chosen,
      inMutuallyExclusiveGroup: !many,
      label: <String>[option.label, ?option.description].join('. '),
      onTap: onPressed,
      excludeSemantics: true,
      child: StableTap(
        target: target,
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: colors.secondary,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: chosen ? colors.accentInk : Colors.transparent,
              width: 2,
            ),
          ),
          // Una scelta di una riga sola sta al centro del tasto.
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: _OptionText(
              option: option,
              letter: letter,
              // Dove se ne sceglie più di una si vede quali sono scelte.
              icon: !many
                  ? null
                  : chosen
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionText extends StatelessWidget {
  const _OptionText({required this.option, required this.letter, this.icon});

  final QuestionOption option;
  final String letter;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final type = context.type;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(20),
          child: Text(
            letter,
            style: TotumFonts.sans(
              fontSize: type.body,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: colors.accentInk,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                option.label,
                style: TotumFonts.sans(
                  fontSize: type.body,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                  color: colors.foreground,
                ),
              ),
              if (option.description != null)
                Text(
                  option.description!,
                  style: TotumFonts.sans(
                    fontSize: type.small,
                    height: 1.35,
                    color: colors.mutedForeground,
                  ),
                ),
            ],
          ),
        ),
        if (icon != null) ...[
          const SizedBox(width: 8),
          Icon(icon, size: 24, color: colors.accentInk),
        ],
      ],
    );
  }
}

/// Un campo dove la persona scrive: la bozza sta nello store, in [text], e
/// cresce anche dettando.
class DraftField extends StatefulWidget {
  const DraftField({
    super.key,
    required this.text,
    required this.hint,
    required this.onChanged,
    this.maxLines = 4,
    this.listening = false,
    this.onTouch,
    this.focusNode,
    this.bare = false,
  });

  final int maxLines;
  final FocusNode? focusNode;

  /// Senza bordo né fondo: li ha il riquadro che lo contiene.
  final bool bare;

  /// Il telefono ascolta: il testo cresce da sé.
  final bool listening;

  /// La persona ha toccato il testo, o ha spostato il cursore.
  final VoidCallback? onTouch;
  final String text;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<DraftField> createState() => _DraftFieldState();
}

class _DraftFieldState extends State<DraftField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.text);
  late final TextTouch _touch;

  @override
  void initState() {
    super.initState();
    _touch = TextTouch(_controller, () => widget.onTouch?.call());
  }

  @override
  void didUpdateWidget(covariant DraftField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text == widget.text) return;
    _controller.value = TextEditingValue(
      text: widget.text,
      selection: TextSelection.collapsed(offset: widget.text.length),
    );
  }

  @override
  void dispose() {
    _touch.dispose();
    _controller.dispose();
    super.dispose();
  }

  static OutlineInputBorder _edge(Color color, {double width = 2}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    // Su uno schermo basso il tasto della tastiera la chiude: si invia dalla
    // barra.
    final low = MediaQuery.sizeOf(context).height < 560;
    final size = widget.bare ? context.type.reading : context.type.body;
    // Nel riquadro una riga è alta quanto i tasti che ha accanto.
    final line = MediaQuery.textScalerOf(context).scale(size) * 1.35;
    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      keyboardType: low ? TextInputType.text : null,
      textInputAction: low ? TextInputAction.done : null,
      minLines: 1,
      maxLines: widget.maxLines,
      maxLength: maxReplyTextChars,
      style: TotumFonts.sans(
        fontSize: size,
        height: 1.35,
        color: colors.foreground,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintMaxLines: widget.bare ? 1 : 2,
        hintStyle: TotumFonts.sans(
          fontSize: size,
          height: 1.35,
          color: colors.mutedForeground,
        ),
        counterText: '',
        filled: !widget.bare,
        fillColor: colors.card,
        isDense: widget.bare,
        contentPadding: widget.bare
            ? EdgeInsets.symmetric(vertical: math.max(6, (48 - line) / 2))
            : const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: widget.bare
            ? InputBorder.none
            : _edge(colors.input, width: 1),
        enabledBorder: widget.bare
            ? InputBorder.none
            : widget.listening
            ? _edge(colors.stError)
            : _edge(colors.input, width: 1),
        focusedBorder: widget.bare
            ? InputBorder.none
            : _edge(widget.listening ? colors.stError : colors.ring),
      ),
      onTap: widget.onTouch,
      onChanged: widget.onChanged,
    );
  }
}

/// L'ultimo messaggio dell'agente, reso e da selezionare.
class AgentMessage extends StatelessWidget {
  const AgentMessage(this.short, {super.key, this.full});

  /// Il messaggio com'è nei testi della sessione, accorciato se è lungo.
  final String short;

  /// Quello intero, se [short] è accorciato.
  final FullReply? full;

  /// Ciò che si legge e che «Copia» copia.
  String get text => full?.message?.text ?? short;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final full = this.full;
    final message = full?.message;
    final note = full == null
        ? null
        : full.loading
            ? l10n.fullMessageLoading
            : message == null || message.truncated
                ? l10n.fullMessageMissing
                : null;
    return Column(
      key: const Key('agent.message'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectionArea(child: MarkdownView(text)),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              note,
              style: TotumFonts.sans(
                fontSize: context.type.small,
                height: 1.4,
                color: context.totum.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}
