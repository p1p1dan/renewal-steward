import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewal_steward/app.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/providers.dart';
import 'package:renewal_steward/services/notifications.dart';
import 'package:renewal_steward/ui/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('empty dashboard shows attention summary and inventory entry', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWith((ref) => db),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: const RenewalStewardApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('总览'), findsWidgets);
    expect(find.text('需要留意'), findsOneWidget);
    expect(find.text('最近没有即将到期的项目。'), findsWidgets);
    expect(find.text('帐盘入口'), findsOneWidget);
    expect(find.text('帐盘'), findsWidgets);
    expect(find.text('流水'), findsWidgets);
    expect(find.text('我的'), findsWidgets);
    expect(find.text('添加'), findsWidgets);
  });

  testWidgets('wide dashboard uses sidebar and summary cards', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWith((ref) => db),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: const RenewalStewardApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('续费管家'), findsWidgets);
    expect(find.text('需要留意'), findsOneWidget);
    expect(find.text('帐盘入口'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(Card), findsWidgets);
  });

  testWidgets('wide secondary page keeps persistent sidebar', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWith((ref) => db),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: RenewalStewardApp(
          router: createRouter(initialLocation: '/teams'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('我管理的团队'), findsOneWidget);
    expect(find.text('续费管家'), findsOneWidget);
    expect(find.text('总览'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('mobile secondary page keeps bottom navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWith((ref) => db),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: RenewalStewardApp(
          router: createRouter(initialLocation: '/teams'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('我管理的团队'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.text('总览'));
    await tester.pumpAndSettle();
    expect(find.text('帐盘入口'), findsOneWidget);
  });
}
