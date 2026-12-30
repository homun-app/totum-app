import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../demo/demo.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../widgets/brand.dart';
import '../widgets/sheets.dart';
import '../widgets/ui.dart';
import 'flex_view.dart' show findFlexFold, resolveFlexRegions;
import 'pairing_navigation.dart';

/// Schermata di prima esecuzione: nessun computer associato.
///
/// Prende il posto della home finché il canale non trova un'associazione, in
/// tutte le modalità: compatta sul display esterno, divisa attorno alla
/// cerniera in Flex. Con l'identità del telefono perduta dice quello, e il
/// tasto diventa «Associa di nuovo».
class OnboardingView extends ConsumerWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final state = ref.watch(totumProvider);
    final notifier = ref.read(totumProvider.notifier);
    final identityLost = state.identityLost;
    final features = MediaQuery.displayFeaturesOf(context);

    return Container(
      color: colors.background,
      child: Stack(
        children: [
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Finestra bassa (display esterno): logo, frase e passi più
                // stretti, senza mai tagliare il tasto.
                final compact = constraints.maxHeight < 560;
                final flex = findFlexFold(features) != null && !compact;
                final content = _content(
                  context,
                  compact: compact,
                  identityLost: identityLost,
                  withAction: !flex,
                  onAction: () => unawaited(pairComputer(context, ref)),
                );
                if (!flex) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 40).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: content,
                      ),
                    ),
                  );
                }
                // Flex: sopra la cerniera logo, frase e passi; sotto, lontano
                // dalla piega, il tasto.
                final regions = resolveFlexRegions(
                  viewport: constraints.biggest,
                  displayFeatures: features,
                );
                return Column(
                  children: [
                    SizedBox(
                      key: const Key('onboarding.top'),
                      height: regions.topHeight,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                        child: _content(
                          context,
                          compact: false,
                          identityLost: identityLost,
                          withAction: false,
                        ),
                      ),
                    ),
                    Container(
                      key: const Key('onboarding.hinge'),
                      height: regions.hingeHeight,
                      width: double.infinity,
                      color: colors.hinge,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                        child: _action(
                          context,
                          identityLost: identityLost,
                          onAction: () =>
                              unawaited(pairComputer(context, ref)),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 8, 0),
                child: TotumKey(
                  size: TotumKeySize.icon,
                  backgroundColor: Colors.transparent,
                  foregroundColor: colors.mutedForeground,
                  semanticLabel: l10n.semanticSettings,
                  onPressed: () => notifier.setSheet(const SettingsSheet()),
                  child: const Icon(Icons.settings_outlined, size: 20),
                ),
              ),
            ),
          ),
          const Sheets(),
        ],
      ),
    );
  }

  Widget _action(
    BuildContext context, {
    required bool identityLost,
    required VoidCallback onAction,
  }) {
    final l10n = context.l10n;
    // Con le chiavi perdute si riparte da capo; altrimenti la prima volta.
    final label = identityLost ? l10n.actionPairAgain : l10n.actionPairComputer;
    // Tutto largo come il testo: è l'azione principale della schermata.
    final pair = SizedBox(
      width: double.infinity,
      child: TotumKey(
        key: const Key('onboarding.action'),
        size: TotumKeySize.lg,
        variant: TotumKeyVariant.lime,
        semanticLabel: label,
        onPressed: onAction,
        child: Text(label),
      ),
    );
    // Chi ha perso le chiavi l'app la conosce già.
    if (identityLost) return pair;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        pair,
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: TotumKey(
            key: const Key('onboarding.demo'),
            size: TotumKeySize.lg,
            variant: TotumKeyVariant.ghost,
            semanticLabel: l10n.demoTry,
            onPressed: () => unawaited(DemoSwitch.of(context)?.enter()),
            child: Text(l10n.demoTry),
          ),
        ),
      ],
    );
  }

  Widget _content(
    BuildContext context, {
    required bool compact,
    required bool identityLost,
    required bool withAction,
    VoidCallback? onAction,
  }) {
    final colors = context.totum;
    final l10n = context.l10n;
    // Il wordmark porta già la mascotte.
    final logo = Wordmark(size: compact ? 24 : 32);
    final Widget body;
    if (identityLost) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: compact ? 36 : 44,
            height: compact ? 36 : 44,
            decoration: BoxDecoration(
              color: colors.stError.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.key_outlined,
              size: compact ? 18 : 22,
              color: colors.stError,
            ),
          ),
          SizedBox(height: compact ? 10 : 16),
          Text(
            l10n.identityLostTitle,
            style: TotumFonts.sans(
              fontSize: compact ? 15 : 17,
              fontWeight: FontWeight.w600,
              height: 1.3,
              letterSpacing: -0.17,
              color: colors.foreground,
            ),
          ),
          SizedBox(height: compact ? 6 : 8),
          Text(
            l10n.identityLostDetail,
            style: TotumFonts.sans(
              fontSize: compact ? 12.5 : 13.5,
              height: 1.4,
              color: colors.mutedForeground,
            ),
          ),
        ],
      );
    } else {
      // Due passi: l'associazione confermata sul computer è il consenso, non
      // c'è un terzo passo sui permessi.
      final steps = <String>[
        l10n.welcomeStepInstall,
        l10n.welcomeStepPair,
      ];
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.welcomeSentence,
            style: TotumFonts.sans(
              fontSize: compact ? 14 : 17,
              fontWeight: FontWeight.w600,
              height: 1.35,
              letterSpacing: -0.17,
              color: colors.foreground,
            ),
          ),
          SizedBox(height: compact ? 14 : 20),
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) SizedBox(height: compact ? 8 : 12),
            Row(
              children: [
                Container(
                  width: compact ? 20 : 24,
                  height: compact ? 20 : 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TotumFonts.sans(
                      fontSize: compact ? 10.5 : 11.5,
                      fontWeight: FontWeight.w600,
                      color: colors.foreground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    steps[i],
                    style: TotumFonts.sans(
                      fontSize: compact ? 12.5 : 13.5,
                      color: colors.foreground,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        SizedBox(height: compact ? 14 : 24),
        body,
        if (withAction) ...[
          SizedBox(height: compact ? 16 : 28),
          _action(
            context,
            identityLost: identityLost,
            onAction: onAction!,
          ),
        ],
      ],
    );
  }
}
