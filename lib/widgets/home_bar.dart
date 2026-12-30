import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../voice/dictation_controller.dart';
import 'page_key.dart';

/// In basso, dove arriva il pollice: filtri, un lavoro nuovo, impostazioni.
class HomeBar extends ConsumerWidget {
  const HomeBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(totumProvider.notifier);
    final filtered = ref.watch(
      totumProvider.select((st) => st.filter.active),
    );
    final inset = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(8, 9, 8, inset > 14 ? inset : 14),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Row(
          children: [
            _BarItem(
              key: const Key('home.filters'),
              icon: Icons.tune_rounded,
              label: l10n.filtersTitle,
              active: filtered,
              onTap: notifier.toggleFilters,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: PageKey(
                  key: const Key('home.new'),
                  label: l10n.actionHandOff,
                  icon: Icons.mic_none_rounded,
                  iconSize: 25,
                  accent: true,
                  minHeight: 60,
                  radius: 30,
                  weight: FontWeight.w700,
                  oneLine: true,
                  onTap: ref.read(dictationProvider.notifier).handOff,
                ),
              ),
            ),
            _BarItem(
              key: const Key('home.settings'),
              icon: Icons.settings_outlined,
              label: l10n.settingsTitle,
              onTap: () => notifier.setSheet(const SettingsSheet()),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final ink = active ? colors.accentInk : colors.foreground;
    return Semantics(
      button: true,
      toggled: active ? true : null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 44,
        child: SizedBox(
          width: 84,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 24, color: ink),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TotumFonts.sans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ink,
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
