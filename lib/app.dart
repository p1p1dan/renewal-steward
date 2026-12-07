import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/repository.dart';
import 'providers.dart';
import 'theme/app_theme.dart';
import 'ui/lock/lock_gate.dart';
import 'ui/router.dart';

class RenewalStewardApp extends ConsumerStatefulWidget {
  const RenewalStewardApp({super.key, this.router});

  /// Optional override used by widget tests / screenshots.
  final RouterConfig<Object>? router;

  @override
  ConsumerState<RenewalStewardApp> createState() => _RenewalStewardAppState();
}

class _RenewalStewardAppState extends ConsumerState<RenewalStewardApp> {
  late final RouterConfig<Object> _router = widget.router ?? createRouter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAutoSync());
  }

  Future<void> _maybeAutoSync() async {
    final settings = ref.read(settingsProvider);
    if (!settings.syncEnabled || !settings.hasSyncConfig) return;
    await ref.read(settingsProvider.notifier).runSync();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    ref.listen(snapshotProvider, (prev, next) {
      next.whenData((snap) {
        final upcoming = collectUpcoming(snap, windowDays: 60);
        ref.read(notificationServiceProvider).sync(upcoming, ref.read(settingsProvider));
      });
    });

    return MaterialApp.router(
      title: '续费管家',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, skin: settings.skin),
      darkTheme: buildTheme(Brightness.dark, skin: settings.skin),
      themeMode: settings.skin.fixedDark ? ThemeMode.dark : settings.themeMode,
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN'), Locale('zh'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
      builder: (context, child) => LockGate(child: child ?? const SizedBox.shrink()),
    );
  }
}
