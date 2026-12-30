import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

import '../../pairing/code_format.dart';
import '../../pairing/controller_name.dart';
import '../../pairing/flow.dart';
import '../../pairing/pairing_coordinator.dart';
import '../../pairing/pairing_link.dart';
import '../../pairing/pairing_messages.dart';
import '../../identity/identity_exception.dart';
import '../../l10n/l10n.dart';
import '../../pairing/pairing_transport.dart';
import '../../storage/device_identity_repository.dart';
import '../../state/totum_store.dart';
import '../../theme/totum_theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/ui.dart';
import '../pairing_navigation.dart';

/// Costruisce il lettore del QR; le prove iniettano un sostituto.
typedef PairingScannerBuilder = Widget Function(
  BuildContext context,
  ValueChanged<String> onDetect,
);

/// Il collegamento della cerimonia: in produzione il TCP NDJSON verso il
/// computer, nelle prove l'hub simulato.
final pairingLinkFactoryProvider = Provider<PairingLinkFactory>(
  (ref) => openTcpPairingLink,
);

/// Il lettore del QR: in produzione la fotocamera (`null`), nelle prove un
/// sostituto.
final pairingScannerBuilderProvider = Provider<PairingScannerBuilder?>(
  (ref) => null,
);

/// L'orologio della cerimonia: in produzione quello del telefono (`null`),
/// nelle prove uno fisso.
final pairingClockProvider = Provider<int Function()?>((ref) => null);

enum _Stage { choice, scanning, manual }

/// Il primo contatto col computer dopo l'esito confermato.
enum _Contact { waiting, connected, timedOut }

/// Quanto resta a schermo «Collegato a …» prima di passare alla home: il
/// tempo di leggere che è andata.
const Duration _connectedLinger = Duration(milliseconds: 900);

/// Schermata dell'associazione: scansione o codice breve, verifica
/// confrontata a voce e attesa della conferma sul computer.
///
/// La conferma sul computer è il consenso (22 dicembre 2026): l'associazione
/// riuscita porta dritto alla lista delle sessioni, senza passi successivi
/// e senza comandi da terminale. La schermata non espone alcuna azione di
/// controllo, che richiede un hub associato e i grant.
///
/// Subito dopo l'esito confermato e l'associazione salvata, la schermata
/// apre il canale e aspetta che il computer lo accetti (il primo contatto,
/// `TotumNotifier.contactPairedComputer`): fino ad allora dice «Associato, in
/// attesa di conferma dal computer…», poi «Collegato a …» e passa alla home.
/// Se il computer non risponde entro [firstContactBudgetProvider] lo dice e
/// offre «Riprova»: nessuna associazione è detta riuscita finché il primo
/// contatto non è avvenuto.
class PairingScreen extends ConsumerStatefulWidget {
  const PairingScreen({
    super.key,
    required this.repository,
    this.linkFactory = openTcpPairingLink,
    this.clock,
    this.random,
    this.scannerBuilder,
    this.deviceName,
  });

  final DeviceIdentityRepository repository;
  final PairingLinkFactory linkFactory;
  final int Function()? clock;
  final Random? random;
  final PairingScannerBuilder? scannerBuilder;

