import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewal_steward/app.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/demo_data.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:renewal_steward/providers.dart';
import 'package:renewal_steward/services/notifications.dart';
import 'package:renewal_steward/ui/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _outDir = '/tmp/renewal-shots';

Future<void> _loadFonts() async {
  final sc = File('/workspace/renewal-steward/tool/NotoSansSC-Regular.otf');
  if (sc.existsSync()) {
    final loader = FontLoader('Noto Sans SC')
      ..addFont(Future.value(ByteData.sublistView(sc.readAsBytesSync())));
    await loader.load();
  }
  final icons = File(
    '/home/box/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
  final finder = find.byType(RepaintBoundary).first;
  final boundary = tester.renderObject(finder) as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  File('$_outDir/$name.png')
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
    await _loadFonts();
    Directory(_outDir).createSync(recursive: true);
  });

  Future<void> pumpAt(
    WidgetTester tester, {
    required String location,
    bool dark = false,
  }) async {
    SharedPreferences.setMockInitialValues({
      if (dark) 'theme_mode': 'dark',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await loadDemoData(StewardRepository(db), now: DateTime(2026, 11, 29));
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2;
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
          child: RenewalStewardApp(router: createRouter(initialLocation: location)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
  }

  testWidgets('dashboard', (tester) async {
    await pumpAt(tester, location: '/dashboard');
    await _capture(tester, '01-dashboard');
  });

  testWidgets('dashboard dark', (tester) async {
    await pumpAt(tester, location: '/dashboard', dark: true);
    await _capture(tester, '11-dashboard-dark');
  });

  testWidgets('assets', (tester) async {
    await pumpAt(tester, location: '/assets');
    await _capture(tester, '02-assets');
  });

  testWidgets('teams', (tester) async {
    await pumpAt(tester, location: '/teams');
    await _capture(tester, '03-teams');
  });

  testWidgets('team detail', (tester) async {
    await pumpAt(tester, location: '/teams/1');
    await _capture(tester, '04-team-detail');
  });

  testWidgets('server detail', (tester) async {
    await pumpAt(tester, location: '/servers/1');
    await _capture(tester, '05-server-detail');
  });

  testWidgets('ledger', (tester) async {
    await pumpAt(tester, location: '/ledger');
    await _capture(tester, '06-ledger');
  });

  testWidgets('wizard', (tester) async {
    await pumpAt(tester, location: '/wizard');
    await _capture(tester, '07-wizard');
  });

  testWidgets('settings', (tester) async {
    await pumpAt(tester, location: '/me');
    await _capture(tester, '08-settings');
  });

  testWidgets('domains', (tester) async {
    await pumpAt(tester, location: '/domains');
    await _capture(tester, '09-domains');
  });

  testWidgets('ips', (tester) async {
    await pumpAt(tester, location: '/ips');
    await _capture(tester, '10-ips');
  });
}
