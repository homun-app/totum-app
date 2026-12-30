// Il Markdown che scrivono gli agenti, senza schermo: come si legge e come
// diventa una riga sola.

import 'package:markdown/markdown.dart' as md;

/// L'albero di [text]: CommonMark con tabelle e testo barrato. L'HTML resta
/// testo e gli indirizzi scritti da soli non diventano collegamenti.
List<md.Node> parseMarkdown(String text) => md.Document(
      extensionSet: md.ExtensionSet.none,
      blockSyntaxes: const <md.BlockSyntax>[
        md.FencedCodeBlockSyntax(),
        md.TableSyntax(),
      ],
      inlineSyntaxes: <md.InlineSyntax>[md.StrikethroughSyntax()],
      encodeHtml: false,
    ).parse(text);

const Set<String> _blocks = <String>{
  'p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'li', 'pre', 'blockquote', //
  'th', 'td', 'ul', 'ol', 'table', 'hr',
};

/// [text] senza i segni del Markdown, su una riga: un punto separa i blocchi.
String plainText(String text) {
  final parts = <String>[];
  final line = StringBuffer();
  void flush() {
    final part = line.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (part.isNotEmpty) parts.add(part);
    line.clear();
  }

  void visit(md.Node node) {
    if (node is! md.Element) {
      line.write(node.textContent);
      return;
    }
    final block = _blocks.contains(node.tag);
    if (block) flush();
    if (node.tag == 'img') line.write(node.attributes['alt'] ?? '');
    if (node.tag == 'br') line.write(' ');
    (node.children ?? const <md.Node>[]).forEach(visit);
    if (block) flush();
  }

  parseMarkdown(text).forEach(visit);
  flush();
  if (parts.isEmpty) return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  // Il segno separa le parti che non si chiudono da sole.
  return parts.reduce(
    (line, part) => RegExp(r'[.!?…:;,]$').hasMatch(line)
        ? '$line $part'
        : '$line · $part',
  );
}
