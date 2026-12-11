# Kamus Bahasa Kutai: Flutter

Versi Flutter dari prototipe [ciel-15/ui-kamus-aplikasi](https://github.com/ciel-15/ui-kamus-aplikasi). UI dibangun ulang dengan widget Flutter, sedangkan struktur kosakata dan kategori tetap disimpan dalam format Apache Parquet.

> **Platform: Android-first.** Android adalah satu-satunya platform yang dikirim dari repo ini. Platform lain (iOS/web/desktop) berada di luar cakupan repo dan tidak dibangun di sini.

> Catatan data: snapshot dataset jadi ter-bundle berisi 4.974 entri dalam 8 kategori (diambil dari pipeline `~/Kutai2Indo`, lihat bagian Dataset), bukan database linguistik yang sudah diverifikasi. Tinjau arti, ejaan, dialek, dan contoh dengan penutur bahasa Kutai sebelum digunakan sebagai referensi resmi.

## Fitur

- Beranda, pencarian kamus, filter kategori dan huruf, detail kata, kategori, favorit, tentang & pengaturan, dan riwayat.
- Kosakata dan kategori dibaca dari aset Apache Parquet (`assets/data/kosakata_lengkap.parquet` dan `assets/data/kategori.parquet`).
- Latihan kartu kosakata (`Latih kosakata`) dan pengelolaan usulan kosakata lokal.
- Tema terang/gelap, favorit, riwayat, dan usulan kosakata disimpan secara lokal di perangkat.
- Layout adaptif Android dengan `NavigationBar` pada ponsel dan `NavigationRail` pada tablet.

## Menyiapkan proyek

Pastikan Flutter SDK terpasang dan `flutter --version` berhasil. Folder ini berisi source Flutter Android (Dart, `pubspec.yaml`, dan aset). Jika runner Android belum tersedia, buat scaffolding Android saja dari terminal di folder ini:

```bash
flutter create --platforms=android .
flutter pub get
```

Jika Flutter menanyakan overwrite file yang sudah ada, jangan izinkan overwrite pada `lib/`, `assets/`, `android/`, atau `pubspec.yaml`; source proyek ini perlu dipertahankan. Umumnya perintah di atas hanya diperlukan untuk menghasilkan folder runner Android.

### Jalankan di Android

Aktifkan USB debugging atau mulai emulator, lalu:

```bash
flutter devices
flutter run -d <device_id>
```

### Build APK

```bash
flutter build apk --release
```

Hasil APK biasanya ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Dataset — batas repo ini

Repo ini hanya berisi aplikasi kamus + snapshot dataset yang sudah jadi: `assets/data/kosakata_lengkap.parquet` (4.974 entri) dan `assets/data/kategori.parquet` (8 kategori). Snapshot ini diambil dari pipeline `~/Kutai2Indo` (default `$HOME/Kutai2Indo`) melalui dataset Hugging Face [ikyyyimut/kamus-kutai](https://huggingface.co/datasets/ikyyyimut/kamus-kutai), yang menjadi source of truth.

**Seluruh pemrosesan dataset hanya ada di `~/Kutai2Indo`** — tidak ada pemrosesan data di repo ini maupun di dalam app. App hanya membaca snapshot Parquet di `assets/data/` untuk pencarian, filter, detail kata, dan latihan kartu.

Untuk memperbarui snapshot di repo ini, tarik dari `~/Kutai2Indo` lalu build ulang:

```bash
~/Kutai2Indo/scripts/pull_to_app.sh
```

(`~/Kutai2Indo/scripts/sync_hf.sh` menerbitkan hasil olahan pipeline ke Hugging Face.) File di `assets/data/` adalah snapshot statis pada saat build; perubahan di Hugging Face tidak otomatis masuk ke app.

## Penyimpanan lokal dan batasan

Aplikasi belum menggunakan backend/server database. Preferensi menggunakan `shared_preferences`. Data tidak otomatis disinkronkan di perangkat berbeda. Usulan kosakata disimpan lokal dan belum dikirim ke pengelola.

## Pemeriksaan kode

Setelah SDK siap, jalankan:

```bash
flutter pub get
flutter analyze
flutter test
```
