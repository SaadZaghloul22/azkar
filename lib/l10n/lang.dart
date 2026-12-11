import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart' show TextDirection;

import 'strings.dart';

export 'content.dart';

/// App language. [current] is set once at start (from settings) and on every change;
/// the whole widget tree is rebuilt when it changes, so plain [tr] calls stay correct.
class Lang {
  Lang._();

  static const codes = ['ar', 'en', 'ur', 'id', 'tr', 'fr'];

  /// Each language's own name, shown in the language picker.
  static const names = {
    'ar': 'العربية',
    'en': 'English',
    'ur': 'اردو',
    'id': 'Bahasa Indonesia',
    'tr': 'Türkçe',
    'fr': 'Français',
  };

  static String current = 'ar';

  static bool get isAr => current == 'ar';
  static bool get isRtl => current == 'ar' || current == 'ur';
  static TextDirection get direction => isRtl ? TextDirection.rtl : TextDirection.ltr;

  /// Locale code for intl date formatting.
  static String get intlLocale => current;

  static String normalize(String? code) {
    if (code == null) return 'ar';
    final c = code.toLowerCase();
    if (c == 'in') return 'id'; // old Java code for Indonesian
    return codes.contains(c) ? c : 'en';
  }

  /// Language for a first launch: the phone's language when we support it, else English.
  static String fromSystem() {
    final locales = PlatformDispatcher.instance.locales;
    for (final l in locales) {
      final c = l.languageCode.toLowerCase() == 'in' ? 'id' : l.languageCode.toLowerCase();
      if (codes.contains(c)) return c;
    }
    return 'en';
  }
}

/// Translated UI string. Placeholders {0}, {1}… are filled from [args] in order.
String tr(String key, [List<Object?> args = const []]) {
  var s = texts[Lang.current]?[key] ?? texts['en']![key] ?? texts['ar']![key] ?? key;
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i] ?? ''}');
  }
  return s;
}
