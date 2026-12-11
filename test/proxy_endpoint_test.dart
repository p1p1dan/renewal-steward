import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewal_steward/core/proxy_endpoint.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:renewal_steward/providers.dart';
import 'package:renewal_steward/ui/ips/ip_edit_page.dart';

const _host = 'example.proxy.test';
const _user = 'proxyuser';
const _pass = 'fake-pass';

void main() {
  group('parseProxyEndpoint', () {
    test('冒号分隔的 socks5 整串，以及前后空白和换行', () {
      expectProxy(
        'socks5://$_host:52771:$_user:$_pass',
        protocol: 'SOCKS5',
        host: _host,
        port: 52771,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
      expectProxy(
        '\n  SOCKS5://$_host:52771:$_user:$_pass \r\n',
        protocol: 'SOCKS5',
        host: _host,
        port: 52771,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
    });

    test('scheme://user:pass@host:port，含 http 与 https', () {
      expectProxy(
        'socks5://$_user:$_pass@$_host:52771',
        protocol: 'SOCKS5',
        host: _host,
        port: 52771,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
      expectProxy(
        'http://$_user:$_pass@$_host:8080',
        protocol: 'HTTP',
        host: _host,
        port: 8080,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
      expectProxy(
        'https://$_user:$_pass@$_host:443/',
        protocol: 'HTTPS',
        host: _host,
        port: 443,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
      expectProxy(
        'HTTP://$_user:fake%3Apass@$_host:8080',
        protocol: 'HTTP',
        host: _host,
        port: 8080,
        username: _user,
        password: 'fake:pass',
        hasAuth: true,
      );
    });

    test('没有协议的相近写法', () {
      expectProxy(
        '$_host:52771:$_user:$_pass',
        host: _host,
        port: 52771,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
      expectProxy(
        '$_user:$_pass@$_host:52771',
        host: _host,
        port: 52771,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
      expectProxy('  $_host:52771  ', host: _host, port: 52771);
      expectProxy(
        'socks5://$_host:52771',
        protocol: 'SOCKS5',
        host: _host,
        port: 52771,
      );
    });

    test('密码里的冒号和 @ 留在密码里，百分号按所在格式处理', () {
      expectProxy(
        'socks5://$_host:52771:$_user:fake:pass:word',
        protocol: 'SOCKS5',
        host: _host,
        port: 52771,
        username: _user,
        password: 'fake:pass:word',
        hasAuth: true,
      );
      expectProxy(
        '$_host:52771:$_user:p@ss',
        host: _host,
        port: 52771,
        username: _user,
        password: 'p@ss',
        hasAuth: true,
      );
      expectProxy(
        '$_host:52771:$_user:100%sure',
        host: _host,
        port: 52771,
        username: _user,
        password: '100%sure',
        hasAuth: true,
      );
      expectProxy(
        'http://$_user:100%@$_host:8080',
        protocol: 'HTTP',
        host: _host,
        port: 8080,
        username: _user,
        password: '100%',
        hasAuth: true,
      );
    });

    test('IPv4 与方括号 IPv6', () {
      expectProxy(
        'socks5://203.0.113.10:1080:$_user:$_pass',
        protocol: 'SOCKS5',
        host: '203.0.113.10',
        port: 1080,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
      expectProxy(
        'http://$_user:$_pass@[2001:db8::1]:8080',
        protocol: 'HTTP',
        host: '2001:db8::1',
        port: 8080,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
      expectProxy(
        'socks5://[2001:db8::1]:1080:$_user:$_pass',
        protocol: 'SOCKS5',
        host: '2001:db8::1',
        port: 1080,
        username: _user,
        password: _pass,
        hasAuth: true,
      );
    });

    test('无法识别时返回 null，不抛异常', () {
      const failures = <String>[
        '',
        '   ',
        '\n\n',
        'hello',
        'socks5://',
        '://$_host:52771',
        'socks5://$_host',
        'socks5://$_host:99999:$_user:$_pass',
        'socks5://$_host:0:$_user:$_pass',
        ':52771:$_user:$_pass',
        '$_user:$_pass@',
        'http://$_user:$_pass@',
        '$_host:52771:$_user',
        'not a host:abc',
        '256.1.1.1:8080',
        'socks5://2001:db8::1:1080:$_user:$_pass',
        'socks5://$_host:52771:$_user:$_pass\nhttp://$_host:80',
      ];
      for (final raw in failures) {
        expect(parseProxyEndpoint(raw), isNull, reason: raw);
      }
    });

    test('调试字符串不包含密码', () {
      final parsed = parseProxyEndpoint('socks5://$_host:52771:$_user:$_pass');
      expect(parsed.toString(), isNot(contains(_pass)));
      expect(parsed.toString(), contains('SOCKS5'));
    });
  });

  group('静态 IP 编辑页', () {
    testWidgets('添加页和编辑页顶部都可以粘贴整串', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await _useTallSurface(tester);

      await tester.pumpWidget(_hostApp(db, const IpEditPage()));
      await _settlePage(tester);
      expect(find.text('添加静态 IP'), findsOneWidget);
      expect(find.text('粘贴代理地址'), findsOneWidget);
      expect(find.text('解析并填入'), findsOneWidget);

      await tester.pumpWidget(_hostApp(db, const IpEditPage(id: 1)));
      await _settlePage(tester);
      expect(find.text('编辑静态 IP'), findsOneWidget);
      expect(find.text('解析并填入'), findsOneWidget);
    });

    testWidgets('输入整串后点解析填入字段，失败时保留已填内容', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await _useTallSurface(tester);
      await tester.pumpWidget(_hostApp(db, const IpEditPage()));
      await _settlePage(tester);

      await tester.enterText(fieldWithHint('例如 Vultr、Cloudie'), 'ExampleCloud');
      await tester.enterText(notesField(), '手写备注');
      await typeSlowly(
        tester,
        fieldWithHint('socks5://主机:端口:用户名:密码'),
        'socks5://$_host:52771:$_user:$_pass',
      );
      tester.testTextInput.hide();
      await tester.pump();

      await tester.ensureVisible(find.text('解析并填入'));
      await tester.tap(find.text('解析并填入'));
      await tester.pump();

      expect(fieldText('IPv4 或 IPv6'), _host);
      expect(fieldText('例如 22、1337'), '52771');
      expect(fieldText('可选'), _user);
      expect(fieldText('保存后在详情页点按查看'), _pass);
      expect(fieldText('例如 HTTP、SOCKS5'), 'SOCKS5');
      expect(fieldText('例如 Vultr、Cloudie'), 'ExampleCloud');
      expect(notesText(), '手写备注');
      expect(fieldText('socks5://主机:端口:用户名:密码'), isEmpty);
      expect(snackBarText(tester), '已填入协议、地址、端口、登录信息');
      expect(snackBarText(tester), isNot(contains(_pass)));

      await tester.enterText(fieldWithHint('例如 22、1337'), '4444');
      await tester.pump();
      expect(fieldText('例如 22、1337'), '4444');

      clearToasts(tester);
      await tester.pump();
      await typeSlowly(
        tester,
        fieldWithHint('socks5://主机:端口:用户名:密码'),
        'socks5://bad host',
      );
      tester.testTextInput.hide();
      await tester.pump();
      await tester.ensureVisible(find.text('解析并填入'));
      await tester.tap(find.text('解析并填入'));
      await tester.pump();

      expect(snackBarText(tester), '无法识别这串代理地址');
      expect(snackBarText(tester), isNot(contains(_pass)));
      expect(fieldText('IPv4 或 IPv6'), _host);
      expect(fieldText('例如 22、1337'), '4444');
      expect(fieldText('可选'), _user);
      expect(fieldText('保存后在详情页点按查看'), _pass);
      expect(fieldText('例如 HTTP、SOCKS5'), 'SOCKS5');
      expect(fieldText('例如 Vultr、Cloudie'), 'ExampleCloud');
      expect(notesText(), '手写备注');
    });

    testWidgets('粘贴整串会自动填入；只有主机端口时不覆盖登录信息', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await _useTallSurface(tester);
      await tester.pumpWidget(_hostApp(db, const IpEditPage()));
      await _settlePage(tester);

      final paste = fieldWithHint('socks5://主机:端口:用户名:密码');
      await tester.enterText(paste, '\n  https://$_user:$_pass@$_host:443 \n');
      await tester.pump();

      expect(fieldText('IPv4 或 IPv6'), _host);
      expect(fieldText('例如 22、1337'), '443');
      expect(fieldText('可选'), _user);
      expect(fieldText('保存后在详情页点按查看'), _pass);
      expect(fieldText('例如 HTTP、SOCKS5'), 'HTTPS');
      expect(fieldText('socks5://主机:端口:用户名:密码'), isEmpty);
      expect(snackBarText(tester), isNot(contains(_pass)));

      clearToasts(tester);
      await tester.enterText(
        fieldWithHint('socks5://主机:端口:用户名:密码'),
        '$_host:9443',
      );
      await tester.pump();

      expect(fieldText('IPv4 或 IPv6'), _host);
      expect(fieldText('例如 22、1337'), '9443');
      expect(fieldText('可选'), _user);
      expect(fieldText('保存后在详情页点按查看'), _pass);
      expect(fieldText('例如 HTTP、SOCKS5'), 'HTTPS');
    });

    testWidgets('手改端口后再保存，备注里不会出现代理口令', (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await _useTallSurface(tester);
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) =>
                const Scaffold(body: Text('list-home')),
          ),
          GoRoute(
            path: '/ips/new',
            builder: (context, state) => const IpEditPage(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWith((ref) => db)],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      router.push('/ips/new');
      await _settlePage(tester);
      expect(find.text('添加静态 IP'), findsOneWidget);

      await tester.enterText(fieldWithHint('例如 Vultr、Cloudie'), 'ExampleCloud');
      await tester.enterText(notesField(), '手写备注');
      await tester.enterText(
        fieldWithHint('socks5://主机:端口:用户名:密码'),
        'socks5://$_host:52771:$_user:$_pass',
      );
      await tester.pump();
      expect(fieldText('例如 22、1337'), '52771');

      await tester.enterText(fieldWithHint('例如 22、1337'), '4444');
      await tester.ensureVisible(find.text('保存'));
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));

      expect(find.text('list-home'), findsOneWidget);
      final saved = (await StewardRepository(db).fetchSnapshot()).ips.single;
      expect(saved.address, _host);
      expect(saved.port, 4444);
      expect(saved.username, _user);
      expect(saved.password, _pass);
      expect(saved.protocol, 'SOCKS5');
      expect(saved.provider, 'ExampleCloud');
      expect(saved.notes, '手写备注');
      expect(saved.notes.contains(_pass), isFalse);
    });
  });
}

void expectProxy(
  String raw, {
  String? protocol,
  required String host,
  required int port,
  String username = '',
  String password = '',
  bool hasAuth = false,
}) {
  final parsed = parseProxyEndpoint(raw);
  expect(parsed, isNotNull, reason: raw);
  expect(parsed!.protocol, protocol, reason: raw);
  expect(parsed.host, host, reason: raw);
  expect(parsed.port, port, reason: raw);
  expect(parsed.username, username, reason: raw);
  expect(parsed.password, password, reason: raw);
  expect(parsed.hasAuth, hasAuth, reason: raw);
  if (password.isNotEmpty) {
    expect(parsed.toString(), isNot(contains(password)), reason: raw);
  }
}

Widget _hostApp(AppDatabase db, Widget home) {
  return ProviderScope(
    overrides: [databaseProvider.overrideWith((ref) => db)],
    child: MaterialApp(home: home),
  );
}

Future<void> _useTallSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(900, 4200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Future<void> _settlePage(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Finder fieldWithHint(String hint) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.hintText == hint,
  );
}

Finder notesField() {
  return find.byWidgetPredicate(
    (widget) =>
        widget is TextField &&
        widget.decoration?.hintText == null &&
        widget.maxLines == 3,
  );
}

String fieldText(String hint) {
  final field = _testerWidget<TextField>(fieldWithHint(hint));
  return field.controller!.text;
}

String notesText() {
  final field = _testerWidget<TextField>(notesField());
  return field.controller!.text;
}

T _testerWidget<T extends Widget>(Finder finder) {
  return finder.evaluate().single.widget as T;
}

String snackBarText(WidgetTester tester) {
  final texts = tester.widgetList<Text>(
    find.descendant(of: find.byType(SnackBar), matching: find.byType(Text)),
  );
  return texts.map((text) => text.data ?? '').join();
}

void clearToasts(WidgetTester tester) {
  final context = tester.element(find.byType(Scaffold));
  ScaffoldMessenger.of(context).clearSnackBars();
}

Future<void> typeSlowly(WidgetTester tester, Finder finder, String text) async {
  await tester.showKeyboard(finder);
  for (var i = 0; i < text.length; i++) {
    final value = text.substring(0, i + 1);
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      ),
    );
    await tester.pump();
  }
}
