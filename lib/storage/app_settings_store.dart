// Le scelte delle impostazioni nella custodia, l'archivio persistente che
// l'app già ha. Un record solo, letto un campo alla volta: ciò che non si
// capisce torna com'era la prima volta, tranne le protezioni, che valgono al
// massimo.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/agent_looks.dart';
import '../logic/work_filter.dart';
import '../models/models.dart';
import '../state/app_settings.dart';
import '../state/send_confirmation.dart';
import '../theme/totum_theme.dart';
import 'secure_records.dart';

/// Chiave del record nella custodia.
const String appSettingsRecordKey = 'totum.settings.v1';

/// Le immagini degli agenti stanno a parte: pesano, e cambiano di rado.
const String agentPicturesRecordKey = 'totum.agentPictures.v1';

final appSettingsStoreProvider = Provider<AppSettingsStore>(
  (ref) => AppSettingsStore(),
);

final class AppSettingsStore {
  AppSettingsStore({SecureRecords? records})
    : _records = records ?? PlatformSecureRecords();

  final SecureRecords _records;

  /// Non lancia mai.
  Future<AppSettings> load() async {
    try {
      final raw = await _records.read(appSettingsRecordKey);
      return raw == null ? const AppSettings() : decodeAppSettings(raw);
    } on Object {
      return AppSettings.guarded;
    }
  }

  Future<void> save(AppSettings settings) =>
      _records.write(appSettingsRecordKey, encodeAppSettings(settings));

  /// Le immagini degli agenti, per nome. Non lancia mai: una che non si legge
  /// si salta, e l'agente riprende il suo simbolo.
  Future<Map<String, Uint8List>> loadPictures() async {
    final pictures = <String, Uint8List>{};
    try {
      final raw = await _records.read(agentPicturesRecordKey);
      if (raw == null) return pictures;
      for (final MapEntry(:key, :value) in (jsonDecode(raw) as Map).entries) {
        try {
          pictures[key as String] = base64Decode(value as String);
        } on Object {
          continue;
        }
      }
    } on Object {
      return pictures;
    }
    return pictures;
  }

  Future<void> savePictures(Map<String, Uint8List> pictures) => pictures.isEmpty
      ? _records.delete(agentPicturesRecordKey)
      : _records.write(
          agentPicturesRecordKey,
          jsonEncode(<String, String>{
            for (final MapEntry(:key, :value) in pictures.entries)
              key: base64Encode(value),
          }),
        );
}

String encodeAppSettings(AppSettings settings) => jsonEncode(<String, Object?>{
  'schemaVersion': 1,
  'theme': settings.theme.name,
  'accent': settings.accent.name,
  'textSize': settings.textSize.name,
  'notices': <String>[for (final kind in settings.notices) kind.name],
  'quietNights': settings.quietNights,
  'permissions': settings.permissions.name,
  'sends': settings.sends.name,
  'lock': settings.lock,
  'dictationLanguage': ?settings.dictationLanguage,
  'dictationService': settings.dictationService,
  'order': settings.order.name,
  'passageExplained': settings.passageExplained,
  'away': settings.away,
  if (settings.agentLooks.isNotEmpty)
    'agentLooks': <String, Object?>{
      for (final MapEntry(key: name, value: look)
          in settings.agentLooks.entries)
        name: <String, Object?>{
          'sign': ?look.sign?.name,
          'tint': look.tint.name,
        },
    },
  if (settings.agentLooksAt.isNotEmpty) 'agentLooksAt': settings.agentLooksAt,
});

AppSettings decodeAppSettings(String raw) {
  final Map<String, Object?> record;
  try {
    record = Map<String, Object?>.from(jsonDecode(raw) as Map);
  } on Object {
    return AppSettings.guarded;
  }
  const first = AppSettings();
  T named<T extends Enum>(String field, List<T> values, T otherwise) =>
      values.asNameMap()[record[field]] ?? otherwise;
  final notices = record['notices'];
  return AppSettings(
    theme: named('theme', AppTheme.values, first.theme),
    accent: named('accent', AccentChoice.values, first.accent),
    textSize: named('textSize', TextSizeChoice.values, first.textSize),
    notices: notices is! List
        ? first.notices
        : <NoticeKind>{
            for (final kind in NoticeKind.values)
              if (notices.contains(kind.name)) kind,
          },
    quietNights: record['quietNights'] == true,
    permissions: named(
      'permissions',
      PermissionConfirmation.values,
      PermissionConfirmation.always,
    ),
    sends: named('sends', SendConfirmation.values, SendConfirmation.all),
    lock: record['lock'] != false,
    dictationLanguage: switch (record['dictationLanguage']) {
      final String language => language,
      _ => null,
    },
    dictationService: record['dictationService'] == true,
    order: named('order', WorkOrder.values, first.order),
    passageExplained: record['passageExplained'] == true,
    away: record['away'] != false,
    agentLooks: _agentLooks(record['agentLooks']),
    agentLooksAt: switch (record['agentLooksAt']) {
      final Map<Object?, Object?> saved => <String, int>{
        for (final MapEntry(:key, :value) in saved.entries)
          if (key is String && value is int && value > 0) key: value,
      },
      _ => first.agentLooksAt,
    },
  );
}

/// Una scelta che non si capisce si salta: l'agente torna com'era all'inizio.
Map<String, AgentLook> _agentLooks(Object? saved) {
  if (saved is! Map) return const <String, AgentLook>{};
  final looks = <String, AgentLook>{};
  for (final MapEntry(:key, :value) in saved.entries) {
    if (key is! String || value is! Map) continue;
    final sign = AgentSign.values.asNameMap()[value['sign']];
    final tint = AgentTint.values.asNameMap()[value['tint']];
    if (tint == null || (sign == null && value['sign'] != null)) continue;
    looks[key] = AgentLook(sign, tint);
  }
  return looks;
}
