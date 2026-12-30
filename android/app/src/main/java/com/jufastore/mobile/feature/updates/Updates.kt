package com.jufastore.mobile

import android.content.*
import android.content.pm.*
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.*
import androidx.compose.ui.text.font.*
import androidx.compose.ui.text.input.*
import androidx.compose.ui.unit.*
import androidx.core.content.FileProvider
import androidx.work.*
import java.io.File
import java.net.URL
import java.security.MessageDigest
import java.time.*
import java.util.*
import java.util.concurrent.TimeUnit
import javax.net.ssl.HttpsURLConnection
import kotlinx.coroutines.*
import org.json.JSONObject

data class Release(
    val tag: String,
    val notes: String,
    val url: String,
    val bytes: Long,
    val digest: String,
)

object Updates {
    private const val repository = "Juanndnich/JufaStoreAppV3"
    private const val signer = "b5688758f2281661f8e0cea29ab025dbfb79c9f290fbad81d8caaf01fe06e3f8"
    private const val production = "com.jufastore.app"

    private fun prefs(ctx: Context) = ctx.getSharedPreferences("updates", Context.MODE_PRIVATE)

    fun enabled(ctx: Context) = prefs(ctx).getBoolean("enabled", true)

    fun schedule(ctx: Context) {
        if (BuildConfig.DEBUG || !enabled(ctx)) return
        val net =
            androidx.work.Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()
        val wm = WorkManager.getInstance(ctx)
        wm.enqueueUniquePeriodicWork(
            "release-check",
            ExistingPeriodicWorkPolicy.KEEP,
            PeriodicWorkRequestBuilder<ReleaseWorker>(12, TimeUnit.HOURS)
                .setConstraints(net)
                .build(),
        )
        if (System.currentTimeMillis() - prefs(ctx).getLong("last", 0) > 6 * 3600000L)
            wm.enqueueUniqueWork(
                "resume-check",
                ExistingWorkPolicy.KEEP,
                OneTimeWorkRequestBuilder<ReleaseWorker>().setConstraints(net).build(),
            )
    }

    fun enable(ctx: Context, value: Boolean) {
        prefs(ctx).edit().putBoolean("enabled", value).apply()
        if (value) schedule(ctx)
        else
            listOf("release-check", "resume-check").forEach {
                WorkManager.getInstance(ctx).cancelUniqueWork(it)
            }
    }

    private fun network(url: String): HttpsURLConnection {
        val c = URL(url).openConnection() as HttpsURLConnection
        c.connectTimeout = 12000
        c.readTimeout = 30000
        c.setRequestProperty("User-Agent", "JufaStore-Android")
        return c
    }

    fun latest(): Release? {
        val conn = network("https://api.github.com/repos/$repository/releases/latest")
        val result =
            try {
                JSONObject(conn.inputStream.bufferedReader().use { it.readText() })
            } finally {
                conn.disconnect()
            }
        val tag = result.getString("tag_name")
        require(Regex("v[0-9]+[.][0-9]+[.][0-9]+").matches(tag)) { "Tag rilis tidak valid." }
        val remote = tag.drop(1).split('.').map { it.toInt() }
        val local = BuildConfig.VERSION_NAME.substringBefore('-').split('.').map { it.toInt() }
        val i = remote.indices.firstOrNull { remote[it] != local[it] } ?: return null
        if (remote[i] < local[i]) return null
        val expected = "jufa-store-$tag.apk"
        val asset = result.rows("assets").single { it.optString("name") == expected }
        val address = "https://github.com/$repository/releases/download/$tag/$expected"
        require(address == asset.getString("browser_download_url"))
        val digest = asset.optString("digest").removePrefix("sha256:")
        require(Regex("[a-f0-9]{64}").matches(digest)) { "SHA-256 rilis belum tersedia." }
        return Release(tag, result.optString("body").take(4000), address, asset.n("size"), digest)
    }

    @Synchronized
    fun check(ctx: Context) {
        if (!enabled(ctx) || BuildConfig.DEBUG) return
        val p = prefs(ctx)
        if (System.currentTimeMillis() - p.getLong("last", 0) < 3600000L) return
        val next = latest()
        p.edit().putLong("last", System.currentTimeMillis()).apply()
        if (
            next != null &&
                p.getString("notified", "") != next.tag &&
                Alerts.send(ctx, 2, "Jufa Store " + next.tag, next.notes.take(360))
        )
            p.edit().putString("notified", next.tag).apply()
    }

    private fun digest(bytes: ByteArray) = bytes.joinToString("") { "%02x".format(Locale.ROOT, it) }

    @Suppress("DEPRECATION")
    private fun signed(info: PackageInfo): Boolean {
        val signers =
            if (Build.VERSION.SDK_INT >= 28) info.signingInfo?.apkContentsSigners
            else info.signatures
        val cert = signers?.singleOrNull() ?: return false
        return digest(MessageDigest.getInstance("SHA-256").digest(cert.toByteArray())) == signer
    }

