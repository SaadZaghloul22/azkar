import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../services/notifications.dart';
import '../services/prayer_service.dart';
import '../state/quran_wird.dart';
import '../state/ramadan.dart';
import '../state/settings.dart';
import '../widgets/common.dart';
import 'quran/quran_screen.dart';
import 'share_screen.dart';
import '../l10n/lang.dart';

/// Authenticated Ramadan du'as and virtues: (key, Arabic text). Title, source and the
/// meaning (for non-Arabic readers) come from the translation table: rd_<key>_t/_s/_m.
const ramadanDuas = [
  ('hilal', 'اللهم أهلّه علينا باليُمن والإيمان، والسلامة والإسلام، ربي وربك الله'),
  ('iftar', 'ذهب الظمأ، وابتلّت العروق، وثبت الأجر إن شاء الله'),
  ('host', 'أفطر عندكم الصائمون، وأكل طعامكم الأبرار، وصلّت عليكم الملائكة'),
  ('qadr', 'اللهم إنك عفوّ تحب العفو فاعفُ عني'),
  ('insult', 'إني صائم، إني صائم'),
  ('fasting', 'من صام رمضان إيمانًا واحتسابًا غُفر له ما تقدّم من ذنبه'),
  ('qiyam', 'من قام رمضان إيمانًا واحتسابًا غُفر له ما تقدّم من ذنبه'),
  ('qadrVirtue', 'من قام ليلة القدر إيمانًا واحتسابًا غُفر له ما تقدّم من ذنبه'),
  ('suhoor', 'تسحّروا فإن في السحور بركة'),
];

class RamadanScreen extends StatefulWidget {
  const RamadanScreen({super.key, this.debugNow});

