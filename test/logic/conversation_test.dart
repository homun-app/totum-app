// La conversazione messa insieme a pezzi (AD-090).

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/conversation.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';

SpokenMessage _message(int id, {String? text, int? at}) => SpokenMessage(
  id: 'm$id',
  from: id.isEven ? Speaker.person : Speaker.agent,
  text: text ?? 'testo $id',
  atUnixMs: at,
);

ConversationPage _page(int from, int to, {String? before}) => ConversationPage(
  messages: <SpokenMessage>[for (var i = from; i < to; i++) _message(i)],
  before: before,
);

List<String> _ids(Conversation talk) =>
    talk.messages.map((message) => message.id).toList();

List<String> _range(int from, int to) =>
    <String>[for (var i = from; i < to; i++) 'm$i'];

void main() {
  test('i pezzi si uniscono senza buchi né doppioni', () {
    var talk = const Conversation('s').withLatest(_page(10, 14, before: 'm10'));
    talk = talk.askingEarlier;
    expect(talk.loadingEarlier, isTrue);
    talk = talk.withEarlier(_page(5, 11, before: 'm5'));
    expect(_ids(talk), _range(5, 14));
    expect((talk.before, talk.loadingEarlier), ('m5', false));

    // Arriva qualcosa di nuovo: ciò che si era letto prima resta.
    talk = talk.withLatest(_page(12, 17, before: 'm12'));
    expect(_ids(talk), _range(5, 17));
    expect(talk.before, 'm5');

    // Fra i due pezzi manca qualcosa: si riparte da quello nuovo.
    talk = talk.withLatest(_page(20, 24, before: 'm20'));
    expect(_ids(talk), _range(20, 24));
    expect(talk.before, 'm20');
  });

  test('un messaggio che cresce sostituisce quello di prima', () {
    final talk = const Conversation('s').withLatest(_page(1, 4)).withLatest(
      ConversationPage(messages: <SpokenMessage>[_message(3, text: 'di più')]),
    );
    expect(_ids(talk), _range(1, 4));
    expect(talk.messages.last.text, 'di più');
  });

  test('ciò che non si legge non toglie ciò che si era letto', () {
    final talk = const Conversation('s').withLatest(_page(1, 4)).notRead;
    expect(_ids(talk), _range(1, 4));
    expect(talk.failed, isTrue);
    expect(_ids(talk.withLatest(const ConversationPage())), _range(1, 4));
  });

  test('riconosce l\'ultima risposta, anche accorciata', () {
    Conversation says(String text) => const Conversation('s').withLatest(
      ConversationPage(messages: <SpokenMessage>[_message(1, text: text)]),
    );
    expect(says('Fatto.\n\nProcedo?').agentSaid('Fatto. Procedo?'), isTrue);
    expect(says('Inizio\n\nmezzo\n\nfine').agentSaid('Inizio … fine'), isTrue);
    expect(says('Un\'altra cosa').agentSaid('Inizio … fine'), isFalse);
    expect(says('Fatto.').agentSaid('Non ancora.'), isFalse);
  });

  test('un testo mandato adesso non è quello uguale di ieri', () {
    const minute = 60 * 1000;
    final talk = const Conversation('s').withLatest(
      ConversationPage(
        messages: <SpokenMessage>[_message(2, text: 'sì', at: 100 * minute)],
      ),
    );
    expect(talk.personSaid('sì', 101 * minute), isTrue);
    expect(talk.personSaid('sì', 200 * minute), isFalse);
    expect(talk.personSaid('no', 101 * minute), isFalse);
  });

  test('non si stampa', () {
    final talk = const Conversation('s').withLatest(
      ConversationPage(messages: <SpokenMessage>[_message(1, text: 'canarino')]),
    );
    expect('$talk ${talk.messages}', isNot(contains('canarino')));
  });
}
