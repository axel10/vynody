package app.vynody.player

import android.content.Intent
import android.database.ContentObserver
import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.Settings
import android.view.KeyEvent
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.concurrent.thread
import kotlin.math.max
import kotlin.math.roundToInt

class MainActivity : AudioServiceActivity() {
    private val MEDIA_OBSERVER_CHANNEL = "app.vynody.player/media_observer"
    private val BATTERY_CHANNEL = "app.vynody.player/battery"
    private val VOLUME_KEY_CHANNEL = "app.vynody.player/volume_key"
    private val VIDEO_COVER_CHANNEL = "vynody/video_cover"

    private var eventSink: EventChannel.EventSink? = null
    private var contentObserver: ContentObserver? = null
    private var volumeKeyChannel: MethodChannel? = null
    @Volatile
    private var interceptVolumeKeys: Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, MEDIA_OBSERVER_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    registerMediaObserver()
                }

                override fun onCancel(arguments: Any?) {
                    unregisterMediaObserver()
                    eventSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openBatterySettings" -> {
                        try {
                            val intent = Intent().apply {
                                action = Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", e.message, null)
                        }
                    }
                    "requestIgnoreBatteryOptimizations" -> {
                        try {
                            val intent = Intent().apply {
                                action = Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS
                                data = Uri.parse("package:$packageName")
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", e.message, null)
                        }
                    }
                    "openAppSettings" -> {
                        try {
                            val intent = Intent().apply {
                                action = Settings.ACTION_APPLICATION_DETAILS_SETTINGS
                                data = Uri.parse("package:$packageName")
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("ERROR", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        val volChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOLUME_KEY_CHANNEL)
        volumeKeyChannel = volChannel
        volChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "setInterceptVolumeKeys" -> {
                    interceptVolumeKeys = call.argument<Boolean>("enabled") ?: false
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VIDEO_COVER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "extractFirstFrame" -> {
                        val path = call.argument<String>("path")
                        val maxDimension = call.argument<Int>("maxDimension") ?: 1024
                        if (path.isNullOrEmpty()) {
                            result.error("invalid_args", "Missing 'path'", null)
                            return@setMethodCallHandler
                        }
                        thread {
                            val retriever = MediaMetadataRetriever()
                            try {
                                if (path.startsWith("content://")) {
                                    retriever.setDataSource(this, Uri.parse(path))
                                } else {
                                    retriever.setDataSource(path)
                                }
                                var bitmap = retriever.getFrameAtTime(
                                    0,
                                    MediaMetadataRetriever.OPTION_CLOSEST_SYNC
                                )
                                if (bitmap == null) {
                                    runOnUiThread { result.success(null) }
                                    return@thread
                                }
                                if (maxDimension > 0 && max(bitmap.width, bitmap.height) > maxDimension) {
                                    val scale = maxDimension.toFloat() / max(bitmap.width, bitmap.height).toFloat()
                                    val dstW = max(1, (bitmap.width * scale).roundToInt())
                                    val dstH = max(1, (bitmap.height * scale).roundToInt())
                                    val scaled = Bitmap.createScaledBitmap(bitmap, dstW, dstH, true)
                                    if (scaled != bitmap) {
                                        bitmap.recycle()
                                        bitmap = scaled
                                    }
                                }
                                val out = ByteArrayOutputStream()
                                bitmap.compress(Bitmap.CompressFormat.JPEG, 92, out)
                                bitmap.recycle()
                                val bytes = out.toByteArray()
                                runOnUiThread { result.success(bytes) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("extract_failed", e.message, null) }
                            } finally {
                                try {
                                    retriever.release()
                                } catch (_: Exception) {}
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (interceptVolumeKeys) {
            val keyCode = event.keyCode
            if (keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN) {
                if (event.action == KeyEvent.ACTION_DOWN) {
                    val direction = if (keyCode == KeyEvent.KEYCODE_VOLUME_UP) 1 else -1
                    volumeKeyChannel?.invokeMethod("onVolumeKey", mapOf("direction" to direction))
                }
                return true
            }
        }
        return super.dispatchKeyEvent(event)
    }

    private fun registerMediaObserver() {
        if (contentObserver != null) return

        val handler = Handler(Looper.getMainLooper())
        contentObserver = object : ContentObserver(handler) {
            override fun onChange(selfChange: Boolean, uri: Uri?) {
                super.onChange(selfChange, uri)
                // Avoid flooding with multiple changes in short time
                handler.removeCallbacksAndMessages(null)
                handler.postDelayed({
                    eventSink?.success("media_changed")
                }, 1000)
            }
        }

        try {
            contentResolver.registerContentObserver(
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                true,
                contentObserver!!
            )
        } catch (e: Exception) {
            // Log error or notify flutter if needed
        }
    }

    private fun unregisterMediaObserver() {
        contentObserver?.let {
            contentResolver.unregisterContentObserver(it)
            contentObserver = null
        }
    }

    override fun onDestroy() {
        unregisterMediaObserver()
        super.onDestroy()
    }
}
