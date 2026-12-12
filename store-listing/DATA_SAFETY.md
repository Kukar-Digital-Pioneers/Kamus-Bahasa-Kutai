# Google Play — Data Safety form answers (Kamus Bahasa Kutai, id.kdp.kamuskutai)

Fill the Play Console "Data Safety" section exactly like this. The app requests the
normal INTERNET permission for one purpose only: downloading the latest public dataset
snapshot from Hugging Face (`ikyyyimut/kamus-kutai`) when the user explicitly taps the
update button in Tentang & Pengaturan. No accounts, no ads, no analytics, and no user
data is sent anywhere (GET requests only, no personal data in the URL or body).

## Overview

- **Does your app collect or share any of the required user data types?**
  → **No** (select "No data collected" / "No data shared").
  All data (favorites, history, suggestions, custom
  `.parquet` files) is stored only on-device in app-private `shared_preferences`.
  Nothing is transmitted to the developer or any third party. The only network
  activity is downloading public dataset files from Hugging Face on explicit user
  action: the app sends no user data with those requests, and the downloaded files
  are public data received by the device, not data collected from the user. (Hugging
  Face may log connection data such as IP address and user agent under its own
  privacy policy; that is third-party processing of a public download, not data the
  app collects.)

## Data types (all: Not collected)

Personal info · Financial info · Location · Emails/Messages · Photos/Videos ·
Audio files · Files and docs · Calendar · Contacts · App activity · Device/other IDs ·
App info and performance · Web browsing

> Note: dictionary `.parquet` files are *handled* on-device (system file picker →
> local preferences), and dataset snapshots downloaded from Hugging Face are public
> files the device receives on explicit user action. Neither is user data transmitted
> by the app, so both are **not** "collected" for Data Safety purposes.

## Security practices

- **Data encrypted in transit** → Not applicable (the app transmits no user data; the
  Hugging Face download itself uses HTTPS).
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
