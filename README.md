# Vocax

**Your Voice. Your World.** — a multilingual (English, Afaan Oromo, Amharic) voice assistant for Android, built with Flutter.

Tap the mic, speak, and Vocax understands the request, replies out loud, and can open a short, fixed list of apps (YouTube, Telegram, WhatsApp, Chrome, Google Maps, Settings).

## Get the APK (no local Flutter needed)

1. Push this project to your GitHub repository (branch `main`).
2. Open the repo on GitHub, then **Actions**, then **Build Vocax APK**. It runs automatically on every push; you can also press **Run workflow**.
3. When it finishes (about 5-10 minutes), open the run and download **vocax-apk** from **Artifacts**.
4. Unzip it. Install `app-arm64-v8a-release.apk` on almost any modern phone (the other two files are for older 32-bit phones). Allow "install from unknown sources" when Android asks.

If a run fails, open the failed step and copy the red error text; that is exactly what is needed to fix it.

## How it works

- `lib/models` - plain data (languages, commands, supported apps).
- `lib/services` - the parts that talk to Android: speech recognition, text-to-speech, permissions, the app launcher, and the command parser.
- `lib/controllers` - the logic that connects them (`AssistantController`, `SettingsController`).
- `lib/features` and `lib/widgets` - the screens and reusable widgets.
- `tool/setup_android.py` - run by the workflow after `flutter create`; it adds permissions, the app name, the icon and the native app launcher.
- To add an app Vocax can open, add one entry in `lib/core/constants/supported_apps.dart`.

## Privacy

Vocax never records or stores audio and collects no personal data. Speech recognition uses the phone's own speech service (usually Google), which may process audio online.

## Notes

- Afaan Oromo and Amharic speech recognition and voices depend on the phone. Settings shows what your phone supports.
- Replies in Afaan Oromo and Amharic should be reviewed by a native speaker.
- The release APK is signed with Android's debug key, which is fine for installing yourself but not for the Play Store.
