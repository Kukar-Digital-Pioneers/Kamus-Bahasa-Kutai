# Privacy Policy — Kamus Bahasa Kutai

Last updated: 12 December 2026
Effective date: 12 December 2026

Kamus Bahasa Kutai ("the App", package `id.kdp.kamuskutai`) is published by Kukar Digital Pioneers.

Canonical URL (for Google Play Console): https://kukar-digital-pioneers.github.io/Kamus-Bahasa-Kutai/privacy/

## Summary

The App is a Kutai–Indonesian dictionary that works offline with the data bundled in the
App. It has **no accounts, no backend server, no analytics, no advertising, and no
tracking**. The only network activity is an optional, user-triggered download: when you
tap the dataset update button in Tentang & Pengaturan, the App downloads the latest
public dataset snapshot (`ikyyyimut/kamus-kutai`) from Hugging Face
(https://huggingface.co) — nothing is uploaded, and no personal data is sent. Everything
you enter in the App stays on your own device.

## Data the App handles — and where it goes

All of the following is stored **only on your device** (Android app-private storage via
`shared_preferences`) and is never transmitted to us:

| Data | How it is used | Leaves the device? |
|---|---|---|
| Dictionary files (`.parquet`) you pick yourself | Replaces the built-in word list on your device | No |
| Favorites, search history, recently viewed words | Powers the Favorites/History screens | No |
| Word suggestions you submit in the App | Listed in your local "Usulan" management screen | No — not sent anywhere |
| Theme (light/dark) and other preferences | Restores your settings | No |
| Dataset update from Hugging Face (`ikyyyimut/kamus-kutai`) | When you tap the update button, the App downloads public dataset files (GET requests only) and stores them on your device as your dictionary | No personal data sent — we receive nothing; Hugging Face may log connection data (such as your IP address and user agent) per its own privacy policy |

Because nothing you enter in the App leaves your device:

- We do **not** collect, sell, share, or disclose any personal data.
- There is **no advertising ID**, no analytics SDK, and no third-party SDK that collects data.
- The App's Google Play **Data Safety** answers are therefore: *No data collected* and
  *No data shared*.

## Permissions

The release build requests **no dangerous permissions**. It requests the normal
`INTERNET` permission, used only for the optional dataset download described above —
network access happens only when you tap the update button. The other entry is an
auto-generated signature-level permission (`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`)
that Android adds for internal broadcast protection; it is not used to access your data.

When you tap "pick dictionary file", the App opens the system file
picker. Android's picker lets you choose a single item; the App reads only the item you
selected and does not scan your files. No `READ_MEDIA_*`,
`READ_EXTERNAL_STORAGE`, or camera permission is requested.

## Children

The App is a general dictionary for learners, speakers, and researchers. It contains no
accounts, chat, purchases, or advertising, and does not knowingly collect data from anyone.

## Your control

- You can clear history and favorites in the App.
- Updating the dataset is entirely manual: tap the update button in Tentang &
  Pengaturan. Nothing is downloaded automatically, and the bundled dataset works fully
  offline if you never tap it.
- Uninstalling the App permanently deletes all locally stored App data.

## Changes to this policy

This revision (12 December 2026) **was made before** the release that adds the optional
Hugging Face dataset download, so the description above matches the App as shipped. If
the App ever gains accounts, analytics, or other network features, this policy will be
updated and its date revised **before** such a version is released, and the Play Data
Safety form will be updated to match.

## Contact

Questions about this policy: Kukar Digital Pioneers, Tenggarong, Kalimantan Timur, Indonesia.
Please use the support email listed on the App's Google Play page.
Source of truth in this repo: `PRIVACY_POLICY.md` (the HTML page under `docs/privacy/` is generated from it).
