import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../state/totum_store.dart';

/// Ciò che la persona ha scelto o scritto finora per ogni domanda di
/// [session]; `null` dove manca ancora una risposta.
List<QuestionAnswer?> answersOf(TotumState state, Session session) =>
    <QuestionAnswer?>[
      for (final (index, question) in session.questions.indexed)
        _answer(state, session.answerKey(index), question),
    ];

QuestionAnswer? _answer(TotumState state, String key, SessionQuestion question) {
  final text = question.freeAnswer ? (state.drafts[key] ?? '').trim() : '';
  // Dove vale una risposta sola, quella scritta prende il posto della scelta.
  final single = !(question.multiSelect ?? false);
  final options = single && text.isNotEmpty
      ? const <int>[]
      : (<int>[...?state.choices[key]]..sort());
  if (options.isEmpty && text.isEmpty) return null;
  return QuestionAnswer(options: options, text: text.isEmpty ? null : text);
}

/// La domanda a cui va un testo dettato: la prima ancora senza risposta fra
/// quelle che accettano testo, altrimenti la prima che lo accetta. `null` se
/// si risponde soltanto scegliendo.
int? spokenQuestion(TotumState state, Session session) {
  final answers = answersOf(state, session);
  final free = <int>[
    for (final (index, question) in session.questions.indexed)
      if (question.freeAnswer) index,
  ];
  return free.where((index) => answers[index] == null).firstOrNull ??
      free.firstOrNull;
}

/// Le risposte date, da rileggere: le opzioni scelte e ciò che si è scritto.
String answersText(
  List<SessionQuestion> questions,
  List<QuestionAnswer> answers,
) =>
    <String>[
      for (final (index, answer) in answers.indexed)
        <String>[
          for (final option in answer.options)
            questions[index].options[option].label,
          ?answer.text,
        ].join(', '),
    ].join('\n');
