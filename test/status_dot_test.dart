// Il pallino di stato: respira solo chi lavora, e solo finché
// qualcuno lo guarda.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/theme/contrast.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/widgets/status_dot.dart';

Future<void> show(
  WidgetTester tester,
  Widget child, {
  bool still = false,
  bool ticking = true,
}) => tester.pumpWidget(
  MaterialApp(
    theme: ThemeData(extensions: const [TotumColors.light]),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: TickerMode(enabled: ticking, child: child),
    ),
  ),
);

Session session(Status status, {bool mayNeedYou = false}) => Session(
  id: 's',
  agent: AgentId.claude,
  device: 'Mac',
  project: 'p',
  task: '',
  status: status,
  timeline: const [],
  mayNeedYou: mayNeedYou,
);

void main() {
  for (final state in DotState.values) {
    testWidgets('${state.name}: respira solo se deve', (tester) async {
      await show(tester, Center(child: StatusDot(state)));
      expect(Breath.instance.beating, state == DotState.working);
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await show(tester, const SizedBox());
      expect(Breath.instance.beating, isFalse);
    });
  }

  testWidgets('fermo con le animazioni ridotte e sotto una pagina intera', (
    tester,
  ) async {
    const dot = Center(child: StatusDot(DotState.working));
    await show(tester, dot, still: true);
    expect(Breath.instance.beating, isFalse);
    await show(tester, dot);
    expect(Breath.instance.beating, isTrue);
    await show(tester, dot, ticking: false);
    expect(Breath.instance.beating, isFalse);
  });

  testWidgets('fermo sotto una pagina intera, che non ferma il resto', (
    tester,
  ) async {
    Widget under({required bool covered}) => Covered(
      covered: covered,
      child: const Center(child: StatusDot(DotState.working)),
    );
    await show(tester, under(covered: false));
    expect(Breath.instance.beating, isTrue);
    await show(tester, under(covered: true));
    expect(Breath.instance.beating, isFalse);
  });

  testWidgets('con l\'app in secondo piano non batte', (tester) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    void to(AppLifecycleState state) =>
        tester.binding.handleAppLifecycleStateChanged(state);
    await show(tester, const Center(child: StatusDot(DotState.working)));
    to(AppLifecycleState.inactive);
    expect(Breath.instance.beating, isTrue);
    to(AppLifecycleState.hidden);
    expect(Breath.instance.beating, isFalse);
    to(AppLifecycleState.inactive);
    expect(Breath.instance.beating, isTrue);
    await show(tester, const SizedBox());
  });

  testWidgets('fuori dalla parte che si vede non chiede fotogrammi', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await show(
      tester,
      SingleChildScrollView(
        controller: scroll,
        child: const Column(
          children: [
            SizedBox(height: 3000),
            StatusDot(DotState.working),
            SizedBox(height: 3000),
          ],
        ),
      ),
    );
    Future<bool> asks() async {
      await tester.pump();
      // Il tempo passa senza disegnare: conta solo chi lo chiede.
      await tester.binding.delayed(const Duration(milliseconds: 200));
      return tester.binding.hasScheduledFrame;
    }

    expect(await asks(), isFalse);
    scroll.jumpTo(2800);
    expect(await asks(), isTrue);
    await show(tester, const SizedBox());
  });

  test('ciò che non si sa non sembra al lavoro', () {
    DotState now(Status status) => dotOf(session(status), live: true);
    DotState old(Status status) => dotOf(session(status), live: false);
    expect(now(Status.working), DotState.working);
    expect(now(Status.approval), DotState.waiting);
    expect(now(Status.input), DotState.waiting);
    expect(now(Status.error), DotState.trouble);
    expect(now(Status.completed), DotState.none);
    expect(now(Status.offline), DotState.unknown);
    expect(old(Status.working), DotState.unknown);
    expect(old(Status.approval), DotState.unknown);
    expect(old(Status.completed), DotState.none);
  });

  test('un forse è un anello, e non copre ciò che è certo', () {
    DotState maybe(Status status, {bool live = true}) =>
        dotOf(session(status, mayNeedYou: true), live: live);
    expect(maybe(Status.working), DotState.maybe);
    expect(maybe(Status.completed), DotState.maybe);
    // Tace da tanto che non si sa se lavora: proprio allora il forse conta.
    expect(maybe(Status.offline), DotState.maybe);
    expect(maybe(Status.approval), DotState.waiting);
    expect(maybe(Status.error), DotState.trouble);
    expect(maybe(Status.working, live: false), DotState.unknown);
  });

  for (final (name, colors) in <(String, TotumColors)>[
    ('chiaro', TotumColors.light),
    ('scuro', TotumColors.dark),
  ]) {
    test('tema $name: i pallini si vedono e si distinguono', () {
      final seen = <String, Color>{
        'lavora': colors.stWorking,
        'aspetta': colors.dotWaitingEdge,
        'problema': colors.dotTrouble,
        'ignoto': colors.dotUnknown,
      };
      for (final under in [colors.background, colors.card, colors.waitCard]) {
        for (final MapEntry(:key, :value) in seen.entries) {
          expect(
            contrastRatio(value, under),
            greaterThanOrEqualTo(3),
            reason: key,
          );
        }
      }
      // Anche senza vedere le tinte: il giallo è ben più chiaro.
      expect(
        contrastRatio(colors.dotWaiting, colors.dotTrouble),
        greaterThanOrEqualTo(2),
      );
    });
  }
}
