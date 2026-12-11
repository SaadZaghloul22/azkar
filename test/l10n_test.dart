import 'dart:convert';
import 'dart:io';

import 'package:azkarak/core/arabic.dart';
import 'package:azkarak/data/models.dart';
import 'package:azkarak/l10n/lang.dart';
import 'package:azkarak/l10n/strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    ContentTr.loadJson(File(ContentTr.asset).readAsStringSync());
  });
  tearDown(() => Lang.current = 'ar');

  group('UI strings', () {
    final placeholder = RegExp(r'\{\d\}');

    test('every language has every key with the same placeholders', () {
      final keys = texts['en']!.keys.toSet();
      for (final lang in Lang.codes) {
        final t = texts[lang]!;
        for (final k in keys) {
          if (lang == 'ar' && (k.startsWith('tsb_') || k.endsWith('_m'))) continue;
          expect(t[k], isNotNull, reason: '$lang/$k');
          expect(t[k]!.trim(), isNotEmpty, reason: '$lang/$k');
          final ref = placeholder.allMatches(texts['en']![k]!).map((m) => m[0]).toList()..sort();
          final got = placeholder.allMatches(t[k]!).map((m) => m[0]).toList()..sort();
          expect(got, ref, reason: '$lang/$k');
        }
      }
    });

    test('every key used in the code exists', () {
      final used = <String>{};
      final call = RegExp(r"\btr\('([A-Za-z0-9_]+)'");
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart')) continue;
        for (final m in call.allMatches(f.readAsStringSync())) {
          used.add(m[1]!);
        }
      }
      expect(used, isNotEmpty);
      for (final k in used) {
        expect(texts['en']!.containsKey(k), isTrue, reason: 'missing key $k');
        expect(texts['ar']!.containsKey(k), isTrue, reason: 'missing Arabic for $k');
      }
      for (final key in ['morning', 'evening', 'sleep', 'random', 'istighfar', 'wird']) {
        expect(texts['en']!.containsKey('rem_$key'), isTrue);
      }
    });

    test('tr fills placeholders and follows the current language', () {
      Lang.current = 'en';
      expect(tr('about_2', ['2.4.0']), 'Version 2.4.0');
      Lang.current = 'fr';
      expect(tr('quran_63', ['5']), 'Page 5');
      Lang.current = 'ar';
      expect(tr('quran_63', ['5']), 'صفحة 5');
      expect(tr('no_such_key'), 'no_such_key');
    });

    test('language codes', () {
      expect(Lang.normalize('in'), 'id');
      expect(Lang.normalize('de'), 'en');
      expect(Lang.normalize('UR'), 'ur');
      Lang.current = 'ur';
      expect(Lang.isRtl, isTrue);
      Lang.current = 'tr';
      expect(Lang.isRtl, isFalse);
    });
  });

  group('formatting per language', () {
    test('digits', () {
      Lang.current = 'ar';
      expect(arNum(2026), '٢٠٢٦');
      Lang.current = 'en';
      expect(arNum(2026), '2026');
      expect(arDigits(12), '١٢');
    });

    test('time', () {
      final t = DateTime(2026, 1, 1, 15, 5);
      Lang.current = 'en';
      expect(timeText(t), '3:05 PM');
      Lang.current = 'tr';
      expect(timeText(t), '15:05');
      Lang.current = 'ur';
      expect(timeText(t), '\u20663:05 PM\u2069');
      Lang.current = 'ar';
      expect(timeText(t), '٣:٠٥ م');
    });

    test('dates in every language', () {
      for (final l in Lang.codes) {
        Lang.current = l;
        expect(gregorianDateText(DateTime(2026, 3, 1)), isNotEmpty, reason: l);
        expect(hijriDateText(DateTime(2026, 3, 1)), isNotEmpty, reason: l);
      }
    });

    test('repeat counts', () {
      Lang.current = 'en';
      expect(timesText(1), 'once');
      expect(timesText(3), '3 times');
      expect(timesText(33), '33 times');
      Lang.current = 'id';
      expect(timesText(100), '100 kali');
    });
  });

  group('content translations', () {
    final data = jsonDecode(File('assets/data/azkar.json').readAsStringSync()) as Map<String, dynamic>;
    final cats = (data['categories'] as List).cast<Map<String, dynamic>>();

    Zekr zekr(int ci, int i) {
      final z = (cats[ci]['items'] as List)[i] as Map<String, dynamic>;
      return Zekr(
        id: (ci + 1) * 1000 + i + 1,
        categoryId: ci + 1,
        title: z['title'] as String,
        content: z['content'] as String,
        repeatCount: z['repeat'] as int,
        virtue: z['virtue'] as String?,
        source: z['source'] as String?,
      );
    }

    test('every zekr has a title, meaning and source in every language', () {
      for (final l in Lang.codes.where((c) => c != 'ar')) {
        Lang.current = l;
        for (var ci = 0; ci < cats.length; ci++) {
          for (var i = 0; i < (cats[ci]['items'] as List).length; i++) {
            final z = zekr(ci, i);
            expect(ContentTr.title(z), isNot(z.title), reason: '$l ${z.id} title');
            expect(ContentTr.meaning(z), isNotNull, reason: '$l ${z.id} meaning');
            expect(ContentTr.source(z), isNot(z.source), reason: '$l ${z.id} source');
            if (z.virtue != null) {
              expect(ContentTr.virtue(z), isNot(z.virtue), reason: '$l ${z.id} virtue');
            }
          }
        }
      }
    });

    test('Arabic keeps the original text and shows no translation', () {
      Lang.current = 'ar';
      final z = zekr(0, 0);
      expect(ContentTr.title(z), z.title);
      expect(ContentTr.meaning(z), isNull);
      expect(ContentTr.translit(z), isNull);
      expect(ContentTr.source(z), z.source);
    });

    test('transliteration only for Latin-script languages', () {
      final z = zekr(0, 4);
      Lang.current = 'en';
      expect(ContentTr.translit(z), isNotNull);
      Lang.current = 'ur';
      expect(ContentTr.translit(z), isNull);
    });

    test('custom azkar are never translated', () {
      Lang.current = 'en';
      const z = Zekr(id: 1001, categoryId: 0, title: 'mine', content: 'x', repeatCount: 1, isCustom: true);
      expect(ContentTr.title(z), 'mine');
      expect(ContentTr.meaning(z), isNull);
    });

    test('section names', () {
      Lang.current = 'en';
      for (final c in cats) {
        expect(ContentTr.category(c['id'] as String, c['name'] as String), isNot(c['name']));
      }
    });

    test('surah names', () {
      expect(surahLatin.length, 114);
      Lang.current = 'fr';
      expect(surahTitle(18, 'الكهف'), 'Al-Kahf');
      Lang.current = 'ur';
      expect(surahTitle(18, 'الكهف'), 'الكهف');
    });
  });
}
