// Le righe delle impostazioni: gruppi con titolo, e dentro una scheda le voci
// separate da una linea. Alte quanto un dito, crescono con il testo.

import 'package:flutter/material.dart';

import '../theme/totum_theme.dart';
import 'page_key.dart';
import 'pick_page.dart';
import 'ui.dart';

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: TotumFonts.sans(
                fontSize: context.type.body,
                fontWeight: FontWeight.w600,
                color: colors.foreground,
              ),
            ),
          ),
        ),
        Material(
          color: colors.card,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, child) in children.indexed) ...[
                if (index > 0) Container(height: 1, color: colors.border),
                child,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

const EdgeInsets _rowPadding = EdgeInsets.symmetric(
  horizontal: 14,
  vertical: 9,
);

TextStyle settingsNote(BuildContext context) => TotumFonts.sans(
  fontSize: context.type.small,
  height: 1.35,
  color: context.totum.mutedForeground,
);

class _Words extends StatelessWidget {
  const _Words(this.label, this.detail);

  final String label;
  final String? detail;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 2,
    children: [
      Text(
        label,
        style: TotumFonts.sans(
          fontSize: context.type.body,
          height: 1.25,
          fontWeight: FontWeight.w500,
          color: context.totum.foreground,
        ),
      ),
      if (detail != null) Text(detail!, style: settingsNote(context)),
    ],
  );
}

/// Una voce che si legge, con un logo e un tasto se servono. Il tasto va a
/// capo quando con le parole non ci sta.
class SettingsInfo extends StatelessWidget {
  const SettingsInfo({
    super.key,
    required this.label,
    this.detail,
    this.leading,
    this.actionLabel,
    this.actionKey,
    this.actionInk,
    this.accent = false,
    this.onAction,
  });

  final String label;
  final String? detail;
  final Widget? leading;
  final String? actionLabel;
  final Key? actionKey;
  final Color? actionInk;
  final bool accent;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final words = _Words(label, detail);
    final key = actionLabel == null
        ? null
        : PageKey(
            key: actionKey,
            label: actionLabel,
            ink: actionInk,
            accent: accent,
            minHeight: 44,
            radius: 22,
            onTap: onAction,
          );
    final large = MediaQuery.textScalerOf(context).scale(context.type.body) > 20;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: _rowPadding,
        child: Row(
          children: [
            if (leading != null) ...[
              ExcludeSemantics(child: leading),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: large && key != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [words, key],
                    )
                  : Row(
                      spacing: 10,
                      children: [
                        Expanded(child: words),
                        if (key != null)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 160),
                            child: key,
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una voce accesa o spenta: si tocca tutta la riga.
class SettingsToggle extends StatelessWidget {
  const SettingsToggle({
    super.key,
    required this.label,
    this.detail,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? detail;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    toggled: value,
    label: detail == null ? label : '$label. $detail',
    onTap: () => onChanged(!value),
    excludeSemantics: true,
    child: InkWell(
      onTap: () => onChanged(!value),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: _rowPadding,
          child: Row(
            spacing: 12,
            children: [
              Expanded(child: _Words(label, detail)),
              TotumSwitch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Una scelta fra poche: si vedono tutte.
class SettingsChoice<T extends Enum> extends StatelessWidget {
  const SettingsChoice({
    super.key,
    required this.name,
    required this.label,
    required this.values,
    required this.chosen,
    required this.labelOf,
    required this.onChosen,
  });

  /// Il nome della voce nelle chiavi: `settings.<name>.<valore>`.
  final String name;
  final String label;
  final List<T> values;
  final T chosen;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChosen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 9,
      children: [
        _Words(label, null),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in values)
              PickPill(
                key: Key('settings.$name.${value.name}'),
                label: labelOf(value),
                onCard: true,
                chosen: value == chosen,
                onTap: () => onChosen(value),
              ),
          ],
        ),
      ],
    ),
  );
}

/// Una scelta fra tante: la riga dice quella in uso e apre l'elenco.
class SettingsSelect extends StatelessWidget {
  const SettingsSelect({
    super.key,
    required this.label,
    required this.value,
    this.leading,
    required this.onTap,
  });

  final String label;
  final String value;
  final Widget? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Semantics(
      container: true,
      button: true,
      label: value.isEmpty ? label : '$label: $value',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: _rowPadding,
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 2,
                    children: [
                      _Words(label, null),
                      if (value.isNotEmpty)
                        Text(
                          value,
                          style: TotumFonts.sans(
                            fontSize: context.type.body,
                            height: 1.25,
                            color: colors.mutedForeground,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, color: colors.mutedForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Due righe di spiegazione dentro un gruppo.
class SettingsNote extends StatelessWidget {
  const SettingsNote(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Text(text, style: settingsNote(context).copyWith(color: color)),
  );
}
