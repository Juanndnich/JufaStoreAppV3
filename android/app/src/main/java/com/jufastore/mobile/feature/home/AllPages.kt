package com.jufastore.mobile

import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Menu
import androidx.compose.material3.Icon
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp

@Composable
fun MenuButton(vm: Store) {
    val source = remember { MutableInteractionSource() }
    val pressed by source.collectIsPressedAsState()
    Box(
        Modifier.size(48.dp).clickable(
            interactionSource = source, indication = null, role = Role.Button,
            enabled = !vm.busy, onClick = { vm.go("Semua halaman") },
        ),
        contentAlignment = Alignment.Center,
    ) {
        Icon(Icons.Default.Menu, "Semua halaman", tint = if (pressed) muted else fg)
    }
}

private data class Shortcut(
    val title: String,
    val destination: String = title,
    val keywords: String = "",
    val filter: String = "",
)

private val sections = listOf(
    "Penjualan" to listOf(
        Shortcut("Catat penjualan"), Shortcut("Visend", keywords = "robux aktual"),
        Shortcut("Gift in Game", keywords = "gig hadiah"), Shortcut("Hitung", keywords = "kalkulator tagihan"),
        Shortcut("Cari rate"), Shortcut("Anggaran"),
    ),
    "Persediaan" to listOf(
        Shortcut("Stok", keywords = "detail batch pinjaman"), Shortcut("Tambah stok", keywords = "beli input sisa"),
        Shortcut("Pakai pribadi"), Shortcut("Riwayat stok", "Riwayat", filter = "stock"),
    ),
    "Aktivitas dan laporan" to listOf(
        Shortcut("Riwayat", keywords = "detail transaksi koreksi csv"), Shortcut("Laporan", keywords = "bulanan"),
        Shortcut("Laba per jenis", keywords = "profit rugi"), Shortcut("Notifikasi"),
        Shortcut("Arsip Robux lama", "Riwayat", filter = "legacy"),
    ),
    "Toko dan aplikasi" to listOf(
        Shortcut("Beranda"), Shortcut("Profil", keywords = "pengaturan tema font rate jual"),
        Shortcut("Cadangan data", keywords = "backup ekspor impor pulihkan"),
        Shortcut("Pembaruan", keywords = "update versi"),
    ),
)

@Composable
fun AllPages(vm: Store) {
    var search by remember { mutableStateOf("") }
    Field("Cari halaman", search) { search = it }
    val query = search.trim()
    var matches = 0
    sections.forEach { (heading, pages) ->
        val visible = pages.filter {
            (it.filter != "legacy" || vm.snapshot.n("legacy") == 1L) &&
                "$heading ${it.title} ${it.keywords}".contains(query, ignoreCase = true)
        }
        if (visible.isNotEmpty()) {
            matches += visible.size
            Title(heading, 16)
            visible.chunked(2).forEach { pair ->
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    pair.forEach { item ->
                        Box(Modifier.weight(1f)) {
                            Action(item.title, primary = false, enabled = !vm.busy) {
                                if (item.destination == "Riwayat") {
                                    vm.search = ""
                                    vm.filter = item.filter
                                }
                                vm.go(item.destination)
                            }
                        }
                    }
                    if (pair.size == 1) Spacer(Modifier.weight(1f))
                }
            }
        }
    }
    if (matches == 0) Label("Halaman tidak ditemukan. Coba kata lain.")
    if (query.isNotEmpty()) Action("Hapus pencarian", false) { search = "" }
    else Action("Kunci aplikasi", false, !vm.busy) { vm.lock() }
}