  /// Da dove viene il nome con cui il telefono si annuncia; senza, il canale
  /// nativo del telefono (`deviceNameProvider`). Le prove iniettano un finto.
  final DeviceNameReader? deviceName;

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen> {
  late final PairingCoordinator _coordinator;
  final TextEditingController _address = TextEditingController();
  final TextEditingController _code = TextEditingController();
  _Stage _stage = _Stage.choice;

  /// Il lettore si misura da questa chiave: ne vuole una globale.
  final GlobalKey _camera = GlobalKey(debugLabel: 'pairing.camera');

  /// La persona non ha concesso la fotocamera.
  bool _cameraRefused = false;
  bool _starting = false;
  bool _disposed = false;

  /// Il primo contatto col computer dopo l'esito confermato; `null` finché
  /// non comincia.
  _Contact? _contact;
  Timer? _linger;

  /// Ultimo avvio tentato, per ripartire da lì dopo aver rimosso
  /// l'associazione di un telefono dalle chiavi perdute.
  String? _lastQr;
  (String address, String code)? _lastManual;

  @override
  void initState() {
    super.initState();
    // Il nome si legge dal contenitore quando serve, a cerimonia avviata.
    // Senza il canale nativo (le prove della schermata da sola) la lettura
    // fallisce e il coordinatore annuncia il nome di riserva.
    DeviceNameReader readDeviceName() =>
        widget.deviceName ?? (() => ref.read(deviceNameProvider.future));
    _coordinator = PairingCoordinator(
      repository: widget.repository,
      linkFactory: widget.linkFactory,
      clock: widget.clock ?? _milliseconds,
      random: widget.random,
      deviceName: readDeviceName(),
    )..onChanged = _onChanged;
  }

  @override
  void dispose() {
    _disposed = true;
    _linger?.cancel();
    _coordinator.dispose();
    _address.dispose();
    _code.dispose();
    super.dispose();
  }

  static int _milliseconds() => DateTime.now().millisecondsSinceEpoch;

  void _onChanged() {
    if (!_disposed && mounted) setState(() {});
    // L'esito è confermato e l'associazione è in custodia: il primo contatto
    // col computer, una volta sola.
    if (!_disposed &&
        _contact == null &&
        _coordinator.flow?.state == PairingFlowState.confirmed &&
        _coordinator.persistenceError == null) {
      unawaited(_startFirstContact());
    }
  }

  /// Apre il canale verso il computer appena associato e attende che lo
  /// accetti; poi la schermata si chiude da sola e lascia il posto alla home.
  Future<void> _startFirstContact() async {
    setState(() => _contact = _Contact.waiting);
    final connected = await ref
        .read(totumProvider.notifier)
        .contactPairedComputer(budget: ref.read(firstContactBudgetProvider));
    if (_disposed || !mounted) return;
    setState(() {
      _contact = connected ? _Contact.connected : _Contact.timedOut;
    });
    if (!connected) return;
    _linger?.cancel();
    _linger = Timer(_connectedLinger, () {
      if (!mounted) return;
      final navigator = Navigator.of(context);
      // `true`: il primo contatto è avvenuto, chi ha aperto la schermata non
      // deve riaprire il canale.
      if (navigator.canPop()) navigator.pop(true);
    });
  }

  Future<void> _startQr(String text) async {
    if (_starting || _coordinator.flow != null) return;
    setState(() {
      _starting = true;
      _stage = _Stage.choice;
      _lastQr = text;
    });
    await _coordinator.startFromQr(text);
    if (!mounted) return;
    setState(() => _starting = false);
  }

  Future<void> _startManual() async {
    if (_starting || _coordinator.flow != null) return;
    setState(() => _starting = true);
    // Il codice si digita a gruppi («123 456») e si accetta anche incollato,
    // con o senza spazi: alla cerimonia vanno le sole cifre.
    final typed = (_address.text.trim(), _code.text.trim());
    _lastManual = typed;
    await _coordinator.startManual(
      address: typed.$1,
      code: shortCodeValue(typed.$2) ?? typed.$2,
    );
    if (!mounted) return;
    setState(() => _starting = false);
  }

  /// Ricomincia da dove si era: chi ha scritto il codice ritrova il modulo.
  Future<void> _restart() async {
    final typed = _coordinator.qr == null && _lastManual != null;
    final opened = _coordinator.flow != null;
    await _coordinator.reset();
    if (!mounted) return;
    setState(() {
      _stage = typed ? _Stage.manual : _Stage.choice;
      _code.clear();
      // Codice e porta valgono per una finestra sola: la prossima li cambia.
      final port = _address.text.lastIndexOf(':');
      if (typed && opened && port > 0) {
        _address.text = _address.text.substring(0, port + 1);
      }
    });
  }

  TextStyle _fieldStyle(TotumColors colors) =>
      TotumFonts.mono(fontSize: 18, color: colors.foreground);

  /// I campi come nel resto dell'app; il lime del tema, su un'etichetta, non
  /// si leggerebbe.
  InputDecoration _fieldDecoration(
    TotumColors colors, {
    required String label,
    required String hint,
  }) {
    final style = TotumFonts.sans(fontSize: 16, color: colors.mutedForeground);
    OutlineInputBorder border(BorderSide side) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: side,
        );
    return InputDecoration(
      labelText: label,
      labelStyle: style,
      floatingLabelStyle: style,
      hintText: hint,
      hintStyle: TotumFonts.mono(fontSize: 18, color: colors.mutedForeground),
      filled: true,
      fillColor: colors.secondary,
      border: border(BorderSide.none),
      enabledBorder: border(BorderSide.none),
      focusedBorder: border(BorderSide(color: colors.foreground, width: 1.5)),
    );
  }

  bool _needsIdentityReset(Object? error) =>
      error is IdentityException &&
      error.code == IdentityErrorCode.identityLost;

