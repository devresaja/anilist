import 'dart:io' show Platform;

import 'package:anilist/core/config/app_flags.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_upgrade_version/flutter_upgrade_version.dart';
import 'package:package_info_plus/package_info_plus.dart' as pkg_info;

enum AppUpdateStatus { idle, available, downloading }

enum AppUpdateStartResult { started, cancelled, failed }

/// Wraps Google Play's in-app update flow (via `flutter_upgrade_version`).
///
/// Only active when the app is built with `IN_APP_UPDATE=true` (release
/// builds) and was installed by the Play Store. Sideloaded APKs and local
/// builds stay idle and never touch the plugin, so a missing Play Store can't
/// raise errors into Crashlytics.
class AppUpdateController extends ChangeNotifier {
  AppUpdateController({
    InAppUpdateManager? manager,
    bool enabled = kInAppUpdateEnabled,
    bool? isAndroid,
    Future<String?> Function()? installerStore,
    DateTime Function()? now,
  }) : _manager = manager,
       _enabled = enabled,
       _isAndroid = isAndroid ?? Platform.isAndroid,
       _installerStore = installerStore,
       _now = now ?? DateTime.now;

  /// Google Play's installer package name.
  static const _playStorePackage = 'com.android.vending';

  static const _minCheckInterval = Duration(minutes: 10);

  final bool _enabled;
  final bool _isAndroid;
  final DateTime Function() _now;
  final Future<String?> Function()? _installerStore;
  InAppUpdateManager? _manager;

  AppUpdateStatus _status = AppUpdateStatus.idle;
  bool _canFlexible = false;
  bool _canImmediate = false;
  bool _dismissed = false;
  bool _checking = false;
  bool _disposed = false;
  bool? _fromPlay;
  DateTime? _lastCheck;

  AppUpdateStatus get status => _status;
  bool get isAvailable => _status == AppUpdateStatus.available;
  bool get isDownloading => _status == AppUpdateStatus.downloading;

  /// Asks Play whether a newer version is available. Safe to call often; it
  /// throttles itself and ignores every failure.
  Future<void> check({bool force = false}) async {
    if (!_enabled || !_isAndroid || _checking || _disposed) return;
    if (!force &&
        _status != AppUpdateStatus.downloading &&
        _lastCheck != null &&
        _now().difference(_lastCheck!) < _minCheckInterval) {
      return;
    }

    _checking = true;
    _lastCheck = _now();
    try {
      // In-app updates only work for copies installed by Google Play. A
      // sideloaded APK is still the same Shorebird release (so it keeps
      // getting OTA patches), but Play Core must never be queried there.
      if (!await _installedFromPlay()) {
        _setStatus(AppUpdateStatus.idle);
        return;
      }

      final manager = _manager ??= InAppUpdateManager();
      final info = await manager.checkForUpdate();
      if (_disposed || info == null) return;

      final availability = info.updateAvailability;
      final canUpdate =
          availability == UpdateAvailability.updateAvailable ||
          availability == UpdateAvailability.developerTriggeredUpdateInProgress;
      final allowed = info.flexibleAllowed || info.immediateAllowed;
      _canFlexible = info.flexibleAllowed;
      _canImmediate = info.immediateAllowed;

      if (!canUpdate || !allowed || _dismissed) {
        _setStatus(AppUpdateStatus.idle);
        return;
      }

      // Play reports an in-progress flexible download this way; keep showing
      // the downloading state until the package completes it.
      if (_status == AppUpdateStatus.downloading &&
          availability ==
              UpdateAvailability.developerTriggeredUpdateInProgress) {
        return;
      }
      _setStatus(AppUpdateStatus.available);
    } catch (_) {
      // Sideloaded or Play-less devices: stay quiet, never report anywhere.
      _setStatus(AppUpdateStatus.idle);
    } finally {
      _checking = false;
    }
  }

  /// Hides the banner until the next app launch.
  void dismiss() {
    if (!_enabled || _dismissed) return;
    _dismissed = true;
    _setStatus(AppUpdateStatus.idle);
  }

  /// Hands over to Play's update flow. Flexible when Play allows it (the
  /// banner stays in a downloading state while the package handles the
  /// restart), otherwise the fullscreen immediate flow.
  Future<AppUpdateStartResult> startUpdate() async {
    if (!_enabled || _status != AppUpdateStatus.available) {
      return AppUpdateStartResult.failed;
    }
    final manager = _manager;
    final type = _canFlexible
        ? AppUpdateType.flexible
        : (_canImmediate ? AppUpdateType.immediate : null);
    if (manager == null || type == null) return AppUpdateStartResult.failed;

    _setStatus(AppUpdateStatus.downloading);
    try {
      await manager.startAnUpdate(type: type);
      return AppUpdateStartResult.started;
    } on InAppUpdateException catch (e) {
      if (!_disposed) _setStatus(AppUpdateStatus.available);
      return e.code == InAppUpdateErrorCode.userCanceled
          ? AppUpdateStartResult.cancelled
          : AppUpdateStartResult.failed;
    } catch (_) {
      if (!_disposed) _setStatus(AppUpdateStatus.available);
      return AppUpdateStartResult.failed;
    }
  }

  Future<bool> _installedFromPlay() async {
    final cached = _fromPlay;
    if (cached != null) return cached;
    try {
      final store = _installerStore != null
          ? await _installerStore()
          : (await pkg_info.PackageInfo.fromPlatform()).installerStore;
      final fromPlay = store == _playStorePackage;
      _fromPlay = fromPlay;
      return fromPlay;
    } catch (_) {
      // Unknown installer: treat as sideloaded and stay quiet.
      return false;
    }
  }

  void _setStatus(AppUpdateStatus next) {
    if (_status == next) return;
    _status = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
