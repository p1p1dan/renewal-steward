import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewal_steward/app.dart';
import 'package:renewal_steward/core/mailboxes.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:renewal_steward/providers.dart';
import 'package:renewal_steward/services/notifications.dart';
import 'package:renewal_steward/theme/app_theme.dart';
import 'package:renewal_steward/ui/router.dart';
import 'package:renewal_steward/ui/teams/joined_seat_list_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('成员默认按组收起，展开后才能看到成员', (tester) async {
    await pumpJoined(tester);

    expect(find.text('我的子号'), findsOneWidget);
    expect(find.text('Nami'), findsOneWidget);
    expect(find.text('伙伴工作室'), findsOneWidget);
    expect(find.text('Kaze'), findsOneWidget);
    expect(find.text('未绑定'), findsOneWidget);
    expect(find.text('管理员 admin@nami.test'), findsOneWidget);
    expect(find.text('管理员不在本应用'), findsOneWidget);
    expect(find.text('尚未绑定团队'), findsOneWidget);
    expect(find.text('2 名成员'), findsNWidgets(3));
    expect(find.text('1 名成员'), findsOneWidget);
    expect(find.text('母号'), findsNothing);
    expect(find.text('aya@nami.test'), findsNothing);
    expect(find.text('loose@nami.test'), findsNothing);
    expect(find.byType(MemberGroupDrawer), findsNWidgets(4));

    await tester.tap(find.text('Nami'));
    await tester.pumpAndSettle();
    expect(find.text('aya@nami.test'), findsOneWidget);
    expect(find.text('ken@nami.test'), findsOneWidget);
    expect(find.text('mio@kaze.test'), findsNothing);

    final aya = tester.getTopLeft(find.text('aya@nami.test'));
    final ken = tester.getTopLeft(find.text('ken@nami.test'));
    expect(ken.dy, greaterThan(aya.dy + 20));

    await tester.tap(find.text('未绑定'));
    await tester.pumpAndSettle();
    expect(find.text('aya@nami.test'), findsOneWidget);
    expect(find.text('loose@nami.test'), findsOneWidget);
    expect(find.text('stray@nami.test'), findsOneWidget);

    await tester.tap(find.text('Nami'));
    await tester.pumpAndSettle();
    expect(find.text('aya@nami.test'), findsNothing);
    expect(find.text('loose@nami.test'), findsOneWidget);
  });

  testWidgets('宽屏展开后，同一组的成员并排', (tester) async {
    await pumpJoined(tester, size: const Size(1280, 900));

    await tester.tap(find.text('Nami'));
    await tester.pumpAndSettle();

    final aya = tester.getTopLeft(find.text('aya@nami.test'));
    final ken = tester.getTopLeft(find.text('ken@nami.test'));
    expect(ken.dy, closeTo(aya.dy, 1));
    expect(ken.dx, greaterThan(aya.dx));
    expect(find.text('未绑定'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('窄屏展开分组不会溢出', (tester) async {
    await pumpJoined(tester, size: const Size(320, 800));
    await tester.tap(find.text('伙伴工作室'));
    await tester.pumpAndSettle();
    expect(find.text('out-a@partner.test'), findsOneWidget);
    expect(find.text('邀请 2026-03-04'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('从成员进入所属团队', (tester) async {
    await pumpJoined(tester);
    await tester.tap(find.text('Nami'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('aya@nami.test'));
    await tester.pumpAndSettle();

    expect(find.text('所属团队'), findsOneWidget);
    expect(find.text('来源'), findsOneWidget);
    expect(find.text('母号'), findsNothing);

    await tester.tap(find.widgetWithText(InkWell, '来源'));
    await tester.pumpAndSettle();
    expect(find.text('团队成员'), findsOneWidget);
    expect(find.text('管理员'), findsWidgets);
    expect(find.text('aya@nami.test'), findsWidgets);
  });

  testWidgets('手动绑定后，成员出现在对应团队分组', (tester) async {
    await pumpJoined(tester);
    await tester.ensureVisible(find.text('未绑定'));
    await tester.tap(find.text('未绑定'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('loose@nami.test'));
    await tester.pumpAndSettle();

    final dropdown = find.byType(DropdownButtonFormField<int?>);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaze').hitTestable().last);
    await tester.pumpAndSettle();

    expect(find.text('已保存'), findsOneWidget);
    GoRouter.of(tester.element(find.text('所属团队'))).pop();
    await tester.pumpAndSettle();

    if (find.text('stray@nami.test').evaluate().isEmpty) {
      await tester.ensureVisible(find.text('未绑定'));
      await tester.tap(find.text('未绑定'));
      await tester.pumpAndSettle();
    }
    expect(find.text('stray@nami.test'), findsOneWidget);
    expect(find.text('loose@nami.test'), findsNothing);

    await tester.ensureVisible(find.text('Kaze'));
    await tester.tap(find.text('Kaze'));
    await tester.pumpAndSettle();
    expect(find.text('loose@nami.test'), findsOneWidget);
    expect(find.text('mio@kaze.test'), findsOneWidget);
    expect(find.text('2 名成员'), findsWidgets);
  });

  testWidgets('五套皮肤都能展开分组', (tester) async {
    await pumpJoined(tester, size: const Size(390, 844));
    final container = ProviderScope.containerOf(
      tester.element(find.text('我的子号')),
    );

    for (final skin in AppSkin.values) {
      await container.read(settingsProvider.notifier).setSkin(skin);
      await tester.pumpAndSettle();
      expect(AppStyle.of(tester.element(find.text('我的子号'))).skin, skin);
      expect(find.text('未绑定'), findsOneWidget);
      expect(find.text('aya@nami.test'), findsNothing);

      await tester.tap(find.text('Nami'));
      await tester.pumpAndSettle();
      expect(find.text('aya@nami.test'), findsOneWidget);
      expect(find.text('ken@nami.test'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Nami'));
      await tester.pumpAndSettle();
      expect(find.text('aya@nami.test'), findsNothing);
    }
  });
}

Future<void> pumpJoined(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  SharedPreferences.setMockInitialValues({'theme_mode': 'light'});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  final repo = StewardRepository(db);
  await _seed(repo);

  tester.view.physicalSize = size;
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
      child: RenewalStewardApp(
        router: createRouter(initialLocation: '/joined'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _seed(StewardRepository repo) async {
  await repo.addClaudeTeam(
    account: 'admin@nami.test',
    workspaceName: 'Nami',
    seatCount: 2,
    seatEmails: const ['aya@nami.test', 'ken@nami.test'],
    expiryDate: '2026-12-20',
    notes: '待确认 stray@nami.test',
  );
  await repo.addClaudeTeam(
    account: 'admin@kaze.test',
    workspaceName: 'Kaze',
    seatEmails: const ['mio@kaze.test'],
    expiryDate: '2027-03-01',
  );
  await repo.addClaudeTeam(
    account: 'out-a@partner.test',
    workspaceName: '伙伴工作室',
    isJoinedSeat: true,
    expiryDate: '2026-12-28',
    invitedAt: '2026-03-04',
  );
  await repo.addClaudeTeam(
    account: 'out-b@partner.test',
    workspaceName: '伙伴工作室',
    isJoinedSeat: true,
  );
  await repo.addDomain(
    name: 'nami.test',
    mailboxEmails: const [
      DomainMailboxEntry(email: 'loose@nami.test', notes: '团队成员'),
    ],
  );
}
