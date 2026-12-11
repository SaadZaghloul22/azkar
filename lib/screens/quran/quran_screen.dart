import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/arabic.dart';
import '../../core/theme.dart';
import '../../data/quran.dart';
import '../../services/notifications.dart';
import '../../state/quran_wird.dart';
import '../../widgets/common.dart';
import 'mushaf_reader.dart';
import 'quran_search.dart';
import '../../l10n/lang.dart';

/// المصحف: three tabs — ورد القرآن (the khatma), الفهرس (surahs / juz), العلامات.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  late final Future<Quran> _quran = Quran.load();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('more_5')),
          actions: [
            IconButton(
              tooltip: tr('quran_1'),
              icon: const Icon(Icons.search_rounded),
              onPressed: () async {
                final q = await _quran;
                if (!context.mounted) return;
                Navigator.push(context, MaterialPageRoute(builder: (_) => QuranSearchScreen(quran: q)));
              },
            ),
          ],
          bottom: TabBar(tabs: [
            Tab(text: tr('home_3')),
            Tab(text: tr('quran_2')),
            Tab(text: tr('quran_3')),
          ]),
        ),
        body: FutureBuilder<Quran>(
          future: _quran,
          builder: (context, snap) {
            if (snap.hasError) {
              return EmptyState(icon: Icons.error_outline_rounded, text: tr('quran_4'));
            }
            final q = snap.data;
            if (q == null) return const _Skeleton();
            return TabBarView(children: [
              WirdTab(quran: q),
              _IndexTab(quran: q),
              _BookmarksTab(quran: q),
            ]);
          },
        ),
      ),
    );
  }
}

/// Opens the reader at [page]; loads the Quran first if needed.
Future<void> openMushaf(BuildContext context, int page, {bool wird = false, int? highlightAyah}) async {
  final q = await Quran.load();
  if (!context.mounted) return;
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => MushafReader(quran: q, initialPage: page, wirdMode: wird, highlightAyah: highlightAyah),
    ),
  );
}

/// Opens Surat al-Kahf (from the Friday reminder).
Future<void> openKahf(BuildContext context) async {
  final q = await Quran.load();
  if (!context.mounted) return;
  await openMushaf(context, q.surahStartPage(18));
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double h) => Container(
          height: h,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(16)),
        );
    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      children: [bar(170), bar(90), bar(64), bar(64), bar(64)],
    );
  }
}

// ======================================================================= wird

class WirdTab extends StatelessWidget {
  const WirdTab({super.key, required this.quran});
  final Quran quran;

  @override
  Widget build(BuildContext context) {
    final w = context.watch<QuranWirdController>();
    return w.active ? _ActiveWird(quran: quran) : _WirdSetup(quran: quran);
  }
}

class _WirdSetup extends StatefulWidget {
  const _WirdSetup({required this.quran});
  final Quran quran;
  @override
  State<_WirdSetup> createState() => _WirdSetupState();
}

class _WirdSetupState extends State<_WirdSetup> {
  static const _choices = [7, 10, 15, 20, 30, 40, 60, 90];
  int _days = 30;
  bool _fromCurrent = false;

  String _perDay(int days, int startPage) {
    final pages = (KhatmaPlan.lastPage - startPage + 1) / days;
    if (startPage == 1 && 30 % days == 0) {
      final juz = 30 ~/ days;
      return juz == 1 ? tr('quran_5') : tr('quran_6', [arNum(juz)]);
    }
    return tr('quran_7', [arNum(pages.ceil())]);
  }

