package com.jufastore.jufa_store

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.TimeUnit

class UpdateCheckBackgroundWorker(
    appContext: Context,
    workerParams: WorkerParameters
) : CoroutineWorker(appContext, workerParams) {

    override suspend fun doWork(): Result = withContext(Dispatchers.IO) {
        try {
            val prefs = applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val enabled = prefs.getBoolean(KEY_UPDATE_NOTIF_ENABLED, true)
            if (!enabled) {
                return@withContext Result.success()
            }

            val connection = (URL(GITHUB_LATEST_RELEASE_URL).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 10_000
                readTimeout = 10_000
                setRequestProperty("Accept", "application/vnd.github+json")
                setRequestProperty("User-Agent", "JufaStore-Android-Updater")
            }

            try {
                if (connection.responseCode != HttpURLConnection.HTTP_OK) {
                    return@withContext Result.success()
                }
                val bodyText = connection.inputStream.bufferedReader().use { it.readText() }
                val json = JSONObject(bodyText)

                if (json.optBoolean("draft", false) || json.optBoolean("prerelease", false)) {
                    return@withContext Result.success()
                }

                val tagName = json.optString("tag_name", "").trim()
                if (tagName.isEmpty()) {
                    return@withContext Result.success()
                }

                val installedVersion = getInstalledVersionName(applicationContext)
                if (!isNewerVersion(installedVersion, tagName)) {
                    return@withContext Result.success()
                }

                val lastNotified = prefs.getString(KEY_LAST_NOTIFIED_VERSION, "") ?: ""
                if (lastNotified == tagName) {
                    return@withContext Result.success()
                }

                val releaseBody = json.optString("body", "")
                val summary = extractSummary(releaseBody, tagName)
                val title = "Pembaruan Aplikasi $tagName"

                showUpdateNotification(title, summary)

                prefs.edit()
                    .putString(KEY_LAST_NOTIFIED_VERSION, tagName)
                    .putString(KEY_PENDING_NATIVE_TITLE, title)
                    .putString(KEY_PENDING_NATIVE_BODY, summary)
                    .apply()
            } finally {
                connection.disconnect()
            }
        } catch (_: Exception) {
            // Silent failure when offline or rate-limited; next periodic run will retry.
        }
        Result.success()
    }

    private fun showUpdateNotification(title: String, body: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                applicationContext,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) return
        }

        val manager = applicationContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val soundUri = Uri.parse("android.resource://${applicationContext.packageName}/raw/notification")

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            if (manager.getNotificationChannel(CHANNEL_ID) == null) {
                val audioAttributes = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    CHANNEL_NAME,
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = CHANNEL_DESC
                    setSound(soundUri, audioAttributes)
                    enableVibration(true)
                }
                manager.createNotificationChannel(channel)
            }
        }

        val launchIntent = Intent(applicationContext, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_NATIVE_ROUTE, "/app-update")
        }

        val pendingFlags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val pendingIntent = PendingIntent.getActivity(
            applicationContext,
            NOTIFICATION_ID,
            launchIntent,
            pendingFlags
        )

        val notification = NotificationCompat.Builder(applicationContext, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setSound(soundUri)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .build()

        NotificationManagerCompat.from(applicationContext).notify(NOTIFICATION_ID, notification)
    }

    companion object {
        const val WORK_NAME = "jufa_store_bg_update_check"
        const val EXTRA_NATIVE_ROUTE = "native_route"
        const val PREFS_NAME = "FlutterSharedPreferences"
        const val KEY_UPDATE_NOTIF_ENABLED = "flutter.update_notif_enabled"
        const val KEY_LAST_NOTIFIED_VERSION = "flutter.last_notified_version"
        const val KEY_PENDING_NATIVE_TITLE = "flutter.pending_native_update_title"
        const val KEY_PENDING_NATIVE_BODY = "flutter.pending_native_update_body"

        private const val GITHUB_LATEST_RELEASE_URL =
            "https://api.github.com/repos/Juanndnich/JufaStoreAppV3/releases/latest"
        private const val CHANNEL_ID = "jufa_store_updates_v2"
        private const val CHANNEL_NAME = "Pembaruan Aplikasi"
        private const val CHANNEL_DESC =
            "Notifikasi saat versi APK terbaru Jufa Store tersedia di GitHub Releases."
        private const val NOTIFICATION_ID = 1001

        fun schedule(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()

            val request = PeriodicWorkRequestBuilder<UpdateCheckBackgroundWorker>(
                15,
                TimeUnit.MINUTES
            )
                .setConstraints(constraints)
                .build()

            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                WORK_NAME,
                ExistingPeriodicWorkPolicy.KEEP,
                request
            )
        }

        fun cancel(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(WORK_NAME)
        }

        private fun getInstalledVersionName(context: Context): String {
            return try {
                val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    context.packageManager.getPackageInfo(
                        context.packageName,
                        PackageManager.PackageInfoFlags.of(0)
                    )
                } else {
                    @Suppress("DEPRECATION")
                    context.packageManager.getPackageInfo(context.packageName, 0)
                }
                info.versionName ?: "1.0.0"
            } catch (_: Exception) {
                "1.0.0"
            }
        }

        private fun isNewerVersion(installed: String, remote: String): Boolean {
            val localParts = parseSemverParts(installed)
            val remoteParts = parseSemverParts(remote)
            for (i in 0 until 3) {
                if (remoteParts[i] != localParts[i]) {
                    return remoteParts[i] > localParts[i]
                }
            }
            return false
        }

        private fun parseSemverParts(raw: String): IntArray {
            val cleaned = raw.trim()
                .removePrefix("v")
                .removePrefix("V")
                .substringBefore("+")
                .substringBefore("-")
            val segments = cleaned.split(".")
            return IntArray(3) { index ->
                segments.getOrNull(index)?.toIntOrNull() ?: 0
            }
        }

        private fun extractSummary(body: String, tagName: String): String {
            val firstLine = body.lineSequence()
                .map { it.trim().trimStart('#', '-', '*', '•', ' ').trim() }
                .firstOrNull { it.isNotEmpty() }
            return if (!firstLine.isNullOrEmpty()) {
                "$firstLine — Ketuk untuk unduh & pasang update."
            } else {
                "Versi $tagName siap dipasang langsung di dalam aplikasi."
            }
        }
    }
}
