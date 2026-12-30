package com.jufastore.mobile

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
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
import java.time.*
import java.time.format.DateTimeFormatter
import java.util.*
import kotlinx.coroutines.*
import org.json.JSONObject

val categories =
    linkedMapOf(
        "" to "Semua aktivitas",
        "sale" to "Semua penjualan",
        "regular" to "Penjualan Robux",
        "visend" to "Visend",
        "gig" to "Gift in Game",
        "difference" to "Penjualan dengan selisih",
        "stock" to "Stok masuk",
        "use" to "Pemakaian pribadi",
        "repay" to "Pelunasan",
        "reverse" to "Koreksi",
    )

@Composable
fun Period(vm: Store) {
    Row(
        Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        TextButton(enabled = !vm.busy, onClick = { vm.month = vm.month.minusMonths(1) }) {
            Text("‹", fontSize = 24.sp)
        }
        Title(
            vm.month.format(
                DateTimeFormatter.ofPattern("MMMM yyyy", Locale.forLanguageTag("id-ID"))
            ),
            16,
        )
        TextButton(
            enabled = !vm.busy && vm.month < YearMonth.now(),
            onClick = { vm.month = vm.month.plusMonths(1) },
        ) {
            Text("›", fontSize = 24.sp)
        }
    }
}

@Composable
fun EntryRow(vm: Store, e: JSONObject) {
    val type = e.getString("kind")
    if (type == "legacy") {
        Panel {
            PairLine("Arsip   /   " + e.optString("day"), (-e.n("qty")).rx())
            PairLine(e.optString("label"), e.n("cash").rp())
            Label("Pembayaran tercatat di versi lama")
        }
        return
    }
    Panel({
        vm.selected = e
        vm.go("Detail transaksi")
    }) {
        PairLine(
            when (type) {
                "sale" -> categories[e.optString("channel")] ?: "Penjualan Robux"
                "reverse" -> "Koreksi " + categories[e.optString("channel")].orEmpty()
                else -> categories[type] ?: "Saldo awal"
            },
            when (type) {
                "sale",
                "reverse",
                "repay" -> e.n("cash").rp()
                else -> e.n("qty").rx()
            },
        )
        Label(
            e.optString("label") + "   /   " + e.optString("day") + "   /   JS-" + e.n("id"),
            size = 12,
        )
        if (e.n("reversed") == 1L) Label("Sudah dikoreksi", warn)
    }
}

@Composable
fun ExportCsv(vm: Store, query: HistoryQuery = vm.historyQuery) {
    val ctx = LocalContext.current
    var done by remember(query) { mutableStateOf(false) }
    var requested by remember { mutableStateOf<HistoryQuery?>(null) }
    val save =
        rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("text/csv")) { uri
            ->
            val selected = requested
            requested = null
            if (uri != null && selected != null && vm.unlocked)
                vm.work {
                    val data = StringBuilder("Bukti,Tanggal,Jenis,Mutasi Robux,Uang,Modal,Saluran\r\n")
                    var count = 0
                    do {
                        val part = vm.entries(selected, count)
                        if (!vm.unlocked) return@work
                        part.forEach { r ->
                            data.appendLine(
                                listOf(
                                        (if (selected.filter == "legacy") "ARSIP-" else "JS-") +
                                            r.n("id"),
                                        LocalDate.parse(r.getString("day")),
                                        r.getString("kind"),
                                        r.n("qty"),
                                        r.n("cash"),
                                        r.n("cost"),
                                        if (r.optString("kind") in listOf("sale", "reverse"))
                                            r.optString("channel") else "",
                                    )
                                    .joinToString(",")
                            )
                        }
                        count += part.size
                    } while (part.size == 100)
                    withContext(Dispatchers.IO) {
                        if (!vm.unlocked) return@withContext
                        checkNotNull(ctx.contentResolver.openOutputStream(uri, "wt"))
                            .bufferedWriter()
                            .use { it.write(data.toString()) }
                    }
                    done = true
                }
        }
    Action("Ekspor CSV", false, !vm.busy) {
        done = false
        requested = query
        save.launch("Jufa-" + query.month + ".csv")
    }
    if (done) Label("CSV tersimpan.")
}

