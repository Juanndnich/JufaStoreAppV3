package com.jufastore.mobile

import android.app.Application
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.res.*
import androidx.compose.ui.text.font.*
import androidx.compose.ui.text.input.*
import androidx.compose.ui.unit.*
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import java.io.File
import java.text.NumberFormat
import java.time.*
import java.util.*
import kotlinx.coroutines.*
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import org.json.JSONObject
import uniffi.jufa_bindings.execute

fun obj(vararg items: Pair<String, Any>) =
    JSONObject().apply { items.forEach { put(it.first, it.second) } }

fun JSONObject.rows(key: String) =
    optJSONArray(key)?.let { a -> List(a.length()) { a.getJSONObject(it) } } ?: emptyList()

fun JSONObject.sub(key: String) = optJSONObject(key) ?: JSONObject()

fun JSONObject.n(key: String) = optLong(key, 0)

fun Long.fmt() = NumberFormat.getIntegerInstance(Locale.forLanguageTag("id-ID")).format(this)

fun Long.rp() = "Rp " + fmt()

fun Long.rx() = fmt() + " R$"

fun Long.rateText() =
    java.math.BigDecimal.valueOf(this, 3).stripTrailingZeros().toPlainString().replace('.', ',')

fun String.rateValue() =
    runCatching { replace(',', '.').toBigDecimal().movePointRight(3).longValueExact() }
        .getOrDefault(0L)

fun String.num() = toLongOrNull() ?: 0L

fun now() = LocalDate.now().toString()

fun JSONObject.operation() =
    put("token", UUID.randomUUID().toString()).put("stamp", System.currentTimeMillis() / 1000)

data class HistoryQuery(val month: YearMonth, val filter: String, val search: String)

class Store(val context: Application) : AndroidViewModel(context) {
    private val database = File(context.noBackupFilesDir, "jufa2.sqlite").absolutePath
    private val serial = Mutex()
    val auth = LocalAccess(context)
    var snapshot by mutableStateOf(JSONObject())
    var month by mutableStateOf(YearMonth.now())
    var filter by mutableStateOf("")
    var search by mutableStateOf("")
    val historyQuery
        get() = HistoryQuery(month, filter, search.trim())

    var page by mutableStateOf("Splash")
    var selected by mutableStateOf(JSONObject())
    var error by mutableStateOf("")
    var busy by mutableStateOf(false)
    var unlocked by mutableStateOf(false)
    var away = 0L
    var pendingPage by mutableStateOf("")
    private var hasLegacy by mutableStateOf(false)
    private val migration =
        context.getSharedPreferences("migration", android.content.Context.MODE_PRIVATE)
    private var migrationReviewed by mutableStateOf(migration.getBoolean("reviewed", false))
    val canImportLegacy
        get() = hasLegacy && !snapshot.optBoolean("initialized") && snapshot.n("legacy") == 0L

    val needsMigration
        get() = canImportLegacy && !migrationReviewed

    fun completeReview() {
        migration.edit().putBoolean("reviewed", true).apply()
        migrationReviewed = true
    }

    fun receiveNotification(update: Boolean) {
        pendingPage = if (update) "Pembaruan" else "Notifikasi"
        if (unlocked) openPending()
    }

    fun openPending() {
        if (!busy && unlocked && !isNew && !needsMigration && pendingPage.isNotEmpty()) {
            go(pendingPage)
            pendingPage = ""
        }
    }

    val profile
        get() = snapshot.sub("profile")

    val stock
        get() = snapshot.n("stock")

    val low
        get() =
            profile.optBoolean("alerts", true) &&
                stock <= profile.n("threshold") &&
                snapshot.optBoolean("initialized")

    val isNew
        get() = profile.length() == 0

    private var stack = mutableListOf<String>()

    fun go(dest: String) {
        if (!unlocked || needsMigration || isNew) return
        if (dest == "Beranda") month = YearMonth.now()
        if (dest in tabs) stack.clear() else if (page != dest) stack.add(page)
        page = dest
    }

    fun home() {
        stack.clear()
        page = "Beranda"
        month = YearMonth.now()
        reload()
    }

    fun back() {
        if (busy) return
        page = stack.removeLastOrNull() ?: "Beranda"
    }

    fun lock() {
        if (auth.exists && (page != "Splash" || ready)) {
            stack.clear()
            unlocked = false
            selected = JSONObject()
            error = ""
            search = ""
            filter = ""
            month = YearMonth.now()
            page = "PIN"
        }
    }

    suspend fun call(o: JSONObject): JSONObject =
        withContext(Dispatchers.IO) {
            serial.withLock {
                try {
                    JSONObject(execute(database, o.toString()))
                } catch (e: uniffi.jufa_bindings.StoreException.Invalid) {
                    throw IllegalArgumentException(e.reason, e)
                }
            }
        }

    fun work(task: suspend () -> Unit) {
        if (busy) return
        busy = true
        viewModelScope.launch {
            try {
                task()
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                error = e.userMessage()
            } finally {
                busy = false
                openPending()
            }
        }
    }

    suspend fun refresh() {
        snapshot =
            call(
                obj(
                    "kind" to "snapshot",
                    "from" to month.atDay(1),
                    "to" to month.atEndOfMonth(),
                    "day" to now(),
                )
            )
    }

    fun reload() = work { refresh() }

    suspend fun entries(query: HistoryQuery, offset: Int = 0): List<JSONObject> =
        call(
                obj(
                    "kind" to "history",
                    "from" to query.month.atDay(1),
                    "to" to query.month.atEndOfMonth(),
                    "filter" to query.filter,
                    "search" to query.search,
                    "offset" to offset,
                )
            )
            .rows("rows")

    var ready by mutableStateOf(false)
        private set

    fun start() = work {
        refresh()
        hasLegacy = withContext(Dispatchers.IO) { LegacyImport.exists(context) }
        ready = true
    }

    fun finishLaunch() {
        if (!ready || page != "Splash") return
        when {
            auth.exists -> lock()
            isNew -> page = "Selamat datang"
            else -> page = "Pulihkan akses"
        }
    }

    fun save(o: JSONObject, onDone: (Long) -> Unit) = work {
        check(unlocked) { "Buka kunci aplikasi terlebih dahulu." }
        val origin = page
        if (!o.has("token")) o.operation()
        val result = call(o)
        val oldLow = low
        val oldStock = stock
        refresh()
        if (unlocked && page == origin) onDone(result.n("id"))
        if (low && (!oldLow || oldStock > 0 && stock == 0L))
            runCatching { Alerts.stock(context, stock) }
    }
}

// Avoid displaying provider paths, raw JSON or signed download URLs in dialogs.
fun Exception.userMessage(): String = when (this) {
    is java.io.IOException -> "Koneksi atau akses berkas gagal. Periksa jaringan dan izin."
    is SecurityException -> "Akses ditolak. Periksa izin aplikasi."
    is IllegalArgumentException, is IllegalStateException ->
        message?.takeIf { !it.contains("://") && !it.contains("/data/") }?.take(200)
            ?: "Periksa data dan coba kembali."
    else -> "Operasi gagal. Coba kembali."
}
