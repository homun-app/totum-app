// Il testo che nasce fuori dai widget e si mostra nella lingua di quando lo
// si guarda.
//
// Ricevute, motivi, cronologia e avvisi nascono nello store, dove non c'è un
// `BuildContext`, e restano nello stato anche per un po'. Se fossero stringhe
// già in una lingua, un cambio di lingua lascerebbe a schermo frasi vecchie
// accanto a nuove. Sono quindi [LocalizedText]: si compongono con la lingua
// corrente soltanto quando un widget li mostra.

import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

/// Testo per la persona, da risolvere nella lingua dell'app al momento di
/// mostrarlo: `(l10n) => l10n.richiestaScaduta`.
typedef LocalizedText = String Function(AppLocalizations l10n);

/// Le parole dell'app nella lingua corrente, dentro un widget.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
