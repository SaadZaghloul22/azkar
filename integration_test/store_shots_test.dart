import 'dart:convert';

import 'package:azkarak/app.dart' show navigatorKey;
import 'package:azkarak/core/arabic.dart';
import 'package:azkarak/l10n/lang.dart';
import 'package:azkarak/data/quran.dart';
import 'package:azkarak/main.dart' as app;
import 'package:azkarak/screens/adhan_screen.dart';
import 'package:azkarak/screens/quran/mushaf_reader.dart';
import 'package:azkarak/screens/ramadan_screen.dart';
import 'package:azkarak/screens/reminders_screen.dart';
import 'package:azkarak/state/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Store screenshots in one language (pass --dart-define=SHOT_LANG=xx).
/// tool/store_shots.sh runs it once per language.
const _lang = String.fromEnvironment('SHOT_LANG', defaultValue: 'en');

/// A city where each language is widely spoken, for the prayer-times screen.
const _cities = {
  'ar': (24.7136, 46.6753), // Riyadh
  'en': (51.5074, -0.1278), // London
  'ur': (24.8607, 67.0011), // Karachi
  'id': (-6.2088, 106.8456), // Jakarta
  'tr': (41.0082, 28.9784), // Istanbul
  'fr': (48.8566, 2.3522), // Paris
};

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester t, [int ms = 1500]) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapText(WidgetTester t, String text) async {
    // Items far down a list are not built until scrolled near; scroll the page to them.
    if (find.text(text).evaluate().isEmpty) {
      final vertical = find
          .byWidgetPredicate((w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == Axis.vertical)
          .hitTestable();
      await t.scrollUntilVisible(find.text(text), 250, scrollable: vertical.first, maxScrolls: 60);
    }
    final f = find.text(text).hitTestable().evaluate().isNotEmpty
        ? find.text(text).hitTestable().first
        : find.text(text).first;
    await t.ensureVisible(f);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(f, warnIfMissed: false);
  }

  testWidgets('store screenshots ($_lang)', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    final city = _cities[_lang]!;
    await prefs.setString('app_lang', _lang);
    await prefs.setBool('onboarded', true);
    await prefs.setString('prayer', jsonEncode(PrayerConfig(lat: city.$1, lng: city.$2).toJson()));
    await prefs.setInt('themeMode', ThemeMode.light.index);

    app.main();
    await settle(tester, 6000);
    await binding.convertFlutterSurfaceToImage();
    await settle(tester, 300);
    expect(Lang.current, _lang);
    expect(find.text(tr('home_1')), findsWidgets);
    await binding.takeScreenshot('${_lang}_01_home');

    // Sections, then a short zekr with transliteration and meaning.
    await tester.tap(find.text(tr('app_7')).last);
    await settle(tester);
    expect(find.text(tr('categories_5')), findsOneWidget);
    await binding.takeScreenshot('${_lang}_02_categories');
    await tapText(tester, ContentTr.category('morning', 'أذكار الصباح'));
    await settle(tester, 2500);
    await tester.tap(find.byTooltip(tr('onboarding_21')));
    await settle(tester, 1500);
    await binding.takeScreenshot('${_lang}_03_reader');
    navigatorKey.currentState!.pop();
    await settle(tester);

    // Tasbih with a few counts.
    await tester.tap(find.text(tr('app_8')).last);
    await settle(tester);
    for (var i = 0; i < 7; i++) {
      await tester.tapAt(tester.getCenter(find.text(tr('tasbih_18', [arNum(33)]))));
      await tester.pump(const Duration(milliseconds: 120));
    }
    await settle(tester);
    await binding.takeScreenshot('${_lang}_04_tasbih');

    // Prayer times for the city above.
    await tester.tap(find.text(tr('app_9')).last);
    await settle(tester, 2500);
    expect(find.text(tr('prayer_13')), findsOneWidget);
    await binding.takeScreenshot('${_lang}_05_prayer');

    // Mushaf index.
    await tester.tap(find.text(tr('app_10')).last);
    await settle(tester);
    await tapText(tester, tr('more_5'));
    await settle(tester, 3000);
    await tapText(tester, tr('quran_2'));
    await settle(tester, 1500);
    await binding.takeScreenshot('${_lang}_06_quran');
    navigatorKey.currentState!.pop();
    await settle(tester);

    // Language picker.
    await tapText(tester, tr('more_12'));
    await settle(tester);
    await tapText(tester, tr('settings_18'));
    await settle(tester, 1500);
    expect(find.text('Türkçe'), findsWidgets);
    await binding.takeScreenshot('${_lang}_07_languages');
    navigatorKey.currentState!.pop(); // sheet
    await settle(tester);

    // Extra captures only for reviewing the translation (not for the store).
    await binding.takeScreenshot('${_lang}_r1_settings');
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await settle(tester);
    await binding.takeScreenshot('${_lang}_r2_settings_end');
    navigatorKey.currentState!.pop();
    await settle(tester);
    Future<void> open(Widget w, String name, [int ms = 2500]) async {
      navigatorKey.currentState!.push(MaterialPageRoute(builder: (_) => w));
      await settle(tester, ms);
      await binding.takeScreenshot('${_lang}_$name');
    }

    await open(const RemindersScreen(), 'r3_reminders');
    navigatorKey.currentState!.pop();
    await open(const AdhanScreen(), 'r4_adhan');
    navigatorKey.currentState!.pop();
    await open(RamadanScreen(debugNow: DateTime(2027, 2, 20, 15, 30)), 'r5_ramadan');
    await tester.drag(find.byType(ListView).last, const Offset(0, -1400));
    await settle(tester, 1500);
    await binding.takeScreenshot('${_lang}_r6_ramadan_duas');
    navigatorKey.currentState!.pop();
    final q = await Quran.load();
    await open(MushafReader(quran: q, initialPage: 3), 'r7_mushaf', 3500);
    navigatorKey.currentState!.pop();
    await settle(tester);
  });
}