  /// Fixed "now" for screenshots/tests (shows the screen as on that day).
  final DateTime? debugNow;
  @override
  State<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends State<RamadanScreen> {
  late Timer _tick;
  late DateTime _now = widget.debugNow ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (widget.debugNow == null) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _resync() async {
    final r = context.read<RamadanController>();
    final prayer = context.read<SettingsController>().prayer;
    await NotificationService.instance.scheduleRamadan(r, prayer);
  }

  @override
  Widget build(BuildContext context) {
    final r = context.watch<RamadanController>();
    final prayer = context.watch<SettingsController>().prayer;
    final info = r.info(_now);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(tr('ramadan_1', [arNum(info.hYear)]))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Hero(info: info, prayer: prayer, now: _now),
          if (!prayer.hasLocation)
            Card(
              color: cs.secondaryContainer,
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text(tr('ramadan_2')),
              ),
            ),
          if (info.inRamadan) ...[
            SectionTitle(tr('ramadan_3')),
            _Tracker(info: info),
          ],
          SectionTitle(tr('ramadan_4')),
          _KhatmaCard(info: info),
          if (prayer.hasLocation) ...[
            SectionTitle(tr('ramadan_5')),
            _Imsakiya(info: info, prayer: prayer),
          ],
          SectionTitle(tr('ramadan_6')),
          Card(
            child: ListTile(
              leading: Icon(Icons.volunteer_activism_rounded, color: cs.primary),
              title: Text(tr('ramadan_7'), style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${arNum(r.zakatPeople)} ${r.zakatPeople == 1 ? tr('ramadan_8') : tr('ramadan_9')} • '
                  '${tr('ramadan_10', [_kg(r.zakatKg * r.zakatPeople)])}'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => const _ZakatSheet(),
              ),
            ),
          ),
          SectionTitle(tr('ramadan_11')),
          for (final d in ramadanDuas)
            _DuaCard(
                title: tr('rd_${d.$1}_t'),
                text: d.$2,
                source: tr('rd_${d.$1}_s'),
                meaning: Lang.isAr ? null : tr('rd_${d.$1}_m')),
          SectionTitle(tr('more_2')),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.nights_stay_rounded),
                  title: Text(tr('ramadan_12')),
                  subtitle: Text(tr('ramadan_13', [arNum(r.suhoorMinutes)])),
                  value: r.suhoor,
                  onChanged: (v) async {
                    await r.update(suhoor: v);
                    if (v) await NotificationService.instance.requestPermission();
                    unawaited(_resync());
                  },
                ),
                if (r.suhoor)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (final m in const [30, 45, 60, 90])
                          ChoiceChip(
                            label: Text(tr('ramadan_14', [arNum(m)])),
                            selected: r.suhoorMinutes == m,
                            onSelected: (_) async {
                              await r.update(suhoorMinutes: m);
                              unawaited(_resync());
                            },
                          ),
                      ],
                    ),
                  ),
                SwitchListTile(
                  secondary: const Icon(Icons.restaurant_rounded),
                  title: Text(tr('ramadan_15')),
                  subtitle: Text(tr('ramadan_16')),
                  value: r.iftar,
                  onChanged: (v) async {
                    await r.update(iftar: v);
                    if (v) await NotificationService.instance.requestPermission();
                    unawaited(_resync());
                  },
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.brightness_3_rounded),
                  title: Text(tr('ramadan_17')),
                  subtitle: Text(tr('ramadan_18')),
                  value: r.crescent,
                  onChanged: (v) async {
                    await r.update(crescent: v);
                    unawaited(_resync());
                  },
                ),
              ],
            ),
          ),
          SectionTitle(tr('ramadan_19')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(tr('ramadan_20'),
                      style: TextStyle(height: 1.6)),
                  const SizedBox(height: 10),
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(value: -1, label: Text(tr('ramadan_21'))),
                      ButtonSegment(value: 0, label: Text(tr('ramadan_22'))),
                      ButtonSegment(value: 1, label: Text(tr('ramadan_23'))),
                    ],
                    selected: {r.offset},
                    onSelectionChanged: (s) async {
                      await r.update(offset: s.first);
                      unawaited(_resync());
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _kg(double v) => arNum(v == v.roundToDouble() ? v.round() : double.parse(v.toStringAsFixed(1)));

String _left(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60;
  if (h == 0) return tr('ramadan_24', [arNum(m)]);
  return tr('ramadan_25', [arNum(h), arNum(m)]);
}

class _Hero extends StatelessWidget {
  const _Hero({required this.info, required this.prayer, required this.now});
  final RamadanInfo info;
  final PrayerConfig prayer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white);
    if (!info.inRamadan) {
      return HeroCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(info.daysUntil == 1 ? tr('home_39') : tr('home_40', [arNum(info.daysUntil)]),
                style: white.copyWith(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(tr('ramadan_26', [arNum(info.hYear), gregorianDateText(info.start)]),
                style: white.copyWith(color: Colors.white70)),
            Text(tr('ramadan_27', [arNum(info.days), gregorianDateText(info.eid)]),
                style: white.copyWith(color: Colors.white70, fontSize: 13)),
          ],
        ),
      );
    }
    final today = PrayerService.timesFor(prayer, now);
    DateTime? t(String k) => today?.firstWhere((s) => s.key == k).time;
    final fajr = t('fajr'), maghrib = t('maghrib');
    String? countdown;
    if (fajr != null && maghrib != null) {
      if (now.isBefore(fajr)) {
        countdown = tr('ramadan_28', [_left(fajr.difference(now))]);
      } else if (now.isBefore(maghrib)) {
        countdown = tr('ramadan_29', [_left(maghrib.difference(now))]);
      } else {
        countdown = info.oddNightTonight ? tr('ramadan_30') : tr('ramadan_31');
      }
    }
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('home_38', [arNum(info.day!)]), style: white.copyWith(fontSize: 24, fontWeight: FontWeight.w800)),
          if (info.lastTen)
            Text(tr('ramadan_32'), style: white.copyWith(color: AppColors.goldSoft, fontWeight: FontWeight.w700)),
          if (countdown != null) ...[
            const SizedBox(height: 6),
            Text(countdown, style: white.copyWith(fontSize: 17, fontWeight: FontWeight.w700)),
          ],
          if (fajr != null && maghrib != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _TimeBox(tr('ramadan_33'), fajr.subtract(const Duration(minutes: 10))),
                _TimeBox(tr('ramadan_34'), fajr),
                _TimeBox(tr('ramadan_35'), maghrib),
                _TimeBox(tr('ramadan_36'), t('isha')!),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  const _TimeBox(this.label, this.time);
  final String label;
  final DateTime time;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(timeText(time), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
          ],
        ),
      );
}

