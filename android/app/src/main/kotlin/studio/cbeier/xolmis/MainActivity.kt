package studio.cbeier.xolmis

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.UUID
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "XolmisIncomingFile"
        private const val METHOD_CHANNEL = "studio.cbeier.xolmis/incoming_file"
        private const val EVENT_CHANNEL = "studio.cbeier.xolmis/incoming_file_events"
        private const val INCOMING_DIR_NAME = "incoming_files"
        private const val STALE_FILE_MAX_AGE_MS = 24L * 60L * 60L * 1000L
        private const val MAX_JSON_FILE_BYTES = 50L * 1024L * 1024L
    }

    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    private var eventSink: EventChannel.EventSink? = null
    private var pendingIncomingFile: Map<String, String>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        cleanupStaleIncomingFiles()
        handleIncomingIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIncomingIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialFile" -> {
                        // Serialize behind any in-flight intent copy on ioExecutor.
                        ioExecutor.execute {
                            val payload = pendingIncomingFile
                            pendingIncomingFile = null
                            mainHandler.post {
                                result.success(payload)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    ioExecutor.execute {
                        val payload = pendingIncomingFile
                        if (payload != null && eventSink != null) {
                            pendingIncomingFile = null
                            mainHandler.post {
                                eventSink?.success(payload)
                            }
                        }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
    }

    override fun onDestroy() {
        eventSink = null
        ioExecutor.shutdown()
        super.onDestroy()
    }

    private fun handleIncomingIntent(incomingIntent: Intent?) {
        if (incomingIntent == null) return

        // Ignore intents replayed when restoring the app from Android Recents.
        if ((incomingIntent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) {
            return
        }

        val uri: Uri? = when (incomingIntent.action) {
            Intent.ACTION_VIEW -> incomingIntent.data
            Intent.ACTION_SEND ->
                extractStreamUri(incomingIntent)
                    ?: incomingIntent.clipData?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.uri
            else -> null
        }

        if (uri == null) return

        // Mark intent as consumed so configuration changes do not re-trigger import.
        incomingIntent.action = Intent.ACTION_MAIN
        incomingIntent.data = null
        incomingIntent.removeExtra(Intent.EXTRA_STREAM)

        ioExecutor.execute {
            val payload = stageIncomingUri(uri) ?: return@execute
            val sink = eventSink
            if (sink != null) {
                mainHandler.post {
                    eventSink?.success(payload) ?: run {
                        ioExecutor.execute {
                            pendingIncomingFile = payload
                        }
                    }
                }
            } else {
                pendingIncomingFile = payload
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun extractStreamUri(intent: Intent): Uri? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            intent.getParcelableExtra(Intent.EXTRA_STREAM)
        }
    }

    private fun stageIncomingUri(uri: Uri): Map<String, String>? {
        return try {
            val displayName = resolveDisplayName(uri)
            val safeName = sanitizeFileName(displayName)
            val incomingDir = File(filesDir, INCOMING_DIR_NAME)
            if (!incomingDir.exists()) {
                incomingDir.mkdirs()
            }

            val stagedFile = File(incomingDir, "${UUID.randomUUID()}_$safeName")
            contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(stagedFile).use { output ->
                    val buffer = ByteArray(16 * 1024)
                    var totalBytes = 0L
                    while (true) {
                        val read = input.read(buffer)
                        if (read == -1) break
                        totalBytes += read
                        if (totalBytes > MAX_JSON_FILE_BYTES) {
                            stagedFile.delete()
                            Log.w(TAG, "Incoming file exceeds size limit: $displayName")
                            return null
                        }
                        output.write(buffer, 0, read)
                    }
                    output.flush()
                }
            } ?: run {
                Log.w(TAG, "Could not open input stream for URI: $uri")
                return null
            }

            mapOf(
                "path" to stagedFile.absolutePath,
                "fileName" to displayName,
            )
        } catch (e: Exception) {
            Log.e(TAG, "Failed to stage incoming file from URI: $uri", e)
            null
        }
    }

    private fun resolveDisplayName(uri: Uri): String {
        if (uri.scheme == "content") {
            try {
                contentResolver.query(
                    uri,
                    arrayOf(OpenableColumns.DISPLAY_NAME),
                    null,
                    null,
                    null,
                )?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                        if (nameIndex >= 0) {
                            val name = cursor.getString(nameIndex)
                            if (!name.isNullOrBlank()) {
                                return name
                            }
                        }
                    }
                }
            } catch (e: Exception) {
                Log.w(TAG, "Failed to query display name for $uri", e)
            }
        }

        val lastSegment = uri.lastPathSegment?.substringAfterLast('/')
        return if (!lastSegment.isNullOrBlank()) lastSegment else "imported.json"
    }

    private fun sanitizeFileName(name: String): String {
        val cleaned = name.replace(Regex("[\\\\/:*?\"<>|]"), "_").trim()
        val base = if (cleaned.isEmpty()) "imported.json" else cleaned
        return if (base.lowercase().endsWith(".json")) base else "$base.json"
    }

    private fun cleanupStaleIncomingFiles() {
        ioExecutor.execute {
            try {
                val incomingDir = File(filesDir, INCOMING_DIR_NAME)
                if (!incomingDir.exists()) return@execute
                val cutoff = System.currentTimeMillis() - STALE_FILE_MAX_AGE_MS
                incomingDir.listFiles()?.forEach { file ->
                    if (file.lastModified() < cutoff) {
                        file.delete()
                    }
                }
            } catch (e: Exception) {
                Log.w(TAG, "Failed to clean stale incoming files", e)
            }
        }
    }
}
