import 'package:anilist/core/env/env.dart';
import 'package:envied/envied.dart';

part 'env_dev.g.dart';

@Envied(path: '.env.dev', allowOptionalFields: false, obfuscate: Env.obfuscate)
abstract class EnvDev {
  // Private environment (Android Firebase options only; no web app config).
  @EnviedField(varName: 'firebaseAndroidApiKey')
  static String firebaseAndroidApiKey = _EnvDev.firebaseAndroidApiKey;
  @EnviedField(varName: 'firebaseAndroidAppId')
  static String firebaseAndroidAppId = _EnvDev.firebaseAndroidAppId;
  @EnviedField(varName: 'firebaseMessagingSenderId')
  static String firebaseMessagingSenderId = _EnvDev.firebaseMessagingSenderId;
  @EnviedField(varName: 'firebaseProjectId')
  static String firebaseProjectId = _EnvDev.firebaseProjectId;
  @EnviedField(varName: 'firebaseStorageBucket')
  static String firebaseStorageBucket = _EnvDev.firebaseStorageBucket;
}
