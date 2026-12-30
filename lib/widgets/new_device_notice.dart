import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/user_messages.dart';
import '../state/new_devices.dart';
import '../theme/totum_theme.dart';
import 'connection_states.dart';

/// Un dispositivo nuovo può comandare gli agenti (AD-098): chi è, che cosa
/// fare se non lo si riconosce, e il modo di dire «sono io».
class NewDeviceNotice extends ConsumerWidget {
  const NewDeviceNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final names = <String>[
      for (final device in ref.watch(newDevicesProvider)) device.name,
    ].join(', ');
    return Column(
      key: const Key('newDevice.notice'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoticeCard(
          tone: NoticeTone.error,
          message: UserMessage(
            (l10n) => l10n.newDeviceTitle,
            action: (l10n) => l10n.newDeviceBody(names),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            key: const Key('newDevice.known'),
            onPressed: ref.read(newDevicesProvider.notifier).recognize,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 44),
              foregroundColor: context.totum.accentInk,
            ),
            child: Text(
              l10n.newDeviceKnown,
              style: TotumFonts.sans(
                fontSize: context.type.small,
                fontWeight: FontWeight.w600,
                color: context.totum.accentInk,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
