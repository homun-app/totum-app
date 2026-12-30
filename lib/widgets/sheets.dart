// Ospite dei fogli: sceglie il corpo dello stato aperto dallo store, lo
// incornicia e chiude al tocco fuori. I corpi stanno nei file `sheet_*.dart`.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'sheet_confirm.dart';
import 'later.dart';
import 'mode.dart';
import 'settings_page.dart';
import 'sheet_detail.dart';
import 'ui.dart';


class Sheets extends ConsumerWidget {
  const Sheets({
    super.key,
    this.cover = false,
    this.contained = false,
  });

  final bool cover;
  final bool contained;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sheet = ref.watch(totumProvider.select((st) => st.sheet));
    final notifier = ref.read(totumProvider.notifier);

    if (sheet is SettingsSheet) {
      return Positioned.fill(
        child: SettingsPage(onClose: notifier.closeSheet),
      );
    }
    final body = switch (sheet) {
      // Un lavoro, «Affida» e le impostazioni hanno la loro pagina.
      null || DetailSheet() || NewTaskSheet() || SettingsSheet() => null,
      RemindSheet(:final id) => RemindSheetBody(id: id),
      ModeSheet(:final id) => ModeSheetBody(id: id),
      InfoSheet(:final id) => InfoSheetBody(id: id),
      ConfirmSheet(
        :final id,
        :final decision,
        :final replyText,
        :final requestId,
        :final answers,
      ) =>
        ConfirmSheetBody(
          id: id,
          decision: decision,
          replyText: replyText,
          requestId: requestId,
          answers: answers,
        ),
    };

    if (body == null) return const SizedBox.shrink();
    return _SheetFrame(
      onClose: notifier.closeSheet,
      cover: cover,
      contained: contained,
      child: body,
    );
  }
}

/// Per quanto un tocco fuori non chiude un foglio appena aperto: è il secondo
/// tocco di chi ne ha dati due.
const Duration sheetSettles = Duration(milliseconds: 500);

class _SheetFrame extends StatefulWidget {
  const _SheetFrame({
    required this.child,
    required this.onClose,
    required this.cover,
    required this.contained,
  });

  final Widget child;
  final VoidCallback onClose;
  final bool cover;
  final bool contained;


  @override
  State<_SheetFrame> createState() => _SheetFrameState();
}

class _SheetFrameState extends State<_SheetFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  double _dragOffset = 0;
  Timer? _opening;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..forward();
    _opening = Timer(sheetSettles, () => _opening = null);
  }

  void _closeFromOutside() {
    if (_opening == null) widget.onClose();
  }

  @override
  void dispose() {
    _opening?.cancel();
    _enterCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    _enterCtrl.duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 240);
    if (reduced) {
      _enterCtrl.value = 1;
    } else if (!_enterCtrl.isAnimating && _enterCtrl.value == 0) {
      _enterCtrl.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final fillFull = widget.cover || widget.contained;

    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxH = constraints.maxHeight;
          return Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  label: l10n.semanticCloseSheet,
                  button: true,
                  onTap: widget.onClose,
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: _closeFromOutside,
                    child: FadeTransition(
                      opacity: _enterCtrl,
                      child: Container(
                        color: colors.background.withValues(alpha: 0.70),
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: _enterCtrl,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                  child: Transform.translate(
                    offset: Offset(0, _dragOffset),
                    child: Container(
                      width: double.infinity,
                      height: fillFull ? maxH : null,
                      constraints: fillFull
                          ? null
                          : BoxConstraints(maxHeight: maxH * 0.88),
                      decoration: BoxDecoration(
                        color: colors.popover,
                        borderRadius: fillFull
                            ? BorderRadius.zero
                            : const BorderRadius.vertical(
                                top: Radius.circular(26),
                              ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        mainAxisSize: fillFull
                            ? MainAxisSize.max
                            : MainAxisSize.min,
                        children: [
                          if (fillFull)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.sheetFrameTitle,
                                    style: TotumFonts.sans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: colors.foreground,
                                    ),
                                  ),
                                  TotumKey(
                                    size: TotumKeySize.icon,
                                    width: 44,
                                    height: 44,
                                    semanticLabel: widget.cover
                                        ? l10n.semanticBackToCover
                                        : l10n.semanticCloseDetails,
                                    onPressed: widget.onClose,
                                    child: const Icon(Icons.close, size: 16),
                                  ),
                                ],
                              ),
                            ),
                          if (fillFull)
                            Expanded(
                              child: SingleChildScrollView(child: widget.child),
                            )
                          else
                            // Maniglia e corpo scorrono insieme: con la
                            // tastiera che lascia poche righe, o su una
                            // finestra bassa, il foglio non va in overflow.
                            Flexible(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onVerticalDragUpdate: (d) {
                                        setState(() {
                                          _dragOffset =
                                              (_dragOffset + d.delta.dy).clamp(
                                            0,
                                            400,
                                          );
                                        });
                                      },
                                      onVerticalDragEnd: (_) {
                                        if (_dragOffset > 100) {
                                          widget.onClose();
                                        } else {
                                          setState(() => _dragOffset = 0);
                                        }
                                      },
                                      child: SizedBox(
                                        height: 28,
                                        width: double.infinity,
                                        child: Center(
                                          child: Container(
                                            width: 36,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color:
                                                  colors.mutedForeground.withValues(
                                                    alpha: 0.4,
                                                  ),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    widget.child,
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
