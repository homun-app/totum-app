# Avvisi ad app chiusa

> Stato: costruiti per iPhone (AD-155 nel motore). Provati sul simulatore; con
> Apple vera soltanto quando il servizio sarà acceso. Su Android non servono: il
> servizio in primo piano tiene vivo il collegamento.

iOS sospende l'app pochi secondi dopo che la si lascia. Da lì può suonare soltanto
Apple, e Apple accetta avvisi soltanto da chi ha la chiave di chi pubblica l'app.

```
computer ──► avvisi.homun.app (totum-push) ──► Apple ──► iPhone
```

- **Che cosa passa.** L'indirizzo che Apple dà all'app su quell'iPhone e se la
  copia viene da Xcode o dallo store. Il testo è fisso: «Ci sono novità dai tuoi
  agenti.», preso da `Localizable.strings` nella lingua dell'iPhone. Mai nomi di
  agenti, lavori o computer. Il servizio non conserva nulla.
- **Di chi è il servizio.** Di chi pubblica Totum, e se ne può fare a meno: spenti
  gli avvisi, il computer non lo chiama. Vale soltanto per la nostra app: chi ne
  costruisce una sua accende il proprio (`crates/totum-push` in totum-daemon).
- **Chi decide.** Il computer suona soltanto per i tipi di avviso accesi nelle
  impostazioni, rispetta le notti tranquille e tace se l'app è aperta.
- **Come lo sa.** Il telefono scrive `phoneAlerts: true` in `streamOpen`; se il
  computer risponde con `phoneAlerts`, gli manda indirizzo, tipi accesi e se
  qualcuno sta guardando l'app. Un computer più vecchio non risponde, e le
  impostazioni dicono ancora che ad app chiusa non arriva nulla.
- **Sul telefono non si salva niente**: l'indirizzo si richiede ad Apple a ogni
  ritorno sull'app.

## Limiti

- Il tocco sull'avviso apre l'app, non il lavoro: l'avviso non sa quale sia.
- Vale la lingua dell'iPhone, non quella scelta dentro Totum.
- Apple non garantisce la consegna: è un campanello, la verità si vede aprendo.
- L'avviso nuovo prende il posto del precedente e sparisce aprendo l'app grazie ad
  `apns-collapse-id`. Il simulatore non lo riproduce: da vedere su un iPhone.

## Provarlo sul simulatore

```
printf '{"aps":{"alert":{"title":"Totum","loc-key":"totum.push.news"},"sound":"default"}}' > avviso.json
xcrun simctl push booted app.homun.totum avviso.json
```
