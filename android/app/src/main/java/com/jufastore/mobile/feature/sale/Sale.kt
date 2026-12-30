package com.jufastore.mobile

import android.content.Intent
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
import java.util.*
import kotlinx.coroutines.delay
import org.json.JSONObject

@Composable
fun Sale(vm: Store) {
    val calc = vm.page == "Hitung"
    val tabs = listOf("Tagihan", "Cari rate", "Anggaran")
    var mode by remember { mutableStateOf(tabs[0]) }
    var qty by remember { mutableStateOf("") }
    var cash by remember { mutableStateOf("") }
    var rate by remember {
        mutableStateOf(vm.profile.n("rate").takeIf { it > 0 }?.rateText().orEmpty())
    }
    var name by remember { mutableStateOf("") }
    var date by remember { mutableStateOf(now()) }
    var adjust by remember { mutableStateOf(false) }
    var delivered by remember { mutableStateOf("") }
    var paid by remember { mutableStateOf("") }
    var note by remember { mutableStateOf("") }
    var review by remember { mutableStateOf(false) }
    var receipt by remember { mutableStateOf(0L) }
    val inputs = listOf(mode, qty, cash, rate, date, adjust.toString(), delivered, paid)
    var quote by remember(inputs) { mutableStateOf(JSONObject()) }
    var draft by remember(inputs) { mutableStateOf(JSONObject()) }
    var issue by remember(inputs) { mutableStateOf("") }
    LaunchedEffect(inputs) {
        delay(130)
        if (
            (mode != tabs[2] && qty.isBlank()) ||
                (mode != tabs[1] && rate.isBlank()) ||
                (mode != tabs[0] && cash.isBlank())
        )
            return@LaunchedEffect
        try {
            val result =
                vm.call(
                    obj(
                        "kind" to "calculate",
                        "mode" to listOf("price", "rate", "budget")[tabs.indexOf(mode)],
                        "rate" to rate.rateValue(),
                        "qty" to qty.num(),
                        "cash" to cash.num(),
                    )
                )
            val req =
                obj(
                    "kind" to "quote",
                    "day" to date,
                    "ordered" to result.n("qty"),
                    "rate" to result.n("rate"),
                    "qty" to
                        if (adjust && delivered.isNotBlank()) delivered.num() else result.n("qty"),
                    "cash" to if (adjust && paid.isNotBlank()) paid.num() else result.n("cash"),
                )
            if (mode == tabs[1]) req.put("invoice", result.n("cash"))
            quote = vm.call(req).put("leftCash", result.n("left"))
            draft = req
        } catch (e: kotlinx.coroutines.CancellationException) {
            throw e
        } catch (e: Exception) {
            issue = e.message.orEmpty()
        }
    }
    if (receipt != 0L) {
        Column(
            Modifier.fillMaxWidth().pageEntrance(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            SavedMark()
            Title("Penjualan tercatat")
            Title(draft.n("cash").rp(), 28)
            Label("JS-" + receipt + "   /   " + date)
        }
        Summary(quote, draft, true)
        ShareReceipt(
            receipt,
            draft.n("qty"),
            draft.n("cash"),
            date,
            vm.profile.optString("store"),
            quote.n("expected"),
        )
        Action("Kembali ke Beranda") { vm.home() }
        return
    }
    androidx.activity.compose.BackHandler(enabled = review && !vm.busy) { review = false }
    if (!review) {
        if (calc)
            Segments(tabs, mode) {
                mode = it
                adjust = false
                paid = ""
                delivered = ""
                note = ""
            }
        if (mode != tabs[2]) Field("Jumlah dipesan (R$)", qty, true) { qty = it }
        if (mode != tabs[0])
            Field(if (mode == tabs[1]) "Total harga (Rp)" else "Anggaran (Rp)", cash, true) {
                cash = it
            }
        if (mode != tabs[1]) Field("Rate jual per Robux", rate, decimal = true) { rate = it }
        if (!calc) Field("Akun Roblox (opsional)", name) { name = it }
        if (!calc) DateField("Tanggal", date) { date = it }
        if (quote.length() > 0)
            Panel {
                when (mode) {
                    tabs[1] -> {
                        Label("Rate per Robux")
                        Title("Rp " + draft.n("rate").rateText(), 26)
                    }
                    tabs[2] -> {
                        Label("Robux diperoleh")
                        Title(draft.n("ordered").rx(), 26)
                        PairLine("Sisa anggaran", quote.n("leftCash").rp())
                    }
                    else -> {
                        Label("Total tagihan")
                        Title(quote.n("expected").rp(), 26)
                    }
                }
            }
        Panel({
            adjust = !adjust
            if (!adjust) {
                delivered = ""
                paid = ""
                note = ""
            }
        }) {
            PairLine("Penyesuaian", if (adjust) "Reset" else "Buka  ›")
            Label("Selisih Robux, diskon, atau tambahan", size = 12)
        }
        androidx.compose.animation.AnimatedVisibility(visible = adjust) {
            Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Field("Robux dikirim", delivered, true) { delivered = it }
                Field("Uang diterima (Rp)", paid, true) { paid = it }
                Label("Kolom kosong mengikuti pesanan awal.")
                Field("Catatan internal", note) { note = it }
            }
        }
    } else {
        Title("Tinjau penjualan")
        Field("Akun Roblox (opsional)", name) { name = it }
        Label(date)
    }
    if (issue.isNotEmpty()) Label(issue, danger)
    if (quote.length() == 0) return
    if (quote.n("short") > 0) {
        Panel {
            PairLine("Stok tersedia", quote.n("stock").rx())
            PairLine("Stok kurang", quote.n("short").rx(), danger)
            Label("Periksa jumlah atau tambah stok.")
        }
        Action("Tambah stok", false) { vm.go("Tambah stok") }
        return
    }
    Summary(quote, draft)
    if (!review) Action(if (calc) "Catat ke penjualan" else "Tinjau penjualan") { review = true }
    else {
        val profit = quote.n("profit")
        val title =
            when {
                profit < 0 -> "Simpan dengan rugi " + (-profit).rp()
                quote.n("extra") != 0L -> "Konfirmasi dan simpan " + draft.n("qty").rx()
                else -> "Simpan penjualan"
            }
        Action(title, enabled = !vm.busy) {
            draft
                .put("kind", "sale")
                .put("label", name.ifBlank { "Penjualan Robux" })
                .put("note", note)
                .put("confirmed", true)
                .put("quotedCost", quote.n("cost"))
                .put("quotedStock", quote.n("stock"))
            vm.save(draft) { receipt = it }
        }
        Action("Ubah penjualan", false, !vm.busy) { review = false }
    }
}

