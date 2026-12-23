import 'package:anilist/core/env/env.dart';
import 'package:envied/envied.dart';

part 'env_prod.g.dart';

@Envied(path: '.env', allowOptionalFields: false, obfuscate: Env.obfuscate)
abstract class EnvProd {
  // Private environment (Android Firebase options only; no web app config).
  @EnviedField(varName: 'firebaseAndroidApiKey')
  static String firebaseAndroidApiKey = _EnvProd.firebaseAndroidApiKey;
  @EnviedField(varName: 'firebaseAndroidAppId')
  static String firebaseAndroidAppId = _EnvProd.firebaseAndroidAppId;
  @EnviedField(varName: 'firebaseMessagingSenderId')
  static String firebaseMessagingSenderId = _EnvProd.firebaseMessagingSenderId;
  @EnviedField(varName: 'firebaseProjectId')
  static String firebaseProjectId = _EnvProd.firebaseProjectId;
  @EnviedField(varName: 'firebaseStorageBucket')
  static String firebaseStorageBucket = _EnvProd.firebaseStorageBucket;
}
