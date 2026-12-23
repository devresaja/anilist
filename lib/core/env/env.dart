import 'package:anilist/core/env/env_dev.dart';
import 'package:anilist/core/env/env_prod.dart';

enum EnvType { dev, prod }

const String _flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');

const EnvType _envType = _flavor == 'prod' ? EnvType.prod : EnvType.dev;

abstract class Env {
  static const bool obfuscate = true;

  /// Tenrai catalogue API — Jikan v4 compatible, no auth, no user data.
  static const String apiBaseUrl = 'https://api.tenrai.org/v1';

  /// True for prod-flavor builds (`--dart-define=FLAVOR=prod`).
  static bool get isProd => _envType == EnvType.prod;

  static String get url => apiBaseUrl;

  static String get firebaseAndroidApiKey {
    switch (_envType) {
      case EnvType.prod:
        return EnvProd.firebaseAndroidApiKey;
      case EnvType.dev:
        return EnvDev.firebaseAndroidApiKey;
    }
  }

  static String get firebaseAndroidAppId {
    switch (_envType) {
      case EnvType.prod:
        return EnvProd.firebaseAndroidAppId;
      case EnvType.dev:
        return EnvDev.firebaseAndroidAppId;
    }
  }

  static String get firebaseMessagingSenderId {
    switch (_envType) {
      case EnvType.prod:
        return EnvProd.firebaseMessagingSenderId;
      case EnvType.dev:
        return EnvDev.firebaseMessagingSenderId;
    }
  }

  static String get firebaseProjectId {
    switch (_envType) {
      case EnvType.prod:
        return EnvProd.firebaseProjectId;
      case EnvType.dev:
        return EnvDev.firebaseProjectId;
    }
  }

  static String get firebaseStorageBucket {
    switch (_envType) {
      case EnvType.prod:
        return EnvProd.firebaseStorageBucket;
      case EnvType.dev:
        return EnvDev.firebaseStorageBucket;
    }
  }
}
