// La risposta di un agente, resa: titoli, elenchi, codice, tabelle. Non
// carica nulla dalla rete e non apre nulla: di un collegamento si legge dove
// porta, di un'immagine la descrizione.

import 'package:flutter/material.dart';
import 'package:markdown/markdown.dart' as md;

import '../l10n/l10n.dart';
import '../logic/markdown_text.dart';
import '../theme/totum_theme.dart';
import 'desk_theme.dart' show Desk;

class MarkdownView extends StatelessWidget {
  const MarkdownView(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final desk = Desk.of(context);
    return _Blocks(
      parseMarkdown(text),
      style: TotumFonts.sans(
        fontSize: desk ? 28 : context.type.reading,
        height: desk ? 1.32 : 1.47,
        color: colors.foreground,
      ),
    );
  }
}

const Set<String> _blockTags = <String>{
  'p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'ul', 'ol', 'pre', //
  'blockquote', 'table', 'hr',
};

/// Una colonna di blocchi; i nodi di testo vicini fanno un paragrafo solo.
class _Blocks extends StatelessWidget {
  const _Blocks(this.nodes, {required this.style, this.gap = 12});

  final List<md.Node> nodes;
  final TextStyle style;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var inline = <md.Node>[];
    void add(Widget child) {
      if (children.isNotEmpty) children.add(SizedBox(height: gap));
      children.add(child);
    }

    void flush() {
      if (inline.isEmpty) return;
      final nodes = inline;
      inline = <md.Node>[];
      if (nodes.every((n) => n is md.Text && n.text.trim().isEmpty)) return;
      add(_rich(context, nodes, style));
    }

    for (final node in nodes) {
      if (node is md.Element && _blockTags.contains(node.tag)) {
        flush();
        add(_block(context, node));
      } else {
        inline.add(node);
      }
    }
    flush();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _block(BuildContext context, md.Element element) {
    final colors = context.totum;
    final children = element.children ?? const <md.Node>[];
    final reading = context.type.reading;
    final heading = switch (element.tag) {
      'h1' => reading + 4,
      'h2' => reading + 2,
      'h3' || 'h4' || 'h5' || 'h6' => reading + 1,
      _ => null,
    };
    if (heading != null) {
      return Semantics(
        header: true,
        child: _rich(
          context,
          children,
          _bold(
            style.copyWith(
              fontSize: Desk.of(context)
                  ? switch (element.tag) {
                      'h1' => 33,
                      'h2' => 31,
                      _ => 29.5,
                    }
                  : heading,
              height: 1.3,
            ),
          ),
        ),
      );
    }
    switch (element.tag) {
      case 'ul' || 'ol':
        return _list(element);
      case 'pre':
        final all = element.textContent;
        final code = all.endsWith('\n')
            ? all.substring(0, all.length - 1)
            : all;
        final desk = Desk.of(context);
        final block = _Scroll(
          child: Text(
            code,
            softWrap: false,
            style: TotumFonts.mono(
              fontSize: desk ? 18 : reading - 2.5,
              height: 1.45,
              color: colors.foreground,
            ),
          ),
        );
        return desk ? _FoldedCode(code: code, child: block) : block;
      case 'blockquote':
        return Container(
          padding: const EdgeInsets.only(left: 12),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: colors.border, width: 3)),
          ),
          child: _Blocks(
            children,
            style: style.copyWith(color: colors.mutedForeground),
          ),
        );
      case 'table':
        return _table(context, element);
      case 'hr':
        return Container(height: 1, color: colors.border);
      default:
        return _rich(context, children, style);
    }
  }

  Widget _list(md.Element list) {
    final start = int.tryParse(list.attributes['start'] ?? '') ?? 1;
    final items = (list.children ?? const <md.Node>[])
        .whereType<md.Element>()
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, item) in items.indexed)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 22),
                  child: Text(
                    list.tag == 'ol' ? '${start + index}. ' : '•',
                    style: style,
                  ),
                ),
                Expanded(
                  child: _Blocks(
                    item.children ?? const <md.Node>[],
                    style: style,
                    gap: 6,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _table(BuildContext context, md.Element table) {
    final colors = context.totum;
    final rows = <md.Element>[];
    void collect(md.Element element) {
      for (final child
          in (element.children ?? const <md.Node>[]).whereType<md.Element>()) {
        child.tag == 'tr' ? rows.add(child) : collect(child);
      }
    }

    collect(table);
    var columns = 0;
    for (final row in rows) {
      final length = row.children?.length ?? 0;
      if (length > columns) columns = length;
    }
    if (columns == 0) return const SizedBox.shrink();
    return _Scroll(
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder(
          horizontalInside: BorderSide(color: colors.border),
        ),
        children: [
          for (final row in rows)
            TableRow(
              children: [
                for (var i = 0; i < columns; i++)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 6, 16, 6),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 240),
                      child: i < (row.children?.length ?? 0)
                          ? _cell(context, row.children![i])
                          : const SizedBox.shrink(),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, md.Node cell) => _rich(
        context,
        cell is md.Element ? cell.children ?? const <md.Node>[] : [cell],
        cell is md.Element && cell.tag == 'th'
            ? _bold(style.copyWith(fontSize: Desk.of(context) ? 20 : 15))
            : style.copyWith(fontSize: Desk.of(context) ? 20 : 15),
      );
}

/// Il codice da lontano non si legge: una riga dice quanto è, e un tocco lo
/// apre.
class _FoldedCode extends StatefulWidget {
  const _FoldedCode({required this.code, required this.child});

  final String code;
  final Widget child;

  @override
  State<_FoldedCode> createState() => _FoldedCodeState();
}

class _FoldedCodeState extends State<_FoldedCode> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final ink = colors.mutedForeground;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Material(
          color: colors.card,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('code.fold'),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.codeLines('\n'.allMatches(widget.code).length + 1),
                      style: TotumFonts.sans(
                        fontSize: 19,
                        height: 1.3,
                        color: ink,
                      ),
                    ),
                  ),
                  Icon(
                    _open
                        ? Icons.expand_less_rounded
                        : Icons.chevron_right_rounded,
                    color: ink,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_open) widget.child,
      ],
    );
  }
}