    @Suppress("DEPRECATION")
    fun download(ctx: Context, r: Release, progress: (Float) -> Unit): Intent {
        check(!BuildConfig.DEBUG && ctx.packageName == production)
        require(r.bytes in 1..220000000L)
        val dir = File(ctx.cacheDir, "verified").apply { mkdirs() }
        val file = File(dir, "install.apk")
        val partial = File(ctx.cacheDir, "jufa-pending.apk")
        val conn = network(r.url)
        val hash = MessageDigest.getInstance("SHA-256")
        var total = 0L
        try {
            conn.inputStream.use { src ->
                partial.outputStream().use { out ->
                    val buf = ByteArray(65536)
                    while (true) {
                        val n = src.read(buf)
                        if (n < 0) break
                        total += n
                        check(total <= r.bytes)
                        hash.update(buf, 0, n)
                        out.write(buf, 0, n)
                        progress(total.toFloat() / r.bytes)
                    }
                }
            }
        } finally {
            conn.disconnect()
        }
        check(total == r.bytes && digest(hash.digest()) == r.digest) {
            "Berkas unduhan tidak cocok."
        }
        val pm = ctx.packageManager
        val flags =
            if (Build.VERSION.SDK_INT >= 28) PackageManager.GET_SIGNING_CERTIFICATES
            else PackageManager.GET_SIGNATURES
        val info = checkNotNull(pm.getPackageArchiveInfo(partial.absolutePath, flags))
        val installed = pm.getPackageInfo(ctx.packageName, flags)
        val newer =
            if (Build.VERSION.SDK_INT >= 28) info.longVersionCode > installed.longVersionCode
            else info.versionCode > installed.versionCode
        check(
            info.packageName == production &&
                "v" + info.versionName == r.tag &&
                newer &&
                signed(info) &&
                signed(installed)
        ) {
            "Versi atau tanda tangan APK tidak sesuai."
        }
        java.util.zip.ZipFile(partial).use { apk ->
            check(
                Build.SUPPORTED_ABIS.any {
                    apk.getEntry("lib/$it/libjufa_bindings.so") != null &&
                        apk.getEntry("lib/$it/libjnidispatch.so") != null
                }
            ) {
                "APK tidak mendukung prosesor HP."
            }
        }
        check(partial.renameTo(file)) { "Tidak dapat menyiapkan pemasangan. Coba kembali." }
        val uri = FileProvider.getUriForFile(ctx, ctx.packageName + ".updates", file)
        return Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
    }
}

class ReleaseWorker(ctx: Context, params: WorkerParameters) : CoroutineWorker(ctx, params) {
    override suspend fun doWork(): Result =
        withContext(Dispatchers.IO) {
            try {
                Updates.check(applicationContext)
                Result.success()
            } catch (e: Exception) {
                if (runAttemptCount < 3) Result.retry() else Result.failure()
            }
        }
}

@Composable
fun UpdatePage(vm: Store) {
    val ctx = LocalContext.current
    var next by remember { mutableStateOf<Release?>(null) }
    var result by remember { mutableStateOf("") }
    var enabled by remember { mutableStateOf(Updates.enabled(ctx)) }
    var progress by remember { mutableFloatStateOf(0f) }
    Hero("Versi terpasang", "Jufa Store", BuildConfig.VERSION_NAME)
    Row(verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.weight(1f)) { Label("Periksa otomatis", fg) }
        Switch(
            enabled,
            {
                enabled = it
                Updates.enable(ctx, it)
            },
        )
    }
    Action("Periksa pembaruan", enabled = !vm.busy) {
        vm.work {
            next = withContext(Dispatchers.IO) { Updates.latest() }
            result = next?.let { "Tersedia " + it.tag } ?: "Tidak ada rilis yang lebih baru."
        }
    }
    Label(result)
    next?.let { r ->
        Panel {
            Title("Apa yang baru")
            Label(r.notes)
            PairLine("Ukuran", (r.bytes / 1024).fmt() + " KB")
        }
        if (!BuildConfig.DEBUG) {
            if (progress > 0f)
                LinearProgressIndicator(progress = { progress }, modifier = Modifier.fillMaxWidth())
            Action("Unduh dan pasang", enabled = !vm.busy) {
                progress = 0f
                if (!ctx.packageManager.canRequestPackageInstalls())
                    ctx.startActivity(
                        Intent(
                            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                            Uri.parse("package:" + ctx.packageName),
                        )
                    )
                else
                    vm.work {
                        val intent =
                            withContext(Dispatchers.IO) {
                                Updates.download(ctx, r) { progress = it }
                            }
                        if (vm.unlocked) ctx.startActivity(intent)
                    }
            }
        }
    }
}
