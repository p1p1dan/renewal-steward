import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewal_steward/app.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/demo_data.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:renewal_steward/providers.dart';
import 'package:renewal_steward/services/notifications.dart';
import 'package:renewal_steward/services/settings.dart';
import 'package:renewal_steward/theme/app_theme.dart';
import 'package:renewal_steward/ui/router.dart';
import 'package:renewal_steward/ui/settings/skin_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all skins build complete light and dark component themes', () {
    for (final skin in AppSkin.values) {
      for (final brightness in Brightness.values) {
        final theme = buildTheme(brightness, skin: skin);
        expect(theme.extension<AppColors>(), isNotNull);
        expect(theme.extension<AppStyle>()?.skin, skin);
        expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
        expect(theme.dialogTheme.shape, isA<RoundedRectangleBorder>());
        expect(theme.inputDecorationTheme.enabledBorder, isA<OutlineInputBorder>());
        if (skin.fixedDark) expect(theme.brightness, Brightness.dark);
      }
    }
  });

  test('settings store persists skin and falls back safely', () async {
    SharedPreferences.setMockInitialValues({'app_skin': 'unknown'});
    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore(prefs);
    expect(store.load().skin, AppSkin.editorial);

    await store.save(AppSettings.defaults.copyWith(skin: AppSkin.sticker));
    expect(store.load().skin, AppSkin.sticker);
    expect(prefs.getString('app_skin'), 'sticker');
  });

  testWidgets('skin selector updates theme immediately and persists choice', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWith((ref) => db),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: RenewalStewardApp(router: createRouter(initialLocation: '/me')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('界面皮肤'), findsOneWidget);
    expect(find.byType(SkinSection), findsOneWidget);

    final sticker = find.text('奶油贴纸');
    await tester.ensureVisible(sticker);
    await tester.tap(sticker);
    await tester.pumpAndSettle();
    expect(prefs.getString('app_skin'), 'sticker');
    expect(AppStyle.of(tester.element(sticker)).skin, AppSkin.sticker);

    final console = find.text('暗夜指挥');
    await tester.ensureVisible(console);
    await tester.tap(console);
    await tester.pumpAndSettle();
    expect(prefs.getString('app_skin'), 'console');
    expect(Theme.of(tester.element(console)).brightness, Brightness.dark);
  });
}
