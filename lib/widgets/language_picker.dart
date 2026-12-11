import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/lang.dart';
import '../state/settings.dart';

/// Bottom sheet listing the app languages, each written in its own language.
/// Choosing one rebuilds the whole app in that language.
Future<void> showLanguagePicker(BuildContext context) async {
  final settings = context.read<SettingsController>();
  final picked = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(tr('settings_18'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ),
          for (final code in Lang.codes)
            ListTile(
              leading: Icon(
                code == settings.lang ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: code == settings.lang ? Theme.of(ctx).colorScheme.primary : null,
              ),
              title: Text(Lang.names[code]!,
                  textDirection: code == 'ar' || code == 'ur' ? TextDirection.rtl : TextDirection.ltr),
              onTap: () => Navigator.pop(ctx, code),
            ),
        ],
      ),
    ),
  );
  if (picked != null && picked != settings.lang) await settings.setLang(picked);
}

/// A compact row showing the current language; tapping opens [showLanguagePicker].
class LanguageTile extends StatelessWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsController>().lang;
    return ListTile(
      leading: const Icon(Icons.language_rounded),
      title: Text(tr('settings_18')),
      subtitle: Text(Lang.names[lang]!),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => showLanguagePicker(context),
    );
  }
}
