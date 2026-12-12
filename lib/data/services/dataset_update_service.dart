import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Metadata ringan tentang snapshot dataset HF terbaru (hasil HEAD, tanpa
/// mengunduh isi berkas).
class HfDatasetInfo {
  const HfDatasetInfo({
    this.commitHash,
    this.etag,
    this.lastModified,
    this.sizeBytes,
  });

  /// Hash commit HF yang tertangkap dari URL redirect terakhir, bila ada.
  final String? commitHash;

  /// Nilai header ETag dari respons HEAD terakhir (kosakata), bila ada.
  final String? etag;

  /// Nilai header Last-Modified (kosakata), bila ada.
  final String? lastModified;

  /// Ukuran berkas kosakata dalam byte (content-length), bila diketahui.
  final int? sizeBytes;
}

/// Hasil unduhan berkas Parquet terbaru dari Hugging Face.
typedef HfDatasetBytes = ({Uint8List words, Uint8List categories});

/// Layanan unduhan dataset Hugging Face — murni I/O jaringan, tanpa UI/state.
///
/// Dataset publik: ikyyyimut/kamus-kutai (CC BY 4.0) dengan berkas
/// kosakata_lengkap.parquet dan kategori.parquet di root repo.
/// Unduhan hanya terjadi saat pengguna menekan tombol pembaruan secara manual;
/// layanan ini tidak pernah dipanggil otomatis saat aplikasi dibuka.
class DatasetUpdateService {
  DatasetUpdateService({http.Client? client}) : _client = client;

  static const wordsUrl =
      'https://huggingface.co/datasets/ikyyyimut/kamus-kutai/resolve/main/kosakata_lengkap.parquet';
  static const categoriesUrl =
      'https://huggingface.co/datasets/ikyyyimut/kamus-kutai/resolve/main/kategori.parquet';

  /// Batas ukuran per berkas (20 MB). Berkas yang melebihi batas ditolak
  /// sebelum disimpan agar tidak menghabiskan penyimpanan lokal.
  static const maxFileBytes = 20 * 1024 * 1024;

  static const _wordsFileName = 'kosakata_lengkap.parquet';
  static const _categoriesFileName = 'kategori.parquet';

  final http.Client? _client;

  http.Client get _http => _client ?? http.Client();

  bool get _ownsClient => _client == null;

  /// Mengambil metadata snapshot terbaru lewat HEAD (mengikuti redirect HF).
  ///
  /// Hash commit dicoba dibaca dari segmen URL final bila HF menyertakannya;
  /// bila tidak ada, cukup ETag/Last-Modified/content-length yang dipakai.
  /// Melempar [StateError] bila server tidak menjawab 200.
  Future<HfDatasetInfo> checkLatest() async {
    final client = _http;
    try {
      final response = await client.head(Uri.parse(wordsUrl));
      if (response.statusCode != 200) {
        throw StateError(
          'Gagal memeriksa dataset terbaru: server menjawab '
          '${response.statusCode}.',
        );
      }
      final sizeHeader = response.headers['content-length'];
      return HfDatasetInfo(
        commitHash: _commitHashFromRequestUrl(response.request?.url),
        etag: response.headers['etag'],
        lastModified: response.headers['last-modified'],
        sizeBytes: sizeHeader != null ? int.tryParse(sizeHeader) : null,
      );
    } finally {
      if (_ownsClient) client.close();
    }
  }

  /// Mengunduh kedua berkas Parquet terbaru dari HF.
  ///
  /// [onProgress] dipanggil selama unduhan berlansung dengan
  /// (bytesReceived, bytesTotal) untuk berkas yang sedang diunduh;
  /// bytesTotal bisa -1 bila server tidak mengirim content-length.
  ///
  /// Melempar [StateError] (pesan Bahasa Indonesia) bila status HTTP bukan
  /// 200 atau berkas melebihi [maxFileBytes]. Pemanggil wajib memvalidasi
  /// isi berkas (parse) sebelum menerapkannya — lihat
  /// KamusState.updateFromHuggingFace.
  Future<HfDatasetBytes> downloadLatest({
    void Function(int received, int total)? onProgress,
  }) async {
    final client = _http;
    try {
      final words = await _downloadFile(
        client,
        Uri.parse(wordsUrl),
        _wordsFileName,
        onProgress: onProgress,
      );
      final categories = await _downloadFile(
        client,
        Uri.parse(categoriesUrl),
        _categoriesFileName,
        onProgress: onProgress,
      );
      return (words: words, categories: categories);
    } finally {
      if (_ownsClient) client.close();
    }
  }

  Future<Uint8List> _downloadFile(
    http.Client client,
    Uri url,
    String fileName, {
    void Function(int received, int total)? onProgress,
  }) async {
    final request = http.Request('GET', url);
    final response = await client.send(request);
    if (response.statusCode != 200) {
      await _drainQuietly(response);
      throw StateError(
        'Gagal mengunduh dataset: server menjawab ${response.statusCode} '
        'saat mengambil $fileName.',
      );
    }

    final total = response.contentLength ?? -1;
    if (total > maxFileBytes) {
      await _drainQuietly(response);
      throw StateError(
        'Gagal mengunduh dataset: berkas $fileName terlalu besar '
        '(${_formatBytes(total)}, batas ${_formatBytes(maxFileBytes)}).',
      );
    }

    final builder = BytesBuilder(copy: false);
    var received = 0;
    await for (final chunk in response.stream) {
      received += chunk.length;
      if (received > maxFileBytes) {
        throw StateError(
          'Gagal mengunduh dataset: berkas $fileName terlalu besar '
          '(batas ${_formatBytes(maxFileBytes)}).',
        );
      }
      builder.add(chunk);
      onProgress?.call(received, total);
    }
    return builder.takeBytes();
  }

  Future<void> _drainQuietly(http.StreamedResponse response) async {
    try {
      await response.stream.drain<void>();
    } catch (_) {
      // Abaikan: respons gagal sudah dilaporkan lewat kode status.
    }
  }

  /// Mengambil segmen hash commit dari URL final redirect HF bila bentuknya
  /// `/resolve/<hash>/...`; mengembalikan null bila tidak ditemukan.
  static String? _commitHashFromRequestUrl(Uri? url) {
    if (url == null) return null;
    final segments = url.pathSegments;
    for (var i = 0; i < segments.length - 1; i++) {
      if (segments[i] == 'resolve') {
        final hash = segments[i + 1];
        if (hash.isNotEmpty && hash != 'main') return hash;
      }
    }
    return null;
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }
}