  /// Conferma esplicita, poi si rimuove l'associazione precedente e si riparte
  /// dall'ultimo avvio tentato.
  Future<void> _resetLostIdentity() async {
    final l10n = context.l10n;
    final confirmed = await confirmRemoval(
      context,
      title: l10n.removePreviousPairingTitle,
      detail: l10n.pairingIdentityLostDetail,
      confirmLabel: l10n.actionRemoveAndPairAgain,
    );
    if (!confirmed || !mounted) return;
    await widget.repository.resetLostIdentity();
    if (!mounted) return;
    final qr = _lastQr;
    final manual = _lastManual;
    if (qr != null) {
      await _startQr(qr);
    } else if (manual != null) {
      _address.text = manual.$1;
      _code.text = manual.$2;
      await _startManual();
    } else {
      await _restart();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  TotumKey(
                    size: TotumKeySize.iconSm,
                    variant: TotumKeyVariant.ghost,
                    semanticLabel: context.l10n.actionBack,
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Icon(Icons.arrow_back, size: 16),
                  ),
                  const SizedBox(width: 10),
                  const Wordmark(size: 18),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: _content(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final coordinator = _coordinator;
    final flow = coordinator.flow;
    final error = coordinator.startError;
    if (error != null) {
      return _errorCard(
        child: _Outcome(
          message: pairingFailureMessage(l10n, error),
          detail: _needsIdentityReset(error)
              ? l10n.pairingIdentityLostDetail
              : null,
          onRetry: _restart,
          // Le chiavi del telefono sono perdute: occorre rimuovere
          // l'associazione precedente, con una conferma esplicita.
          repair: _needsIdentityReset(error) ? _resetLostIdentity : null,
          onClose: () => Navigator.of(context).maybePop(),
        ),
      );
    }
    if (flow != null) {
      return _ceremony(context, flow);
    }
    switch (_stage) {
      case _Stage.scanning:
        return _scanning(context);
      case _Stage.manual:
        return _manual(context, colors);
      case _Stage.choice:
        return _choice(context, colors);
    }
  }

  Widget _choice(BuildContext context, TotumColors colors) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.actionPairComputer,
          key: const Key('pairing.title'),
          style: TotumFonts.sans(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.pairingIntro,
          style: TotumFonts.sans(
            fontSize: 14,
            height: 1.4,
            color: colors.mutedForeground,
          ),
        ),
        const SizedBox(height: 20),
        if (_starting)
          const Center(child: CircularProgressIndicator())
        else ...[
          TotumKey(
            size: TotumKeySize.lg,
            variant: TotumKeyVariant.lime,
            onPressed: () => setState(() {
              _cameraRefused = false;
              _stage = _Stage.scanning;
            }),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.qr_code_scanner, size: 18),
                const SizedBox(width: 8),
                Text(l10n.pairingScanQr),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TotumKey(
            size: TotumKeySize.lg,
            variant: TotumKeyVariant.ghost,
            onPressed: () => setState(() => _stage = _Stage.manual),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.keyboard_outlined, size: 18),
                const SizedBox(width: 8),
                Text(l10n.pairingEnterShortCode),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _scanning(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final scanner = widget.scannerBuilder?.call(context, _startQr) ??
        _defaultScanner(context, _startQr);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _cameraRefused ? l10n.permissionCamera : l10n.pairingScanPrompt,
          style: TotumFonts.sans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: 14),
        if (_cameraRefused)
          TotumKey(
            size: TotumKeySize.lg,
            variant: TotumKeyVariant.lime,
            onPressed: () => setState(() => _stage = _Stage.manual),
            child: Text(l10n.pairingEnterShortCode),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(aspectRatio: 1, child: scanner),
          ),
        if (_starting) ...[
          const SizedBox(height: 16),
          const Center(child: CircularProgressIndicator()),
        ],
        const SizedBox(height: 16),
        TotumKey(
          size: TotumKeySize.md,
          variant: TotumKeyVariant.ghost,
          onPressed: () => setState(() => _stage = _Stage.choice),
          child: Text(l10n.actionCancel),
        ),
      ],
    );
  }

  Widget _defaultScanner(BuildContext context, ValueChanged<String> onDetect) {
    return QRView(
      key: _camera,
      formatsAllowed: const <BarcodeFormat>[BarcodeFormat.qrcode],
      // Il flusso si chiude con la vista, e chi lo ascolta con lui.
      onQRViewCreated: (camera) => camera.scannedDataStream.listen((seen) {
        final text = seen.code;
        if (mounted && text != null && text.isNotEmpty) onDetect(text);
      }),
      onPermissionSet: (_, granted) {
        if (mounted && _cameraRefused == granted) {
          setState(() => _cameraRefused = !granted);
        }
      },
    );
  }

