# Kamus Bahasa Kutai

[![Flutter CI](https://github.com/Kukar-Digital-Pioneers/Kamus-Bahasa-Kutai/actions/workflows/flutter.yml/badge.svg)](https://github.com/Kukar-Digital-Pioneers/Kamus-Bahasa-Kutai/actions/workflows/flutter.yml)
[![Privacy Policy](https://img.shields.io/badge/Privacy%20Policy-kukar--digital--pioneers.github.io-teal)](https://kukar-digital-pioneers.github.io/Kamus-Bahasa-Kutai/privacy/)
[![Dataset](https://img.shields.io/badge/Dataset-Hugging%20Face-yellow)](https://huggingface.co/datasets/ikyyyimut/kamus-kutai)

Aplikasi kamus **Kutai–Indonesia berbasis Flutter untuk Android**: cari kata, telusuri arti dan contoh pakai, simpan favorit, dan latih kosakata — offline di perangkat, dengan satu pengecualian opsional: tombol perbarui dataset yang di-tap pengguna secara eksplisit untuk mengunduh snapshot terbaru dari Hugging Face.

> **Akar proyek:** versi Flutter dari prototipe web [ciel-15/ui-kamus-aplikasi](https://github.com/ciel-15/ui-kamus-aplikasi), dibangun ulang dengan widget Flutter. Data kosakata berjalan di atas Apache Parquet tanpa database server.
>
> **Status platform:** Android adalah satu-satunya platform yang dikirim dari repo ini. Platform lain berada di luar cakupan.
>
> **Catatan data:** snapshot yang ter-bundle berisi **5.539 entri dalam 8 kategori** (diambil dari pipeline dataset di `~/Kutai2Indo` → Hugging Face, lihat [Dataset](#dataset--batas-repo-ini)). Ini bukan database linguistik yang sudah terverifikasi — tinjau arti, ejaan, dialek, dan contoh bersama penutur bahasa Kutai sebelum digunakan sebagai referensi resmi.

## Fitur

- **Beranda** — pencarian, “Kata hari ini” deterministik + “Kata acak”, pencarian terakhir, kategori, dan kata unggulan kurasi.
- **Kamus** — pencarian dua arah (Kutai→Indonesia dan Indonesia→Kutai, dengan deteksi arah otomatis), filter kategori/huruf awal/kelas kata, urut relevansi atau abjad, dan highlight hasil cocok.
- **Detail kata** — pelafalan, kelas kata, makna, contoh + terjemahan, catatan leksikon, favorit, dan “Kata serumpun” se-kategori.
- **Kategori** — 8 rumpun tema dengan pencarian dan urut nama/terbanyak.
- **Favorit & Riwayat** — arsip pribadi dengan penyaringan lokal, hapus riwayat dengan undo, dan tombol “Latih kosakata” (flashcard Kutai↔Indonesia dari favorit/kategori/semua).
- **Tentang & Pengaturan** — cerita proyek, usulan kosakata lokal (tambah/kelola/hapus, tersimpan di perangkat), tema terang/gelap, metrik arsip, penggantian dataset Parquet, dan tombol perbarui dataset dari Hugging Face (manual, hanya saat di-tap).
- **Offline secara default** — tidak ada akun, backend, atau analytics. Snapshot ter-bundle adalah bawaan dan bekerja penuh offline; satu-satunya jaringan adalah unduhan dataset opsional dari Hugging Face saat pengguna men-tap tombol perbarui (tanpa data pengguna yang dikirim). Semua data pengguna tetap di perangkat.

## Arsitektur

```text
lib/
├── main.dart                  # entrypoint (8 baris)
├── app/
│   ├── kamus_app.dart         # bootstrap: loading → error-retry → app
│   └── main_shell.dart        # shell 5 tab: NavigationBar / NavigationRail
├── state/
│   └── kamus_state.dart       # satu ChangeNotifier: data + indeks + prefs
├── data/
│   ├── models/                # DictionaryEntry, CategoryItem, WordSuggestion
│   └── services/
│       ├── dictionary_repository.dart   # baca Parquet (isolate) + indeks pencarian
│       └── preferences_service.dart     # SharedPreferences (termasuk bytes kustom)
├── features/                  # home, dictionary, category, favorites,
│   │                          # history, study, about (+ suggestions)
│   └── dictionary/widgets/, category/widgets/
└── core/                      # tema Material 3, breakpoint, widget bersama
```

Prinsipnya sederhana dan disengaja:

- **Satu state terpusat** (`KamusState`) dipegang shell dan dioper eksplisit ke setiap screen lewat constructor — tanpa `Provider`/`InheritedWidget`. Aliran data satu arah: repository → state → UI.
- **Dataset adalah snapshot file**, bukan query server. `DictionaryRepository` mem-parse Parquet di isolate (`compute`) secara toleran (kolom wajib divalidasi, kolom opsional default kosong), membangun indeks pencarian (haystack lowercase per entri, hitungan kategori/kelas kata, huruf awal), lalu `KamusState` menerapkannya secara atomik. Kegagalan parse pada hotswap tidak mengubah data aktif maupun bytes tersimpan.
- **Persistensi lokal saja** lewat `shared_preferences`: tema, favorit, riwayat, pencarian terakhir, usulan, dan bytes Parquet kustom (Base64). Tidak ada sinkronisasi antar-perangkat.
- **Lapisan jaringan terbatas satu tujuan.** Satu-satunya dependensi jaringan adalah `http`, dipakai eksklusif untuk mengunduh snapshot dataset publik dari Hugging Face saat pengguna men-tap tombol perbarui — tanpa akun, tanpa upload, tanpa data pengguna di URL/body. Selain itu tidak ada backend, analytics, atau SDK jaringan lain.

Detail batas komponen, `uses`/`forbids`, invariant ter-test, dan alasannya dinyatakan mesin-cekin di [.ael/system.k](.ael/system.k) — jalankan `ael map` dan `ael contract <file>` sebelum mengedit file berisiko.

## Dataset — batas repo ini

Repo ini berisi **aplikasi + snapshot dataset jadi** (saat ini 5.539 entri, 8 kategori). Pemrosesan dataset adalah proyek terpisah:

| | Di mana |
|---|---|
| Aplikasi kamus (repo ini) | `Kukar-Digital-Pioneers/Kamus-Bahasa-Kutai` — hanya mengonsumsi `assets/data/*.parquet` |
| Pipeline dataset (folder lokal terpisah, `~/Kutai2Indo`) | PDF *Kamus Kutai–Indonesia* (Balai Bahasa Kaltim) → JSON → bersih/merge → Parquet → validasi (`scripts/validate_data.py`) → publish (`scripts/sync_hf.sh`) |
| Sumber kebenaran dataset | Hugging Face [`ikyyyimut/kamus-kutai`](https://huggingface.co/datasets/ikyyyimut/kamus-kutai) (CC BY 4.0), config `kosakata` + `kategori` |

Kontrak snapshot yang wajib dijaga pipeline `Kutai2Indo` agar app tidak berubah adalah skema Parquet di kedua file — kolom wajib `id`/`kata`/`arti` (kosakata) dan `id`/`nama` (kategori) harus ada dan non-null; kolom selebihnya opsional dengan default aplikasi (`dialek` → `Kutai`, `ikon` → `menu_book`). Detailnya di parser (`lib/data/services/dictionary_repository.dart`) dan di [dataset card](https://huggingface.co/datasets/ikyyyimut/kamus-kutai).

Memperbarui snapshot di repo ini (dari folder `Kutai2Indo`):

```bash
~/Kutai2Indo/scripts/pull_to_app.sh   # tarik Parquet terbaru → assets/data/, lalu validasi
flutter test                          # pastikan snapshot lolos test sebelum commit
```

Script `sync_hf.sh` di sisi `Kutai2Indo` menerbitkan hasil olahan ke Hugging Face. File di `assets/data/` adalah snapshot statis pada saat build — perubahan di Hugging Face tidak otomatis masuk ke app. Di dalam app, pengguna juga bisa mengganti dataset secara manual lewat **Tentang & Pengaturan → Data kamus (Parquet)** (berkas `.parquet` jadi, sekali pilih, tersimpan lokal).

### Memperbarui dataset dari dalam app (runtime)

App dapat mengambil snapshot terbaru langsung dari Hugging Face [`ikyyyimut/kamus-kutai`](https://huggingface.co/datasets/ikyyyimut/kamus-kutai) saat runtime: pengguna men-tap tombol perbarui di **Tentang & Pengaturan**, app mengunduh berkas Parquet jadi (GET saja, tanpa data pengguna yang dikirim), memvalidasinya lewat parser yang sama seperti hotswap berkas, baru menerapkannya. Unduhan yang gagal atau berkas yang tidak valid tidak mengubah kamus aktif maupun bytes tersimpan — snapshot ter-bundle tetap menjadi bawaan dan fallback offline.

## Memulai

Prasyarat: Flutter SDK (stable) yang bisa menjalankan `flutter` di terminal, dan perangkat/emulator Android dengan USB debugging untuk menjalankan app.

```bash
git clone https://github.com/Kukar-Digital-Pioneers/Kamus-Bahasa-Kutai.git
cd Kamus-Bahasa-Kutai
flutter pub get
```

Folder runner `android/` sudah ada di repo. Jika Anda perlu membuat ulang scaffolding Android dari awal (mis. clone yang tidak lengkap), jalankan **hanya** untuk Android:

```bash
flutter create --platforms=android .
```

Jangan izinkan overwrite pada `lib/`, `assets/`, `android/`, atau `pubspec.yaml` — source proyek harus dipertahankan; perintah ini pada umumnya tidak diperlukan.

### Jalankan di Android

```bash
flutter devices          # catat device_id
flutter run -d <device_id>
```

### Build release

```bash
flutter build appbundle --release   # untuk Google Play (AAB)
flutter build apk --release         # untuk sideload lokal
```

Hasil: `build/app/outputs/bundle/release/app-release.aab` / `build/app/outputs/flutter-apk/app-release.apk`.

Signing release (`android/app/build.gradle.kts`) membaca `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) — file ini **gitignored** dan tidak pernah masuk repo. Tanpa `key.properties`, build release lokal akan gagal signing dengan benar (bukan diam-diam unsigned). Di CI, keempat nilai itu datang dari GitHub Secrets (lihat [CI](#ci-dan-rilis)) dan build gagal tertutup bila secret keystore tidak terpasang.

### Pemeriksaan sebelum commit

```bash
flutter analyze --no-fatal-infos   # 18 info deprecation material lama ditoleransi CI
flutter test                       # 33 test: unit + widget (termasuk kontras tema & 200% text-scale)
ael check --strict --depth         # gate arsitektur AEL (lihat .ael/)
```

## CI dan rilis

| Workflow | Pemicu | Isi |
|---|---|---|
| **Flutter CI** (`.github/workflows/flutter.yml`) | push/PR ke `main`, manual | `analyze + test` selalu; **Build signed AAB** hanya pada push ke `main`/manual (memverifikasi signature upload-key, mengunggah `app-release.aab` sebagai artifact 30 hari) |
| **Deploy privacy policy** (`.github/workflows/pages.yml`) | perubahan `docs/**`, manual | Deploy halaman privasi ke GitHub Pages |

Repository remote ini memakai format objek Git **SHA-256**; kedua workflow menyertakan `GIT_DEFAULT_HASH: sha256` dan `actions/checkout@v6` agar checkout di runner membaca format tersebut dengan benar.

Kebijakan privasi: <https://kukar-digital-pioneers.github.io/Kamus-Bahasa-Kutai/privacy/> (sumber kebenaran: [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md), ter-deploy dari `docs/privacy/`). Ringkasannya: tidak ada data yang dikumpulkan atau dibagikan; satu-satunya izin jaringan adalah `INTERNET` normal untuk unduhan dataset opsional dari Hugging Face saat pengguna men-tap tombol perbarui (tanpa data pengguna yang dikirim); izin berbahaya tidak diminta; `android:allowBackup="false"` mencegah backup otomatis data lokal.

## Penyimpanan lokal dan batasan

- Tidak ada backend/server. Preferensi dan data pengguna memakai `shared_preferences` (termasuk bytes Parquet kustom/snapshot hasil unduhan sebagai Base64) — perbesar ukuran hati-hati: penyimpanan penuh gagal dengan error eksplisit, bukan overwrite diam-diam.
- Data tidak tersinkron antar-perangkat. Usulan kosakata disimpan lokal dan belum dikirim ke pengelola.
- Hotswap dataset (berkas lokal maupun unduhan dari Hugging Face) hanya menerima berkas `.parquet` jadi yang lolos validasi kolom wajib; berkas tidak valid ditolak tanpa mengubah kamus aktif.
- Aplikasi tidak mengoleksi analytics; SDK pihak ketiga adalah `shared_preferences`, `parquet`, `file_picker`, dan `http` (khusus unduh snapshot dataset).

## Dependensi utama

| Paket | Peran |
|---|---|
| `flutter` (SDK) | UI Material 3, `compute`, `rootBundle` |
| `parquet` | membaca snapshot kamus/kategori |
| `shared_preferences` | persistensi lokal (termasuk bytes Parquet kustom) |
| `file_picker` | memilih berkas `.parquet` jadi untuk hotswap dataset |
| `http` (`^1.2.0`) | mengunduh snapshot dataset terbaru dari Hugging Face saat pengguna men-tap tombol perbarui |

## Lisensi dan atribusi

Kode aplikasi mengikuti lisensi repo ini. Dataset adalah turunan *Kamus Kutai–Indonesia* (Balai Bahasa Kalimantan Timur, 2013; ISBN 978-602-777-736-1) — lihat dataset card di Hugging Face untuk lisensi data (CC BY 4.0) dan kewajiban atribusi.

---

*Kamus Bahasa Kutai · Kukar Digital Pioneers · “Kata Punya Cerita”*
