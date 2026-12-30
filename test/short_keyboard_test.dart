// Con la tastiera aperta su una finestra bassa (schermo basso, telefono di
// lato) resta in vista ciò che si scrive.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import 'support/home_harness.dart';

void main() {
  for (final (name, size) in <(String, Size)>[
    ('schermo basso', const Size(600, 411)),
    ('telefono di lato', const Size(860, 400)),
  ]) {
    testWidgets('$name: si vede ciò che si scrive', (tester) async {
      final hub = ScenarioHub();
      addTearDown(hub.transport.close);
      final container = await pumpHome(
        tester,
        size: size,
        transport: hub.transport,
      );
      container
          .read(totumProvider.notifier)
          .setSheet(const DetailSheet('totum.session.3'));
      await settle(tester);

      final field = find.byKey(const Key('detail.reply'));
      await tester.ensureVisible(field);
      await tester.showKeyboard(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 290);
      addTearDown(tester.view.resetViewInsets);
      await settle(tester);
      await tester.enterText(field, 'Sì, grazie');
      await settle(tester);
      expect(tester.takeException(), isNull);
      final text = tester.getRect(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      expect(text.top, greaterThanOrEqualTo(0));
      expect(text.bottom, lessThanOrEqualTo(size.height - 290));

      // Il tasto della tastiera la chiude; il testo resta e si può inviare.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      tester.view.viewInsets = FakeViewPadding.zero;
      await settle(tester);
      expect(workKey('send'), findsOneWidget);
      expect(
        container.read(totumProvider).drafts['totum.session.3'],
        'Sì, grazie',
      );
    });
  }
}
