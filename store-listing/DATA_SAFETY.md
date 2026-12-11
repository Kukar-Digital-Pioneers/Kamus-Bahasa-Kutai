# Google Play — Data Safety form answers (Kamus Bahasa Kutai, id.kdp.kamuskutai)

Fill the Play Console "Data Safety" section exactly like this. The app has no network
access in release (only an auto-generated signature permission), no accounts, no ads,
no analytics.

## Overview

- **Does your app collect or share any of the required user data types?**
  → **No** (select "No data collected" / "No data shared").
  All data (favorites, history, suggestions, custom
  `.parquet` files) is stored only on-device in app-private `shared_preferences`.
  Nothing is transmitted to the developer or any third party.

## Data types (all: Not collected)

Personal info · Financial info · Location · Emails/Messages · Photos/Videos ·
Audio files · Files and docs · Calendar · Contacts · App activity · Device/other IDs ·
App info and performance · Web browsing

> Note: dictionary `.parquet` files are *handled* on-device (system file picker →
> local preferences). Because they are never transmitted, they are **not** "collected"
> for Data Safety purposes.

## Security practices

- **Data encrypted in transit** → Not applicable (no data leaves the device).
- **Users can request data deletion** → Yes, by clearing app data / uninstalling.
  (Also: clear history/favorites inside the App.)
- **Committed to Data Safety section / Families policy** (if asked) → follow the form;
  no ads, no account creation, no user-generated content sharing.

## Other declarations

- **Ads:** No ads → "Your app does not contain ads."
- **App category:** Reference (or Education). Choose Reference for a dictionary.
- **Content rating:** Complete the questionnaire truthfully — expect *Everyone*
  (no violence, sex, gambling, drugs, or user-generated public content; suggestions are local-only).
- **Target audience:** 13+ is safe; avoid selecting "Designed for families" unless needed.
- **News / government / etc.:** No special declarations apply.
- **Privacy policy URL:** https://kukar-digital-pioneers.github.io/Kamus-Bahasa-Kutai/privacy/  (hosted via GitHub Pages from `docs/privacy/`; source: `PRIVACY_POLICY.md`)
