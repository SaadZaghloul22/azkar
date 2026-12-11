import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/store_prompts.dart';
import 'app.dart';
import 'data/database.dart';
import 'services/background.dart';
import 'services/notifications.dart';
import 'state/app_state.dart';
import 'state/quran_wird.dart';
import 'state/ramadan.dart';
import 'state/settings.dart';
import 'l10n/lang.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final prefs = await SharedPreferences.getInstance();
  await StorePrompts.init(prefs);
  final settings = SettingsController(prefs); // also sets Lang.current
  try {
    ContentTr.loadJson(await rootBundle.loadString(ContentTr.asset));
  } catch (e) {
    debugPrint('content translations unavailable: $e');
  }
  final db = await AppDatabase.open();
  final state = AppState(db, settings);
  final quranWird = QuranWirdController(prefs);
  final ramadan = RamadanController(prefs);
  await state.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: state),
        ChangeNotifierProvider.value(value: quranWird),
        ChangeNotifierProvider.value(value: ramadan),
      ],
      child: const AzkarApp(),
    ),
  );

  // Non-blocking startup work: keep schedules and services in sync.
  Future(() async {
    try {
      await NotificationService.instance.init();
      await state.syncPrayerAlerts();
      await state.syncReminders();
      await registerBackgroundWork();
      await state.syncOverlay();
      await NotificationService.instance.scheduleQuranWird(quranWird);
      await NotificationService.instance.scheduleRamadan(ramadan, settings.prayer);
    } catch (e) {
      debugPrint('startup sync failed: $e');
    }
  });
}
