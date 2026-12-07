import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/enums.dart';
import 'core/fx.dart';
import 'data/app_database.dart';
import 'data/backup.dart';
import 'data/demo_data.dart';
import 'data/repository.dart';
import 'services/notifications.dart';
import 'services/settings.dart';
import 'services/sync_client.dart';
import 'theme/skins.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError('SharedPreferences 未注入');
});

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final repositoryProvider = Provider<StewardRepository>((ref) {
  return StewardRepository(ref.watch(databaseProvider));
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final snapshotProvider = StreamProvider<InventorySnapshot>((ref) {
  return ref.watch(repositoryProvider).watchSnapshot();
});

class SettingsNotifier extends Notifier<AppSettings> {
  SettingsStore get _store => SettingsStore(ref.read(sharedPreferencesProvider));

  @override
  AppSettings build() => _store.load();

  Future<void> setTheme(ThemeMode mode) async {
    final next = state.copyWith(themeMode: mode);
    await _store.save(next);
    state = next;
  }

  Future<void> setSkin(AppSkin skin) async {
    if (state.skin == skin) return;
    final next = state.copyWith(skin: skin);
    state = next;
    await _store.save(next);
  }

  Future<void> setNotifications(bool enabled) async {
    final next = state.copyWith(notificationsEnabled: enabled);
    await _store.save(next);
    state = next;
    await _refreshNotifications();
  }

  Future<void> setReminderDays(List<int> days) async {
    final next = state.copyWith(reminderDays: days..sort((a, b) => b.compareTo(a)));
    await _store.save(next);
    state = next;
    await _refreshNotifications();
  }

  Future<void> enablePin(String pin) async {
    state = await _store.setPin(state, pin);
  }

  Future<void> disablePin() async {
    state = await _store.clearPin(state);
  }

  bool verifyPin(String pin) => _store.verify(state, pin);

  Future<void> setDemoEnabled(bool enabled) async {
    final repo = ref.read(repositoryProvider);
    if (enabled) {
      await repo.deleteDemoRows();
      await loadDemoData(repo);
    } else {
      await repo.deleteDemoRows();
    }
    final next = state.copyWith(demoEnabled: enabled);
    await _store.save(next);
    state = next;
  }

  Future<int> importBackupJson(String raw, {required bool replace}) async {
    final doc = decodeBackup(raw);
    final repo = ref.read(repositoryProvider);
    final count = await importBackup(repo, doc, replace: replace);
    await _refreshNotifications();
    return count;
  }

  Future<void> _refreshNotifications() async {
    final snap = await ref.read(repositoryProvider).fetchSnapshot();
    await ref
        .read(notificationServiceProvider)
        .sync(collectUpcoming(snap, windowDays: 60), state);
  }

  Future<AppSettings> _withDeviceId() async {
    final next = await _store.ensureDeviceId(state);
    if (next.deviceId != state.deviceId) state = next;
    return next;
  }

  Future<void> setSyncConfig({
    String? baseUrl,
    String? token,
    bool? enabled,
  }) async {
    var next = state.copyWith(
      syncBaseUrl: baseUrl,
      syncToken: token,
      syncEnabled: enabled,
    );
    next = (await _store.ensureDeviceId(next));
    await _store.save(next);
    state = next;
  }

  Future<void> setDisplayCurrency(MoneyCurrency currency) async {
    final next = state.copyWith(displayCurrency: currency);
    await _store.save(next);
    state = next;
  }

  Future<void> setFxRates({
    double? cnyPerUsd,
    double? cnyPerCad,
    double? cnyPerJpy,
  }) async {
    final next = state.copyWith(
      fxCnyPerUsd: cnyPerUsd,
      fxCnyPerCad: cnyPerCad,
      fxCnyPerJpy: cnyPerJpy,
      fxUserEdited: true,
    );
    await _store.save(next);
    state = next;
  }

  Future<void> resetFxRates() async {
    final next = state.copyWith(
      fxCnyPerUsd: FxTable.officialCnyPerUnit[MoneyCurrency.usd],
      fxCnyPerCad: FxTable.officialCnyPerUnit[MoneyCurrency.cad],
      fxCnyPerJpy: FxTable.officialCnyPerUnit[MoneyCurrency.jpy],
      fxUserEdited: false,
    );
    await _store.save(next);
    state = next;
  }

  Future<void> markSynced() async {
    final next = state.copyWith(lastSyncAt: DateTime.now().toUtc());
    await _store.save(next);
    state = next;
  }

  bool _syncing = false;

  Future<SyncTestResult> testSyncConnection() async {
    final client = SyncClient();
    try {
      return await client.testConnection(
        baseUrl: state.syncBaseUrl,
        token: state.syncToken,
      );
    } finally {
      client.close();
    }
  }

  Future<SyncRunResult> runSync() async {
    if (_syncing) {
      return const SyncRunResult(ok: false, message: '正在同步，请稍候。');
    }
    _syncing = true;
    ref.read(syncUiProvider.notifier).setSyncing();
    final client = SyncClient();
    try {
      final settings = await _withDeviceId();
      final result = await client.syncAll(
        baseUrl: settings.syncBaseUrl,
        token: settings.syncToken,
        deviceId: settings.deviceId,
        repo: ref.read(repositoryProvider),
      );
      if (result.ok) {
        await markSynced();
        ref.read(syncUiProvider.notifier).clear();
      } else {
        ref.read(syncUiProvider.notifier).setError(
          result.message.isNotEmpty ? result.message : '同步出了问题，本地数据仍可读写。',
        );
      }
      return result;
    } catch (e) {
      ref.read(syncUiProvider.notifier).setError('同步出了问题，本地数据仍可读写。');
      return const SyncRunResult(ok: false, message: '同步出了问题，本地数据仍可读写。');
    } finally {
      _syncing = false;
      client.close();
    }
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Locked until the correct PIN is entered (only when PIN is enabled).
class LockNotifier extends Notifier<bool> {
  @override
  bool build() {
    final settings = ref.watch(settingsProvider);
    return settings.hasPin;
  }

  void lock() {
    if (ref.read(settingsProvider).hasPin) {
      state = true;
    }
  }

  bool unlock(String pin) {
    final ok = ref.read(settingsProvider.notifier).verifyPin(pin);
    if (ok) state = false;
    return ok;
  }
}

final lockProvider = NotifierProvider<LockNotifier, bool>(LockNotifier.new);


class SyncUiState {
  const SyncUiState({this.syncing = false, this.error});

  final bool syncing;
  final String? error;

  SyncUiState copyWith({bool? syncing, String? error, bool clearError = false}) {
    return SyncUiState(
      syncing: syncing ?? this.syncing,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class SyncUiNotifier extends Notifier<SyncUiState> {
  @override
  SyncUiState build() => const SyncUiState();

  void setSyncing() => state = const SyncUiState(syncing: true);

  void setError(String message) => state = SyncUiState(error: message);

  void clear() => state = const SyncUiState();

  void dismiss() => state = state.copyWith(clearError: true, syncing: false);
}

final syncUiProvider = NotifierProvider<SyncUiNotifier, SyncUiState>(SyncUiNotifier.new);