class _Tracker extends StatelessWidget {
  const _Tracker({required this.info});
  final RamadanInfo info;
  @override
  Widget build(BuildContext context) {
    final r = context.watch<RamadanController>();
    final cs = Theme.of(context).colorScheme;
    final day = info.day!;
    final done = r.doneOn(info.hYear, day);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in RamadanController.items.entries)
                  FilterChip(
                    label: Text(e.value),
                    selected: done.contains(e.key),
                    onSelected: (_) => r.toggle(info.hYear, day, e.key),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(tr('ramadan_37', [arNum(r.fastedDays(info.hYear)), arNum(info.days)]),
                style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var d = 1; d <= info.days; d++)
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: r.doneOn(info.hYear, d).contains('fast')
                          ? cs.primary
                          : cs.surfaceContainerHighest,
                      border: d == day ? Border.all(color: AppColors.gold, width: 2) : null,
                    ),
                    child: Text(arNum(d),
                        style: TextStyle(
                            fontSize: 11,
                            color: r.doneOn(info.hYear, d).contains('fast') ? cs.onPrimary : cs.onSurface)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KhatmaCard extends StatelessWidget {
  const _KhatmaCard({required this.info});
  final RamadanInfo info;
  @override
  Widget build(BuildContext context) {
    final w = context.watch<QuranWirdController>();
    final cs = Theme.of(context).colorScheme;
    void open() => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranScreen(initialTab: 0)));
    if (w.active) {
      final t = w.today()!;
      return Card(
        child: ListTile(
          leading: Icon(Icons.auto_stories_rounded, color: cs.primary),
          title: Text(t.done ? tr('home_30') : tr('home_31', [arNum(t.from), arNum(t.to)]),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(tr('ramadan_38', [arNum((t.khatmaRatio * 100).floor())])),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: open,
        ),
      );
    }
    final daysLeft = info.inRamadan ? info.days - info.day! + 1 : info.days;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              info.inRamadan
                  ? tr('ramadan_39', [arNum(daysLeft)])
                  : tr('ramadan_40'),
              style: const TextStyle(height: 1.6),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: info.inRamadan
                  ? () async {
                      await w.start(days: daysLeft, startPage: 1);
                      await NotificationService.instance.requestPermission();
                      unawaited(NotificationService.instance.scheduleQuranWird(w));
                      if (context.mounted) open();
                    }
                  : null,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(info.inRamadan ? tr('ramadan_41') : tr('ramadan_42')),
            ),
          ],
        ),
      ),
    );
  }
}

class _Imsakiya extends StatelessWidget {
  const _Imsakiya({required this.info, required this.prayer});
  final RamadanInfo info;
  final PrayerConfig prayer;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const head = TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5);
    Widget cell(String s, {TextStyle? style, int flex = 2}) =>
        Expanded(flex: flex, child: Text(s, textAlign: TextAlign.center, style: style ?? const TextStyle(fontSize: 13)));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: info.inRamadan,
        leading: Icon(Icons.calendar_month_rounded, color: cs.primary),
        title: Text(tr('ramadan_43', [arNum(info.hYear)]), style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(tr('ramadan_44')),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(children: [
              cell(tr('ramadan_45'), style: head, flex: 1),
              cell(tr('ramadan_46'), style: head, flex: 3),
              cell(tr('ramadan_33'), style: head),
              cell(tr('ramadan_34'), style: head),
              cell(tr('ramadan_47'), style: head),
              cell(tr('ramadan_36'), style: head),
            ]),
          ),
          const Divider(height: 1),
          for (var d = 1; d <= info.days; d++)
            Builder(builder: (context) {
              final date = info.dateOf(d);
              final times = PrayerService.timesFor(prayer, date);
              if (times == null) return const SizedBox.shrink();
              DateTime t(String k) => times.firstWhere((s) => s.key == k).time;
              final isToday = info.day == d;
              return Container(
                color: isToday ? AppColors.gold.withValues(alpha: 0.18) : (d.isEven ? cs.surfaceContainerHighest.withValues(alpha: 0.4) : null),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                child: Row(children: [
                  cell(arNum(d), flex: 1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  cell('${arNum(date.day)}/${arNum(date.month)}', flex: 3),
                  cell(timeText(t('fajr').subtract(const Duration(minutes: 10)))),
                  cell(timeText(t('fajr'))),
                  cell(timeText(t('maghrib')), style: TextStyle(fontSize: 13, color: cs.primary, fontWeight: FontWeight.w700)),
                  cell(timeText(t('isha'))),
                ]),
              );
            }),
        ],
      ),
    );
  }
}