@Composable
fun Summary(q: JSONObject, draft: JSONObject, saved: Boolean = false) {
    val profit = q.n("profit")
    Panel {
        PairLine("Dipesan", draft.n("ordered").rx())
        PairLine("Dikirim", draft.n("qty").rx())
        if (q.n("extra") != 0L) PairLine("Selisih Robux", q.n("extra").rx(), warn)
        PairLine("Tagihan awal", q.n("expected").rp())
        if (q.n("diff") != 0L) PairLine("Selisih harga", q.n("diff").rp(), warn)
        PairLine("Uang diterima", draft.n("cash").rp())
        PairLine("Modal FIFO", q.n("cost").rp())
        PairLine("Sisa stok", q.n("left").rx())
        HorizontalDivider(color = muted.copy(alpha = .22f))
        PairLine(
            if (profit < 0) "Rugi" else "Laba kotor",
            kotlin.math.abs(profit).rp(),
            if (profit < 0) danger else fg,
        )
    }
    if (!saved && q.n("extra") < 0) Label("Pastikan pelanggan menyetujui jumlah baru.", warn)
    if (!saved && profit < 0)
        Label("Uang diterima di bawah modal. Periksa kembali jumlah yang dikirim.", danger)
}

@Composable
fun ShareReceipt(id: Long, qty: Long, cash: Long, day: String, store: String, expected: Long) {
    val ctx = LocalContext.current
    Action("Bagikan struk pelanggan", false) {
        val text =
            buildList {
                    add(store)
                    add("JS-" + id + "   /   " + day)
                    add("Robux dikirim   " + qty.rx())
                    if (cash != expected) {
                        add("Harga awal   " + expected.rp())
                        add(
                            if (cash < expected) "Potongan   " + (expected - cash).rp()
                            else "Tambahan   " + (cash - expected).rp()
                        )
                    }
                    add("Dibayar   " + cash.rp())
                }
                .joinToString("\n")
        ctx.startActivity(
            Intent.createChooser(
                Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text),
                "Bagikan struk",
            )
        )
    }
}
