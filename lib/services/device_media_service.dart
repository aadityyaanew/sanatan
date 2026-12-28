import 'dart:io';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

enum WallpaperTarget { home, lock, both }

enum ToneResult { success, permissionRequired, failed }

class DeviceMediaService {
  static const MethodChannel _channel =
      MethodChannel('com.sanatandharma.sanatan_dharma/device_media');

  static Future<File> _downloadToTemp(String url, String ext) async {
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200 || resp.bodyBytes.isEmpty) {
      throw Exception('Download failed (HTTP ${resp.statusCode})');
    }
    final file = File(
      '${Directory.systemTemp.path}/sanatanone_${DateTime.now().millisecondsSinceEpoch}.$ext',
    );
    await file.writeAsBytes(resp.bodyBytes, flush: true);
    return file;
  }

  static Future<void> setWallpaperFromUrl(
    String url,
    WallpaperTarget target,
  ) async {
    if (!Platform.isAndroid) {
      throw UnsupportedError('Wallpaper setting is only supported on Android.');
    }
    final file = await _downloadToTemp(url, 'jpg');
    try {
      await _channel.invokeMethod('setWallpaper', {
        'path': file.path,
        'target': target.name,
      });
    } finally {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  static Future<bool> canWriteSettings() async {
    if (!Platform.isAndroid) return false;
    final res = await _channel.invokeMethod<bool>('canWriteSettings');
    return res ?? false;
  }

  static Future<void> openWriteSettings() async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod('openWriteSettings');
  }

  static Future<ToneResult> setToneFromUrl({
    required String url,
    required String title,
    required bool isAlarm,
  }) async {
    if (!Platform.isAndroid) return ToneResult.failed;
    final allowed = await canWriteSettings();
    if (!allowed) {
      await openWriteSettings();
      return ToneResult.permissionRequired;
    }
    final file = await _downloadToTemp(url, 'mp3');
    try {
      await _channel.invokeMethod('setRingtone', {
        'path': file.path,
        'title': title,
        'isAlarm': isAlarm,
      });
      return ToneResult.success;
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_REQUIRED') {
        await openWriteSettings();
        return ToneResult.permissionRequired;
      }
      return ToneResult.failed;
    } finally {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
