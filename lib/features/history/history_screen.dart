import 'package:flutter/material.dart';

import '../../core/widgets/common_widgets.dart';
import '../../data/models/dictionary_entry.dart';
import '../../state/kamus_state.dart';
import '../dictionary/detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.state});
  final KamusState state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder<List<String>>(
      valueListenable: state.historyIdsNotifier,
      builder: (context, _, _) {
        final items = state.history;
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Riwayat penjelajahan',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              if (items.isNotEmpty)
                TextButton(
                  onPressed: () => clearHistoryWithUndo(context, state),
                  child: const Text('Hapus semua'),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: ResponsiveContent(
            maxWidth: 820,
            child: items.isEmpty
                ? const Center(
                    child: EmptyState(
                      title: 'Belum ada riwayat',
                      message: 'Kata yang dibuka akan tercatat di sini.',
                      icon: Icons.history_rounded,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final DictionaryEntry entry = items[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colors.secondaryContainer,
                            child: Icon(
                              Icons.menu_book_rounded,
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                          title: Text(
                            entry.word,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            entry.meaning,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: 'Hapus ${entry.word} dari riwayat',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => state.removeHistoryItem(entry.id),
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  DetailScreen(state: state, entry: entry),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
