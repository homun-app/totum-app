// «Più tardi» e i promemoria, dalla scheda, dalla pagina e dalle notifiche.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/later.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/later_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/work_card.dart';

import 'support/fake_notification_center.dart';
import 'support/fake_secure_records.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

final class Desk {
  Desk(this.tester, this.hub, this.channel, this.container, this.phone);

  final WidgetTester tester;
  final ScenarioHub hub;
  final CountingChannel channel;
  final ProviderContainer container;
  final FakeNotificationCenter phone;
  static DateTime now = DateTime(2026, 12, 24, 10);

  static Future<Desk> open(
    WidgetTester tester, {
    FakeSecureRecords? records,
    ScenarioHub? hub,
    FakeNotificationCenter? phone,
    MobileMode mode = MobileMode.full,
    double textScale = 1,
  }) async {
    final from = hub ?? ScenarioHub(journal: const <ProtocolMessage>[]);
    if (hub == null) addTearDown(from.transport.close);
    final center = phone ?? FakeNotificationCenter();
    final channel = CountingChannel(FixtureChannel(from.transport));
    final container = await pumpHome(
      tester,
      size: modeWindows[mode]!,
      features: modeFeatures(mode),
      textScale: textScale,
      transport: channel,
      overrides: <Override>[
        commandClockProvider.overrideWithValue(
          () => now.millisecondsSinceEpoch,
        ),
        notificationCenterProvider.overrideWithValue(center),
        laterStoreProvider.overrideWithValue(
          LaterStore(records: records ?? FakeSecureRecords()),
        ),
      ],
    );
    return Desk(tester, from, channel, container, center);
  }

  TotumState get state => container.read(totumProvider);
  TotumNotifier get notifier => container.read(totumProvider.notifier);
  Session one(String id) => state.sessions.firstWhere((s) => s.id == id);

  Future<void> asks(String id, {String action = 'rm -rf build'}) async {
    hub.raiseApprovalRequest(
      sessionId: id,
      action: action,
      risk: RiskClass.high,
    );
    await settle(tester);
  }

  Future<void> hold(Finder finder) async {
    await tester.pump(tapSettle);
    await tester.longPress(finder.first);
    await settle(tester);
  }

  Future<void> close() => closeHome(tester, container);
}