@Composable
fun History(vm: Store) {
    var drop by remember { mutableStateOf(false) }
    Field("Cari bukti, game, item, akun atau catatan", vm.search) { vm.search = it }
    Box {
        val filters =
            if (vm.snapshot.n("legacy") == 1L) categories + ("legacy" to "Arsip Robux lama")
            else categories
        Panel({ drop = true }) { PairLine("Jenis aktivitas", filters[vm.filter].orEmpty() + "  ⌄") }
        DropdownMenu(expanded = drop, onDismissRequest = { drop = false }) {
            filters.forEach { (k, v) ->
                DropdownMenuItem(
                    text = { Text(v) },
                    onClick = {
                        vm.filter = k
                        drop = false
                    },
                )
            }
        }
    }
    Period(vm)
    val query = vm.historyQuery
    var history by remember(query) { mutableStateOf(emptyList<JSONObject>()) }
    var more by remember(query) { mutableStateOf(false) }
    var page by remember(query) { mutableIntStateOf(0) }
    var loading by remember(query) { mutableStateOf(true) }
    LaunchedEffect(query, page) {
        loading = true
        try {
            val offset = history.size
            if (offset == 0) delay(200)
            val rows = vm.entries(query, offset)
            history = if (offset == 0) rows else history + rows
            more = rows.size == 100
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            vm.error = e.userMessage()
        } finally {
            loading = false
        }
    }
    if (loading) Label("Memuat riwayat…")
    else if (history.isEmpty()) Label("Belum ada aktivitas untuk filter ini.")
    history.forEach { EntryRow(vm, it) }
    if (more) Action("Muat lagi", false, !loading && !vm.busy) { page++ }
    ExportCsv(vm)
}

@Composable
fun Detail(vm: Store) {
    val e = vm.selected
    val sale = e.optString("kind") == "sale"
    var cancel by remember { mutableStateOf(false) }
    var pin by remember { mutableStateOf("") }
    var reason by remember { mutableStateOf("") }
    var returned by remember { mutableStateOf(false) }
    var proof by remember { mutableStateOf(0L) }
    Hero("JS-" + e.n("id"), e.optString("label"), e.optString("day"))
    Panel {
        PairLine("Mutasi stok", e.n("qty").rx())
        if (sale) {
            PairLine("Jenis", categories[e.optString("channel")].orEmpty())
            if (e.optString("channel") == "gig") {
                PairLine("Game", e.optString("game"))
                PairLine("Item", e.optString("item"))
                PairLine("Penerima", e.optString("recipient"))
            }
            PairLine("Rate per Robux", "Rp " + e.n("rate").rateText())
            PairLine("Dipesan", e.n("ordered").rx())
            PairLine("Tagihan awal", e.n("expected").rp())
        }
        PairLine("Uang", e.n("cash").rp())
        PairLine("Modal", e.n("cost").rp())
        if (sale || e.optString("kind") == "reverse")
            PairLine("Laba kotor", (e.n("cash") - e.n("cost")).rp())
        if (e.n("original") > 0) PairLine("Bukti asal", "JS-" + e.n("original"))
        if (e.optString("note").isNotBlank()) Label(e.optString("note"))
    }
    if (proof > 0) {
        SavedMark()
        Title("Koreksi tercatat")
        PairLine("Bukti koreksi", "JS-" + proof)
        PairLine("Stok akhir", vm.stock.rx())
        Action("Kembali ke riwayat") { vm.go("Riwayat") }
        return
    }
    if (!sale) return
    if (e.n("reversed") == 1L) {
        Label("Sudah dikoreksi", warn)
        return
    }
    ShareReceipt(
        e.n("id"),
        -e.n("qty"),
        e.n("cash"),
        e.optString("day"),
        vm.profile.optString("store"),
        e.n("expected"),
        e,
    )
    if (!cancel) Action("Koreksi transaksi", false) { cancel = true }
    else {
        Panel {
            Label("Seluruh transaksi akan dibatalkan", warn, 15, true)
            PairLine("Stok kembali", (-e.n("qty")).rx())
            PairLine("Koreksi omzet", (-e.n("cash")).rp())
            PairLine("Koreksi laba", (e.n("cost") - e.n("cash")).rp())
            Row(verticalAlignment = Alignment.CenterVertically) {
                Checkbox(returned, { returned = it })
                Label("Robux belum keluar atau sudah kembali. Pembayaran sudah dikembalikan.")
            }
        }
        Field("Alasan", reason) { reason = it }
        Field("PIN", pin, true, true) { pin = it }
        Action(
            "Konfirmasi pembatalan penuh",
            enabled = returned && reason.isNotBlank() && pin.length == 6 && !vm.busy,
        ) {
            vm.work {
                withContext(Dispatchers.IO) { vm.auth.verify(pin) }
                check(vm.unlocked)
                proof =
                    vm.call(
                            obj(
                                    "kind" to "reverse",
                                    "sale" to e.n("id"),
                                    "label" to ("JS-" + e.n("id")),
                                    "note" to reason,
                                    "day" to now(),
                                    "confirmed" to true,
                                )
                                .operation()
                        )
                        .n("id")
                vm.refresh()
            }
        }
        Action("Kembali tanpa koreksi", false) {
            pin = ""
            cancel = false
        }
    }
}

