# Anilist

Anilist is an Android app for anime fans: browse the seasonal and all-time
charts, search the catalogue, follow the weekly schedule, and open a detail page
with synopsis, characters, themes, relations, artwork and recommendations.
Trailers play inside the app.

Catalogue data comes from the [Tenrai API](https://api.tenrai.org/v1) (Jikan v4
compatible). There are no accounts and no cloud sync — the app is read-only.

## Download

- [Play Store](https://play.google.com/store/apps/details?id=com.anilist.android)

## Features

- **Home** — random hero picks, now airing, top ranking, "because you watch"
  rail and this week's broadcast slots.
- **Explore** — genre grid with per-genre counts and the whole catalogue.
- **Search** — debounced search with type, status and sort filters, plus recent
  queries and a trending rail.
- **Schedule** — the week's airing slots, grouped per day and ordered from today.
- **Anime detail** — hero with score/rank/genres, synopsis, facts grid, the five
  latest episodes (plus a full episode sheet), characters with voice actors,
  opening/ending themes, in-app related anime **and manga**, artwork gallery with
  a zoomable viewer, and recommendations.
- **Episode detail** — still image, air date, runtime, score and synopsis.
- **Manga detail** — chapters, volumes, status, publication, authors,
  serialisations and counters, with an optional MyAnimeList escape hatch.
- **Trailer** — the official YouTube trailer in a bottom sheet.
- **Settings** — UI language (English/Indonesian), content filter, data source
  and app info.
- Dark-only theme, Indonesian and English copy, no text scaling.

## Tech stack

| Layer | Choice |
|---|---|
| UI | Flutter 3.50.2 (pinned in `.fvmrc`, managed with FVM) |
| State | `provider` + `ChangeNotifier` view models |
| Navigation | `go_router` (`StatefulShellRoute`, four tabs) |
| HTTP | `dio` |
| Localisation | `easy_localization` (`assets/i18n/{en,id}.json`) |
| Video | `youtube_player` |
| Crash reports | `firebase_core` + `firebase_crashlytics` only |
| Ads | `google_mobile_ads` (app-open ad only when it loads within 4 seconds of foregrounding, 1 per 2 hours AdMob frequency cap, plus a banner under successful search results; demo units on dev) |
| Build config | `envied` + `build_runner` (Firebase keys from `.env` files) |
| Misc | `url_launcher`, `package_info_plus`, `shorebird_code_push` |

No authentication, Firestore or analytics are wired into the app.

## Project structure

```
lib/
├── main.dart            # boot: Firebase, AppInfo, localisation
├── app.dart             # providers, router, theme
├── core/
│   ├── config/          # app name + version
│   ├── env/             # envied bindings per flavor (dev/prod)
│   ├── router/          # go_router routes + shell
│   └── theme/           # colours, radii, typography
├── data/
│   ├── models/          # anime, episode, characters, themes, relations, manga
│   ├── sources/         # dio client + Tenrai endpoints
│   └── repositories/    # parsing, caching, per-screen bundles
├── features/<feature>/  # view (widgets) + viewmodel, one folder per screen
└── shared/              # reusable widgets and helpers
```

Android lives in `android/` with two flavors: `dev` (`com.anilist.android.dev`,
debug signing, `Anilist-dev`) and `prod` (`com.anilist.android`, release signing
from `android/key.properties`).

## Getting started

### Requirements

- [Flutter 3.50.2](https://docs.flutter.dev/get-started/install) via
  [FVM](https://fvm.app/) — this is the one version, pinned in `.fvmrc`
  (`fvm install` fetches it; Dart comes bundled)
- Android SDK (compileSdk 36, minSdk 24)
- A Firebase project (Android app only)
- Firebase CLI (optional, for CI symbols/distribution)
- Shorebird CLI (optional, for OTA patches)

### Steps

1. **Clone and install**

   ```sh
   git clone https://github.com/devresaja/anilist.git
   cd anilist
   fvm install
   fvm flutter pub get
   ```

2. **Firebase**

   Register the Android app `com.anilist.android` in your Firebase project, and a
   second app with the `.dev` suffix if you want a separate dev environment. Put
   each `google-services.json` next to its flavor:

   - `android/app/src/prod/google-services.json`
   - `android/app/src/dev/google-services.json`

   Never put it in `android/app/`.

3. **Environment values**

   Create `.env` (prod) and `.env.dev` (dev) in the project root:

   ```
   firebaseAndroidApiKey=''
   firebaseAndroidAppId=''
   firebaseMessagingSenderId=''
   firebaseProjectId=''
   firebaseStorageBucket=''
   ```
The values come from your Firebase project settings. Then generate the
   bindings (`.g.dart` files are ignored by git):

   ```sh
   fvm dart run build_runner build --delete-conflicting-outputs
   ```

   `build.yaml` points local generation at `.env.dev` (`override: true`). For a
   local prod build regenerate with
   `--define=envied_generator:envied=path=.env`; CI passes the matching path
   (`.env` for release, `.env.dev` for release-candidate).

4. **Run**

   ```sh
   fvm flutter run --flavor dev --dart-define=FLAVOR=dev
   ```

   The in-app update check is off unless the build passes
   `--dart-define=IN_APP_UPDATE=true` (release builds do). At runtime it also
   checks the installer package and only runs when the app came from Google
   Play (`com.android.vending`); sideloaded copies and local builds never call
   Play Core.

5. **Build a release**

   One Shorebird command produces both artifacts — the Play App Bundle and,
   because of `--artifact=apk`, the sideload APK — from the same release, so
   both receive OTA patches:

   ```sh
   shorebird release android --flutter-version=3.50.2 --artifact=apk \
     --flavor prod -- --dart-define=FLAVOR=prod --dart-define=IN_APP_UPDATE=true \
     --split-debug-info=symbols --obfuscate
   ```

   Outputs: `build/app/outputs/bundle/prodRelease/app-prod-release.aab` and
   `build/app/outputs/flutter-apk/app-prod-release.apk`. `prod` needs
   `android/key.properties` pointing at your keystore; `dev` is signed with
   the debug key. The update banner only appears on Play-installed copies; the
   sideloaded APK updates manually (or via OTA patches) and skips the check.

### Optional: pre-commit hook

```sh
git config core.hooksPath .git-hooks
```

The hook rejects staged Google API keys and requires `override: true` in
`build.yaml` and `obfuscate = true` in `lib/core/env/env.dart`. Run the command
again after every clone.

## CI

`.github/workflows/`:

| Workflow | Trigger | What it does |
|---|---|---|
| `release-candidate.yml` | tag `v*-rc*` | builds dev APK + AAB, uploads symbols to Crashlytics, pushes to Firebase App Distribution, opens a GitHub pre-release |
| `release.yml` | push to `main` | builds the prod AAB + sideload APK in one Shorebird release (`--artifact=apk`, `IN_APP_UPDATE=true`), uploads symbols to Crashlytics, tags and publishes a GitHub release |
| `patch.yml` | push to `main` whose message contains `patch` | ships a Shorebird OTA patch for the current version |

Secrets: `FIREBASE_TOKEN`, `FIREBASE_ANDROID_APP_ID`,
`FIREBASE_ANDROID_APP_ID_DEV`, `GOOGLE_SERVICES_JSON_PROD`,
`GOOGLE_SERVICES_JSON_DEV`, `ENV`, `ENV_DEV`, `KEYSTORE`, `KEY_PROPERTIES` and
`SHOREBIRD_TOKEN`. If you don't publish or use OTA updates, delete the workflow
you don't need and the matching secrets.

`SHOREBIRD_TOKEN` must be a Shorebird **API key** (`sb_api_…`): create a service
account in the Shorebird Console (Settings → Service accounts, role Developer)
and an API key, then paste it into the repository secret. Tokens from
`shorebird login:ci` no longer work. The workflows run the latest Shorebird CLI
(`shorebirdtech/setup-shorebird@v1`) and build every release/patch with Flutter
3.50.2, pinned in `shorebird.yaml` (`flutter_version`) and in the actions'
`flutter-version` input.

## License

Personal use only; commercial use is not allowed. See [LICENSE.md](LICENSE.md).