  Future<void> _customDays() async {
    final ctrl = TextEditingController(text: '$_days');
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('quran_8')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: tr('quran_9')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('custom_azkar_9'))),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(ctrl.text.trim().replaceAllMapped(
                  RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}'));
              Navigator.pop(ctx, n);
            },
            child: Text(tr('quran_10')),
          ),
        ],
      ),
    );
    if (v != null && v >= 1 && v <= 365) setState(() => _days = v);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.watch<QuranWirdController>();
    final cs = Theme.of(context).colorScheme;
    final startPage = _fromCurrent ? w.lastPage : 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        HeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('quran_11'),
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                w.khatmas > 0
                    ? tr('quran_12', [arNum(w.khatmas), w.khatmas == 1 ? tr('quran_13') : tr('quran_14')])
                    : tr('quran_15'),
                style: const TextStyle(color: Colors.white70, height: 1.6),
              ),
            ],
          ),
        ),
        SectionTitle(tr('quran_16')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in _choices)
              ChoiceChip(
                label: Text(tr('quran_17', [arNum(d)])),
                selected: _days == d,
                onSelected: (_) => setState(() => _days = d),
              ),
            ChoiceChip(
              label: Text(_choices.contains(_days) ? tr('quran_18') : tr('quran_17', [arNum(_days)])),
              selected: !_choices.contains(_days),
              onSelected: (_) => _customDays(),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: Icon(Icons.menu_book_rounded, color: cs.primary),
            title: Text(_perDay(_days, startPage), style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(tr('quran_19', [gregorianDateText(DateTime.now().add(Duration(days: _days - 1)))])),
          ),
        ),
        if (w.lastPage > 1) ...[
          SectionTitle(tr('quran_20')),
          Card(
            child: RadioGroup<bool>(
              groupValue: _fromCurrent,
              onChanged: (v) => setState(() => _fromCurrent = v ?? false),
              child: Column(
                children: [
                  RadioListTile<bool>(
                    value: false,
                    title: Text(tr('quran_21')),
                  ),
                  RadioListTile<bool>(
                    value: true,
                    title: Text(tr('quran_22', [arNum(w.lastPage)])),
                    subtitle: Text(tr('mushaf_reader_12', [widget.quran.surahOfPage(w.lastPage).title])),
                  ),
                ],
              ),
            ),
          ),
        ],
        SectionTitle(tr('more_2')),
        _ReminderCard(),
        const SizedBox(height: 20),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () async {
            await w.start(days: _days, startPage: startPage);
            await NotificationService.instance.requestPermission();
            unawaited(NotificationService.instance.scheduleQuranWird(w));
          },
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(tr('quran_23'), style: TextStyle(fontSize: 17)),
        ),
      ],
    );
  }
}

class _ReminderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final w = context.watch<QuranWirdController>();
    final t = DateTime(2000, 1, 1, w.remindHour, w.remindMinute);
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_rounded),
            title: Text(tr('quran_24')),
            value: w.remind,
            onChanged: (v) async {
              await w.setReminder(on: v);
              if (v) await NotificationService.instance.requestPermission();
              unawaited(NotificationService.instance.scheduleQuranWird(w));
            },
          ),
          if (w.remind)
            ListTile(
              leading: const Icon(Icons.schedule_rounded),
              title: Text(tr('quran_25')),
              trailing: Text(timeText(t), style: const TextStyle(fontWeight: FontWeight.w700)),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: w.remindHour, minute: w.remindMinute),
                );
                if (picked == null) return;
                await w.setReminder(on: true, hour: picked.hour, minute: picked.minute);
                unawaited(NotificationService.instance.scheduleQuranWird(w));
              },
            ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.wb_sunny_outlined),
            title: Text(tr('quran_26')),
            subtitle: Text(w.kahf
                ? tr('quran_27', [timeText(DateTime(2000, 1, 1, w.kahfHour, w.kahfMinute))])
                : tr('quran_28')),
            value: w.kahf,
            onChanged: (v) async {
              await w.setKahf(on: v);
              if (v) await NotificationService.instance.requestPermission();
              unawaited(NotificationService.instance.scheduleQuranWird(w));
            },
          ),
          if (w.kahf)
            ListTile(
              leading: const Icon(Icons.schedule_rounded),
              title: Text(tr('quran_29')),
              trailing: Text(timeText(DateTime(2000, 1, 1, w.kahfHour, w.kahfMinute)),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: w.kahfHour, minute: w.kahfMinute),
                );
                if (picked == null) return;
                await w.setKahf(on: true, hour: picked.hour, minute: picked.minute);
                unawaited(NotificationService.instance.scheduleQuranWird(w));
              },
            ),
        ],
      ),
    );
  }
}

class _ActiveWird extends StatelessWidget {
  const _ActiveWird({required this.quran});
  final Quran quran;

