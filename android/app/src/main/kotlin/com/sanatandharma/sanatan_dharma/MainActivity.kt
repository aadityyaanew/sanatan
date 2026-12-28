package com.sanatandharma.sanatan_dharma

import android.app.WallpaperManager
import android.content.ContentValues
import android.content.Intent
import android.graphics.BitmapFactory
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "com.sanatandharma.sanatan_dharma/device_media"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setWallpaper" -> {
                        val path = call.argument<String>("path")
                        val target = call.argument<String>("target") ?: "both"
                        if (path.isNullOrBlank()) {
                            result.error("INVALID_PATH", "Wallpaper file path is missing.", null)
                            return@setMethodCallHandler
                        }
                        Thread {
                            try {
                                val file = File(path)
                                val bitmap = BitmapFactory.decodeFile(file.absolutePath)
                                    ?: throw IllegalStateException("Could not decode image file.")
                                val wm = WallpaperManager.getInstance(applicationContext)
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                    val flag = when (target) {
                                        "home" -> WallpaperManager.FLAG_SYSTEM
                                        "lock" -> WallpaperManager.FLAG_LOCK
                                        else -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                                    }
                                    wm.setBitmap(bitmap, null, true, flag)
                                } else {
                                    wm.setBitmap(bitmap)
                                }
                                runOnUiThread { result.success(true) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("WALLPAPER_ERROR", e.message, null)
                                }
                            }
                        }.start()
                    }

                    "canWriteSettings" -> {
                        val canWrite = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            Settings.System.canWrite(applicationContext)
                        } else {
                            true
                        }
                        result.success(canWrite)
                    }

                    "openWriteSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val intent = Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS).apply {
                                data = Uri.parse("package:$packageName")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                        }
                        result.success(true)
                    }

                    "setRingtone" -> {
                        val path = call.argument<String>("path")
                        val title = call.argument<String>("title") ?: "SanatanOne Tone"
                        val isAlarm = call.argument<Boolean>("isAlarm") ?: false
                        if (path.isNullOrBlank()) {
                            result.error("INVALID_PATH", "Audio file path is missing.", null)
                            return@setMethodCallHandler
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                            !Settings.System.canWrite(applicationContext)
                        ) {
                            result.error("PERMISSION_REQUIRED", "WRITE_SETTINGS not granted", null)
                            return@setMethodCallHandler
                        }
                        Thread {
                            try {
                                val srcFile = File(path)
                                if (!srcFile.exists()) {
                                    throw IllegalStateException("Audio file not found.")
                                }
                                val safeName = title
                                    .replace(Regex("[^a-zA-Z0-9_-]"), "_")
                                    .take(40)
                                    .ifBlank { "sanatanone_tone" }
                                val fileName = "${safeName}_${System.currentTimeMillis()}.mp3"

                                val values = ContentValues().apply {
                                    put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                                    put(MediaStore.MediaColumns.TITLE, title)
                                    put(MediaStore.MediaColumns.MIME_TYPE, "audio/mpeg")
                                    put(MediaStore.Audio.Media.IS_RINGTONE, !isAlarm)
                                    put(MediaStore.Audio.Media.IS_ALARM, isAlarm)
                                    put(MediaStore.Audio.Media.IS_NOTIFICATION, false)
                                    put(MediaStore.Audio.Media.IS_MUSIC, false)
                                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                                        val dir = if (isAlarm) {
                                            Environment.DIRECTORY_ALARMS
                                        } else {
                                            Environment.DIRECTORY_RINGTONES
                                        }
                                        put(MediaStore.MediaColumns.RELATIVE_PATH, dir)
                                        put(MediaStore.MediaColumns.IS_PENDING, 1)
                                    }
                                }

                                val collection = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
                                val itemUri = contentResolver.insert(collection, values)
                                    ?: throw IllegalStateException("Failed to create MediaStore entry.")

                                contentResolver.openOutputStream(itemUri)?.use { out ->
                                    srcFile.inputStream().use { input ->
                                        input.copyTo(out)
                                    }
                                } ?: throw IllegalStateException("Failed to write audio stream.")

                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                                    val ready = ContentValues().apply {
                                        put(MediaStore.MediaColumns.IS_PENDING, 0)
                                    }
                                    contentResolver.update(itemUri, ready, null, null)
                                }

                                val toneType = if (isAlarm) {
                                    RingtoneManager.TYPE_ALARM
                                } else {
                                    RingtoneManager.TYPE_RINGTONE
                                }
                                RingtoneManager.setActualDefaultRingtoneUri(
                                    applicationContext,
                                    toneType,
                                    itemUri
                                )
                                runOnUiThread { result.success(true) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("RINGTONE_ERROR", e.message, null)
                                }
                            }
                        }.start()
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
