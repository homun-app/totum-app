// Le scelte delle impostazioni: restano salvate, e togliere una protezione
// vuole l'impronta.

import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/send_confirmation.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';
import 'package:totum_flutter/storage/secure_records.dart';
import 'package:totum_flutter/theme/totum_theme.dart';

import '../support/fake_secure_records.dart';

/// Una custodia che non risponde.
final class _Broken implements SecureRecords {
  @override
  Future<String?> read(String key) => throw StateError('chiusa');
  @override
  Future<void> write(String key, String value) => throw StateError('chiusa');
  @override
  Future<void> delete(String key) => throw StateError('chiusa');
}

final class _Phone {
  bool? answer = true;
  int asked = 0;

  ProviderContainer open(SecureRecords records) {
    final container = ProviderContainer(
      overrides: [
        appSettingsStoreProvider.overrideWithValue(
          AppSettingsStore(records: records),
        ),
        deviceUnlockProvider.overrideWithValue(
          DeviceUnlock(
            authenticate: ({
              required String localizedReason,
              required bool biometricOnly,
            }) async {
              asked++;
              return answer ??
                  (throw const LocalAuthException(
                    code: LocalAuthExceptionCode.noBiometricsEnrolled,
                  ));
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const chosen = AppSettings(
    theme: AppTheme.light,
    accent: AccentChoice.violet,
    textSize: TextSizeChoice.large,
    notices: <NoticeKind>{NoticeKind.authorization},
    quietNights: true,
    permissions: PermissionConfirmation.always,
    sends: SendConfirmation.all,
    lock: true,
    dictationLanguage: 'en-US',
    order: WorkOrder.waiting,
  );

  test('dopo un riavvio si ritrova tutto', () async {
    final records = FakeSecureRecords();
    final phone = _Phone();
    final first = phone.open(records);
    await first.read(appSettingsProvider.notifier).change((_) => chosen);
    final second = phone.open(records);
    await loadSettingsBeforeFirstFrame(second);
    expect(second.read(appSettingsProvider), chosen);
    expect(second.read(appThemeProvider), AppTheme.light);
    expect(second.read(sendConfirmationProvider), SendConfirmation.all);
  });

  test('la prima volta valgono le scelte predefinite', () async {
    final container = _Phone().open(FakeSecureRecords());
    await loadSettingsBeforeFirstFrame(container);
    final settings = container.read(appSettingsProvider);
    expect(settings, const AppSettings());
    expect(settings.sends, SendConfirmation.start);
    expect(settings.permissions, PermissionConfirmation.risky);
    expect(settings.lock, isFalse);
    expect(settings.notices, NoticeKind.values.toSet());
  });

  test('se il telefono non le sa dire, valgono le protezioni più alte', () async {
    final container = _Phone().open(_Broken());
    await loadSettingsBeforeFirstFrame(container);
    final settings = container.read(appSettingsProvider);
    expect(settings.sends, SendConfirmation.all);
    expect(settings.permissions, PermissionConfirmation.always);
    expect(settings.lock, isTrue);
    expect(settings.theme, AppTheme.system);
  });

  test('la prima chat passata si ricorda, senza toccare le scelte', () async {
    final records = FakeSecureRecords();
    final first = _Phone().open(records);
    await loadSettingsBeforeFirstFrame(first);
    await first
        .read(appSettingsProvider.notifier)
        .change((it) => it.copyWith(theme: AppTheme.dark));
    // All'avvio la custodia non ha risposto: valgono le protezioni più alte.
    final second = _Phone().open(records);
    second.read(appSettingsProvider.notifier).adopt(AppSettings.guarded);
    await second.read(appSettingsProvider.notifier).explainPassage();
    final third = _Phone().open(records);
    await loadSettingsBeforeFirstFrame(third);
    expect(
      third.read(appSettingsProvider),
      const AppSettings(theme: AppTheme.dark, passageExplained: true),
    );
  });

  test('un campo rovinato non porta via gli altri, e protegge', () {
    final record = jsonDecode(encodeAppSettings(chosen)) as Map<String, Object?>;
    final read = decodeAppSettings(
      jsonEncode(<String, Object?>{
        ...record,
        'accent': 'ultravioletto',
        'sends': 7,
        'lock': 'forse',
        'nuovo': true,
      }),
    );
    expect(read.accent, AccentChoice.lime);
    expect(read.sends, SendConfirmation.all);
    expect(read.lock, isTrue);
    expect(read.textSize, TextSizeChoice.large);
    expect(decodeAppSettings('{non è').sends, SendConfirmation.all);
  });

  group('l\'impronta', () {
    Future<(SettingChange, AppSettings, int)> change(
      AppSettings from,
      AppSettings Function(AppSettings) edit, {
      bool? answer = true,
    }) async {
      final phone = _Phone();
      final container = phone.open(FakeSecureRecords());
      final notifier = container.read(appSettingsProvider.notifier)
        ..adopt(from);
      phone.answer = answer;
      final outcome = await notifier.change(edit);
      return (outcome, container.read(appSettingsProvider), phone.asked);
    }

    test('non serve per colori e notifiche, né per proteggere di più', () async {
      final (outcome, now, asked) = await change(
        const AppSettings(),
        (s) => s.copyWith(
          accent: AccentChoice.pink,
          sends: SendConfirmation.all,
          permissions: PermissionConfirmation.always,
        ),
      );
      expect(outcome, SettingChange.saved);
      expect(now.sends, SendConfirmation.all);
      expect(asked, 0);
    });

    final weaker = <String, AppSettings Function(AppSettings)>{
      'rispondere e affidare': (s) => s.copyWith(sends: SendConfirmation.start),
      'i permessi': (s) =>
          s.copyWith(permissions: PermissionConfirmation.risky),
      'il blocco': (s) => s.copyWith(lock: false),
    };
    for (final MapEntry(:key, value: edit) in weaker.entries) {
      test('serve per allentare $key', () async {
        final (yes, now, asked) = await change(chosen, edit);
        expect((yes, now, asked), (SettingChange.saved, edit(chosen), 1));
        final (no, still, _) = await change(chosen, edit, answer: false);
        expect((no, still), (SettingChange.refused, chosen));
        final (none, same, _) = await change(chosen, edit, answer: null);
        expect((none, same), (SettingChange.unavailable, chosen));
      });
    }

    test('serve per accendere il blocco: chi non può aprire non si chiude '
        'fuori', () async {
      final (outcome, now, asked) = await change(
        const AppSettings(),
        (s) => s.copyWith(lock: true),
        answer: null,
      );
      expect((outcome, now.lock, asked), (SettingChange.unavailable, false, 1));
    });
  });
}
