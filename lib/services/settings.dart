import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../core/enums.dart';
import '../core/fx.dart';
import '../core/pin.dart';
import '../theme/skins.dart';

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.pinEnabled,
    required this.pinSalt,
    required this.pinHash,
    required this.demoEnabled,
    required this.notificationsEnabled,
    required this.reminderDays,
    this.skin = AppSkin.editorial,
    this.syncBaseUrl = '',
    this.syncToken = '',
    this.syncEnabled = false,
    this.deviceId = '',
    this.lastSyncAt,
    this.displayCurrency = MoneyCurrency.cny,
    this.fxCnyPerUsd = 6.7069,
    this.fxCnyPerCad = 4.6788,
    this.fxCnyPerJpy = 0.041921,
    this.fxUserEdited = false,
  });

  final ThemeMode themeMode;
  final AppSkin skin;
  final bool pinEnabled;
  final String? pinSalt;
  final String? pinHash;
  final bool demoEnabled;
  final bool notificationsEnabled;
  final List<int> reminderDays;
  final String syncBaseUrl;
  final String syncToken;
  final bool syncEnabled;
  final String deviceId;
  final DateTime? lastSyncAt;

  /// Currency used to present totals on the home and ledger screens.
  final MoneyCurrency displayCurrency;

  /// CNY per 1 USD / CAD / JPY. Defaults are the 2026-12-01 CFETS mid rates.
  final double fxCnyPerUsd;
  final double fxCnyPerCad;
  final double fxCnyPerJpy;
  final bool fxUserEdited;

  FxTable get fxTable => FxTable(
    cnyPerUnit: {
      MoneyCurrency.cny: 1,
      MoneyCurrency.usd: fxCnyPerUsd,
      MoneyCurrency.cad: fxCnyPerCad,
      MoneyCurrency.jpy: fxCnyPerJpy,
    },
    source: fxUserEdited ? '自定义汇率' : FxTable.officialSource,
    sourceDate: fxUserEdited ? '' : FxTable.officialSourceDate,
    userEdited: fxUserEdited,
  );

  bool get hasPin =>
      pinEnabled && pinSalt != null && pinSalt!.isNotEmpty && pinHash != null;

  bool get hasSyncConfig =>
      syncBaseUrl.trim().isNotEmpty && syncToken.trim().isNotEmpty;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? pinEnabled,
    String? pinSalt,
    String? pinHash,
    bool clearPin = false,
    bool? demoEnabled,
    bool? notificationsEnabled,
    List<int>? reminderDays,
    AppSkin? skin,
    String? syncBaseUrl,
    String? syncToken,
    bool? syncEnabled,
    String? deviceId,
    DateTime? lastSyncAt,
    bool clearLastSync = false,
    MoneyCurrency? displayCurrency,
    double? fxCnyPerUsd,
    double? fxCnyPerCad,
    double? fxCnyPerJpy,
    bool? fxUserEdited,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      pinSalt: clearPin ? null : (pinSalt ?? this.pinSalt),
      pinHash: clearPin ? null : (pinHash ?? this.pinHash),
      demoEnabled: demoEnabled ?? this.demoEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderDays: reminderDays ?? this.reminderDays,
      skin: skin ?? this.skin,
      syncBaseUrl: syncBaseUrl ?? this.syncBaseUrl,
      syncToken: syncToken ?? this.syncToken,
      syncEnabled: syncEnabled ?? this.syncEnabled,
      deviceId: deviceId ?? this.deviceId,
      lastSyncAt: clearLastSync ? null : (lastSyncAt ?? this.lastSyncAt),
      displayCurrency: displayCurrency ?? this.displayCurrency,
      fxCnyPerUsd: fxCnyPerUsd ?? this.fxCnyPerUsd,
      fxCnyPerCad: fxCnyPerCad ?? this.fxCnyPerCad,
      fxCnyPerJpy: fxCnyPerJpy ?? this.fxCnyPerJpy,
      fxUserEdited: fxUserEdited ?? this.fxUserEdited,
    );
  }

  static const defaults = AppSettings(
    themeMode: ThemeMode.system,
    pinEnabled: false,
    pinSalt: null,
    pinHash: null,
    demoEnabled: false,
    notificationsEnabled: true,
    reminderDays: [7, 3, 0],
  );
}

