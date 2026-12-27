import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/app_update_dialog.dart';

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.versionCode,
    required this.versionName,
    required this.apkUrl,
    required this.releaseNotes,
    required this.forceUpdate,
  });

  final int versionCode;
  final String versionName;
  final String apkUrl;
  final String releaseNotes;
  final bool forceUpdate;

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      versionCode: (json['version_code'] as num).toInt(),
      versionName: json['version_name'] as String? ?? '',
      apkUrl: json['apk_url'] as String? ?? '',
      releaseNotes: json['release_notes'] as String? ?? '',
      forceUpdate: json['force_update'] as bool? ?? false,
    );
  }
}

class AppUpdateService {
  AppUpdateService._();

  static final AppUpdateService instance = AppUpdateService._();

  bool _hasCheckedThisSession = false;

  /// Checks Supabase `app_versions` for a newer build and shows [AppUpdateDialog].
  Future<void> checkForUpdate(BuildContext context) async {
    if (kIsWeb || !Platform.isAndroid || _hasCheckedThisSession) return;
    _hasCheckedThisSession = true;

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

      final response = await Supabase.instance.client
          .from('app_versions')
          .select('version_code, version_name, apk_url, release_notes, force_update')
          .order('version_code', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return;

      final update = AppUpdateInfo.fromJson(response);
      if (update.versionCode <= currentBuild || update.apkUrl.isEmpty) {
        return;
      }

      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: !update.forceUpdate,
        builder: (_) => AppUpdateDialog(update: update),
      );
    } catch (e) {
      debugPrint('AppUpdateService.checkForUpdate failed: $e');
    }
  }

  /// Downloads the APK and launches the Android package installer.
  Stream<OtaEvent> startOtaUpdate(String apkUrl) {
    return OtaUpdate().execute(
      apkUrl,
      destinationFilename: 'sanatan_dharma_update.apk',
    );
  }
}