class _ZakatSheet extends StatelessWidget {
  const _ZakatSheet();
  @override
  Widget build(BuildContext context) {
    final r = context.watch<RamadanController>();
    final cs = Theme.of(context).colorScheme;
    final kg = r.zakatKg * r.zakatPeople;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('ramadan_6'), style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                tr('ramadan_48'),
                style: TextStyle(height: 1.6, color: cs.onSurface.withValues(alpha: 0.8)),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Text(tr('ramadan_49'), style: TextStyle(fontWeight: FontWeight.w700))),
                  IconButton.outlined(
                    onPressed: r.zakatPeople > 1 ? () => r.update(zakatPeople: r.zakatPeople - 1) : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(arNum(r.zakatPeople),
                        textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                  IconButton.outlined(
                    onPressed: () => r.update(zakatPeople: r.zakatPeople + 1),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(tr('ramadan_50'), style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              SegmentedButton<double>(
                segments: [
                  ButtonSegment(value: 3, label: Text(tr('ramadan_51'))),
                  ButtonSegment(value: 2.5, label: Text(tr('ramadan_52'))),
                ],
                selected: {r.zakatKg},
                onSelectionChanged: (s) => r.update(zakatKg: s.first),
              ),
              const SizedBox(height: 4),
              Text(tr('ramadan_53'),
                  style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.65))),
              const SizedBox(height: 14),
              TextFormField(
                initialValue: r.zakatPricePerKg > 0 ? r.zakatPricePerKg.toString() : '',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: tr('ramadan_54'),
                  helperText: tr('ramadan_55'),
                ),
                onChanged: (v) {
                  final n = double.tryParse(v.trim().replaceAllMapped(
                      RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}').replaceAll('٫', '.'));
                  r.update(zakatPricePerKg: n ?? 0);
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(tr('ramadan_10', [_kg(kg)]), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                    Text(tr('ramadan_56', [arNum(r.zakatPeople), r.zakatPeople == 1 ? tr('ramadan_8') : tr('ramadan_9')])),
                    if (r.zakatPricePerKg > 0)
                      Text(tr('ramadan_57', [arNum((kg * r.zakatPricePerKg).round())]),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(tr('ramadan_58'),
                  style: TextStyle(fontSize: 12, height: 1.6, color: cs.onSurface.withValues(alpha: 0.65))),
            ],
          ),
        ),
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({required this.title, required this.text, required this.source, this.meaning});
  final String title;
  final String text;
  final String source;
  final String? meaning;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.w800, color: cs.primary)),
            const SizedBox(height: 6),
            Text(text,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'Amiri', fontSize: 20, height: 1.8)),
            if (meaning != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 2),
                child: Text(meaning!, style: const TextStyle(fontSize: 14, height: 1.5)),
              ),
            Row(
              children: [
                Expanded(
                    child: Text(source, style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.65)))),
                IconButton(
                  tooltip: tr('mushaf_reader_10'),
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(
                        text: meaning == null ? '$text\n($source)' : '$text\n$meaning\n($source)'));
                    if (context.mounted) showSnack(context, tr('ramadan_59'));
                  },
                ),
                IconButton(
                  tooltip: tr('home_14'),
                  icon: const Icon(Icons.image_rounded, size: 20),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ShareScreen(
                        zekr: Zekr(id: -9000, categoryId: 0, title: title, content: text, repeatCount: 1, source: source),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
