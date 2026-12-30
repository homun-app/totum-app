// Come si riconosce un agente: un simbolo e un colore, con il nome sempre
// accanto. Si parte da valori ben distinti, e la persona li cambia.
//
// I simboli sono icone generiche di informatica: nessuno riprende il marchio di
// chi fa l'agente. Vedi `docs/marchi.md`.

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/totum_theme.dart';
import 'agent_sign.dart';

export 'agent_sign.dart';

/// I colori fra cui scegliere, uno per il tema chiaro e uno per lo scuro. Il
/// nome si salva: non va cambiato.
enum AgentTint {
  coral(0xFFB8502C, 0xFFF0906B),
  orange(0xFFA85B00, 0xFFFFAB4D),
  brown(0xFF7A5230, 0xFFD0A27C),
  olive(0xFF6B6400, 0xFFC9C04A),
  green(0xFF2C7A3F, 0xFF7FD08A),
  teal(0xFF00766C, 0xFF4FCFC0),
  sky(0xFF00759E, 0xFF5CC8EE),
  blue(0xFF2A62D0, 0xFF7FAEFF),
  indigo(0xFF4B4BC9, 0xFFA3A2FF),
  violet(0xFF8337C4, 0xFFCE97FA),
  pink(0xFFBE2F78, 0xFFFF8FC0),
  neutral(0xFF0E1110, 0xFFF3F4F2);

  const AgentTint(this._onLight, this._onDark);

  final int _onLight;
  final int _onDark;

  Color on(TotumColors colors) => Color(colors.isDark ? _onDark : _onLight);
}

@immutable
class AgentLook {
  const AgentLook(this.sign, this.tint);

  /// `null` è il logo dell'agente, dove si può usare ([hasOwnLogo]).
  final AgentSign? sign;
  final AgentTint tint;

  @override
  bool operator ==(Object other) =>
      other is AgentLook && other.sign == sign && other.tint == tint;

  @override
  int get hashCode => Object.hash(sign, tint);
}

/// OpenCode pubblica il suo logo per questo uso; l'altro è di Totum.
bool hasOwnLogo(AgentId agent) =>
    agent == AgentId.opencode || agent == AgentId.homun;

/// Il simbolo e il colore di partenza.
AgentLook firstLook(AgentId agent) => switch (agent) {
  AgentId.claude => const AgentLook(AgentSign.terminal, AgentTint.coral),
  AgentId.codex => const AgentLook(AgentSign.code, AgentTint.teal),
  AgentId.gemini => const AgentLook(AgentSign.binary, AgentTint.blue),
  AgentId.opencode => const AgentLook(null, AgentTint.neutral),
  AgentId.cursor => const AgentLook(AgentSign.cursor, AgentTint.brown),
  AgentId.copilot => const AgentLook(AgentSign.branch, AgentTint.violet),
  AgentId.grok => const AgentLook(AgentSign.circuits, AgentTint.orange),
  AgentId.zcode => const AgentLook(AgentSign.braces, AgentTint.sky),
  AgentId.goose => const AgentLook(AgentSign.laptop, AgentTint.olive),
  AgentId.droid => const AgentLook(AgentSign.robot, AgentTint.pink),
  AgentId.qoder => const AgentLook(AgentSign.chip, AgentTint.green),
  AgentId.hermes => const AgentLook(AgentSign.at, AgentTint.indigo),
  AgentId.other => const AgentLook(AgentSign.window, AgentTint.neutral),
  AgentId.homun => const AgentLook(null, AgentTint.teal),
};
