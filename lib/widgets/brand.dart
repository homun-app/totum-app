import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/totum_theme.dart';

enum Mood { idle, working, attention, done, listening }

Color statusColor(Status status, TotumColors colors) {
  switch (status) {
    case Status.working:
      return colors.stWorking;
    case Status.approval:
      return colors.stApproval;
    case Status.input:
      return colors.stInput;
    case Status.completed:
      return colors.stDone;
    case Status.error:
      return colors.stError;
    case Status.paused:
      return colors.stPaused;
    case Status.offline:
      return colors.stOffline;
  }
}

/// I colori da usare sopra la fascia scura dei comandi (`TotumColors.device`),
/// in entrambi i temi: sono quelli del tema scuro, perché il fondo è scuro
/// anche quando l'app è chiara. Le tinte di stato del tema chiaro, più scure,
/// lì non si leggerebbero.
const TotumColors bandColors = TotumColors.dark;

/// Totum jelly mascot: near-circular organic body, two vertical eyes.
class Mascot extends StatefulWidget {
  const Mascot({
    super.key,
    this.size = 22,
    this.mood = Mood.idle,
  });

  final double size;
  final Mood mood;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with TickerProviderStateMixin {
  late final AnimationController _blinkCtrl;
  late final AnimationController _moodCtrl;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _moodCtrl = AnimationController(
      vsync: this,
      duration: _moodDuration(widget.mood),
    );
    _syncMoodAnimation();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce == _reduceMotion) return;
    _reduceMotion = reduce;
    if (reduce) {
      _blinkCtrl.stop();
      _blinkCtrl.value = 0;
      _syncMoodAnimation();
    } else {
      _blinkCtrl.repeat();
      _syncMoodAnimation();
    }
  }

  Duration _moodDuration(Mood m) {
    if (m == Mood.attention) return const Duration(milliseconds: 1700);
    return const Duration(milliseconds: 1600);
  }

  void _syncMoodAnimation() {
    _moodCtrl.duration = _moodDuration(widget.mood);
    if (!_reduceMotion &&
        (widget.mood == Mood.working || widget.mood == Mood.attention)) {
      _moodCtrl.repeat();
    } else {
      _moodCtrl.stop();
      _moodCtrl.value = 0;
    }
  }

  @override
  void didUpdateWidget(covariant Mascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _syncMoodAnimation();
    }
  }

  @override
  void dispose() {
    _blinkCtrl.dispose();
    _moodCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_blinkCtrl, _moodCtrl]),
      builder: (context, _) {
        final tBlink = _blinkCtrl.value;
        double eyeScaleY = 1.0;
        if (tBlink > 0.90 && tBlink <= 0.95) {
          eyeScaleY = 1.0 - ((tBlink - 0.90) / 0.05) * 0.9;
        } else if (tBlink > 0.95) {
          eyeScaleY = 0.1 + ((tBlink - 0.95) / 0.05) * 0.9;
        }

        double scaleX = 1.0;
        double scaleY = 1.0;
        double angle = 0.0;
        if (widget.mood == Mood.working) {
          final wave = math.sin(_moodCtrl.value * math.pi);
          scaleY = 1.0 - 0.06 * wave;
          scaleX = 1.0 + 0.04 * wave;
        } else if (widget.mood == Mood.attention) {
          // 0..0.3 (0.5s out of 1.7s) rocks -6deg to +6deg
          final p = _moodCtrl.value / (0.5 / 1.7);
          if (p <= 1.0) {
            angle = math.sin(p * math.pi * 2) * (6.0 * math.pi / 180.0);
          }
        }

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..rotateZ(angle)
            ..scaleByDouble(scaleX, scaleY, 1.0, 1.0),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _MascotPainter(
                bodyColor: totumLime,
                eyeColor: totumLimeInk,
                mood: widget.mood,
                eyeScaleY: eyeScaleY,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MascotPainter extends CustomPainter {
  const _MascotPainter({
    required this.bodyColor,
    required this.eyeColor,
    required this.mood,
    required this.eyeScaleY,
  });

  final Color bodyColor;
  final Color eyeColor;
  final Mood mood;
  final double eyeScaleY;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 64.0;
    final sy = size.height / 64.0;
    canvas.save();
    canvas.scale(sx, sy);

    final bodyPath = Path()
      ..moveTo(32, 9)
      ..cubicTo(45.5, 9, 55, 18.3, 55, 31.4)
      ..cubicTo(55, 45, 45.3, 55, 32, 55)
      ..cubicTo(18.7, 55, 9, 45, 9, 31.4)
      ..cubicTo(9, 18.3, 18.5, 9, 32, 9)
      ..close();

    canvas.drawPath(bodyPath, Paint()..color = bodyColor);

    if (mood == Mood.done) {
      final smilePaint = Paint()
        ..color = eyeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round;
      final leftSmile = Path()
        ..moveTo(21, 30)
        ..quadraticBezierTo(25, 34, 29, 30);
      final rightSmile = Path()
        ..moveTo(35, 30)
        ..quadraticBezierTo(39, 34, 43, 30);
      canvas.drawPath(leftSmile, smilePaint);
      canvas.drawPath(rightSmile, smilePaint);
    } else {
      final eyePaint = Paint()..color = eyeColor;
      final h = 11.0 * eyeScaleY;
      final top = 28.5 - h / 2.0;
      final r = Radius.circular(math.min(2.5, h / 2.0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(23, top, 5, h), r),
        eyePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(36, top, 5, h), r),
        eyePaint,
      );
    }

    if (mood == Mood.attention) {
      final sparkPaint = Paint()
        ..color = bodyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(52, 6), const Offset(49, 12), sparkPaint);
      canvas.drawLine(const Offset(60, 13), const Offset(54, 16), sparkPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.eyeColor != eyeColor ||
      oldDelegate.mood != mood ||
      oldDelegate.eyeScaleY != eyeScaleY;
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Mascot(size: size * 1.22),
        const SizedBox(width: 6),
        Text(
          // Il wordmark: il nome dell'app, uguale in ogni lingua.
          'totum',
          style: TotumFonts.sans(
            fontSize: size,
            fontWeight: FontWeight.w700,
            height: 1.0,
            letterSpacing: -0.03 * size,
            color: colors.foreground,
          ),
        ),
      ],
    );
  }
}
