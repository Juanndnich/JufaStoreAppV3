package com.jufastore.mobile

import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.res.*
import androidx.compose.ui.text.font.*
import androidx.compose.ui.text.input.*
import androidx.compose.ui.unit.*
import java.time.*
import java.time.format.TextStyle
import java.util.*
import org.json.JSONObject

@Composable
fun Home(vm: Store) {
    val p = vm.profile
    val today = vm.snapshot.sub("today")
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Box(
            Modifier.size(46.dp).background(fg, CircleShape).clickable { vm.go("Profil") },
            contentAlignment = Alignment.Center,
        ) {
            Title(p.optString("store").take(1).uppercase(), 18, bg)
        }
        Column(Modifier.weight(1f).clickable { vm.go("Profil") }) {
            Label("Halo, " + p.optString("owner"))
            Title(p.optString("store"))
        }
        MenuButton(vm)
        IconButton(onClick = { vm.go("Notifikasi") }) {
            Icon(Icons.Default.Notifications, "Notifikasi", tint = if (vm.low) warn else fg)
        }
    }
    if (Updates.enabled(vm.context) && !Alerts.permitted(vm.context, 2)) {
        Panel({ vm.go("Pembaruan") }) {
            PairLine("Notifikasi pembaruan", "Aktifkan  ›", warn)
        }
    }
    Hero(
        "Stok Robux",
        vm.stock.rx(),
        if (p.n("rate") == 0L) "Atur rate jual"
        else "Rate jual   Rp " + p.n("rate").rateText() + " / R$",
    ) {
        vm.go("Profil")
    }
    if (vm.low)
        Panel({ vm.go("Stok") }) {
            Label(
                if (vm.stock == 0L) "Stok habis"
                else "Stok menipis. Batas " + p.n("threshold").rx(),
                warn,
                14,
                true,
            )
        }
    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        listOf("Omzet hari ini" to "cash", "Laba kotor hari ini" to "profit").forEach { (s, k) ->
            Box(Modifier.weight(1f)) {
                Panel({ vm.go("Laporan") }) {
                    Label(s)
                    Title(today.n(k).rp(), 18, if (today.n(k) < 0) danger else fg)
                }
            }
        }
    }
    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        Box(Modifier.weight(1.2f)) { Action("Catat penjualan") { vm.go("Catat penjualan") } }
        Box(Modifier.weight(1f)) { Action("+ Tambah stok", false) { vm.go("Tambah stok") } }
    }
    Panel({ vm.go("Laporan") }) {
        PairLine("Omzet 7 hari", "Laporan  →")
        val values = vm.snapshot.rows("series").associate { it.optString("day") to it.n("cash") }
        val days = (6 downTo 0).map { LocalDate.now().minusDays(it.toLong()) }
        val max = values.values.maxOfOrNull { kotlin.math.abs(it) }?.coerceAtLeast(1L) ?: 1L
        Row(
            Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceEvenly,
            verticalAlignment = Alignment.Bottom,
        ) {
            days.forEachIndexed { i, d ->
                val n = values[d.toString()] ?: 0
                val fraction = animatedFraction(kotlin.math.abs(n).toFloat() / max, i * 32)
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    Box(
                        Modifier.width(21.dp)
                            .height(80.dp)
                            .graphicsLayer {
                                transformOrigin = TransformOrigin(.5f, 1f)
                                scaleY = .025f + .975f * fraction.value
                            }
                            .background(
                                if (n < 0) danger
                                else if (d == days.last()) fg else muted.copy(alpha = .55f),
                                RoundedCornerShape(5.dp),
                            )
                    )
                    Label(
                        d.dayOfWeek.getDisplayName(TextStyle.SHORT, Locale.forLanguageTag("id-ID")),
                        size = 11,
                    )
                }
            }
        }
    }
    Title("Aktivitas terakhir", 16)
    var latest by remember { mutableStateOf(emptyList<JSONObject>()) }
    LaunchedEffect(vm.snapshot) {
        try {
            latest =
                vm.call(
                        obj(
                            "kind" to "history",
                            "filter" to "",
                            "search" to "",
                            "from" to "1970-01-01",
                            "to" to now(),
                            "offset" to 0,
                        )
                    )
                    .rows("rows")
                    .take(3)
        } catch (e: kotlinx.coroutines.CancellationException) {
            throw e
        } catch (e: Exception) {
            vm.error = e.userMessage()
        }
    }
    if (latest.isEmpty()) Label("Belum ada transaksi. Atur rate jual dan tambahkan stok pertama.")
    latest.forEach { EntryRow(vm, it) }
}

@Composable
fun Notifications(vm: Store) {
    Panel({ vm.go("Profil") }) {
        PairLine("Batas stok", vm.profile.n("threshold").rx())
        Label(
            if (vm.low) "Stok perlu diisi kembali" else "Pengaturan peringatan",
            if (vm.low) warn else muted,
        )
    }
    vm.snapshot
        .rows("batches")
        .filter { it.n("loan") > 0 && it.n("paid") == 0L }
        .forEach { b ->
            Panel {
                PairLine("Jatuh tempo", b.optString("due"))
                Title(b.n("loan").rp())
            }
        }
    Action("Tambah stok") { vm.go("Tambah stok") }
    Action("Cek pembaruan", false) { vm.go("Pembaruan") }
}
