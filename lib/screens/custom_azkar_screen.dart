import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/zekr_tile.dart';
import 'reader_screen.dart';
import '../l10n/lang.dart';

/// The user's own azkar. Always labelled as user-added, separate from verified content.
class CustomAzkarScreen extends StatelessWidget {
  const CustomAzkarScreen({super.key});

  Future<void> _edit(BuildContext context, [Zekr? z]) async {
    final title = TextEditingController(text: z?.title ?? '');
    final content = TextEditingController(text: z?.content ?? '');
    final repeat = TextEditingController(text: '${z?.repeatCount ?? 1}');
    final formKey = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(z == null ? tr('custom_azkar_1') : tr('custom_azkar_2')),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: title,
                  decoration: InputDecoration(labelText: tr('custom_azkar_3')),
                  validator: (v) => (v ?? '').trim().isEmpty ? tr('custom_azkar_4') : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: content,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(labelText: tr('custom_azkar_5')),
                  validator: (v) => (v ?? '').trim().isEmpty ? tr('custom_azkar_6') : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: repeat,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: tr('custom_azkar_7')),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    return (n == null || n < 1 || n > 10000) ? tr('custom_azkar_8') : null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('custom_azkar_9'))),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: Text(tr('custom_azkar_10')),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final state = context.read<AppState>();
    final n = int.parse(repeat.text.trim());
    if (z == null) {
      await state.db.addCustomZekr(title.text.trim(), content.text.trim(), n);
    } else {
      await state.db.updateCustomZekr(z.id, title.text.trim(), content.text.trim(), n);
    }
    await state.reloadCustom();
  }

  Future<void> _delete(BuildContext context, Zekr z) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('custom_azkar_11')),
        content: Text(tr('custom_azkar_12', [z.title])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('custom_azkar_9'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('custom_azkar_13'))),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final state = context.read<AppState>();
    await state.db.deleteCustomZekr(z.id);
    await state.reloadCustom();
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<AppState>().customAzkar;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('categories_4')),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: tr('custom_azkar_14'),
              icon: const Icon(Icons.play_arrow_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ReaderScreen.list(title: tr('categories_4'), azkar: items, counterKey: 'custom'),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(tr('custom_azkar_15')),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cs.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                      tr('custom_azkar_16'),
                      style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyState(
                    icon: Icons.edit_note_rounded,
                    text: tr('custom_azkar_17'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => ZekrTile(
                      zekr: items[i],
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) =>
                            v == 'edit' ? _edit(context, items[i]) : _delete(context, items[i]),
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'edit', child: Text(tr('custom_azkar_18'))),
                          PopupMenuItem(value: 'delete', child: Text(tr('custom_azkar_13'))),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
