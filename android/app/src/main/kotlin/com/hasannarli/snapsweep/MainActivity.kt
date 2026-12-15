package com.hasannarli.snapsweep

import android.app.Activity
import android.content.ContentUris
import android.content.Intent
import android.os.Build
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingFavorite: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "supportsFavorites" ->
                        result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.R)
                    "favorite" ->
                        favorite(call.argument<List<Map<String, Any>>>("items").orEmpty(), result)
                    else -> result.notImplemented()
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
    }
}
