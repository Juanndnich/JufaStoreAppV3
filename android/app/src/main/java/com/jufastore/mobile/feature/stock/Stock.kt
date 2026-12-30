package com.jufastore.mobile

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
import java.time.*
import java.util.*

@Composable
fun Stock(vm: Store) {
    val active = vm.snapshot.rows("batches")
    Hero("Stok tersedia", vm.stock.rx(), "Modal " + active.sumOf { it.n("left") }.rp())
    if (vm.low)
        Panel({ vm.go("Profil") }) {
            Label("Stok menipis. Batas " + vm.profile.n("threshold").rx(), warn)
        }
    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        Box(Modifier.weight(1f)) { Action("Tambah stok") { vm.go("Tambah stok") } }
        Box(Modifier.weight(1f)) {
            Action("Pakai pribadi", false, vm.stock > 0) { vm.go("Pakai pribadi") }
        }
    }
    Title("Batch aktif", 17)
    if (active.isEmpty()) Label("Belum ada batch aktif.")
    active.forEach { b ->
        Panel({
            vm.selected = b
            vm.go("Detail batch")
        }) {
            PairLine("Batch #" + b.n("id"), b.optString("date"))
            Title(b.optString("label"), 16)
            val fraction = animatedFraction(b.n("qty").toFloat() / b.n("initial").toFloat())
            LinearProgressIndicator(
                progress = { fraction.value },
                modifier = Modifier.fillMaxWidth(),
            )
            PairLine("Sisa stok", b.n("qty").rx() + " / " + b.n("initial").rx())
            if (b.n("loan") > 0 && b.n("paid") == 0L)
                PairLine("Jatuh tempo", b.optString("due"), warn)
        }
    }
    Action("Riwayat stok", false) {
        vm.filter = "stock"
        vm.search = ""
        vm.go("Riwayat")
    }
}

@Composable
fun Batch(vm: Store) {
    val b = vm.selected
    Hero("Batch #" + b.n("id"), b.n("qty").rx(), b.optString("label"))
    Panel {
        PairLine("Tanggal", b.optString("date"))
        PairLine("Jumlah awal", b.n("initial").rx())
        PairLine("Modal awal", b.n("cost").rp())
        PairLine("Modal tersisa", b.n("left").rp())
        PairLine("Dana pribadi", (b.n("cost") - b.n("loan")).rp())
        PairLine("Pinjaman", b.n("loan").rp())
    }
    if (b.n("loan") > 0 && b.n("paid") == 0L) {
        var confirm by remember { mutableStateOf(false) }
        Label("Jatuh tempo " + b.optString("due"), warn)
        Action("Tandai pinjaman lunas") { confirm = true }
        if (confirm)
            AlertDialog(
                onDismissRequest = { confirm = false },
                title = { Title("Konfirmasi pelunasan") },
                text = { Text("Pinjaman " + b.n("loan").rp() + " sudah dibayar?") },
                confirmButton = {
                    TextButton(
                        onClick = {
                            vm.save(
                                obj(
                                    "kind" to "repay",
                                    "batch" to b.n("id"),
                                    "day" to now(),
                                    "label" to b.optString("label"),
                                    "note" to "",
                                )
                            ) {
                                vm.go("Stok")
                            }
                        }
                    ) {
                        Text("Sudah dibayar")
                    }
                },
            )
    }
}

@Composable
fun StockForm(vm: Store) {
    val personal = vm.page == "Pakai pribadi"
    var mode by remember { mutableStateOf("Beli stok") }
    var funding by remember { mutableStateOf("Pribadi") }
    var label by remember { mutableStateOf("") }
    var qty by remember { mutableStateOf("") }
    var rate by remember { mutableStateOf("") }
    var cost by remember { mutableStateOf("") }
    var loan by remember { mutableStateOf("") }
    var date by remember { mutableStateOf(now()) }
    var due by remember { mutableStateOf(now()) }
    var note by remember { mutableStateOf("") }
    var auto by remember(qty, rate) { mutableStateOf(0L) }
    LaunchedEffect(qty, rate) {
        auto = 0
        if (!personal && qty.num() > 0 && rate.rateValue() > 0) {
            try {
                auto =
                    vm.call(
                            obj(
                                "kind" to "calculate",
                                "mode" to "price",
                                "qty" to qty.num(),
                                "rate" to rate.rateValue(),
                                "cash" to 0,
                            )
                        )
                        .n("cash")
            } catch (e: kotlinx.coroutines.CancellationException) {
                throw e
            } catch (e: Exception) {
                vm.error = e.message.orEmpty()
            }
        }
    }
    if (!personal) Segments(listOf("Beli stok", "Input sisa"), mode) { mode = it }
    Field(if (personal) "Tujuan penggunaan" else "Sumber stok", label) { label = it }
    Field("Jumlah Robux", qty, true) {
        qty = it
        cost = ""
    }
    if (!personal) {
        Field("Rate beli per Robux", rate, decimal = true) {
            rate = it
            cost = ""
        }
        Field("Total modal (Rp)", if (cost.isEmpty() && auto > 0) auto.toString() else cost, true) {
            cost = it
        }
    }
    DateField("Tanggal", date) { date = it }
    val total = if (cost.isEmpty()) auto else cost.num()
    if (!personal) {
        Label("Sumber dana")
        Segments(listOf("Pribadi", "Pinjaman", "Gabungan"), funding) { funding = it }
        if (funding == "Gabungan") Field("Uang pinjaman (Rp)", loan, true) { loan = it }
        if (funding != "Pribadi") DateField("Jatuh tempo", due, true) { due = it }
    }
    val borrowed =
        when (funding) {
            "Pribadi" -> 0L
            "Pinjaman" -> total
            else -> loan.num()
        }
    Field("Catatan (opsional)", note) { note = it }
    Panel {
        PairLine("Stok saat ini", vm.stock.rx())
        if (!personal) {
            PairLine("Dana pribadi", (total - borrowed).rp())
            PairLine("Total modal", total.rp())
        } else Label("Stok berkurang sesuai FIFO. Omzet tetap.")
    }
    Action(if (personal) "Simpan pemakaian" else "Simpan stok", enabled = !vm.busy) {
        if (
            !personal &&
                (rate.rateValue() <= 0 ||
                    total <= 0 ||
                    funding == "Gabungan" && (borrowed <= 0 || borrowed >= total))
        )
            vm.error = "Periksa rate, modal, dan sumber dana."
        else
            vm.save(
                obj(
                    "kind" to
                        (if (personal) "use" else if (mode == "Beli stok") "stock" else "opening"),
                    "day" to date,
                    "qty" to qty.num(),
                    "label" to label,
                    "note" to note,
                    "loan" to borrowed,
                    "cost" to total,
                    "due" to if (borrowed > 0) due else "",
                )
            ) {
                vm.go("Stok")
            }
    }
}
