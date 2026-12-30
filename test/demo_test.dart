// «Prova senza computer»: l'app vera con quattro lavori inventati, che
// reagiscono, e che non lasciano nulla sul telefono.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/demo/demo.dart';
import 'package:totum_flutter/demo/demo_hub.dart';
import 'package:totum_flutter/logic/start_session.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/demo_mode.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/storage/language_preference_store.dart';
import 'package:totum_flutter/storage/later_store.dart';
import 'package:totum_flutter/storage/outbox_store.dart';
import 'package:totum_flutter/storage/replies_seen_store.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/views/onboarding_view.dart';

import 'support/fake_secure_records.dart';
import 'support/home_harness.dart';

/// Il telefono vero, senza un computer: ogni custodia è [records].
List<Override> _phone(FakeSecureRecords records) => <Override>[
  hubBindingProvider.overrideWith((ref) async => null),
  channelRepositoryProvider.overrideWithValue(
    DeviceIdentityRepository(records: records),
  ),
  appSettingsStoreProvider.overrideWithValue(
    AppSettingsStore(records: records),
  ),
  languagePreferenceStoreProvider.overrideWithValue(
    CustodyLanguagePreferenceStore(records: records),
  ),
  laterStoreProvider.overrideWithValue(LaterStore(records: records)),
  outboxStoreProvider.overrideWithValue(OutboxStore(records: records)),
  repliesSeenStoreProvider.overrideWithValue(
    CustodyRepliesSeenStore(records: records),
  ),
];

ProviderContainer _shown(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(TotumApp)));

Future<FakeSecureRecords> _enter(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // La lingua scelta nell'app vale anche nella prova.
  final records = FakeSecureRecords()
    ..values[preferencesRecordKey] = encodeLanguagePreference(AppLanguage.it)!;
  await tester.pumpWidget(
    DemoSwitch(
      first: await openContainer(_phone(records)),
      reopen: () => openContainer(_phone(records)),
      child: const TotumApp(),
    ),
  );
  await settle(tester);
  await tester.ensureVisible(find.byKey(const Key('onboarding.demo')));
  await tester.tap(find.byKey(const Key('onboarding.demo')));
  await waitFor(
    tester,
    () =>
        find.byType(TotumApp).evaluate().isNotEmpty &&
        _shown(tester).read(totumProvider).sessions.length == 4,
    because: 'i quattro lavori',
  );
  await settle(tester);
  return records;
}

Future<void> _leave(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('demo.exit')));
  await waitFor(
    tester,
    () => find.byType(OnboardingView).evaluate().isNotEmpty,
    because: 'il benvenuto',
  );
  await tester.pumpWidget(const SizedBox());
}

Session _job(WidgetTester tester, String id) => _shown(
  tester,
).read(totumProvider).sessions.firstWhere((session) => session.id == id);