@Composable
fun Report(vm: Store) {
    Period(vm)
    var loaded by remember(vm.month) { mutableStateOf(false) }
    LaunchedEffect(vm.month) {
        try {
            vm.refresh()
            loaded = true
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            vm.error = e.userMessage()
        }
    }
    if (!loaded) {
        Label("Memuat laporan…")
        return
    }
    val r = vm.snapshot.sub("report")
    val margin =
        if (r.n("cash") > 0)
            String.format(
                Locale.forLanguageTag("id-ID"),
                "%.2f%%",
                100.0 * r.n("profit") / r.n("cash"),
            )
        else "—"
    Hero("Laba kotor", r.n("profit").rp(), "Margin   " + margin)
    Panel {
        PairLine("Omzet", r.n("cash").rp())
        PairLine("Harga pokok", r.n("cost").rp())
        PairLine("Penjualan dan koreksi", r.n("count").toString())
    }
    if (vm.page == "Laba per jenis") {
        PairLine("Stok akhir periode", vm.snapshot.n("end").rx())
        val channels = vm.snapshot.rows("channels")
        if (channels.isEmpty()) Label("Belum ada penjualan pada periode ini.")
        channels.forEach { channel ->
            val key = channel.getString("channel")
            val profit = channel.n("cash") - channel.n("cost")
            Panel({
                vm.filter = key
                vm.search = ""
                vm.go("Riwayat")
            }) {
                Title(categories[key] ?: "Penjualan Robux", 16)
                PairLine("Penjualan / koreksi", "${channel.n("count")} / ${channel.n("reversals")}")
                PairLine("Robux keluar bersih", channel.n("qty").rx())
                PairLine("Omzet", channel.n("cash").rp())
                PairLine("Modal FIFO", channel.n("cost").rp())
                PairLine(if (profit < 0) "Rugi" else "Laba kotor",
                    kotlin.math.abs(profit).rp(), if (profit < 0) danger else fg)
            }
        }
        Action("Lihat stok bersama", false) { vm.go("Stok") }
        return
    }
    Action("Laba per jenis", false) { vm.go("Laba per jenis") }
    Title("Omzet per periode", 16)
    Panel {
        val series = vm.snapshot.rows("weekly").associate { it.n("period").toInt() to it.n("cash") }
        val max = series.values.maxOfOrNull { kotlin.math.abs(it) }?.coerceAtLeast(1L) ?: 1L
        listOf("1–7", "8–14", "15–21", "22–" + vm.month.lengthOfMonth()).forEachIndexed { i, s ->
            val cash = series[i] ?: 0L
            PairLine(s, cash.rp())
            val fraction = animatedFraction(kotlin.math.abs(cash).toFloat() / max, i * 32)
            LinearProgressIndicator(
                progress = { fraction.value },
                color = if (cash < 0) danger else fg,
                modifier = Modifier.fillMaxWidth(),
            )
        }
    }
    Title("Pergerakan stok", 16)
    Panel({
        vm.filter = ""
        vm.search = ""
        vm.go("Riwayat")
    }) {
        PairLine("Saldo awal", vm.snapshot.n("start").rx())
        vm.snapshot
            .rows("moves")
            .filter { it.optString("kind") != "repay" }
            .forEach {
                PairLine(categories[it.getString("kind")] ?: "Input sisa", it.n("qty").rx())
            }
        PairLine("Perubahan bersih", vm.snapshot.rows("moves").sumOf { it.n("qty") }.rx())
        PairLine("Saldo akhir", vm.snapshot.n("end").rx())
    }
    ExportCsv(vm, HistoryQuery(vm.month, "", ""))
}