Finder clock(String id) => find.byKey(Key('card.later.$id'));
Finder choice(ReminderChoice kind) => find.byKey(Key('remind.${kind.name}'));
final Finder pill = find.byKey(const Key('detail.later'));
final Finder toastKey = find.byKey(const Key('toast.open'));

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => Desk.now = DateTime(2026, 12, 24, 10));

  testWidgets('dalla scheda: va in fondo, non chiama più e torna con un tocco', (
    tester,
  ) async {
    final desk = await Desk.open(tester);
    await desk.asks('s.a');
    await desk.asks('s.b');
    final first = desk.state.visible.first.id;
    await press(tester, clock(first));
    expect(desk.state.visible.last.id, first);
    expect(desk.one(first).needsPerson, isFalse);
    expect(
      find.descendant(
        of: find.byType(WorkStatusLine),
        matching: find.textContaining('Messo da parte'),
      ),
      findsOneWidget,
    );
    // All'agente non è arrivato nulla.
    expect(desk.channel.commands, isEmpty);
    await press(tester, clock(first));
    expect(desk.one(first).needsPerson, isTrue);
    expect(find.text('Rimesso tra quelli che ti aspettano'), findsOneWidget);
    expect(desk.channel.commands, isEmpty);
    await desk.close();
  });

  testWidgets('dalla pagina si passa al prossimo che aspetta, poi all\'elenco', (
    tester,
  ) async {
    final desk = await Desk.open(tester);
    await desk.asks('s.a');
    await desk.asks('s.b');
    desk.notifier.setSheet(const DetailSheet('s.a'));
    await settle(tester);
    await press(tester, pill);
    expect((desk.state.sheet! as DetailSheet).id, 's.b');
    await press(tester, pill);
    expect(desk.state.sheet, isNull);
    await desk.close();
  });

  testWidgets('«Ricordamelo» dall\'avviso, e il telefono ha il promemoria', (
    tester,
  ) async {
    final desk = await Desk.open(tester);
    await desk.asks('s.a');
    await press(tester, clock('s.a'));
    expect(desk.phone.reminders, isEmpty);
    await press(tester, toastKey);
    await press(tester, choice(ReminderChoice.tonight));
    expect(find.text('Te lo ricordo alle 20:00'), findsOneWidget);
    expect(find.textContaining('Promemoria alle 20:00'), findsOneWidget);
    final set = desk.phone.reminders.values.single;
    expect(set.at, DateTime(2026, 12, 24, 20));
    expect(set.title, 'Totum');
    expect(
      set.body,
      'Promemoria: riprendi il lavoro con ${desk.one('s.a').sessionName}',
    );
    await desk.close();
  });

  testWidgets('la pressione lunga chiede quando, senza mettere da parte', (
    tester,
  ) async {
    final desk = await Desk.open(tester);
    await desk.asks('s.a');
    await desk.hold(clock('s.a'));
    expect(desk.state.sheet, isA<RemindSheet>());
    expect(desk.one('s.a').setAside, isNull);
    desk.notifier.closeSheet();
    await settle(tester);
    desk.notifier.setSheet(const DetailSheet('s.a'));
    await settle(tester);
    await desk.hold(pill);
    expect(desk.state.sheet, isA<RemindSheet>());
    desk.notifier.closeSheet();
    expect((desk.state.sheet! as DetailSheet).id, 's.a');
    await desk.close();
  });

  testWidgets('risposto o deciso, il promemoria si annulla', (tester) async {
    final desk = await Desk.open(tester);
    await desk.asks('s.a');
    desk.notifier.setAside('s.a', until: DateTime(2026, 12, 24, 20));
    await settle(tester);
    expect(desk.phone.reminders, hasLength(1));
    desk.hub.resolveApprovalRequest('s.a');
    await settle(tester);
    expect(desk.phone.reminders, isEmpty);
    expect(desk.state.later, isEmpty);
    await desk.close();
  });

  testWidgets('se chiede un\'altra cosa torna in lista da solo', (tester) async {
    final desk = await Desk.open(tester);
    await desk.asks('s.a');
    desk.notifier.setAside('s.a');
    await settle(tester);
    desk.hub.resolveApprovalRequest('s.a');
    await desk.asks('s.a', action: 'git push');
    expect(desk.one('s.a').needsPerson, isTrue);
    await desk.close();
  });

  testWidgets('all\'ora scelta torna in lista e lo si dice', (tester) async {
    final desk = await Desk.open(tester);
    await desk.asks('s.a');
    desk.notifier.setAside('s.a', until: DateTime(2026, 12, 24, 10, 15));
    await settle(tester);
    desk.notifier.dismissToast();
    Desk.now = DateTime(2026, 12, 24, 10, 16);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(desk.one('s.a').needsPerson, isTrue);
    expect(
      find.text('${desk.one('s.a').sessionName} ti aspetta'),
      findsOneWidget,
    );
    await desk.close();
  });

  testWidgets('con l\'app viva ma non davanti suona all\'ora giusta, senza '
      'aspettare il telefono', (tester) async {
    final desk = await Desk.open(tester);
    await desk.asks('s.a');
    desk.notifier.setAside('s.a', until: DateTime(2026, 12, 24, 10, 15));
    await settle(tester);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    Desk.now = DateTime(2026, 12, 24, 10, 15);
    await tester.pump(const Duration(minutes: 15));
    expect(desk.phone.rung, hasLength(1));
    expect(desk.phone.reminders, isEmpty);
    // Il tocco apre il lavoro, e l'avviso se ne va.
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    desk.phone.tapReminder(desk.phone.rung.keys.single);
    await settle(tester);
    expect((desk.state.sheet! as DetailSheet).id, 's.a');
    expect(desk.phone.rung, isEmpty);
    await desk.close();
  });

  testWidgets('con l\'app davanti lo dice l\'app, non anche il telefono', (
    tester,
  ) async {
    final desk = await Desk.open(tester);
    await desk.asks('s.a');
    desk.notifier.setAside('s.a', until: DateTime(2026, 12, 24, 10, 15));
    await settle(tester);
    Desk.now = DateTime(2026, 12, 24, 10, 15);
    await tester.pump(const Duration(minutes: 15));
    expect(desk.phone.rung, isEmpty);
    expect(desk.phone.reminders, isEmpty);
    await desk.close();
  });

  testWidgets('dopo un riavvio dell\'app è ancora da parte, e il tocco sul '
      'promemoria lo apre', (tester) async {
    final records = FakeSecureRecords();
    final before = await Desk.open(tester, records: records);
    await before.asks('s.a');
    before.notifier.setAside('s.a', until: DateTime(2026, 12, 24, 20));
    await settle(tester);
    final slot = before.phone.reminders.keys.single;
    await before.close();

    // Il computer racconta di nuovo la stessa richiesta.
    final after = await Desk.open(tester, records: records);
    await after.asks('s.a');
    expect(after.one('s.a').setAside, isNotNull);
    expect(after.phone.reminders.keys, <int>[slot]);
    after.phone.tapReminder(slot);
    await settle(tester);
    expect((after.state.sheet! as DetailSheet).id, 's.a');
    await after.close();
  });

  testWidgets('con le notifiche spente il foglio lo dice', (tester) async {
    final desk = await Desk.open(
      tester,
      phone: FakeNotificationCenter(
        permission: NotificationAuthorization.denied,
      ),
    );
    await desk.asks('s.a');
    desk.notifier.askWhen('s.a');
    await settle(tester);
    expect(find.byKey(const Key('remind.silent')), findsOneWidget);
    await desk.close();
  });

  for (final mode in MobileMode.values) {
    for (final scale in <double>[1, 2]) {
      testWidgets('scheda, pagina e foglio ci stanno: ${mode.name} a $scale', (
        tester,
      ) async {
        final desk = await Desk.open(tester, mode: mode, textScale: scale);
        await desk.asks('s.a');
        expect(tester.takeException(), isNull);
        desk.notifier.setSheet(const DetailSheet('s.a'));
        await settle(tester);
        await tester.ensureVisible(pill.first);
        await desk.hold(pill);
        expect(desk.state.sheet, isA<RemindSheet>());
        await tester.ensureVisible(choice(ReminderChoice.tomorrow));
        await press(tester, choice(ReminderChoice.tomorrow));
        expect(desk.one('s.a').setAside?.remindAtMs, isNotNull);
        expect(tester.takeException(), isNull);
        await desk.close();
      });
    }
  }
}