  @override
  Widget build(BuildContext context) {
    final w = context.watch<QuranWirdController>();
    final plan = w.plan!;
    final t = w.today()!;
    final cs = Theme.of(context).colorScheme;
    final fromSurah = quran.surahOfPage(t.from).title;
    final toSurah = quran.surahs[quran.surahOf(quran.pageLastAyah(t.to)) - 1].title;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        HeroCard(
          child: Row(
            children: [
              ProgressRing(
                value: t.khatmaRatio,
                size: 92,
                color: AppColors.goldSoft,
                track: Colors.white24,
                child: Text(tr('home_15', [arNum((t.khatmaRatio * 100).floor())]),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('home_33', [arNum(t.day), arNum(t.days)]),
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(tr('quran_30', [arNum(t.progress), arNum(KhatmaPlan.lastPage)]),
                        style: const TextStyle(color: Colors.white70)),
                    Text(tr('quran_31', [gregorianDateText(plan.endDate)]),
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ),
        ),
        SectionTitle(tr('quran_32')),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: t.done
                ? Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: cs.primary, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('mushaf_reader_21'),
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                            Text(tr('quran_33', [arNum(t.progress + 1)])),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(tr('quran_34', [arNum(t.from), arNum(t.to)]),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                        fromSurah == toSurah
                            ? tr('quran_35', [fromSurah, arNum(t.pages)])
                            : tr('quran_36', [fromSurah, toSurah, arNum(t.pages)]),
                        style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7)),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        onPressed: () {
                          final resume = w.lastPage >= t.from && w.lastPage <= t.to ? w.lastPage : t.from;
                          openMushaf(context, resume, wird: true);
                        },
                        icon: const Icon(Icons.auto_stories_rounded),
                        label: Text(w.lastPage > t.from && w.lastPage <= t.to ? tr('quran_37') : tr('quran_38')),
                      ),
                    ],
                  ),
          ),
        ),
        if (t.behind > 0) ...[
          const SizedBox(height: 8),
          Card(
            color: cs.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(tr('quran_39', [arNum(t.behind)]),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(tr('quran_40')),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await w.reschedule();
                        unawaited(NotificationService.instance.scheduleQuranWird(w));
                        if (context.mounted) showSnack(context, tr('quran_41'));
                      },
                      icon: const Icon(Icons.event_repeat_rounded),
                      label: Text(tr('quran_42')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _Stat(icon: Icons.local_fire_department_rounded, value: arNum(w.streak), label: tr('quran_43'))),
            const SizedBox(width: 10),
            Expanded(child: _Stat(icon: Icons.menu_book_rounded, value: arNum(w.pagesToday), label: tr('quran_44'))),
            const SizedBox(width: 10),
            Expanded(child: _Stat(icon: Icons.workspace_premium_rounded, value: arNum(w.khatmas), label: tr('quran_14'))),
          ],
        ),
        SectionTitle(tr('more_2')),
        _ReminderCard(),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(tr('quran_45')),
                content: Text(tr('quran_46')),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('quran_47'))),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('quran_48'))),
                ],
              ),
            );
            if (ok != true) return;
            await w.stop();
            unawaited(NotificationService.instance.scheduleQuranWird(w));
          },
          icon: const Icon(Icons.stop_circle_outlined),
          label: Text(tr('quran_49')),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: cs.primary),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            Text(label, style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.7))),
          ],
        ),
      ),
    );
  }
}

// ====================================================================== index

class _IndexTab extends StatefulWidget {
  const _IndexTab({required this.quran});
  final Quran quran;
  @override
  State<_IndexTab> createState() => _IndexTabState();
}

