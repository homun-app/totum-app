import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/totum_theme.dart';
import 'page_key.dart';
import 'ui.dart' show totumMotionDuration;

/// Una voce di [PickPage].
@immutable
class PickItem {
  const PickItem({
    required this.id,
    required this.label,
    this.detail,
    this.leading,
  });

  final String id;
  final String label;
  final String? detail;
  final Widget? leading;
}

/// Apre una pagina intera sopra quella che c'è.
Future<void> openPage(BuildContext context, Widget page) {
  final motion = totumMotionDuration(
    context,
    const Duration(milliseconds: 180),
  );
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      transitionDuration: motion,
      reverseTransitionDuration: motion,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// Una pagina con tutte le voci e la ricerca: per scegliere fra tante cose
/// senza metterle tutte sotto gli occhi. Con [many] se ne scelgono più d'una e
/// si chiude con «Fatto»; altrimenti la prima scelta chiude.
class PickPage extends StatefulWidget {
  const PickPage({
    super.key,
    required this.title,
    required this.items,
    required this.chosen,
    required this.onPick,
    this.many = false,
  });

  final String title;
  final List<PickItem> items;
  final Set<String> chosen;
  final ValueChanged<String> onPick;
  final bool many;

  static Future<void> open(BuildContext context, PickPage page) =>
      openPage(context, page);

  @override
  State<PickPage> createState() => _PickPageState();
}

class _PickPageState extends State<PickPage> {
  late final Set<String> _chosen = <String>{...widget.chosen};
  String _find = '';

  void _pick(String id) {
    widget.onPick(id);
    if (!widget.many) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _chosen.contains(id) ? _chosen.remove(id) : _chosen.add(id));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final type = context.type;
    final l10n = context.l10n;
    final find = _find.trim().toLowerCase();
    final found = <PickItem>[
      for (final item in widget.items)
        if (item.label.toLowerCase().contains(find)) item,
    ];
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
                  title: widget.title,
                  onClose: () => Navigator.of(context).pop(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    key: const Key('pick.find'),
                    onChanged: (value) => setState(() => _find = value),
                    textInputAction: TextInputAction.search,
                    style: TotumFonts.sans(
                      fontSize: type.body,
                      color: colors.foreground,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.searchHint,
                      hintStyle: TotumFonts.sans(
                        fontSize: type.body,
                        color: colors.mutedForeground,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: colors.mutedForeground,
                      ),
                      filled: true,
                      fillColor: colors.secondary,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: found.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            l10n.searchNothing,
                            style: TotumFonts.sans(
                              fontSize: type.body,
                              color: colors.mutedForeground,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                          itemCount: found.length,
                          itemBuilder: (context, index) => _PickRow(
                            item: found[index],
                            chosen: _chosen.contains(found[index].id),
                            onTap: () => _pick(found[index].id),
                          ),
                        ),
                ),
                if (widget.many)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                    child: PageKey(
                      key: const Key('pick.done'),
                      label: l10n.actionDone,
                      accent: true,
                      minHeight: 56,
                      radius: 28,
                      onTap: () => Navigator.of(context).pop(),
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

class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.item,
    required this.chosen,
    required this.onTap,
  });

  final PickItem item;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        button: true,
        selected: chosen,
        child: Material(
          color: chosen ? colors.card : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            key: Key('pick.${item.id}'),
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    if (item.leading != null) ...[
                      ExcludeSemantics(child: item.leading),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: TotumFonts.sans(
                              fontSize: type.body,
                              fontWeight: FontWeight.w500,
                              color: colors.foreground,
                            ),
                          ),
                          if (item.detail != null)
                            Text(
                              item.detail!,
                              style: TotumFonts.sans(
                                fontSize: type.small,
                                color: colors.mutedForeground,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (chosen)
                      Icon(Icons.check_rounded, color: colors.accentInk),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Il titolo di una pagina intera, con il tasto che la chiude.
class PageTitle extends StatelessWidget {
  const PageTitle({super.key, required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 8, 16, 2),
    child: Row(
      children: [
        IconButton(
          key: const Key('page.close'),
          tooltip: context.l10n.actionClose,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: Icon(Icons.close_rounded, color: context.totum.foreground),
          onPressed: onClose,
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: TotumFonts.sans(
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: context.totum.foreground,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Una pillola che si sceglie: il bordo ha il colore scelto dalla persona.
class PickPill extends StatelessWidget {
  const PickPill({
    super.key,
    required this.label,
    required this.onTap,
    this.chosen = false,
    this.quiet = false,
    this.onCard = false,
    this.leading,
    this.trailing,
  });

  final String label;
  final bool chosen;

  /// Non è una scelta: apre l'elenco intero.
  final bool quiet;

  /// Sta sopra una scheda e non sul fondo.
  final bool onCard;
  final Widget? leading;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final style = TotumFonts.sans(
      fontSize: context.type.body,
      fontWeight: quiet ? FontWeight.w600 : FontWeight.w500,
      color: colors.foreground,
    );
    return Semantics(
      button: true,
      selected: quiet ? null : chosen,
      child: Material(
        color: quiet || onCard ? colors.secondary : colors.card,
        shape: StadiumBorder(
          side: BorderSide(
            width: 2,
            color: chosen ? colors.accentInk : Colors.transparent,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.fromLTRB(leading == null ? 16 : 8, 6, 16, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[
                    ExcludeSemantics(child: leading),
                    const SizedBox(width: 9),
                  ],
                  Flexible(child: Text(label, style: style)),
                  if (trailing != null) ...[
                    const SizedBox(width: 9),
                    Text(
                      trailing!,
                      style: style.copyWith(color: colors.mutedForeground),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
