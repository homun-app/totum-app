// I messaggi in attesa si vedono dove si scrive e in testa all'elenco, e da lì
// si annullano (AD-107).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/outbox_store.dart';
import 'package:totum_flutter/widgets/stable_tap.dart' show tapSettle;

import 'state/support/scripted_channel.dart';
import 'support/fake_secure_records.dart';
import 'support/home_harness.dart';

const String _id = 'totum.session.coda';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('senza collegamento si scrive lo stesso, e si può annullare', (
    tester,
  ) async {
    final channel = ScriptedChannel(
      hubName: 'Mac di casa',
      snapshotEvents: <ProtocolMessage>[
        SessionUpdateMessage(
          envelope: hubEnvelope('sessionUpdate'),
          session: const SessionView(
            sessionId: _id,
            productId: 'opencode',
            projectId: 'proj.alpha',
            revision: 1,
            mode: SessionMode.observed,
            state: ProtocolSessionState.completed,
            capabilities: <String>['readStatus', 'instruct'],
          ),
        ),
      ],
    );
    final container = await pumpHome(
      tester,
      transport: channel,
      overrides: <Override>[
        outboxStoreProvider.overrideWithValue(
          OutboxStore(records: FakeSecureRecords()),
        ),
      ],
    );
    channel
      ..failConnect = true
      ..drop();
    await settle(tester);
    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet(_id));
    await settle(tester);
    // Lo si legge quando si sta per scrivere.
    await tester.showKeyboard(find.byKey(const Key('detail.reply')));
    await settle(tester);
    expect(find.text(itL10n.outboxHint('Mac di casa')), findsOneWidget);

    Future<void> write(String text) async {
      await tester.enterText(find.byKey(const Key('detail.reply')), text);
      await settle(tester);
      await tester.pump(tapSettle);
      await tester.tap(find.byKey(const Key('detail.send')));
      await settle(tester);
    }

    await write('Aggiungi le prove');
    expect(
      find.descendant(
        of: find.byKey(const Key('detail.mine')),
        matching: find.text('Aggiungi le prove'),
      ),
      findsOneWidget,
    );
    expect(find.text(itL10n.outboxAsleep('Mac di casa')), findsOneWidget);

    await tester.pump(tapSettle);
    await tester.tap(find.byKey(const Key('detail.outbox.cancel')));
    await settle(tester);
    expect(find.byKey(const Key('detail.outbox')), findsNothing);
    expect(
      container.read(totumProvider).drafts[_id],
      'Aggiungi le prove',
    );

    await write('Aggiungi le prove');
    container.read(totumProvider.notifier).closeSheet();
    await settle(tester);
    expect(find.text(itL10n.outboxHome(1, 'Mac di casa')), findsOneWidget);
    final entry = container.read(totumProvider).outbox.single;
    await tester.tap(find.byKey(Key('home.outbox.cancel.${entry.commandId}')));
    await settle(tester);
    expect(find.byKey(const Key('home.outbox')), findsNothing);
    await closeHome(tester, container);
  });
}
