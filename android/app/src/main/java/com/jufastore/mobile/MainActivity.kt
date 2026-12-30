package com.jufastore.mobile

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.*
import androidx.activity.viewModels
import androidx.compose.animation.*
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowLeft
import androidx.compose.material.icons.filled.*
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
import kotlinx.coroutines.*
import org.json.JSONObject

class MainActivity : ComponentActivity() {
    private val store by viewModels<Store>()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE)
        if (savedInstanceState == null && intent.hasExtra("update"))
            store.receiveNotification(intent.getBooleanExtra("update", false))
        setContent { JufaTheme(store.profile) { Root(store) } }
    }

    override fun onNewIntent(intent: android.content.Intent) {
        super.onNewIntent(intent)
        if (intent.hasExtra("update"))
            store.receiveNotification(intent.getBooleanExtra("update", false))
    }

    override fun onStop() {
        super.onStop()
        if (!isChangingConfigurations) store.away = android.os.SystemClock.elapsedRealtime()
    }

    override fun onStart() {
        super.onStart()
        if (
            store.away != 0L && android.os.SystemClock.elapsedRealtime() - store.away >= 60000
        )
            store.lock()
        store.away = 0L
        if (store.unlocked && !store.isNew && !store.needsMigration) Updates.schedule(this)
    }
}

@Composable
fun Root(vm: Store) {
    LaunchedEffect(Unit) { if (vm.page == "Splash") vm.start() }
    LaunchedEffect(vm.unlocked, vm.needsMigration, vm.isNew) {
        if (vm.unlocked && !vm.needsMigration && !vm.isNew) {
            vm.openPending()
            Updates.schedule(vm.context)
        }
    }
    val top = vm.page in tabs
    BackHandler(enabled = vm.unlocked && !vm.isNew && vm.page != "Beranda" && !vm.busy) {
        if (top) vm.home() else vm.back()
    }
    BackHandler(enabled = vm.busy) {}
    LaunchedEffect(vm.unlocked, vm.isNew) {
        if (vm.unlocked && !vm.isNew) {
            var last = LocalDate.now()
            while (isActive) {
                delay(30_000)
                val today = LocalDate.now()
                if (today != last && !vm.busy) {
                    if (vm.month == YearMonth.from(last)) vm.month = YearMonth.from(today)
                    vm.reload()
                    last = today
                }
            }
        }
    }
    Surface(Modifier.fillMaxSize(), color = bg) {
        Column(Modifier.safeDrawingPadding().imePadding()) {
            if (vm.busy && vm.page != "Splash") LinearProgressIndicator(Modifier.fillMaxWidth())
            if (vm.page == "Splash") LaunchScreen(vm)
            else if (!vm.unlocked || vm.isNew) key(vm.page) { Access(vm) }
            else if (vm.needsMigration) {
                Column(
                    Modifier.fillMaxSize()
                        .pageEntrance()
                        .verticalScroll(rememberScrollState())
                        .padding(20.dp),
                    verticalArrangement = Arrangement.spacedBy(14.dp),
                ) {
                    Title("Pindahkan data lama")
                    Label(
                        "Periksa saldo sebelum mulai mencatat. Data asli tetap tersimpan di HP ini."
                    )
                    Backup(vm, migration = true)
                }
            } else {
                key(vm.page) {
                    Column(
                        Modifier.weight(1f)
                            .fillMaxWidth()
                            .pageEntrance()
                            .verticalScroll(rememberScrollState())
                            .padding(20.dp),
                        verticalArrangement = Arrangement.spacedBy(14.dp),
                    ) {
                        if (vm.page != "Beranda") {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                if (!top)
                                    IconButton(onClick = { vm.back() }) {
                                        Icon(Icons.AutoMirrored.Filled.KeyboardArrowLeft, "Kembali")
                                    }
                                Box(Modifier.weight(1f)) { Title(vm.page, if (top) 25 else 20) }
                                if (top) MenuButton(vm)
                            }
                        }
                        when (vm.page) {
                            "Beranda" -> Home(vm)
                            "Stok" -> Stock(vm)
                            "Tambah stok",
                            "Pakai pribadi" -> StockForm(vm)
                            "Detail batch" -> Batch(vm)
                            "Hitung",
                            "Visend",
                            "Gift in Game",
                            "Cari rate",
                            "Anggaran",
                            "Catat penjualan" -> Sale(vm)
                            "Semua halaman" -> AllPages(vm)
                            "Riwayat" -> History(vm)
                            "Detail transaksi" -> Detail(vm)
                            "Laporan", "Laba per jenis" -> Report(vm)
                            "Profil" -> Profile(vm)
                            "Notifikasi" -> Notifications(vm)
                            "Cadangan data" -> Backup(vm)
                            "Pembaruan" -> UpdatePage(vm)
                        }
                    }
                }
                if (top) Nav(vm)
            }
        }
        if (vm.error.isNotBlank())
            AlertDialog(
                onDismissRequest = { vm.error = "" },
                title = { Title("Periksa kembali") },
                text = { Text(vm.error) },
                confirmButton = {
                    TextButton(
                        onClick = {
                            vm.error = ""
                            if (vm.page == "Splash") vm.start()
                        }
                    ) {
                        Text("Mengerti")
                    }
                },
            )
    }
}

