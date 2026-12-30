// «Cosa fa Codex», «quelli finiti», «quali devo approvare»: le frasi con cui si
// chiede di vedere dei lavori, in italiano, inglese e francese.
//
// Una frase è un comando soltanto se ogni sua parola è fra quelle che servono a
// chiedere: una sola parola in più («spiegami cosa fa Codex nel progetto») e
// resta il testo di un lavoro. Un comando mostra e basta: non approva, non
// risponde e non avvia nulla.

import '../data/agent_catalog.dart';
import '../logic/work_filter.dart';
import '../models/models.dart';

/// Vero se nella lingua [localeId] (`it-IT`) ci sono comandi.
bool speaksCommands(String? localeId) => _grammarOf(localeId) != null;

/// Che cosa si è chiesto di vedere, o `null` se la frase non è un comando.
/// Un filtro vuoto è «mostrami tutto».
WorkFilter? spokenFilter(
  String heard, {
  required String? localeId,
  required List<Session> sessions,
}) {
  final grammar = _grammarOf(localeId);
  if (grammar == null) return null;
  var left = ' ${_plain(heard)} ';
  if (left.trim().isEmpty) return null;

  /// Toglie dalla frase ciò che corrisponde; vero se c'era.
  bool take(String pattern) {
    final found = RegExp('(?<= )(?:$pattern)(?= )');
    if (!found.hasMatch(left)) return false;
    left = left.replaceAll(found, ' ').replaceAll(RegExp(' +'), ' ');
    return true;
  }

  final agents = <String>{};
  for (final MapEntry(key: id, value: pattern) in _agentWords.entries) {
    if (!take(pattern)) continue;
    final known = <String>{
      for (final s in sessions)
        if (s.agent == id) s.sessionName,
    };
    agents.addAll(known.isEmpty ? <String>[agentsMap[id]!.name] : known);
  }
  // Gli altri come si leggono nelle schede, i più lunghi davanti.
  final names = agentsIn(sessions)
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final name in names) {
    final plain = _plain(name);
    if (plain.isNotEmpty && take(RegExp.escape(plain))) agents.add(name);
  }

  if (RegExp(grammar.clear).hasMatch(left.trim())) return const WorkFilter();

  final phases = <WorkPhase>{};
  final asks = <Status>{};
  for (final (pattern, phase, ask) in grammar.states) {
    if (!take(pattern)) continue;
    phases.add(phase);
    if (phase == WorkPhase.waiting) asks.add(ask ?? Status.offline);
  }

  final rest = left.trim().isEmpty
      ? const <String>[]
      : left.trim().split(RegExp(' +'));
  if (!rest.every(grammar.filler.contains)) return null;
  if (agents.isEmpty && phases.isEmpty) {
    final all = rest.any(grammar.all.contains);
    final asked = rest.length == 1 || rest.any(grammar.show.contains);
    return all && asked ? const WorkFilter() : null;
  }
  return WorkFilter(
    agents: agents,
    phases: phases,
    // «In attesa» e «da approvare» insieme: chi aspetta, per qualunque motivo.
    asks: asks.length == 1 && asks.single != Status.offline
        ? asks.single
        : null,
  );
}

/// Come il telefono può scrivere il nome di un agente dopo averlo sentito.
const Map<AgentId, String> _agentWords = <AgentId, String>{
  AgentId.claude: '(?:claude|claud|clode|clod|cloud)(?: code)?',
  AgentId.codex: 'codex|codecs|codec|kodex|code x|co dex',
  AgentId.gemini: 'gemini',
  AgentId.opencode: 'open ?code',
  AgentId.cursor: 'cursor',
  AgentId.copilot: 'co ?pilot',
  AgentId.grok: 'grok|groc',
  AgentId.zcode: 'z ?code|zed code|zeta code',
};

class _Grammar {
  _Grammar({
    required this.clear,
    required this.states,
    required String filler,
    required String show,
    required String all,
  }) : show = show.split(' ').toSet(),
       all = all.split(' ').toSet(),
       filler = '$filler $show $all'.split(RegExp(r'\s+')).toSet();

  /// «Togli i filtri», tutta la frase.
  final String clear;

  /// Le parole di ogni stato; per chi aspetta, anche che cosa aspetta.
  final List<(String, WorkPhase, Status?)> states;

  /// Le parole che non cambiano ciò che si chiede.
  final Set<String> filler;

  /// Senza un agente né uno stato, ci vuole almeno una di queste.
  final Set<String> show;
  final Set<String> all;
}

_Grammar? _grammarOf(String? localeId) =>
    switch (localeId?.replaceAll('_', '-').toLowerCase().split('-').first) {
      'it' => _italian,
      'en' => _english,
      'fr' => _french,
      _ => null,
    };