  Widget _manual(BuildContext context, TotumColors colors) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.pairingEnterShortCode,
          style: TotumFonts.sans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.pairingManualIntro,
          style: TotumFonts.sans(
            fontSize: 14,
            height: 1.4,
            color: colors.mutedForeground,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          key: const Key('pairing-address-input'),
          controller: _address,
          keyboardType: TextInputType.url,
          autocorrect: false,
          style: _fieldStyle(colors),
          decoration: _fieldDecoration(
            colors,
            label: l10n.pairingAddressLabel,
            // Un indirizzo com'è, non una parola.
            hint: '192.168.1.10:7777',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('pairing-code-input'),
          controller: _code,
          keyboardType: TextInputType.number,
          // Il campo raggruppa da sé («123 456») e ferma a sei cifre.
          inputFormatters: const <TextInputFormatter>[ShortCodeInputFormatter()],
          style: _fieldStyle(colors),
          decoration: _fieldDecoration(
            colors,
            label: l10n.pairingCodeLabel,
            hint: '123 456',
          ),
        ),
        const SizedBox(height: 20),
        if (_starting)
          const Center(child: CircularProgressIndicator())
        else ...[
          TotumKey(
            size: TotumKeySize.lg,
            variant: TotumKeyVariant.lime,
            onPressed: _startManual,
            child: Text(l10n.pairingStart),
          ),
          const SizedBox(height: 10),
          TotumKey(
            size: TotumKeySize.md,
            variant: TotumKeyVariant.ghost,
            onPressed: () => setState(() => _stage = _Stage.choice),
            child: Text(l10n.actionBack),
          ),
        ],
      ],
    );
  }

  Widget _ceremony(BuildContext context, PairingFlow flow) {
    final colors = context.totum;
    final l10n = context.l10n;
    final coordinator = _coordinator;
    final qr = coordinator.qr;
    final pending = flow.pending;
    final failure = flow.failure;
    final title = qr?.hubName ?? coordinator.manualAddress ?? manualPairingHubName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: TotumFonts.sans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: colors.foreground,
          ),
        ),
        if (qr != null) ...[
          const SizedBox(height: 6),
          Text(
            l10n.fingerprintLabel(groupFingerprint(qr.certificateSha256)),
            style: TotumFonts.mono(
              fontSize: 13,
              color: colors.mutedForeground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            qr.addresses.join(' · '),
            style: TotumFonts.mono(
              fontSize: 12,
              color: colors.mutedForeground,
            ),
          ),
        ],
        const SizedBox(height: 24),
        // A cerimonia conclusa parla solo l'esito, una volta.
        if (!flow.isTerminal)
          Text(
            _statusText(flow),
            style: TotumFonts.sans(
              fontSize: 15,
              height: 1.4,
              color: colors.foreground,
            ),
          ),
        if (pending != null && !flow.isTerminal) ...[
          const SizedBox(height: 18),
          Text(
            l10n.pairingVerificationCode,
            style: TotumFonts.sans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.88,
              color: colors.mutedForeground,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatVerificationCode(pending.code),
            key: const Key('pairing-code'),
            style: TotumFonts.mono(
              fontSize: 42,
              fontWeight: FontWeight.w600,
              height: 1.1,
              color: colors.foreground,
            ).copyWith(letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.pairingCompareCode,
            style: TotumFonts.sans(
              fontSize: 14,
              height: 1.4,
              color: colors.mutedForeground,
            ),
          ),
        ],
        if (flow.attempts > 0) ...[
          const SizedBox(height: 10),
          Text(
            l10n.pairingAttemptsUsed(flow.attempts, maxPairingAttempts),
            style: TotumFonts.sans(
              fontSize: 13,
              color: colors.mutedForeground,
            ),
          ),
        ],
        const SizedBox(height: 22),
        if (flow.isTerminal)
          _outcome(context, flow, failure)
        else
          TotumKey(
            size: TotumKeySize.md,
            variant: TotumKeyVariant.danger,
            onPressed: () => _coordinator.abort(),
            child: Text(l10n.actionCancel),
          ),
      ],
    );
  }

  Widget _outcome(
    BuildContext context,
    PairingFlow flow,
    Object? failure,
  ) {
    final l10n = context.l10n;
    final persistenceError = _coordinator.persistenceError;
    final coordinator = _coordinator;
    final computer = coordinator.qr?.hubName ??
        flow.result?.channel?.name ??
        coordinator.manualAddress ??
        manualPairingHubName;
    if (flow.state == PairingFlowState.confirmed && persistenceError == null) {
      return _afterPairing(context, computer);
    }
    if (flow.state == PairingFlowState.confirmed) {
      return _Outcome(
        message: l10n.pairingConfirmedNotSaved,
        onClose: () => Navigator.of(context).maybePop(),
        onRetry: _restart,
      );
    }
    return _Outcome(
      message: pairingFailureMessage(
        l10n,
        failure,
        computer: computer,
        typedCode: coordinator.qr == null,
      ),
      onClose: () => Navigator.of(context).maybePop(),
      onRetry: _restart,
    );
  }

  /// Dopo l'esito confermato e l'associazione salvata: il primo contatto col
  /// computer, poi la home.
  Widget _afterPairing(BuildContext context, String computer) {
    final colors = context.totum;
    final l10n = context.l10n;
    switch (_contact) {
      case _Contact.connected:
        return _ContactLine(
          key: const Key('pairing.connected'),
          icon: Icons.check_circle_outline,
          color: colors.stDone,
          text: l10n.pairingConnectedTo(computer),
        );
      case _Contact.timedOut:
        return _Outcome(
          key: const Key('pairing.contact-failed'),
          message: l10n.pairingFirstContactFailedTitle,
          detail: l10n.pairingFirstContactFailedDetail(computer),
          onClose: () => Navigator.of(context).maybePop(),
          onRetry: _startFirstContact,
        );
      case _Contact.waiting:
      case null:
        return _ContactLine(
          key: const Key('pairing.waiting'),
          icon: null,
          color: colors.mutedForeground,
          text: l10n.pairingWaitingForComputer,
        );
    }
  }

  Widget _errorCard({required Widget child}) {
    final colors = context.totum;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: child,
    );
  }

  String _statusText(PairingFlow flow) {
    final l10n = context.l10n;
    return switch (flow.state) {
      PairingFlowState.awaitingWindow => l10n.pairingAwaitingComputer,
      PairingFlowState.readyToShare ||
      PairingFlowState.awaitingShareV =>
        l10n.pairingSendingRequest,
      PairingFlowState.awaitingVerify => l10n.pairingVerifyingComputer,
      PairingFlowState.awaitingConfirmed => l10n.pairingConfirmOnComputer,
      // A esito confermato parla `_afterPairing`, non questa riga.
      PairingFlowState.confirmed => l10n.pairingWaitingForComputer,
      PairingFlowState.expired ||
      PairingFlowState.cancelled ||
      PairingFlowState.failed =>
        l10n.pairingInterrupted,
    };
  }
}

