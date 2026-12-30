package com.jufastore.mobile

import android.Manifest
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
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
fun Profile(vm: Store) {
    val p = vm.profile
    var name by remember { mutableStateOf(p.optString("store")) }
    var owner by remember { mutableStateOf(p.optString("owner")) }
    var phone by remember { mutableStateOf(p.optString("phone")) }
    var bio by remember { mutableStateOf(p.optString("bio")) }
    var rate by remember { mutableStateOf(p.n("rate").takeIf { it > 0 }?.rateText() ?: "") }
    var threshold by remember { mutableStateOf(p.n("threshold").toString()) }
    var theme by remember { mutableStateOf(p.optString("theme")) }
    var font by remember { mutableStateOf(p.optString("font")) }
    var alerts by remember { mutableStateOf(p.optBoolean("alerts")) }
    val permission =
        rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) {}
    Panel {
        PairLine(name, owner)
        Label("Versi " + BuildConfig.VERSION_NAME)
    }
    Field("Nama toko", name) { name = it }
    Field("Nama kasir", owner) { owner = it }
    Field("Nomor WhatsApp", phone) { phone = it }
    Field("Deskripsi", bio) { bio = it }
    Field("Rate jual per Robux", rate, decimal = true) { rate = it }
    Row(verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.weight(1f)) { Label("Notifikasi stok", fg, 15, true) }
        Switch(alerts, { alerts = it })
    }
    if (alerts) Field("Batas stok menipis (R$)", threshold, true) { threshold = it }
    Title("Tampilan dan font", 16)
    Segments(listOf("Sistem", "Gelap", "Terang"), theme) { theme = it }
    Segments(listOf("Inter", "Poppins", "Roboto"), font) { font = it }
    JufaTheme(obj("theme" to theme, "font" to font)) {
        Panel {
            Label("Pratinjau")
            Title(name)
            Label(owner)
        }
    }
    Action("Simpan perubahan", enabled = !vm.busy) {
        if (rate.isNotBlank() && rate.rateValue() <= 0) {
            vm.error = "Rate harus lebih dari nol."
            return@Action
        }
        if (alerts && Build.VERSION.SDK_INT >= 33)
            permission.launch(Manifest.permission.POST_NOTIFICATIONS)
        vm.save(
            obj(
                "kind" to "profile",
                "store" to name.trim(),
                "owner" to owner.trim(),
                "phone" to phone,
                "bio" to bio,
                "rate" to rate.rateValue(),
                "threshold" to threshold.num(),
                "alerts" to alerts,
                "theme" to theme,
                "font" to font,
            )
        ) {
            vm.go("Beranda")
        }
    }
    Title("Data dan aplikasi", 17)
    Action("Cadangan data", false) { vm.go("Cadangan data") }
    Action("Pembaruan aplikasi", false) { vm.go("Pembaruan") }
    Action("Kunci aplikasi", false, !vm.busy) { vm.lock() }
}