/// Un riquadro che scorre di lato: codice e tabelle non vanno a capo.
class _Scroll extends StatelessWidget {
  const _Scroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: context.totum.secondary,
          borderRadius: BorderRadius.circular(10),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(12),
          child: child,
        ),
      );
}

/// Ogni peso del carattere è un file a sé: si chiede il grassetto al tema
/// invece di cambiare il peso di uno stile già scelto.
TextStyle _bold(TextStyle style) => TotumFonts.sans(
      fontSize: style.fontSize ?? 16,
      height: style.height,
      fontWeight: FontWeight.w700,
      color: style.color,
    ).copyWith(fontStyle: style.fontStyle, decoration: style.decoration);

Widget _rich(BuildContext context, List<md.Node> nodes, TextStyle style) =>
    Text.rich(
      TextSpan(style: style, children: _spans(context, nodes, style)),
    );

List<InlineSpan> _spans(
  BuildContext context,
  List<md.Node> nodes,
  TextStyle style,
) {
  final colors = context.totum;
  final spans = <InlineSpan>[];
  for (final node in nodes) {
    if (node is! md.Element) {
      // Un a capo semplice in CommonMark è uno spazio.
      spans.add(
        TextSpan(text: node.textContent.replaceAll('\n', ' '), style: style),
      );
      continue;
    }
    final children = node.children ?? const <md.Node>[];
    switch (node.tag) {
      case 'br':
        spans.add(const TextSpan(text: '\n'));
      case 'code':
        spans.add(
          TextSpan(
            text: node.textContent,
            style: TotumFonts.mono(
              fontSize: (style.fontSize ?? 16) - 1,
              color: style.color ?? colors.foreground,
            ).copyWith(backgroundColor: colors.secondary),
          ),
        );
      case 'img':
        spans.add(TextSpan(text: node.attributes['alt'] ?? '', style: style));
      case 'a':
        final href = node.attributes['href'] ?? '';
        spans.addAll(
          _spans(
            context,
            children,
            style.copyWith(decoration: TextDecoration.underline),
          ),
        );
        if (href.isNotEmpty && href != node.textContent) {
          spans.add(
            TextSpan(
              text: ' ($href)',
              style: style.copyWith(color: colors.mutedForeground),
            ),
          );
        }
      default:
        final inner = switch (node.tag) {
          'strong' => _bold(style),
          'em' => style.copyWith(fontStyle: FontStyle.italic),
          'del' => style.copyWith(decoration: TextDecoration.lineThrough),
          _ => style,
        };
        spans.addAll(_spans(context, children, inner));
    }
  }
  return spans;
}