class _IndexTabState extends State<_IndexTab> {
  bool _juz = false;
  String _query = '';
  late final List<String> _normNames = widget.quran.surahs
      .map((s) => '${normalizeArabic(s.name)} ${surahLatin[s.number - 1].toLowerCase()}')
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final q = widget.quran;
    final w = context.watch<QuranWirdController>();
    final cs = Theme.of(context).colorScheme;
    final nq = normalizeArabic(_query).toLowerCase();
    final surahs = [
      for (var i = 0; i < q.surahs.length; i++)
        if (nq.isEmpty || _normNames[i].contains(nq) || '${i + 1}' == _query.trim()) q.surahs[i],
    ];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList.list(children: [
            Card(
              color: cs.primaryContainer,
              child: ListTile(
                leading: Icon(Icons.auto_stories_rounded, color: cs.onPrimaryContainer),
                title: Text(tr('quran_50'), style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(tr('quran_51', [arNum(w.lastPage), q.surahOfPage(w.lastPage).title])),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => openMushaf(context, w.lastPage),
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(tr('quran_52')), icon: Icon(Icons.list_rounded)),
                ButtonSegment(value: true, label: Text(tr('quran_53')), icon: Icon(Icons.layers_rounded)),
              ],
              selected: {_juz},
              onSelectionChanged: (s) => setState(() => _juz = s.first),
            ),
            if (!_juz) ...[
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: tr('quran_54'),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ],
            const SizedBox(height: 4),
          ]),
        ),
        if (_juz)
          SliverList.builder(
            itemCount: Quran.juzCount,
            itemBuilder: (context, i) {
              final page = q.juzStartPage(i + 1);
              final s = q.surahOfPage(page);
              return ListTile(
                leading: _Num(i + 1),
                title: Text(tr('mushaf_reader_26', [arNum(i + 1)]), style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(tr('quran_55', [s.title])),
                trailing: Text(tr('quran_56', [arNum(page)])),
                onTap: () => openMushaf(context, page),
              );
            },
          )
        else if (surahs.isEmpty)
          SliverToBoxAdapter(
              child: Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text(tr('quran_57'))),
          ))
        else
          SliverList.builder(
            itemCount: surahs.length,
            itemBuilder: (context, i) {
              final s = surahs[i];
              final page = q.surahStartPage(s.number);
              return ListTile(
                leading: _Num(s.number),
                title: Text(tr('mushaf_reader_12', [s.title]), style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(tr('quran_58', [s.meccan ? tr('mushaf_reader_27') : tr('mushaf_reader_28'), arNum(s.ayahs)])),
                trailing: Text(tr('quran_56', [arNum(page)])),
                onTap: () => openMushaf(context, page),
              );
            },
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _Num extends StatelessWidget {
  const _Num(this.n);
  final int n;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.gold, width: 1.5),
        color: cs.primary.withValues(alpha: 0.06),
      ),
      child: Text(arNum(n), style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

// ================================================================== bookmarks

class _BookmarksTab extends StatelessWidget {
  const _BookmarksTab({required this.quran});
  final Quran quran;
  @override
  Widget build(BuildContext context) {
    final w = context.watch<QuranWirdController>();
    final pages = w.bookmarks.toList()..sort();
    final ayat = w.ayahMarks.toList()..sort();
    if (pages.isEmpty && ayat.isEmpty) {
      return EmptyState(
        icon: Icons.bookmark_border_rounded,
        text: tr('quran_59'),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (ayat.isNotEmpty) ...[
          Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: SectionTitle(tr('quran_60'))),
          for (final id in ayat)
            ListTile(
              leading: const Icon(Icons.format_quote_rounded, color: AppColors.gold),
              title: Text(quran.shareText(id),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 17, height: 1.8)),
              subtitle: Text(tr('mushaf_reader_4', [quran.reference(id), arNum(quran.pageOf(id))])),
              trailing: IconButton(
                tooltip: tr('quran_61'),
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => w.toggleAyahMark(id),
              ),
              onTap: () => openMushaf(context, quran.pageOf(id), highlightAyah: id),
            ),
        ],
        if (pages.isNotEmpty) ...[
          Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: SectionTitle(tr('quran_62'))),
          for (final p in pages)
            ListTile(
              leading: const Icon(Icons.bookmark_rounded, color: AppColors.gold),
              title: Text(tr('quran_63', [arNum(p)]), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(tr('quran_64', [quran.surahOfPage(p).title, arNum(quran.juzOfPage(p))])),
              trailing: IconButton(
                tooltip: tr('quran_61'),
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => w.toggleBookmark(p),
              ),
              onTap: () => openMushaf(context, p),
            ),
        ],
      ],
    );
  }
}
