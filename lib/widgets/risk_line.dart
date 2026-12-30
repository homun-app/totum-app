import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../logic/session_mapping.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../theme/totum_theme.dart';
import 'brand.dart';

/// Rischio di una richiesta in parole, con un glifo che lo distingue anche
/// senza leggerne il colore: scudo per alto, avviso per medio, spunta per basso.
class RiskLine extends StatelessWidget {
  const RiskLine({super.key, required this.request, this.onBand = false});

  final AgentRequest request;

  /// Vero quando la riga sta sulla fascia scura del comando (`device`): lì
  /// servono le tinte chiare del tema scuro, che valgono in entrambi i temi;
  /// su una carta si usano i colori del tema, perché nel chiaro quelli del
  /// tema scuro (l'ambra, il verde) sul bianco non si leggerebbero.
  final bool onBand;

  @override
  Widget build(BuildContext context) {
    final high = request.risk == RiskClass.high;
    final low = request.risk == RiskClass.low;
    final icon = high
        ? Icons.shield_outlined
        : (low ? Icons.check_circle_outline : Icons.warning_amber_rounded);
    final palette = onBand ? bandColors : context.totum;
    // Sulla fascia scura del comando servono tinte chiare: lime, ambra e
    // verde valgono in entrambi i temi.
    final tint = high
        ? palette.stError
        : (low ? palette.stDone : palette.stApproval);
    return Row(
      key: const Key('request.risk'),
      children: [
        Icon(icon, size: 15, color: tint),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            requestRiskLabel(context.l10n, request),
            style: TotumFonts.sans(
              fontSize: 14,
              fontWeight: high ? FontWeight.w600 : FontWeight.w400,
              color: tint,
            ),
          ),
        ),
      ],
    );
  }
}