Future<void> _done(WidgetTester tester, String id) => waitFor(
  tester,
  () => _job(tester, id).status == Status.completed,
  because: '$id finito',
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets(
    'si entra dal benvenuto, si esce, e sul telefono non resta nulla',
    (tester) async {
      final records = await _enter(tester);
      expect(find.text(itL10n.demoStrip), findsOneWidget);
      expect(find.text(itL10n.demoComputer), findsOneWidget);
      expect(find.text(itL10n.demoDeployTitle), findsOneWidget);

      final container = _shown(tester);
      await container
          .read(appSettingsProvider.notifier)
          .change((now) => now.copyWith(theme: AppTheme.light, lock: true));
      container.read(totumProvider.notifier).setAside('demo.photos');
      await settle(tester);

      await tester.tap(find.byKey(const Key('demo.exit')));
      await waitFor(
        tester,
        () => find.byType(OnboardingView).evaluate().isNotEmpty,
        because: 'il benvenuto',
      );
      expect(find.byKey(const Key('demo.strip')), findsNothing);
      expect(_shown(tester).read(demoModeProvider), isFalse);
      expect(_shown(tester).read(appSettingsProvider).lock, isFalse);
      expect(records.writes, 0);
      expect(records.values.keys, <String>[preferencesRecordKey]);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('un permesso dato fa lavorare l\'agente, che poi ha finito', (
    tester,
  ) async {
    await _enter(tester);
    final job = _job(tester, 'demo.deploy');
    expect(job.status, Status.approval);
    expect(job.canApprove, isTrue);
    expect(job.request!.why, itL10n.demoDeployWhy);
    await _shown(
      tester,
    ).read(totumProvider.notifier).decide(job.id, 'approve', confirmed: true);
    await waitFor(
      tester,
      () => _job(tester, job.id).status == Status.working,
      because: 'al lavoro',
    );
    expect(_job(tester, job.id).project, 'bakery-website');
    await _done(tester, job.id);
    expect(_job(tester, job.id).lastMessage, itL10n.demoDeployDone);
    await _leave(tester);
  });

  testWidgets('un permesso negato: l\'agente lo dice e non pubblica', (
    tester,
  ) async {
    await _enter(tester);
    await _shown(
      tester,
    ).read(totumProvider.notifier).decide('demo.deploy', 'reject');
    await _done(tester, 'demo.deploy');
    expect(_job(tester, 'demo.deploy').lastMessage, itL10n.demoDeployRefused);
    await _leave(tester);
  });

  testWidgets('a una domanda si risponde, e a un lavoro finito si scrive', (
    tester,
  ) async {
    await _enter(tester);
    final notifier = _shown(tester).read(totumProvider.notifier);
    expect(_job(tester, 'demo.search').questions, hasLength(1));
    final asking = _job(tester, 'demo.search');
    await notifier.answerOption(
      asking.id,
      requestId: asking.questionRequestId,
      question: asking.questions.single,
      option: 0,
    );
    await _done(tester, 'demo.search');
    expect(_job(tester, 'demo.search').lastMessage, itL10n.demoSearchDone);
    expect(_job(tester, 'demo.search').questions, isEmpty);

    await notifier.instruct('demo.photos', 'Grazie!', confirmed: true);
    await settle(tester);
    expect(_job(tester, 'demo.photos').status, Status.working);
    await _done(tester, 'demo.photos');
    expect(_job(tester, 'demo.photos').lastMessage, itL10n.demoReply);
    await _leave(tester);
  });

  testWidgets('si comincia un lavoro nuovo', (tester) async {
    await _enter(tester);
    final notifier = _shown(tester).read(totumProvider.notifier);
    await notifier.refreshProjects(force: true);
    await settle(tester);
    await notifier.startSession(
      productId: 'codex',
      projectId: 'prj.0000000000000003',
      prompt: 'Aggiungi le rose',
    );
    await waitFor(
      tester,
      () => _shown(tester).read(totumProvider).sessions.length == 5,
      because: 'il lavoro nuovo',
    );
    await waitFor(
      tester,
      () => _shown(tester)
          .read(totumProvider)
          .sessions
          .any(
            (it) =>
                it.title == 'Aggiungi le rose' &&
                it.project == 'garden-notes' &&
                it.lastMessage == itL10n.demoReply,
          ),
      because: 'la risposta',
    );
    await _leave(tester);
  });

  testWidgets('a Claude Code si risponde: non si affida e non si scrive', (
    tester,
  ) async {
    await _enter(tester);
    final notifier = _shown(tester).read(totumProvider.notifier);
    await notifier.refreshProjects(force: true);
    await settle(tester);
    expect(
      startableAgents(_shown(tester).read(totumProvider).projects),
      <String>['codex', 'opencode'],
    );
    notifier.setSheet(const DetailSheet('demo.tests'));
    await settle(tester);
    await settle(tester);
    expect(
      find.textContaining(itL10n.demoTestsAsk, findRichText: true),
      findsWidgets,
    );
    expect(find.byType(TextField), findsNothing);
    await _leave(tester);
  });

  testWidgets('aperto un lavoro la conversazione si legge, sopra la striscia', (
    tester,
  ) async {
    await _enter(tester);
    _shown(
      tester,
    ).read(totumProvider.notifier).setSheet(const DetailSheet('demo.photos'));
    await settle(tester);
    await settle(tester);
    expect(
      find.textContaining(itL10n.demoPhotosAsk, findRichText: true),
      findsWidgets,
    );
    final strip = tester.getRect(find.byKey(const Key('demo.strip')));
    final page = tester.getRect(
      find.byKey(const ValueKey('detail.demo.photos')),
    );
    expect(page.bottom, lessThanOrEqualTo(strip.top));
    await _leave(tester);
  });

  testWidgets(
    'dalle impostazioni si esce, e non si dimentica nessun computer',
    (tester) async {
      await _enter(tester);
      _shown(
        tester,
      ).read(totumProvider.notifier).setSheet(const SettingsSheet());
      await settle(tester);
      expect(find.byKey(const Key('settings.demo')), findsOneWidget);
      expect(find.byKey(const Key('settings.computer')), findsNothing);
      await _leave(tester);
    },
  );

  testWidgets('sullo schermo esterno la striscia c\'è', (tester) async {
    await _enter(tester, size: const Size(360, 380));
    expect(find.text(itL10n.demoStrip), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _leave(tester);
  });

  test('l\'agente finto risponde in pochi secondi', () {
    expect(demoWork, lessThan(const Duration(seconds: 8)));
  });
}
