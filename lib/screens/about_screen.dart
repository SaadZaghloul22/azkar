import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../widgets/common.dart';
import '../l10n/lang.dart';

const appVersion = '2.4.0';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr('about_1'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HeroCard(
            child: Column(
              children: [
                const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 44),
                const SizedBox(height: 8),
                Text(tr('app_1'),
                    style: TextStyle(
                        color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                Text(tr('about_2', [arNum(appVersion)]),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                tr('about_3'),
                style: TextStyle(height: 1.8, fontSize: 15),
              ),
            ),
          ),
          SectionTitle(tr('about_4')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                tr('about_5'),
                style: TextStyle(height: 1.8, color: cs.onSurface.withValues(alpha: 0.8)),
              ),
            ),
          ),
          SectionTitle(tr('about_6')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                tr('about_7') +
                tr('about_8') +
                tr('about_9') +
                tr('about_10'),
                style: TextStyle(height: 1.8, color: cs.onSurface.withValues(alpha: 0.8)),
              ),
            ),
          ),
          SectionTitle(tr('about_11')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                tr('about_12'),
                style: TextStyle(height: 1.8, color: cs.onSurface.withValues(alpha: 0.8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static String get text => tr('about_13');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('about_14'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(text, style: const TextStyle(height: 1.9, fontSize: 15)),
      ),
    );
  }
}
