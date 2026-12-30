import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureState;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../widgets/filters_page.dart';
import '../widgets/hand_off_page.dart';
import '../widgets/home_bar.dart';
import '../widgets/search_page.dart';
import '../widgets/sheets.dart';
import '../widgets/stable_tap.dart';
import '../widgets/later.dart';
import '../widgets/toast_bar.dart';
import '../widgets/work_card.dart';
import '../widgets/ui.dart' show FadedEnd;
import '../widgets/work_page.dart';
import 'home_view.dart';

const double defaultFlexHinge = 22;

/// Piega orizzontale socchiusa che attiva Flex, se presente.
DisplayFeature? findFlexFold(Iterable<DisplayFeature> features) {
  for (final feature in features) {
    if (feature.state == DisplayFeatureState.postureHalfOpened &&
        feature.bounds.width >= feature.bounds.height) {
      return feature;
    }
  }
  return null;
}

@immutable
final class FlexRegions {
  const FlexRegions({
    required this.topHeight,
    required this.hingeHeight,
    required this.bottomHeight,
  });

  final double topHeight;
  final double hingeHeight;
  final double bottomHeight;
}

/// Regioni di Flex in coordinate locali al viewport già insettato in alto.
///
/// Segue i bounds reali della piega; una piega senza spessore lascia comunque
/// una fascia sicura centrata sulla linea, mentre senza piega resta la cerniera
/// centrale di [fallbackHinge].
FlexRegions resolveFlexRegions({
  required Size viewport,
  required Iterable<DisplayFeature> displayFeatures,
  double topInset = 0,
  double fallbackHinge = defaultFlexHinge,
}) {
  final height = math.max(0.0, viewport.height);
  final feature = findFlexFold(displayFeatures);
  if (feature == null) {
    final hinge = fallbackHinge.clamp(0.0, height).toDouble();
    final top = math.max(0.0, (height - hinge) / 2.0);
    return FlexRegions(
      topHeight: top,
      hingeHeight: hinge,
      bottomHeight: math.max(0.0, height - top - hinge),
    );
  }
  final bounds = feature.bounds.shift(Offset(0, -topInset));
  final double rawTop;
  final double rawBottom;
  if (bounds.height > 0) {
    rawTop = bounds.top;
    rawBottom = bounds.bottom;
  } else {
    final half = fallbackHinge / 2.0;
    rawTop = bounds.center.dy - half;
    rawBottom = bounds.center.dy + half;
  }
  final top = rawTop.clamp(0.0, height).toDouble();
  final bottom = rawBottom.clamp(top, height).toDouble();
  return FlexRegions(
    topHeight: top,
    hingeHeight: bottom - top,
    bottomHeight: height - bottom,
  );
}

/// Flex: regione sopra, cerniera e regione sotto seguono i bounds reali della
/// piega. Sopra si legge, sotto si agisce; niente sulla cerniera.
class FlexView extends ConsumerWidget {
  const FlexView({super.key, this.hinge = defaultFlexHinge});

  final double hinge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final notifier = ref.read(totumProvider.notifier);
    final (sheet, filters, searching, focus) = ref.watch(
      totumProvider.select(
        (st) => (st.sheet, st.filtersOpen, st.searchOpen, st.focused),
      ),
    );
    // Risposto a uno, sotto passa il prossimo che aspetta.
    final shown = focus != null && focus.needsPerson
        ? focus
        : ref.watch(
                totumProvider.select(
                  (st) => st.visible.where((s) => s.needsPerson).firstOrNull,
                ),
              ) ??
              focus;
    final work = openWorkId(sheet);
    filterWhenAsked(ref);
    final topInset = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final regions = resolveFlexRegions(
              viewport: constraints.biggest,
              displayFeatures: MediaQuery.displayFeaturesOf(context),
              topInset: topInset,
              fallbackHinge: hinge,
            );
            return Stack(
              children: [
                Column(
                  children: [
                    SizedBox(
                      key: const Key('flex.top'),
                      height: regions.topHeight,
                      child: work != null
                          ? WorkTranscript(id: work, asks: false)
                          : filters
                          ? FiltersPage(onClose: notifier.toggleFilters)
                          : searching
                          ? SearchPage(onClose: notifier.toggleSearch)
                          : Column(
                              children: [
                                const HomeHeader(),
                                Expanded(
                                  child: FadedEnd(
                                    child: HomeList(
                                      focusId: shown?.id,
                                      onPick: notifier.selectSession,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    Container(
                      key: const Key('flex.hinge'),
                      height: regions.hingeHeight,
                      width: double.infinity,
                      color: colors.hinge,
                    ),
                    Expanded(
                      key: const Key('flex.bottom'),
                      child: switch (work) {
                        _ when work != null => _FlexWork(id: work),
                        // Fra la piega e la tastiera non c'è posto per altro.
                        _
                            when searching &&
                                constraints.maxHeight -
                                        regions.topHeight -
                                        regions.hingeHeight <
                                    260 =>
                          const SizedBox.expand(),
                        _ => Column(
                          children: [
                            Expanded(
                              child: FadedEnd(
                                child: _FlexFocus(session: shown),
                              ),
                            ),
                            const ToastBar(),
                            const HomeBar(),
                          ],
                        ),
                      },
                    ),
                  ],
                ),
                if (sheet is NewTaskSheet)
                  Positioned.fill(
                    child: HandOffPage(
                      topHeight: regions.topHeight,
                      hingeHeight: regions.hingeHeight,
                    ),
                  ),
                const Sheets(),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Sotto la piega di un lavoro aperto: ciò che chiede, e dove si scrive.
class _FlexWork extends StatelessWidget {
  const _FlexWork({required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: StableTapArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 13,
                children: [WorkAsks(id: id), LaterFor(id: id)],
              ),
            ),
          ),
        ),
        const ToastBar(),
        // Con la tastiera aperta resta poco: si vede il campo.
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: box.maxHeight),
          child: SingleChildScrollView(
            reverse: true,
            child: WorkComposer(id: id, tight: box.maxHeight < 260),
          ),
        ),
      ],
    ),
  );
}

/// Il lavoro selezionato sotto la piega, con i suoi tasti.
class _FlexFocus extends StatelessWidget {
  const _FlexFocus({required this.session});

  final Session? session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    // Perché non ce n'è uno lo dice già l'elenco, sopra la piega.
    if (s == null) return const SizedBox.expand();
    // I tasti stanno fermi in fondo, dove arriva il pollice.
    if (s.needsPerson) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: StableTapArea(
          settle: listTapSettle,
          child: WorkCard(session: s, fills: true),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: StableTapArea(child: WorkCard(session: s)),
    );
  }
}
