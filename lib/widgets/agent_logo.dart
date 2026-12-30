// Il segno di un agente, uguale ovunque compare: quello scelto dalla persona,
// o quello di partenza.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/agent_looks.dart';
import '../models/models.dart';
import '../state/agent_pictures.dart';
import '../state/app_settings.dart';
import '../theme/totum_theme.dart';

/// Il marchio di OpenCode, dai file ufficiali per fondo chiaro e scuro
/// (opencode.ai/brand): i colori sono i suoi e non si cambiano.
const _openCodeOnLight =
    '<svg viewBox="0 0 240 300" xmlns="http://www.w3.org/2000/svg"><path d="M180 240H60V120H180V240Z" fill="#1F1F1F" fill-opacity="0.2"/><path d="M180 60H60V240H180V60ZM240 300H0V0H240V300Z" fill="#1F1F1F"/></svg>';
const _openCodeOnDark =
    '<svg viewBox="0 0 240 300" xmlns="http://www.w3.org/2000/svg"><path d="M180 240H60V120H180V240Z" fill="#EEEEEE" fill-opacity="0.28"/><path d="M180 60H60V240H180V60ZM240 300H0V0H240V300Z" fill="#EEEEEE"/></svg>';

/// Il simbolo e il colore di un agente adesso.
AgentLook watchAgentLook(WidgetRef ref, AgentId agent, String name) =>
    ref.watch(appSettingsProvider.select((st) => st.agentLooks[name])) ??
    firstLook(agent);

/// Il segno di un agente, nudo: nessun riquadro, e lo stato non lo cambia mai.
/// Il nome sta sempre accanto, perché un segno da solo non dice chi è.
class AgentLogo extends ConsumerWidget {
  const AgentLogo({
    super.key,
    required this.agent,
    required this.name,
    this.size = 28,
  });

  final AgentId agent;

  /// Il nome mostrato, sotto cui è salvata la scelta della persona.
  final String name;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AgentMark(
    agent: agent,
    look: watchAgentLook(ref, agent, name),
    picture: ref.watch(agentPicturesProvider.select((it) => it[name])),
    size: size,
  );
}

/// L'immagine della persona se c'è, altrimenti un simbolo con il suo colore o
/// il logo dell'agente dove si può usare.
class AgentMark extends StatelessWidget {
  const AgentMark({
    super.key,
    required this.agent,
    required this.look,
    this.picture,
    this.size = 28,
  });

  final AgentId agent;
  final AgentLook look;
  final Uint8List? picture;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final sign = look.sign;
    final Widget mark;
    if (sign != null) {
      mark = SignMark(sign, size: size, color: look.tint.on(colors));
    } else if (agent == AgentId.opencode) {
      // OpenCode chiede passi interi di 4 × 5 punti, perché i bordi non
      // sfumino.
      final step = math.max(1, (size * 0.92 / 5).floor()).toDouble();
      mark = SvgPicture.string(
        colors.isDark ? _openCodeOnDark : _openCodeOnLight,
        width: step * 4,
        height: step * 5,
      );
    } else {
      mark = CustomPaint(
        size: Size.square(size),
        painter: _TotumPainter(look.tint.on(colors)),
      );
    }
    final picture = this.picture;
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: picture == null
            ? mark
            : ClipRRect(
                borderRadius: BorderRadius.circular(size * 0.2),
                child: Image.memory(
                  picture,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => mark,
                ),
              ),
      ),
    );
  }
}

/// Il segno di un agente in PNG, su fondo scuro e largo al più [side] punti: lo
/// stesso di [AgentMark], per chi non può disegnarlo da sé.
Future<Uint8List> agentMarkPng({
  required AgentId agent,
  required AgentLook look,
  required Uint8List? picture,
  required int side,
}) async {
  if (picture != null) {
    try {
      return await shrinkPicture(picture, side: side);
    } on Object {
      // Un'immagine che non si legge: resta il simbolo, come in [AgentMark].
    }
  }
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = side.toDouble();
  final color = look.tint.on(TotumColors.dark);
  final svg = look.sign?.svg ??
      (agent == AgentId.opencode ? _openCodeOnDark : null);
  if (svg == null) {
    _TotumPainter(color).paint(canvas, Size.square(size));
  } else {
    final drawing = await vg.loadPicture(SvgStringLoader(svg), null);
    final scale = size / drawing.size.longestSide;
    if (look.sign != null) {
      canvas.saveLayer(
        null,
        Paint()..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
      );
    }
    canvas.translate(
      (size - drawing.size.width * scale) / 2,
      (size - drawing.size.height * scale) / 2,
    );
    canvas.scale(scale);
    canvas.drawPicture(drawing.picture);
    if (look.sign != null) canvas.restore();
    drawing.picture.dispose();
  }
  final painted = recorder.endRecording();
  try {
    final image = await painted.toImage(side, side);
    try {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      return png!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    painted.dispose();
  }
}

/// Un simbolo da solo, del colore dato.
class SignMark extends StatelessWidget {
  const SignMark(
    this.sign, {
    super.key,
    required this.size,
    required this.color,
  });

  final AgentSign sign;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    sign.svg,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    excludeFromSemantics: true,
  );
}

class _TotumPainter extends CustomPainter {
  const _TotumPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64.0, size.height / 64.0);
    final body = Path()
      ..moveTo(32, 9)
      ..cubicTo(45.5, 9, 55, 18.3, 55, 31.4)
      ..cubicTo(55, 45, 45.3, 55, 32, 55)
      ..cubicTo(18.7, 55, 9, 45, 9, 31.4)
      ..cubicTo(9, 18.3, 18.5, 9, 32, 9)
      ..close();
    canvas.drawPath(body, Paint()..color = color);
    final eye = Paint()..color = Colors.white;
    for (final left in const <double>[23, 36]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, 23, 5, 11),
          const Radius.circular(2.5),
        ),
        eye,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TotumPainter old) => old.color != color;
}
