package com.zibaentertainment.simple_plate

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.DocumentsContract
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

/**
 * Android's own "save as" window for a backup. The share menu has no way to simply keep a file on
 * the phone.
 *
 * `save` gets the path of the finished file and answers whether it was saved: false when the
 * window was closed without saving, an error when it couldn't be written.
 */
class BackupSaver(private val activity: Activity, private val channel: String) {
    private var source: String? = null
    private var reply: MethodChannel.Result? = null

    fun listen(messenger: BinaryMessenger) {
        MethodChannel(messenger, channel).setMethodCallHandler { call, result ->
            if (call.method == "save") open(call.arguments as String, result)
            else result.notImplemented()
        }
    }

    private fun open(path: String, result: MethodChannel.Result) {
        // A second tap while the window is opening.
        if (reply != null) return result.success(false)
        val window = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/json")
            .putExtra(Intent.EXTRA_TITLE, File(path).name)
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(window, REQUEST)
            source = path
            reply = result
        } catch (e: ActivityNotFoundException) {
            result.error("no_window", e.message, null)
        }
    }

    /** True when the result was for this window. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        val from = source
        // Null when Android closed the app behind the window. The file is still written then, there
        // is only nobody left to tell.
        val to = reply
        source = null
        reply = null
        val target = data?.data
        if (resultCode != Activity.RESULT_OK || target == null || from == null) {
            to?.success(false)
            return true
        }
        // The place can be a cloud, so not on the main thread.
        Thread {
            val error = write(File(from), target)
            activity.runOnUiThread {
                if (error == null) to?.success(true) else to?.error("not_saved", error, null)
            }
        }.start()
        return true
    }

    /** What went wrong, or null. The window has made an empty file by now; that one goes again. */
    private fun write(from: File, target: Uri): String? {
        val resolver = activity.contentResolver
        return try {
            val out = resolver.openOutputStream(target) ?: throw IOException("no stream")
            out.use { to -> from.inputStream().use { it.copyTo(to) } }
            null
        } catch (e: Exception) {
            Log.w("BackupSaver", "not saved", e)
            try {
                DocumentsContract.deleteDocument(resolver, target)
            } catch (_: Exception) {
            }
            e.toString()
        }
    }

    fun keep(state: Bundle) = state.putString(KEY, source)

    fun restore(state: Bundle?) {
        source = state?.getString(KEY)
    }

    private companion object {
        const val REQUEST = 4127
        const val KEY = "backup_source"
    }
}
