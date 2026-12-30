// Quanto è aperto il telefono, dalla sua cerniera. Di norma la piega la dice il
// sistema (`MediaQuery.displayFeatures`); se non lo fa, basta l'angolo.

import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const MethodChannel hingeChannel = MethodChannel(
  'app.totum.totum_flutter/hinge',
);

/// I gradi della cerniera; `null` se il telefono non ne ha una.
final hingeAngleProvider = NotifierProvider<HingeAngle, double?>(
  HingeAngle.new,
);

class HingeAngle extends Notifier<double?> {
  @override
  double? build() {
    hingeChannel.setMethodCallHandler((call) async {
      if (call.method == 'angle' && call.arguments is num) {
        state = (call.arguments as num).toDouble();
      }
    });
    ref.onDispose(() => hingeChannel.setMethodCallHandler(null));
    return null;
  }
}

/// Le pieghe dello schermo, con quella che il sistema non ha segnalato come
/// socchiusa benché la cerniera lo sia.
///
/// Vale per il telefono che si piega a metà della sua altezza: o il sistema
/// dice dov'è la piega, o lo schermo è lungo e stretto come il suo. Una
/// finestra che non occupa tutto lo schermo non si divide.
List<DisplayFeature> foldsWithHinge(
  List<DisplayFeature> features, {
  required double? angle,
  required Size window,
  required Size display,
}) {
  if (angle == null || angle < 60 || angle > 130) return features;
  if (window.height < display.height * 0.9 || window.height < window.width) {
    return features;
  }
  final folds = features.where(
    (f) =>
        f.type == DisplayFeatureType.fold || f.type == DisplayFeatureType.hinge,
  );
  if (folds.any((f) => f.state == DisplayFeatureState.postureHalfOpened)) {
    return features;
  }
  final known = folds.firstOrNull;
  if (known != null && known.bounds.width < known.bounds.height) {
    return features;
  }
  if (known == null && window.height < window.width * 1.9) return features;
  return <DisplayFeature>[
    for (final f in features)
      if (f != known) f,
    DisplayFeature(
      bounds:
          known?.bounds ?? Rect.fromLTWH(0, window.height / 2, window.width, 0),
      type: known?.type ?? DisplayFeatureType.fold,
      state: DisplayFeatureState.postureHalfOpened,
    ),
  ];
}

/// Per i dettagli tecnici: gradi, pieghe segnalate, finestra e schermo.
String describeFold(BuildContext context, double angle) {
  final media = MediaQuery.of(context);
  return <String>[
    '${angle.round()}°',
    for (final f in media.displayFeatures)
      if (f.type != DisplayFeatureType.cutout) f.state.name,
    '${media.size.width.round()}×${media.size.height.round()}',
    '#${View.of(context).display.id}',
  ].join(' · ');
}
