import 'dart:async';
import 'dart:ui' show DisplayFeature;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/demo_mode.dart';
import '../state/dev_tools.dart';
import '../state/hinge.dart';
import '../state/mobile_mode.dart';
import '../state/totum_store.dart';
import '../state/watch_link.dart';
import '../theme/totum_theme.dart';
import 'flex_view.dart';
import 'home_view.dart';
import '../notifications/notification_controller.dart';
import 'onboarding_view.dart';
import '../widgets/short_keyboard.dart';

export '../state/mobile_mode.dart';

/// Shell dell'app: sceglie Full, Cover o Flex dalla finestra e dalla postura.
///
/// Senza computer associato mostra il benvenuto in ogni modalità.
class MobileHome extends ConsumerWidget {
  const MobileHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;

    // Le notifiche vivono quanto la shell: il controllore segue lo store e il
    // ciclo di vita del telefono anche con l'app in background.
    ref.watch(notificationsProvider);
    if (!ref.watch(demoModeProvider)) ref.watch(watchLinkProvider);

    // «Indietro» chiude il foglio aperto; dall'elenco esce dall'app.
    final sheetOpen = ref.watch(
      totumProvider.select((st) => st.sheet != null || st.filtersOpen || st.searchOpen,
      ),
    );
    return PopScope(
      canPop: !sheetOpen,
      onPopInvokedWithResult: (didPop, _) {
        final notifier = ref.read(totumProvider.notifier);
        if (didPop) return;
        final now = ref.read(totumProvider);
        if (now.sheet != null) {
          notifier.closeSheet();
        } else if (now.filtersOpen) {
          notifier.toggleFilters();
        } else if (now.searchOpen) {
          notifier.toggleSearch();
        }
      },
      child: ShortKeyboard.fromWindow(context, child: _ListClock(child: Scaffold(
      backgroundColor: colors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final display = View.of(context).display;
          final externalDisplay = display.id != 0;
          // La tastiera riduce i vincoli del body ma non la finestra: usare i
          // vincoli farebbe scambiare per Cover un telefono alto con IME aperto.
          final window = MediaQuery.sizeOf(context);
          final folds = foldsWithHinge(
            MediaQuery.displayFeaturesOf(context),
            angle: externalDisplay ? null : ref.watch(hingeAngleProvider),
            window: window,
            display: display.size / display.devicePixelRatio,
          );
          final mode = _effectiveMode(
            ref,
            window,
            folds,
            externalDisplay: externalDisplay,
          );
          final missing = ref.watch(
            totumProvider.select((st) => st.hubMissing),
          );
          final Widget content;
          if (missing) {
            content = const OnboardingView();
          } else {
            switch (mode) {
              case MobileMode.full:
                content = const HomeView();
              case MobileMode.flex:
                content = const FlexView();
              case MobileMode.cover:
                content = const HomeView(cover: true);
            }
          }
          // Sulla modalità forzata «Flip · Cover» fuori dal display esterno la
          // Cover sta in una finestra quadra, come quella del telefono chiuso.
          final frameCover = mode == MobileMode.cover &&
              !(externalDisplay || isCoverWindow(window));
          if (!frameCover) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(displayFeatures: folds),
              child: content,
            );
          }
          return SafeArea(
            child: Center(
              child: Container(
                width: 360,
                height: 360,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: const Size.square(360),
                  ),
                  child: content,
                ),
              ),
            ),
          );
        },
      ),
    ))));
  }

  MobileMode _effectiveMode(
    WidgetRef ref,
    Size window,
    List<DisplayFeature> folds, {
    required bool externalDisplay,
  }) {
    // La modalità forzata è uno strumento di sviluppo: vale solo in debug.
    final manual = ref.watch(devToolsProvider)
        ? ref.watch(manualModeProvider)
        : null;
    if (manual != null) return manual;
    final flexPosture = findFlexFold(folds) != null;
    return resolveMobileMode(
      window: window,
      flexPosture: flexPosture,
      externalDisplay: externalDisplay,
    );
  }
}

/// Fa scorrere il tempo dell'elenco: le sessioni finite e le risposte vecchie
/// se ne vanno anche se dal computer non arriva nulla.
class _ListClock extends ConsumerStatefulWidget {
  const _ListClock({required this.child});

  final Widget child;

  @override
  ConsumerState<_ListClock> createState() => _ListClockState();
}

class _ListClockState extends ConsumerState<_ListClock> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => ref.read(totumProvider.notifier).refreshExpired(),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
