import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/zekr_tile.dart';
import '../l10n/lang.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  int? _category;
  List<Zekr> _results = [];
  bool _searched = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), _run);
  }

  Future<void> _run() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty && _category == null) {
      setState(() {
        _results = [];
        _searched = false;
      });
      return;
    }
    final state = context.read<AppState>();
    final r = await state.db.search(q, categoryId: _category);
    // Readers of other languages can also search the meanings and transliterations.
    if (!Lang.isAr && q.isNotEmpty) {
      final lq = q.toLowerCase();
      final seen = {for (final z in r) z.id};
      for (final z in state.allAzkar) {
        if (seen.contains(z.id)) continue;
        if (_category != null && z.categoryId != _category) continue;
        if (ContentTr.searchText(z).contains(lq)) r.add(z);
      }
    }
    if (mounted) {
      setState(() {
        _results = r;
        _searched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<AppState>().categories;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: tr('search_1'),
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_ctrl.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _ctrl.clear();
                _run();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(tr('search_2')),
                    selected: _category == null,
                    onSelected: (_) {
                      setState(() => _category = null);
                      _run();
                    },
                  ),
                ),
                for (final c in cats)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(c.title),
                      selected: _category == c.id,
                      onSelected: (_) {
                        setState(() => _category = c.id);
                        _run();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: !_searched
                ? EmptyState(
                    icon: Icons.search_rounded,
                    text: tr('search_3'))
                : _results.isEmpty
                    ? EmptyState(icon: Icons.search_off_rounded, text: tr('quran_search_2'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: _results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => ZekrTile(zekr: _results[i]),
                      ),
          ),
        ],
      ),
    );
  }
}
