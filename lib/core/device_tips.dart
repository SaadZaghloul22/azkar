import '../l10n/lang.dart';

/// Phone-maker specific steps so background reminders and floating azkar keep working.
String? deviceTip(String manufacturer) {
  final m = manufacturer.toLowerCase();
  if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
    return tr('device_tips_1');
  }
  if (m.contains('oppo') || m.contains('realme') || m.contains('oneplus')) {
    return tr('device_tips_2');
  }
  if (m.contains('vivo') || m.contains('iqoo')) {
    return tr('device_tips_3');
  }
  if (m.contains('samsung')) {
    return tr('device_tips_4');
  }
  if (m.contains('huawei') || m.contains('honor')) {
    return tr('device_tips_5');
  }
  if (m.isEmpty) return null;
  return tr('device_tips_6');
}
