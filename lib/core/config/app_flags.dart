/// Build-time feature switches, passed with `--dart-define`.
library;

/// Turns on the in-app update check.
///
/// Release builds pass `--dart-define=IN_APP_UPDATE=true`. Even then the
/// check only runs when the app was installed by the Play Store (checked at
/// runtime from the installer package); sideloaded APKs and local dev builds
/// stay off and never query Play Core.
const bool kInAppUpdateEnabled = bool.fromEnvironment('IN_APP_UPDATE');
