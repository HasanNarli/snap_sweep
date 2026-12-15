package com.hasannarli.snapsweep

import android.app.Activity
import android.content.ContentUris
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.effect.Presentation
import androidx.media3.transformer.Composition
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.Effects
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.ProgressHolder
import androidx.media3.transformer.Transformer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var pendingFavorite: MethodChannel.Result? = null
    private var channel: MethodChannel? = null
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "supportsFavorites" ->
                        result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.R)
                    "supportsCompression" ->
                        result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q)
                    "favorite" ->
                        favorite(call.argument<List<Map<String, Any>>>("items").orEmpty(), result)
                    "compressVideo" -> compressVideo(
                        call.argument<String>("id")!!,
                        call.argument<Int>("shortSide") ?: 0,
                        call.argument<Number>("bytes")?.toLong() ?: 0L,
                        result,
                    )
                    else -> result.notImplemented()
                }
            }
        }
    }

    // One system confirmation for the whole batch (Android 11+).
    private fun favorite(items: List<Map<String, Any>>, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R || items.isEmpty() || pendingFavorite != null) {
            result.success(false)
            return
        }
        try {
            val uris = items.map { item ->
                val base = if (item["video"] == true) {
                    MediaStore.Video.Media.EXTERNAL_CONTENT_URI
                } else {
                    MediaStore.Images.Media.EXTERNAL_CONTENT_URI
                }
                ContentUris.withAppendedId(base, (item["id"] as String).toLong())
            }
            val request = MediaStore.createFavoriteRequest(contentResolver, uris, true)
            pendingFavorite = result
            startIntentSenderForResult(request.intentSender, FAVORITE_REQUEST, null, 0, 0, 0)
        } catch (e: Exception) {
            pendingFavorite = null
            result.error("favorite_failed", e.message, null)
        }
    }

    // Re-encodes one video (HEVC, short side at most 1080) and saves it next to
    // the original. The original is never touched here.
    private fun compressVideo(id: String, shortSide: Int, originalBytes: Long, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            result.success(mapOf("outcome" to "failed"))
            return
        }
        val input = ContentUris.withAppendedId(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, id.toLong())
        val output = File(cacheDir, "compress_$id.mp4").apply { delete() }
        val videoEffects = if (shortSide > TARGET_SHORT_SIDE) {
            listOf(Presentation.createForShortSide(TARGET_SHORT_SIDE))
        } else {
            emptyList()
        }
        val item = EditedMediaItem.Builder(MediaItem.fromUri(input))
            .setEffects(Effects(emptyList(), videoEffects))
            .build()

        var done = false
        val transformer = Transformer.Builder(this)
            .setVideoMimeType(MimeTypes.VIDEO_H265)
            .addListener(object : Transformer.Listener {
                override fun onCompleted(composition: Composition, exportResult: ExportResult) {
                    done = true
                    result.success(finishCompression(input, output, originalBytes))
                }

                override fun onError(
                    composition: Composition,
                    exportResult: ExportResult,
                    exception: ExportException,
                ) {
                    done = true
                    output.delete()
                    result.success(mapOf("outcome" to "failed"))
                }
            })
            .build()

        try {
            transformer.start(item, output.absolutePath)
        } catch (e: Exception) {
            output.delete()
            result.success(mapOf("outcome" to "failed"))
            return
        }

        val holder = ProgressHolder()
        main.post(object : Runnable {
            override fun run() {
                if (done) return
                if (transformer.getProgress(holder) == Transformer.PROGRESS_STATE_AVAILABLE) {
                    channel?.invokeMethod(
                        "compressProgress",
                        mapOf("id" to id, "progress" to holder.progress / 100.0),
                    )
                }
                main.postDelayed(this, 400)
            }
        })
    }

    private fun finishCompression(input: Uri, output: File, originalBytes: Long): Map<String, Any> {
        val bytes = output.length()
        if (bytes <= 0 || (originalBytes > 0 && bytes > originalBytes * MAX_RATIO)) {
            output.delete()
            return mapOf("outcome" to "notSmaller")
        }
        return try {
            val saved = saveBeside(input, output)
            output.delete()
            if (saved == null) {
                mapOf("outcome" to "failed")
            } else {
                mapOf("outcome" to "compressed", "id" to saved.toString(), "bytes" to bytes)
            }
        } catch (e: Exception) {
            output.delete()
            mapOf("outcome" to "failed")
        }
    }

    // Keeps the original's date; falls back to Movies/SnapSweep when the
    // original's folder isn't writable (e.g. WhatsApp's).
    private fun saveBeside(input: Uri, file: File): Long? {
        var name = "video"
        var dateTaken = System.currentTimeMillis()
        var folder: String? = null
        contentResolver.query(
            input,
            arrayOf(
                MediaStore.Video.Media.DISPLAY_NAME,
                MediaStore.Video.Media.DATE_TAKEN,
                MediaStore.Video.Media.RELATIVE_PATH,
            ),
            null,
            null,
            null,
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                name = cursor.getString(0)?.substringBeforeLast('.') ?: name
                if (!cursor.isNull(1)) dateTaken = cursor.getLong(1)
                folder = cursor.getString(2)
            }
        }
        val fallback = Environment.DIRECTORY_MOVIES + "/SnapSweep/"
        for (path in listOfNotNull(folder, fallback).distinct()) {
            val uri = insertVideo(file, "${name}_compressed.mp4", path, dateTaken) ?: continue
            return ContentUris.parseId(uri)
        }
        return null
    }

    private fun insertVideo(file: File, name: String, folder: String, dateTaken: Long): Uri? {
        val values = ContentValues().apply {
            put(MediaStore.Video.Media.DISPLAY_NAME, name)
            put(MediaStore.Video.Media.MIME_TYPE, "video/mp4")
            put(MediaStore.Video.Media.RELATIVE_PATH, folder)
            put(MediaStore.Video.Media.DATE_TAKEN, dateTaken)
            put(MediaStore.Video.Media.IS_PENDING, 1)
        }
        val collection = MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val uri = try {
            contentResolver.insert(collection, values)
        } catch (e: Exception) {
            null
        } ?: return null
        return try {
            contentResolver.openOutputStream(uri)!!.use { out -> file.inputStream().use { it.copyTo(out) } }
            contentResolver.update(
                uri,
                ContentValues().apply { put(MediaStore.Video.Media.IS_PENDING, 0) },
                null,
                null,
            )
            uri
        } catch (e: Exception) {
            contentResolver.delete(uri, null, null)
            null
        }
    }

    @Deprecated("Needed for the MediaStore confirmation result")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == FAVORITE_REQUEST) {
            pendingFavorite?.success(resultCode == Activity.RESULT_OK)
            pendingFavorite = null
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    private companion object {
        const val CHANNEL = "snapsweep/media"
        const val FAVORITE_REQUEST = 4711
        const val TARGET_SHORT_SIDE = 1080
        // A copy must be at least 20% smaller to be worth keeping.
        const val MAX_RATIO = 0.8
    }
}