class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _theme = 'theme_mode';
  static const _skin = 'app_skin';
  static const _pinOn = 'pin_enabled';
  static const _pinSalt = 'pin_salt';
  static const _pinHash = 'pin_hash';
  static const _demo = 'demo_enabled';
  static const _notif = 'notifications_enabled';
  static const _remind = 'reminder_days';
  static const _syncUrl = 'sync_base_url';
  static const _syncToken = 'sync_token';
  static const _syncOn = 'sync_enabled';
  static const _deviceId = 'sync_device_id';
  static const _lastSync = 'sync_last_at';
  static const _displayCcy = 'display_currency';
  static const _fxUsd = 'fx_cny_per_usd';
  static const _fxCad = 'fx_cny_per_cad';
  static const _fxJpy = 'fx_cny_per_jpy';
  static const _fxEdited = 'fx_user_edited';

  AppSettings load() {
    final themeRaw = _prefs.getString(_theme);
    final theme = switch (themeRaw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final remindRaw = _prefs.getString(_remind);
    var days = AppSettings.defaults.reminderDays;
    if (remindRaw != null && remindRaw.isNotEmpty) {
      days = remindRaw
          .split(',')
          .map(int.tryParse)
          .whereType<int>()
          .toList();
      if (days.isEmpty) days = AppSettings.defaults.reminderDays;
    }
    return AppSettings(
      themeMode: theme,
      skin: appSkinFromName(_prefs.getString(_skin)),
      pinEnabled: _prefs.getBool(_pinOn) ?? false,
      pinSalt: _prefs.getString(_pinSalt),
      pinHash: _prefs.getString(_pinHash),
      demoEnabled: _prefs.getBool(_demo) ?? false,
      notificationsEnabled: _prefs.getBool(_notif) ?? true,
      reminderDays: days,
      syncBaseUrl: _prefs.getString(_syncUrl) ?? '',
      syncToken: _prefs.getString(_syncToken) ?? '',
      syncEnabled: _prefs.getBool(_syncOn) ?? false,
      deviceId: _prefs.getString(_deviceId) ?? '',
      lastSyncAt: _parseTime(_prefs.getString(_lastSync)),
      displayCurrency: MoneyCurrency.fromCode(_prefs.getString(_displayCcy) ?? 'CNY'),
      fxCnyPerUsd: _prefs.getDouble(_fxUsd) ?? FxTable.officialCnyPerUnit[MoneyCurrency.usd]!,
      fxCnyPerCad: _prefs.getDouble(_fxCad) ?? FxTable.officialCnyPerUnit[MoneyCurrency.cad]!,
      fxCnyPerJpy: _prefs.getDouble(_fxJpy) ?? FxTable.officialCnyPerUnit[MoneyCurrency.jpy]!,
      fxUserEdited: _prefs.getBool(_fxEdited) ?? false,
    );
  }

  Future<void> save(AppSettings s) async {
    await _prefs.setString(
      _theme,
      switch (s.themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
    );
    await _prefs.setString(_skin, s.skin.name);
    await _prefs.setBool(_pinOn, s.pinEnabled);
    if (s.pinSalt == null) {
      await _prefs.remove(_pinSalt);
    } else {
      await _prefs.setString(_pinSalt, s.pinSalt!);
    }
    if (s.pinHash == null) {
      await _prefs.remove(_pinHash);
    } else {
      await _prefs.setString(_pinHash, s.pinHash!);
    }
    await _prefs.setBool(_demo, s.demoEnabled);
    await _prefs.setBool(_notif, s.notificationsEnabled);
    await _prefs.setString(_remind, s.reminderDays.join(','));
    await _prefs.setString(_syncUrl, s.syncBaseUrl);
    await _prefs.setString(_syncToken, s.syncToken);
    await _prefs.setBool(_syncOn, s.syncEnabled);
    await _prefs.setString(_deviceId, s.deviceId);
    if (s.lastSyncAt == null) {
      await _prefs.remove(_lastSync);
    } else {
      await _prefs.setString(_lastSync, s.lastSyncAt!.toUtc().toIso8601String());
    }
    await _prefs.setString(_displayCcy, s.displayCurrency.code);
    await _prefs.setDouble(_fxUsd, s.fxCnyPerUsd);
    await _prefs.setDouble(_fxCad, s.fxCnyPerCad);
    await _prefs.setDouble(_fxJpy, s.fxCnyPerJpy);
    await _prefs.setBool(_fxEdited, s.fxUserEdited);
  }

  Future<AppSettings> setPin(AppSettings current, String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError('PIN 需为 $kPinMinLength–$kPinMaxLength 位数字');
    }
    final salt = randomSalt();
    final next = current.copyWith(
      pinEnabled: true,
      pinSalt: salt,
      pinHash: hashPin(pin, salt),
    );
    await save(next);
    return next;
  }

  Future<AppSettings> clearPin(AppSettings current) async {
    final next = current.copyWith(pinEnabled: false, clearPin: true);
    await save(next);
    return next;
  }

  Future<AppSettings> ensureDeviceId(AppSettings current) async {
    if (current.deviceId.isNotEmpty) return current;
    final next = current.copyWith(deviceId: const Uuid().v4());
    await save(next);
    return next;
  }

  static DateTime? _parseTime(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  bool verify(AppSettings current, String pin) {
    if (!current.hasPin) return false;
    return verifyPin(pin: pin, salt: current.pinSalt!, hash: current.pinHash!);
  }
}