@Composable
fun Access(vm: Store) {
    val setup = vm.page == "Buat profil"
    var owner by remember { mutableStateOf("") }
    var store by remember { mutableStateOf("") }
    var pin by remember(vm.page) { mutableStateOf("") }
    var confirm by remember { mutableStateOf("") }
    Box(
        Modifier.fillMaxSize()
            .background(
                Brush.linearGradient(
                    listOf(Color(0xFF090A0C), Color(0xFF1C1E23), Color(0xFF090A0C))
                )
            )
    ) {
        JufaTheme(JSONObject()) {
            Column(
                Modifier.fillMaxSize()
                    .pageEntrance()
                    .verticalScroll(rememberScrollState())
                    .padding(26.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(16.dp, Alignment.CenterVertically),
            ) {
                Image(
                    painterResource(R.drawable.jufa),
                    "Jufa Store",
                    Modifier.size(if (setup || vm.page == "PIN") 76.dp else 128.dp),
                )
                Title("Jufa Store", 32)
                when (vm.page) {
                    "Selamat datang" -> {
                        Label(
                            if (vm.needsMigration)
                                "Data versi lama ditemukan. Buat PIN baru, lalu tinjau stok dan profil lama."
                            else "Pantau stok, hitung harga, dan catat penjualan."
                        )
                        Action("Mulai sekarang") { vm.page = "Buat profil" }
                    }
                    "Buat profil" -> {
                        if (vm.needsMigration)
                            Label(
                                "Nama berikut digunakan bila profil lama belum lengkap. PIN lama tidak disalin."
                            )
                        Field("Nama toko", store) { store = it }
                        Field("Nama kasir", owner) { owner = it }
                        if (!vm.auth.exists) {
                            Field("PIN 6 digit", pin, true, true) { pin = it }
                            Field("Ulangi PIN", confirm, true, true) { confirm = it }
                        }
                        Action("Buat profil", enabled = !vm.busy) {
                            vm.work {
                                require(store.isNotBlank() && owner.isNotBlank()) {
                                    "Isi nama toko dan kasir."
                                }
                                if (!vm.auth.exists) {
                                    require(pin == confirm) { "PIN tidak sama." }
                                    withContext(Dispatchers.IO) { vm.auth.setup(pin) }
                                }
                                vm.call(
                                    obj(
                                        "kind" to "profile",
                                        "store" to store,
                                        "owner" to owner,
                                        "phone" to "",
                                        "bio" to "",
                                        "threshold" to 0,
                                        "rate" to 0,
                                        "theme" to "Gelap",
                                        "font" to "Inter",
                                        "alerts" to true,
                                        "token" to UUID.randomUUID().toString(),
                                    )
                                )
                                vm.refresh()
                                vm.unlocked = true
                                vm.page = "Beranda"
                            }
                        }
                    }
                    "PIN" -> {
                        PinPad(pin, !vm.busy) { pin = it }
                        Action("Buka aplikasi", enabled = pin.length == 6 && !vm.busy) {
                            vm.work {
                                val code = pin
                                pin = ""
                                withContext(Dispatchers.IO) { vm.auth.verify(code) }
                                vm.refresh()
                                vm.unlocked = true
                                vm.page = if (vm.isNew) "Buat profil" else "Beranda"
                            }
                        }
                    }
                    else ->
                        Label(
                            "Data ditemukan tanpa kunci perangkat. Akses dihentikan agar data tetap aman."
                        )
                }
            }
        }
    }
}