/// Una riga con l'indicatore (o l'icona dell'esito) e il testo del primo
/// contatto.
class _ContactLine extends StatelessWidget {
  const _ContactLine({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData? icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: icon == null
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: color),
                )
              : Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TotumFonts.sans(
              fontSize: 15,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: context.totum.foreground,
            ),
          ),
        ),
      ],
    );
  }
}

final class _Outcome extends StatelessWidget {
  const _Outcome({
    super.key,
    required this.message,
    required this.onClose,
    required this.onRetry,
    this.detail,
    this.repair,
  });

  final String message;

  /// Spiegazione più lunga, quando serve.
  final String? detail;

  /// Azione che ripara lo stato bloccato, dopo una conferma esplicita.
  final VoidCallback? repair;

  final VoidCallback onClose;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            message,
            style: TotumFonts.sans(
              fontSize: 15,
              height: 1.4,
              color: colors.foreground,
            ),
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 6),
          Text(
            detail!,
            style: TotumFonts.sans(
              fontSize: 13.5,
              height: 1.4,
              color: colors.mutedForeground,
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (repair != null) ...[
          TotumKey(
            key: const Key('pairing.repair'),
            size: TotumKeySize.lg,
            variant: TotumKeyVariant.danger,
            onPressed: repair,
            child: Text(l10n.actionRemoveAndPairAgain),
          ),
          const SizedBox(height: 10),
        ] else if (onRetry != null) ...[
          TotumKey(
            size: TotumKeySize.lg,
            variant: TotumKeyVariant.lime,
            onPressed: onRetry,
            child: Text(l10n.actionRetry),
          ),
          const SizedBox(height: 10),
        ],
        TotumKey(
          size: TotumKeySize.md,
          variant: TotumKeyVariant.ghost,
          onPressed: onClose,
          child: Text(l10n.actionClose),
        ),
      ],
    );
  }
}
