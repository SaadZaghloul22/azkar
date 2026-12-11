import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../state/settings.dart';
import '../widgets/common.dart';
import '../widgets/language_picker.dart';
import 'about_screen.dart';
import 'auto_azkar_screen.dart';
import 'reminders_screen.dart';
import '../l10n/lang.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final cs = Theme.of(context).colorScheme;
    void go(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    return Scaffold(
      appBar: AppBar(title: Text(tr('more_12'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionTitle(tr('settings_1')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_rounded),
                      label: Text(tr('settings_2'))),
                  ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_rounded),
                      label: Text(tr('settings_3'))),
                  ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_rounded),
                      label: Text(tr('settings_4'))),
                ],
                selected: {s.themeMode},
                onSelectionChanged: (v) => s.setThemeMode(v.first),
              ),
            ),
          ),
          SectionTitle(tr('settings_5')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'Amiri', label: Text(tr('settings_6'))),
                      ButtonSegment(value: 'Cairo', label: Text(tr('settings_7'))),
                    ],
                    selected: {s.azkarFont},
                    onSelectionChanged: (v) => s.setAzkarFont(v.first),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(tr('settings_8')),
                      Expanded(
                        child: Slider(
                          value: s.fontSize,
                          min: 18,
                          max: 38,
                          divisions: 10,
                          label: arNum(s.fontSize.round()),
                          onChanged: s.setFontSize,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
                        textAlign: TextAlign.center, style: azkarTextStyle(context)),
                  ),
                ],
              ),
            ),
          ),
          SectionTitle(tr('settings_9')),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(tr('settings_10')),
                  subtitle: Text(tr('settings_11')),
                  value: s.autoAdvance,
                  onChanged: s.setAutoAdvance,
                ),
                const Divider(),
                SwitchListTile(
                  title: Text(tr('settings_12')),
                  value: s.showVirtue,
                  onChanged: s.setShowVirtue,
                ),
                if (!Lang.isAr) ...[
                  const Divider(),
                  SwitchListTile(
                    title: Text(tr('settings_meaning')),
                    value: s.showMeaning,
                    onChanged: s.setShowMeaning,
                  ),
                ],
                if (!Lang.isRtl) ...[
                  const Divider(),
                  SwitchListTile(
                    title: Text(tr('settings_translit')),
                    value: s.showTranslit,
                    onChanged: s.setShowTranslit,
                  ),
                ],
                const Divider(),
                SwitchListTile(
                  title: Text(tr('settings_13')),
                  value: s.vibration,
                  onChanged: s.setVibration,
                ),
                const Divider(),
                SwitchListTile(
                  title: Text(tr('settings_14')),
                  subtitle: Text(tr('settings_15')),
                  value: s.sound,
                  onChanged: s.setSound,
                ),
              ],
            ),
          ),
          SectionTitle(tr('settings_16')),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_active_rounded),
                  title: Text(tr('more_2')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => go(const RemindersScreen()),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.picture_in_picture_alt_rounded),
                  title: Text(tr('auto_azkar_5')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => go(const AutoAzkarScreen()),
                ),
              ],
            ),
          ),
          SectionTitle(tr('settings_17')),
          Card(
            child: Column(
              children: [
                const LanguageTile(),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_rounded),
                  title: Text(tr('about_14')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => go(const PrivacyScreen()),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.info_rounded),
                  title: Text(tr('about_1')),
                  subtitle: Text(tr('about_2', [arNum(appVersion)])),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => go(const AboutScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
