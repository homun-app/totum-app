// Ciò che si dice attorno al microfono: dove va l'audio, perché la dettatura
// non è andata; e il microfono che si lascia con l'app in secondo piano.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/user_messages.dart';
import '../theme/totum_theme.dart';
import '../voice/dictation.dart';
import '../voice/dictation_controller.dart';
import 'connection_states.dart';
import 'page_key.dart';

/// Avvisa quando la persona sposta il cursore o seleziona: il testo è lo
/// stesso, cambia la selezione. Ciò che scrive la dettatura cambia il testo.
class TextTouch {
  TextTouch(this._controller, this._onTouch) : _last = _controller.value {
    _controller.addListener(_check);
  }

  final TextEditingController _controller;
  final VoidCallback _onTouch;
  TextEditingValue _last;

  void _check() {
    final before = _last;
    final now = _last = _controller.value;
    if (now.text == before.text && now.selection != before.selection) {
      _onTouch();
    }
  }

  void dispose() => _controller.removeListener(_check);
}

/// Riga piccola e onesta su dove va l'audio della dettatura.
class DictationPrivacyLine extends StatelessWidget {
  const DictationPrivacyLine({super.key, required this.onDevice});

  /// Falso quando il riconoscimento passa dal servizio vocale del telefono.
  final bool onDevice;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final onDevice = this.onDevice;
    final l10n = context.l10n;
    final notice = onDevice
        ? l10n.dictationOnDeviceNotice
        : l10n.dictationServiceNotice;
    return Semantics(
      key: const Key('voice.privacy'),
      label: notice,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.privacy_tip_outlined,
              size: 15,
              color: colors.mutedForeground,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                notice,
                style: TotumFonts.sans(
                  fontSize: context.type.small,
                  height: 1.35,
                  color: colors.mutedForeground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Perché la dettatura non è andata, e che cosa fare.
class VoiceTrouble extends ConsumerWidget {
  const VoiceTrouble({
    super.key,
    required this.message,
    required this.settings,
    required this.settingsFailed,
  });

  final UserMessage message;
  final bool settings;
  final bool settingsFailed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      key: const Key('voice.failure'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        NoticeCard(message: message, tone: NoticeTone.neutral),
        if (settingsFailed)
          Text(
            l10n.voiceSettingsFailed,
            key: const Key('voice.settings.failed'),
            style: TotumFonts.sans(
              fontSize: context.type.small,
              color: context.totum.stError,
            ),
          ),
        if (ref.watch(dictationProvider).blockedBy ==
            DictationUnavailableReason.serviceNotChosen)
          PageKey(
            key: const Key('voice.service'),
            label: l10n.dictationUseService,
            onTap: () =>
                unawaited(ref.read(dictationProvider.notifier).useService()),
          ),
        if (settings)
          PageKey(
            key: const Key('voice.settings'),
            label: l10n.actionOpenSettings,
            onTap: () => unawaited(
              ref.read(dictationProvider.notifier).openSettings(),
            ),
          ),
      ],
    );
  }
}

/// L'app lascia il primo piano: il microfono si lascia e resta il testo
/// sentito fin lì. La domanda del sistema sul microfono la copre soltanto.
class DictationGuard extends ConsumerStatefulWidget {
  const DictationGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DictationGuard> createState() => _DictationGuardState();
}

class _DictationGuardState extends ConsumerState<DictationGuard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    if (state == AppLifecycleState.inactive &&
        ref.read(dictationProvider).phase == DictationPhase.preparing) {
      return;
    }
    ref.read(dictationProvider.notifier).finishRound();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