final _Grammar _italian = _Grammar(
  clear: r'^(?:togli|leva|azzera|rimuovi)(?: (?:i|il|tutti i))? filtr[oi]$',
  states: const <(String, WorkPhase, Status?)>[
    (
      'da approvare|approvare|approva|approvazion[ei]|essere approvati|'
          'da autorizzare|autorizzare|autorizzazion[ei]|permess[oi]',
      WorkPhase.waiting,
      Status.approval,
    ),
    (
      'rispondere|rispost[ae]|domand[ae]',
      WorkPhase.waiting,
      Status.input,
    ),
    (
      'in attesa|attesa|aspetta|aspettano|aspettando|attendono|in sospeso|'
          'richiest[ae]',
      WorkPhase.waiting,
      null,
    ),
    (
      'in corso|al lavoro|lavorando|lavora|lavorano|attiv[oi]',
      WorkPhase.working,
      null,
    ),
    (
      'finit[oiae]|completat[oiae]|terminat[oiae]|conclus[oiae]',
      WorkPhase.done,
      null,
    ),
    (
      'ferm[oiae]|fermat[oiae]|bloccat[oiae]|fallit[oiae]|error[ei]|'
          'in pausa|pausa',
      WorkPhase.stopped,
      null,
    ),
  ],
  filler:
      'ehi hey ok totum totem fammi fai dimmi dammi apri voglio vorrei posso '
      'puoi mi ti ci che cosa cos c quali quale qual quello quelli quella '
      'quelle chi sta stanno sto facendo fa fanno ha hanno fatto come va vanno '
      'andando messo e ed o oppure meno di da d del dei degli delle della dal '
      'dai a al ai il lo la i gli le l li un una in con per solo soltanto '
      'agente agenti sono essere devo devono ora adesso momento favore '
      'punto dirmi dici farmi apre aprimi filtra parte tipo so ne',
  show:
      'mostra mostrami mostri mostrare mostrarmi vedere vedi vediamo elenca '
      'elenco lavori lavoro',
  all: 'tutto tutti tutte tutta',
);

final _Grammar _english = _Grammar(
  clear: r'^(?:clear|remove|reset)(?: (?:the|all|all the))? filters?$',
  states: const <(String, WorkPhase, Status?)>[
    (
      'to approve|approve|approvals?|to authori[sz]e|authori[sz]e|'
          'permissions?',
      WorkPhase.waiting,
      Status.approval,
    ),
    (
      'questions?|to answer|answers?|to reply|reply|replies',
      WorkPhase.waiting,
      Status.input,
    ),
    ('waiting|pending|requests?', WorkPhase.waiting, null),
    (
      'in progress|working|running|active|ongoing',
      WorkPhase.working,
      null,
    ),
    ('done|finished|completed?', WorkPhase.done, null),
    ('stopped|failed|errors?|paused|stuck|blocked', WorkPhase.stopped, null),
  ],
  filler:
      'hey ok totum totem me us let s tell open i want would like can could '
      'you please what whats is are has have been doing do does which who ones '
      'one those that the of from by with for on in at and or my it they them '
      'now right only just who anything any agent agents need needs to be how going m d ll a an '
      'not',
  show: 'show see list job jobs work works task tasks session sessions',
  all: 'all everything',
);

final _Grammar _french = _Grammar(
  clear: r'^(?:enleve|retire|efface|supprime)(?: (?:le|les|tous les))? filtres?$',
  states: const <(String, WorkPhase, Status?)>[
    (
      'a approuver|approuver|approuve|approbations?|a autoriser|autoriser|'
          'autorisations?|a valider|valider',
      WorkPhase.waiting,
      Status.approval,
    ),
    ('questions?|repondre|reponses?', WorkPhase.waiting, Status.input),
    (
      'en attente|attente|attend|attendent|demandes?',
      WorkPhase.waiting,
      null,
    ),
    (
      'en cours|au travail|travaille|travaillent|actifs?',
      WorkPhase.working,
      null,
    ),
    (
      'finie?s?|terminee?s?|achevee?s?|completee?s?',
      WorkPhase.done,
      null,
    ),
    (
      'arretee?s?|bloquee?s?|erreurs?|echouee?s?|en pause|pause',
      WorkPhase.stopped,
      null,
    ),
  ],
  filler:
      'ou en he hey ok totum totem moi nous dis donne ouvre je j veux voudrais peux '
      'tu s il te plait vous qu que quoi qui quel quels quelle quelles '
      'lequel lesquels laquelle lesquelles auxquels auxquelles est ce '
      'c sont a ont en train de d du des le la les l un une dans pour par avec '
      'et ou seulement juste agent agents ceux celui celles celle maintenant '
      'moment comment va vont fait font faire fais dois doit doivent etre on '
      'me m',
  show:
      'montre montrez affiche affichez voir liste travaux travail tache taches '
      'session sessions',
  all: 'tout tous toute toutes',
);

const Map<String, String> _folded = <String, String>{
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', //
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', //
  'ç': 'c', 'œ': 'oe',
};

/// Minuscole, senza accenti né punteggiatura, una parola per spazio.
String _plain(String text) => text
    .toLowerCase()
    .split('')
    .map((char) => _folded[char] ?? char)
    .join()
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();
