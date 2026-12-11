import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewal_steward/app.dart';
import 'package:renewal_steward/core/mailboxes.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:renewal_steward/providers.dart';
import 'package:renewal_steward/services/notifications.dart';
import 'package:renewal_steward/theme/skins.dart';
import 'package:renewal_steward/ui/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _outDir = '/opt/cursor/artifacts';

Future<void> _loadFonts() async {
  Future<void> family(String name, List<String> assets) async {
    final loader = FontLoader(name);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await family('Noto Sans SC', [
    'assets/fonts/NotoSansSC-Regular.ttf',
    'assets/fonts/NotoSansSC-Bold.ttf',
  ]);
  await family('Noto Serif SC', ['assets/fonts/NotoSerifSC-SemiBold.ttf']);
  await family('Nunito', [
    'assets/fonts/Nunito-Regular.ttf',
    'assets/fonts/Nunito-SemiBold.ttf',
    'assets/fonts/Nunito-Bold.ttf',
    'assets/fonts/Nunito-Black.ttf',
  ]);
  await family('Inter', [
    'assets/fonts/Inter-Regular.ttf',
    'assets/fonts/Inter-Medium.ttf',
    'assets/fonts/Inter-SemiBold.ttf',
    'assets/fonts/Inter-Bold.ttf',
  ]);
  // Swiss asks for Arial, which is not bundled. Map it to Noto Sans SC here
  // so the screenshot still shows Latin and Chinese.
  await family('Arial', [
    'assets/fonts/NotoSansSC-Regular.ttf',
    'assets/fonts/NotoSansSC-Bold.ttf',
  ]);

  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = root == null
      ? null
      : File(
          '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        );
  if (icons != null && icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('timed out waiting for $finder');
}

Future<void> _capture(WidgetTester tester, String name) async {
  await tester.pump();
  final boundary = tester.renderObject(
    find.byType(RepaintBoundary).first,
  ) as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File('$_outDir/$name.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _seed(StewardRepository repo) async {
  await repo.addClaudeTeam(
    account: 'team@nami-studio.net',
    workspaceName: 'Nami',
    seatCount: 5,
    seatEmails: const ['aya@nami-studio.net', 'ken@nami-studio.net'],
    expiryDate: '2026-12-18',
    notes: '待确认 stray@nami-studio.net',
  );
  await repo.setMemberInvitedAt(
    email: 'aya@nami-studio.net',
    invitedAt: '2026-04-02',
  );
  await repo.addClaudeTeam(
    account: 'hello@kaze-lab.jp',
    workspaceName: 'Kaze Lab',
    seatEmails: const ['mio@kaze-lab.jp'],
    expiryDate: '2027-04-02',
  );
  await repo.addClaudeTeam(
    account: 'lin@partner.studio',
    workspaceName: '伙伴工作室',
    isJoinedSeat: true,
    expiryDate: '2026-12-25',
    invitedAt: '2026-03-04',
    fee: 20,
  );
  await repo.addClaudeTeam(
    account: 'ren@partner.studio',
    workspaceName: '伙伴工作室',
    isJoinedSeat: true,
    invitedAt: '2026-06-18',
  );
  await repo.addDomain(
    name: 'nami-studio.net',
    mailboxEmails: const [
      DomainMailboxEntry(email: 'new@nami-studio.net', notes: '团队成员'),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
    await _loadFonts();
    Directory(_outDir).createSync(recursive: true);
  });

  Future<void> pump(
    WidgetTester tester, {
    required Size logical,
    required double dpr,
  }) async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'light'});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final repo = StewardRepository(db);
    await _seed(repo);
    tester.view.physicalSize = Size(logical.width * dpr, logical.height * dpr);
    tester.view.devicePixelRatio = dpr;
    addTearDown(() async {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      await db.close();
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWith((ref) => db),
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: RepaintBoundary(
          child: RenewalStewardApp(
            router: createRouter(initialLocation: '/joined'),
          ),
        ),
      ),
    );
    await _until(tester, find.text('Nami'));
  }

  testWidgets('phone groups', (tester) async {
    await pump(tester, logical: const Size(390, 844), dpr: 1);
    await _capture(tester, 'joined-phone-collapsed');

    await tester.tap(find.text('Nami'));
    await _until(tester, find.text('aya@nami-studio.net'));
    await _capture(tester, 'joined-phone-expanded');

    await tester.tap(find.text('Nami'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.ensureVisible(find.text('未绑定'));
    await tester.tap(find.text('未绑定'));
    await _until(tester, find.text('new@nami-studio.net'));
    await tester.ensureVisible(find.text('new@nami-studio.net'));
    await _capture(tester, 'joined-phone-unbound');

    final container = ProviderScope.containerOf(
      tester.element(find.text('我的子号')),
    );
    await tester.tap(find.text('未绑定'));
    await tester.pump(const Duration(milliseconds: 50));
    for (final skin in [
      AppSkin.console,
      AppSkin.swiss,
      AppSkin.glass,
      AppSkin.sticker,
    ]) {
      await container.read(settingsProvider.notifier).setSkin(skin);
      // Theme changes animate for 200ms. Capture after that settles.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(AppStyle.of(tester.element(find.text('我的子号'))).skin, skin);
      await _capture(tester, 'joined-skin-${skin.name}');
    }
  });

  testWidgets('desktop groups', (tester) async {
    await pump(tester, logical: const Size(1280, 860), dpr: 1.5);
    await tester.tap(find.text('Nami'));
    await _until(tester, find.text('aya@nami-studio.net'));
    await _capture(tester, 'joined-desktop-expanded');
  });
}
