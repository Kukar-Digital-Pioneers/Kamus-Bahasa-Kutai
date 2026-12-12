import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:parquet/parquet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui_kamus_aplikasi/data/services/dataset_update_service.dart';
import 'package:ui_kamus_aplikasi/state/kamus_state.dart';

Uint8List _buildFakeWordsParquet() {
  final schema =
      (ParquetSchemaBuilder()
            ..addBinary('id', utf8: true, nullable: false)
            ..addBinary('kata', utf8: true, nullable: false)
            ..addBinary('arti', utf8: true, nullable: false)
            ..addBinary('kategori', utf8: true, nullable: false))
          .build();

  BinaryColumn col(String name, String value) {
    final encoded = utf8.encode(value);
    return BinaryColumn(
      name: name,
      data: Uint8List.fromList(encoded),
      offsets: Uint32List.fromList([0, encoded.length]),
      validity: Validity(1, allValid: true),
      isUtf8: true,
    );
  }

  final table = ParquetTable(
    schema: schema,
    columns: [
      col('id', 'hfuji'),
      col('kata', 'Hfuji'),
      col('arti', 'Kata uji Hugging Face'),
      col('kategori', 'umum'),
    ],
    numRows: 1,
  );
  return writeParquetTable(table);
}

Uint8List _buildFakeCategoriesParquet() {
  final schema =
      (ParquetSchemaBuilder()
            ..addBinary('id', utf8: true, nullable: false)
            ..addBinary('nama', utf8: true, nullable: false))
          .build();

  BinaryColumn col(String name, String value) {
    final encoded = utf8.encode(value);
    return BinaryColumn(
      name: name,
      data: Uint8List.fromList(encoded),
      offsets: Uint32List.fromList([0, encoded.length]),
      validity: Validity(1, allValid: true),
      isUtf8: true,
    );
  }

  final table = ParquetTable(
    schema: schema,
    columns: [col('id', 'umum'), col('nama', 'Umum')],
    numRows: 1,
  );
  return writeParquetTable(table);
}

MockClient _fakeHfClient({
  Uint8List? wordsBytes,
  Uint8List? categoriesBytes,
  int statusCode = 200,
}) {
  final words = wordsBytes ?? _buildFakeWordsParquet();
  final categories = categoriesBytes ?? _buildFakeCategoriesParquet();
  return MockClient((request) async {
    if (request.url.path.endsWith('kosakata_lengkap.parquet')) {
      return http.Response.bytes(words, statusCode);
    }
    if (request.url.path.endsWith('kategori.parquet')) {
      return http.Response.bytes(categories, statusCode);
    }
    return http.Response('tidak ditemukan', 404);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('downloadLatest mengunduh kedua berkas Parquet dari HF', () async {
    final words = _buildFakeWordsParquet();
    final categories = _buildFakeCategoriesParquet();
    final service = DatasetUpdateService(
      client: _fakeHfClient(wordsBytes: words, categoriesBytes: categories),
    );

    final progress = <(int, int)>[];
    final result = await service.downloadLatest(
      onProgress: (received, total) => progress.add((received, total)),
    );

    expect(result.words, words);
    expect(result.categories, categories);
    expect(progress, isNotEmpty);
    for (final (received, total) in progress) {
      if (total > 0) expect(received, lessThanOrEqualTo(total));
    }
  });

  test('checkLatest membaca ETag dan content-length via HEAD', () async {
    final client = MockClient((request) async {
      expect(request.method, 'HEAD');
      return http.Response.bytes(
        Uint8List(0),
        200,
        headers: {'etag': '"abc123"', 'content-length': '123456'},
      );
    });
    final service = DatasetUpdateService(client: client);

    final info = await service.checkLatest();

    expect(info.etag, '"abc123"');
    expect(info.sizeBytes, 123456);
  });

  test('downloadLatest menolak berkas yang melebihi batas ukuran', () async {
    final client = MockClient.streaming((request, bodyStream) async {
      return http.StreamedResponse(
        Stream<List<int>>.value(const <int>[]),
        200,
        contentLength: DatasetUpdateService.maxFileBytes + 1,
      );
    });
    final service = DatasetUpdateService(client: client);

    await expectLater(
      service.downloadLatest(),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('terlalu besar'),
        ),
      ),
    );
  });

  test(
    'updateFromHuggingFace mengganti entri dan kategori aktif saat sukses',
    () async {
      SharedPreferences.setMockInitialValues({});
      final state = KamusState();
      addTearDown(state.dispose);
      await state.load();
      final bundledCount = state.entries.length;
      expect(bundledCount, greaterThanOrEqualTo(1600));

      final service = DatasetUpdateService(client: _fakeHfClient());
      await state.updateFromHuggingFace(service: service);

      expect(state.entries.length, 1);
      expect(state.entries.first.id, 'hfuji');
      expect(state.categories.length, 1);
      expect(state.categories.first.id, 'umum');
      expect(state.hasCustomWords, isTrue);
      expect(state.hasCustomCategories, isTrue);
      expect(state.customWordsName, startsWith('HF '));
      expect(state.customCategoriesName, startsWith('HF '));

      // Byte yang tersimpan terbaca oleh instance baru (persist round-trip).
      final reloaded = KamusState();
      addTearDown(reloaded.dispose);
      await reloaded.load();
      expect(reloaded.entries.length, 1);
      expect(reloaded.entries.first.id, 'hfuji');
    },
  );

  test(
    'updateFromHuggingFace membiarkan kamus aktif utuh saat HTTP 500',
    () async {
      SharedPreferences.setMockInitialValues({});
      final state = KamusState();
      addTearDown(state.dispose);
      await state.load();
      final originalCount = state.entries.length;
      final originalFirstId = state.entries.first.id;

      final service = DatasetUpdateService(
        client: _fakeHfClient(statusCode: 500),
      );

      await expectLater(
        state.updateFromHuggingFace(service: service),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('500'),
          ),
        ),
      );
      expect(state.entries.length, originalCount);
      expect(state.entries.first.id, originalFirstId);
      expect(state.hasCustomWords, isFalse);
      expect(state.hasCustomCategories, isFalse);
    },
  );

  test(
    'updateFromHuggingFace membiarkan kamus aktif utuh saat byte tidak valid',
    () async {
      SharedPreferences.setMockInitialValues({});
      final state = KamusState();
      addTearDown(state.dispose);
      await state.load();
      final originalCount = state.entries.length;

      final garbage = Uint8List.fromList([1, 2, 3, 4, 5]);
      final service = DatasetUpdateService(
        client: _fakeHfClient(wordsBytes: garbage, categoriesBytes: garbage),
      );

      await expectLater(
        state.updateFromHuggingFace(service: service),
        throwsA(anything),
      );
      expect(state.entries.length, originalCount);
      expect(state.hasCustomWords, isFalse);
      expect(state.hasCustomCategories, isFalse);
    },
  );
}
