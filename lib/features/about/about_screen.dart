import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/widgets/common_widgets.dart';
import '../../state/kamus_state.dart';
import '../history/history_screen.dart';
import 'suggestions_screen.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, required this.state});
  final KamusState state;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  bool _swappingData = false;

  Future<void> _pickAndHotswap({required bool isCategories}) async {
    final state = widget.state;
    if (_swappingData || state.isUpdatingData) return;
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['parquet'],
      );
      if (file == null) return;
      final bytes = await file.xFile.readAsBytes();
      if (bytes.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Berkas Parquet tidak dapat dibaca.')),
          );
        }
        return;
      }

      setState(() => _swappingData = true);
      if (isCategories) {
        await state.hotswapCategoriesParquet(bytes, fileName: file.name);
      } else {
        await state.hotswapWordsParquet(bytes, fileName: file.name);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isCategories
                  ? 'Kategori diperbarui dari ${file.name} (${state.categories.length} kategori).'
                  : 'Kosakata diperbarui dari ${file.name} (${state.entries.length} kata).',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat Parquet: $error')));
      }
    } finally {
      if (mounted) setState(() => _swappingData = false);
    }
  }

  Future<void> _updateFromHuggingFace() async {
    final state = widget.state;
    if (_swappingData || state.isUpdatingData) return;

    setState(() => _swappingData = true);
    try {
      await state.updateFromHuggingFace();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Dataset diperbarui dari Hugging Face '
              '(${state.entries.length} kata, ${state.categories.length} kategori).',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal memperbarui dataset: $error '
              'Kamus aktif tidak berubah.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _swappingData = false);
    }
  }

  Future<void> _resetData() async {
    final state = widget.state;
    final confirmed = await confirmDestructiveAction(
      context,
      title: 'Kembalikan data bawaan?',
      message:
          'Berkas Parquet kustom yang sedang aktif akan dihapus dan diganti dengan data bawaan aplikasi.',
      confirmLabel: 'Kembalikan',
    );
    if (!confirmed) return;

    setState(() => _swappingData = true);
    try {
      await state.resetToBundledData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data kamus dikembalikan ke berkas Parquet bawaan.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _swappingData = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final colors = Theme.of(context).colorScheme;
    return ResponsiveContent(
      maxWidth: 860,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.auto_stories_rounded,
                  size: 42,
                  color: colors.onPrimary,
                ),
                const SizedBox(height: 10),
                Text(
                  'Kata Punya Cerita',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Arsip leksikon Kalimantan Timur',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onPrimary.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const PageIntro(
            eyebrow: 'Dokumentasi terbuka',
            title: 'Tentang & Pengaturan',
            subtitle:
                'Ruang digital untuk mengenal, merawat, dan mempelajari kosakata bahasa Kutai, lengkap dengan pengaturan tampilan dan data kamus di perangkat ini.',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.history_edu_rounded, color: colors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Bahasa menyimpan cerita',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Kamus Bahasa Kutai adalah prototipe dokumentasi digital untuk memperkenalkan kosakata, ungkapan, contoh pemakaian, dan ragam dialek Kutai. Data awal disimpan terpisah dari tampilan agar mudah dikembangkan dan diperiksa kembali.',
                    style: TextStyle(height: 1.6),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Catatan: makna serta contoh kata perlu diverifikasi bersama penutur lokal sebelum dijadikan rujukan resmi.',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bantu perkaya kamus',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Punya kata atau ungkapan lain? Simpan usulan kosakata di perangkat untuk ditinjau kemudian.',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            showWordSuggestionDialog(context, state),
                        icon: const Icon(Icons.add_comment_rounded),
                        label: const Text('Usulkan kosakata'),
                      ),
                      ListenableBuilder(
                        listenable: state,
                        builder: (context, _) {
                          if (state.suggestions.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SuggestionsScreen(state: state),
                              ),
                            ),
                            icon: const Icon(Icons.list_alt_rounded),
                            label: Text(
                              'Kelola ${state.suggestions.length} usulan lokal',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeading('Pengaturan'),
          ListenableBuilder(
            listenable: state,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeading(
                  'Jejak penjelajahan',
                  action: 'Lihat riwayat',
                  onAction: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => HistoryScreen(state: state),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(
                      context,
                    ).scale(1.0);
                    final isNarrow =
                        constraints.maxWidth < 360 || textScale >= 1.6;
                    final cards = [
                      _MetricCard(
                        number: '${state.favoriteIds.length}',
                        label: 'Kata favorit',
                        icon: Icons.bookmark_rounded,
                      ),
                      _MetricCard(
                        number: '${state.historyIds.length}',
                        label: 'Dibuka',
                        icon: Icons.menu_book_rounded,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => HistoryScreen(state: state),
                          ),
                        ),
                        tooltip: 'Lihat riwayat penjelajahan',
                      ),
                      _MetricCard(
                        number: '${state.suggestions.length}',
                        label: 'Usulan lokal',
                        icon: Icons.lightbulb_outline_rounded,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SuggestionsScreen(state: state),
                          ),
                        ),
                        tooltip: 'Kelola usulan lokal',
                      ),
                    ];

                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          cards[0],
                          const SizedBox(height: 8),
                          cards[1],
                          const SizedBox(height: 8),
                          cards[2],
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 8),
                        Expanded(child: cards[1]),
                        const SizedBox(width: 8),
                        Expanded(child: cards[2]),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.dark_mode_outlined,
                      color: colors.primary,
                    ),
                    title: const Text('Tema gelap'),
                    subtitle: const Text(
                      'Simpan preferensi tampilan di perangkat ini',
                    ),
                    trailing: Switch(
                      value: state.isDarkMode,
                      onChanged: state.setDarkMode,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const SectionHeading('Perbarui dataset (Hugging Face)'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.cloud_download_outlined,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Unduh dari Hugging Face',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (_swappingData || state.isUpdatingData)
                              const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Unduh snapshot kosakata terbaru dari Hugging Face '
                          '(ikyyyimut/kamus-kutai). Unduhan hanya terjadi saat '
                          'Anda menekan tombol di bawah — aplikasi tidak pernah '
                          'mengambil data otomatis saat dibuka. Bila unduhan '
                          'atau validasi gagal, kamus aktif tidak berubah.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.45,
                              ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: (_swappingData || state.isUpdatingData)
                              ? null
                              : _updateFromHuggingFace,
                          icon: (_swappingData || state.isUpdatingData)
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.cloud_download_rounded),
                          label: const Text('Periksa & perbarui dari HF'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const SectionHeading('Data kamus (Parquet)'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.storage_rounded, color: colors.primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${state.entries.length} kosakata · ${state.categories.length} kategori',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (_swappingData || state.isUpdatingData)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kosakata: ${state.hasCustomWords ? (state.customWordsName ?? 'Kustom') : 'Bawaan (.parquet)'}\n'
                          'Kategori: ${state.hasCustomCategories ? (state.customCategoriesName ?? 'Kustom') : 'Bawaan (.parquet)'}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.45,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kolom wajib kosakata: id, kata, arti. Kolom wajib kategori: id, nama.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: (_swappingData || state.isUpdatingData)
                                  ? null
                                  : () => _pickAndHotswap(isCategories: false),
                              icon: const Icon(Icons.swap_horiz_rounded),
                              label: const Text('Ganti kosakata (.parquet)'),
                            ),
                            OutlinedButton.icon(
                              onPressed: (_swappingData || state.isUpdatingData)
                                  ? null
                                  : () => _pickAndHotswap(isCategories: true),
                              icon: const Icon(Icons.category_outlined),
                              label: const Text('Ganti kategori (.parquet)'),
                            ),
                            if (state.hasCustomWords ||
                                state.hasCustomCategories)
                              TextButton.icon(
                                onPressed:
                                    (_swappingData || state.isUpdatingData)
                                    ? null
                                    : _resetData,
                                icon: const Icon(Icons.restore_rounded),
                                label: const Text('Kembalikan data bawaan'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Kamus Bahasa Kutai · Edisi Flutter · Data Apache Parquet',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.number,
    required this.label,
    required this.icon,
    this.onTap,
    this.tooltip,
  });

  final String number;
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Column(
        children: [
          Icon(icon, color: colors.secondary, size: 20),
          const SizedBox(height: 7),
          Text(
            number,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );

    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: content,
            )
          : content,
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: card);
    }
    return card;
  }
}
