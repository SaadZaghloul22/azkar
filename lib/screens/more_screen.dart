import 'package:flutter/material.dart';

import '../services/native_bridge.dart';
import '../widgets/common.dart';
import 'about_screen.dart';
import 'adhan_screen.dart';
import 'quran/quran_screen.dart';
import 'ramadan_screen.dart';
import 'auto_azkar_screen.dart';
import 'custom_azkar_screen.dart';
import 'favorites_screen.dart';
import 'qibla_screen.dart';
import 'reminders_screen.dart';
import 'settings_screen.dart';
import '../l10n/lang.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void go(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    Widget group(List<Widget> tiles) => Card(
          child: Column(children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const Divider(indent: 56),
              tiles[i],
            ]
          ]),
        );
    return Scaffold(
      appBar: AppBar(title: Text(tr('app_10'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          group([
            ListTile(
              leading: const Icon(Icons.picture_in_picture_alt_rounded),
              title: Text(tr('auto_azkar_5')),
              subtitle: Text(tr('more_1')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const AutoAzkarScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active_rounded),
              title: Text(tr('more_2')),
              subtitle: Text(tr('more_3')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const RemindersScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.brightness_3_rounded),
              title: Text(tr('arabic_9')),
              subtitle: Text(tr('more_4')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const RamadanScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories_rounded),
              title: Text(tr('more_5')),
              subtitle: Text(tr('more_6')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const QuranScreen(initialTab: 1)),
            ),
            ListTile(
              leading: const Icon(Icons.mosque_rounded),
              title: Text(tr('adhan_4')),
              subtitle: Text(tr('more_7')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const AdhanScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.explore_rounded),
              title: Text(tr('more_8')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const QiblaScreen()),
            ),
          ]),
          const SizedBox(height: 12),
          group([
            ListTile(
              leading: const Icon(Icons.favorite_rounded),
              title: Text(tr('categories_2')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const FavoritesScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.edit_note_rounded),
              title: Text(tr('auto_azkar_30')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const CustomAzkarScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.widgets_rounded),
              title: Text(tr('more_9')),
              subtitle: Text(tr('more_10')),
              onTap: () async {
                final ok = await NativeBridge.requestPinWidget();
                if (!ok && context.mounted) {
                  showSnack(context,
                      tr('more_11'));
                }
              },
            ),
          ]),
          const SizedBox(height: 12),
          group([
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: Text(tr('more_12')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const SettingsScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_rounded),
              title: Text(tr('about_14')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const PrivacyScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.info_rounded),
              title: Text(tr('about_1')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const AboutScreen()),
            ),
          ]),
        ],
      ),
    );
  }
}
