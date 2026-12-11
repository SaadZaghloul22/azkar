import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'screens/categories_screen.dart';
import 'screens/home_screen.dart';
import 'screens/more_screen.dart';
import 'screens/prayer_screen.dart';
import 'screens/quran/quran_screen.dart';
import 'screens/ramadan_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/reader_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/tasbih_screen.dart';
import 'services/native_bridge.dart';
import 'services/notifications.dart';
import 'state/app_state.dart';
import 'state/settings.dart';
import 'l10n/lang.dart';

/// Replaced when the language changes, because the whole app is rebuilt then.
var navigatorKey = GlobalKey<NavigatorState>();

class AzkarApp extends StatefulWidget {
  const AzkarApp({super.key});

  @override
  State<AzkarApp> createState() => _AzkarAppState();
}

class _AzkarAppState extends State<AzkarApp> {
  late String _lang;
  bool _langChanged = false;

  @override
  void initState() {
    super.initState();
    _lang = context.read<SettingsController>().lang;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    if (settings.lang != _lang) {
      // Rebuild every screen in the new language: new app subtree, new navigator.
      _lang = settings.lang;
      _langChanged = true;
      navigatorKey = GlobalKey<NavigatorState>();
    }
    Lang.current = _lang;
    final Widget home = !_langChanged
        ? const SplashScreen()
        : settings.onboarded
            ? const HomeShell(reopenSettings: true)
            : const OnboardingScreen();
    return MaterialApp(
      key: ValueKey(_lang),
      navigatorKey: navigatorKey,
      title: tr('app_1'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: Locale(_lang),
      supportedLocales: [for (final c in Lang.codes) Locale(c)],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // Respect system font scaling but keep layouts sane on very large settings.
        final mq = MediaQuery.of(context);
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Theme.of(context).colorScheme.surface,
          ),
          child: MediaQuery(
            data: mq.copyWith(
                textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.3)),
            child: child!,
          ),
        );
      },
      home: home,
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.reopenSettings = false});

  /// Opens Settings again after the language was changed from there.
  final bool reopenSettings;

  /// Lets other screens switch the bottom tab (e.g. "open tasbih").
  static final tab = ValueNotifier<int>(0);

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  @override
  void initState() {
    super.initState();
    final n = NotificationService.instance.tappedPayload;
    n.addListener(_onPayload);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.reopenSettings) {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
        return;
      }
      _onPayload();
      _checkUpdate();
    });
  }

  Future<void> _checkUpdate() async {
    if (!await NativeBridge.updateAvailable() || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.system_update_rounded, size: 40),
        title: Text(tr('app_2')),
        content: Text(tr('app_3')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('app_4'))),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              NativeBridge.startUpdate();
            },
            child: Text(tr('app_5')),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    NotificationService.instance.tappedPayload.removeListener(_onPayload);
    super.dispose();
  }

  void _onPayload() {
    final payload = NotificationService.instance.tappedPayload.value;
    if (payload == null) return;
    NotificationService.instance.tappedPayload.value = null;
    final state = context.read<AppState>();
    if (payload.startsWith('cat:')) {
      final c = state.categoryByKey(payload.substring(4));
      if (c != null) {
        navigatorKey.currentState?.push(MaterialPageRoute(
            builder: (_) => ReaderScreen(category: c)));
      }
    } else if (payload.startsWith('zekr:')) {
      final id = int.tryParse(payload.substring(5));
      final z = state.allAzkar.where((e) => e.id == id).firstOrNull;
      if (z != null) {
        navigatorKey.currentState?.push(MaterialPageRoute(
            builder: (_) => ReaderScreen.single(zekr: z)));
      }
    } else if (payload == 'tasbih') {
      HomeShell.tab.value = 2;
    } else if (payload == 'prayer') {
      HomeShell.tab.value = 3;
    } else if (payload == 'ramadan') {
      navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => const RamadanScreen()));
    } else if (payload == 'kahf') {
      final ctx = navigatorKey.currentContext;
      if (ctx != null) openKahf(ctx);
    } else if (payload == 'quran_wird') {
      navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => const QuranScreen(initialTab: 0)));
    } else {
      HomeShell.tab.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: HomeShell.tab,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(
          index: index,
          children: const [
            HomeScreen(),
            CategoriesScreen(),
            TasbihScreen(),
            PrayerScreen(),
            MoreScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => HomeShell.tab.value = i,
          destinations: [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: tr('app_6')),
            NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: tr('app_7')),
            NavigationDestination(
                icon: Icon(Icons.radio_button_checked_outlined),
                selectedIcon: Icon(Icons.radio_button_checked_rounded),
                label: tr('app_8')),
            NavigationDestination(
                icon: Icon(Icons.access_time_outlined),
                selectedIcon: Icon(Icons.access_time_filled_rounded),
                label: tr('app_9')),
            NavigationDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(Icons.grid_view_rounded),
                label: tr('app_10')),
          ],
        ),
      ),
    );
  }
}
