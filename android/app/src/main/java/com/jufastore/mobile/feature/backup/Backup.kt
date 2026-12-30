package com.jufastore.mobile

import android.net.Uri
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
import java.security.*
import java.time.*
import java.util.*
import javax.crypto.*
import javax.crypto.spec.*
import kotlinx.coroutines.*
import org.json.JSONObject

private object Archive {
    private val header = "JUFA-01".toByteArray()

    private fun cipher(mode: Int, password: String, salt: ByteArray, iv: ByteArray): Cipher {
        val spec = PBEKeySpec(password.toCharArray(), salt, 600000, 256)
        val bytes =
            try {
                SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).encoded
            } finally {
                spec.clearPassword()
            }
        val key = SecretKeySpec(bytes, "AES")
        bytes.fill(0)
        return Cipher.getInstance("AES/GCM/NoPadding").apply {
            init(mode, key, GCMParameterSpec(128, iv))
            updateAAD(header)
        }
    }

    fun encrypt(data: ByteArray, password: String): ByteArray {
        require(password.length >= 10) { "Gunakan kata sandi minimal 10 karakter." }
        val salt = ByteArray(16).also { SecureRandom().nextBytes(it) }
        val iv = ByteArray(12).also { SecureRandom().nextBytes(it) }
        return header + salt + iv + cipher(Cipher.ENCRYPT_MODE, password, salt, iv).doFinal(data)
    }

    fun open(raw: ByteArray, password: String): JSONObject {
        if (raw.size > 51 && raw.copyOfRange(0, 7).contentEquals(header)) {
            val output =
                cipher(
                        Cipher.DECRYPT_MODE,
                        password,
                        raw.copyOfRange(7, 23),
                        raw.copyOfRange(23, 35),
                    )
                    .doFinal(raw, 35, raw.size - 35)
            return try {
                JSONObject(String(output, Charsets.UTF_8)).also {
                    require(it.optString("app") == "com.jufastore.app")
                }
            } finally {
                output.fill(0)
            }
        }
        return JSONObject(String(raw, Charsets.UTF_8)).also {
            require(it.optString("app") == "jufa_store") { "Format berkas tidak dikenal." }
        }
    }
}

@Composable
fun Backup(vm: Store, migration: Boolean = false) {
    val ctx = LocalContext.current
    val resolver = ctx.contentResolver
    var password by remember { mutableStateOf("") }
    var repeat by remember { mutableStateOf("") }
    var pin by remember { mutableStateOf("") }
    var status by remember { mutableStateOf("") }
    var preview by remember { mutableStateOf(JSONObject()) }
    var incoming by remember { mutableStateOf(JSONObject()) }
    var confirmEmpty by remember { mutableStateOf(false) }
    suspend fun inspect(raw: JSONObject) {
        val data =
            obj(
                "kind" to "inspect",
                "day" to now(),
                "stamp" to System.currentTimeMillis() / 1000,
                "data" to raw,
            )
        preview = vm.call(data)
        incoming = data
        password = ""
        repeat = ""
    }
    fun read(uri: Uri): ByteArray {
        return checkNotNull(resolver.openInputStream(uri)).use { src ->
            val dest = java.io.ByteArrayOutputStream()
            val buf = ByteArray(32768)
            while (true) {
                val count = src.read(buf)
                if (count < 0) break
                require(dest.size() + count <= 25 * 1024 * 1024) {
                    "Ukuran cadangan melebihi batas."
                }
                dest.write(buf, 0, count)
            }
            dest.toByteArray()
        }
    }
    val export =
        rememberLauncherForActivityResult(
            ActivityResultContracts.CreateDocument("application/octet-stream")
        ) { uri ->
            if (uri != null && vm.unlocked)
                vm.work {
                    val source = vm.call(obj("kind" to "export"))
                    val secret = password
                    withContext(Dispatchers.IO) {
                        val plain = source.toString().toByteArray()
                        val bytes = try {
                            Archive.encrypt(plain, secret)
                        } finally {
                            plain.fill(0)
                        }
                        if (!vm.unlocked) return@withContext
                        checkNotNull(resolver.openOutputStream(uri, "wt")).use { it.write(bytes) }
                        check(bytes.contentEquals(read(uri))) { "Verifikasi hasil ekspor gagal." }
                    }
                    if (!vm.unlocked) return@work
                    status = "Cadangan terenkripsi tersimpan dan terverifikasi."
                    password = ""
                    repeat = ""
                }
        }
    val open =
        rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
            if (uri != null && vm.unlocked)
                vm.work {
                    val raw =
                        withContext(Dispatchers.IO) {
                            try {
                                Archive.open(read(uri), password)
                            } catch (e: Exception) {
                                error("Berkas rusak, terlalu besar, atau kata sandi salah.")
                            }
                        }
                    if (vm.unlocked) inspect(raw)
                }
        }
    if (!migration) Hero("Data pada HP ini", vm.stock.rx(), "Penyimpanan lokal")
    if (vm.snapshot.n("legacy") == 1L)
        Label("Saldo awal berasal dari Flutter. Riwayat lama disimpan dalam arsip.", warn)
    if (preview.length() == 0) {
        if (vm.canImportLegacy) DeviceImport(vm) { inspect(it) }
        Label(
            if (migration) "Atau pilih cadangan lama. Kosongkan kata sandi untuk JSON."
            else
                "Gunakan kata sandi terpisah. Jika lupa, cadangan terenkripsi tidak dapat dibuka. Untuk JSON lama, biarkan kosong."
        )
        Field("Kata sandi cadangan", password, secret = true) { password = it }
        if (!migration) Field("Ulangi untuk ekspor", repeat, secret = true) { repeat = it }
        if (!migration)
            Action("Ekspor cadangan", enabled = !vm.busy) {
                if (password.length < 10 || password != repeat)
                    vm.error = "Samakan kedua kata sandi, minimal 10 karakter."
                else {
                    status = ""
                    export.launch("Jufa-" + now() + ".jufa")
                }
            }
        Action("Pulihkan dari file", false, !vm.busy) {
            status = ""
            open.launch(arrayOf("*/*"))
        }
        if (migration) {
            TextButton(onClick = { confirmEmpty = true }, enabled = !vm.busy) {
                Text("Mulai tanpa data lama")
            }
            if (confirmEmpty)
                AlertDialog(
                    onDismissRequest = { confirmEmpty = false },
                    title = { Text("Mulai dengan stok kosong?") },
                    text = {
                        Text(
                            "Data lama tetap tersimpan. Impor lewat Profil hanya bisa dilakukan sebelum mencatat transaksi atau stok pertama."
                        )
                    },
                    confirmButton = {
                        TextButton(onClick = { vm.completeReview() }) { Text("Mulai kosong") }
                    },
                    dismissButton = {
                        TextButton(onClick = { confirmEmpty = false }) { Text("Kembali") }
                    },
                )
        }
    } else {
        Title("Tinjau pemulihan")
        Panel {
            PairLine("Stok", vm.stock.rx() + " → " + preview.n("stock").rx())
            PairLine("Aktivitas", preview.n("before").toString() + " → " + preview.n("entries"))
            PairLine("Pinjaman aktif", preview.n("outstanding").rp())
            if (preview.optBoolean("legacy")) {
                PairLine("Penjualan di arsip", preview.n("archived").toString())
                Label(
                    "Profil, saldo awal dan pinjaman aktif akan dipindahkan. Modal sisa dihitung proporsional. Penjualan lama disimpan di arsip.",
                    warn,
                )
            }
        }
        Label(
            "Data aktif dan profil akan diganti setelah salinan pengaman dibuat. PIN perangkat tetap sama.",
            warn,
        )
        Field("PIN untuk konfirmasi", pin, true, true) { pin = it }
        Action(
            if (migration) "Pindahkan data" else "Ganti data aktif",
            enabled = pin.length == 6 && !vm.busy,
        ) {
            vm.work {
                withContext(Dispatchers.IO) { vm.auth.verify(pin) }
                check(vm.unlocked)
                vm.call(
                    incoming.put("kind", "restore").put("stamp", System.currentTimeMillis() / 1000)
                )
                vm.refresh()
                if (migration) vm.completeReview()
                vm.filter = ""
                vm.search = ""
                vm.month = YearMonth.now()
                vm.selected = JSONObject()
                preview = JSONObject()
                incoming = JSONObject()
                pin = ""
                status = "Pemulihan selesai. Saldo sudah diperiksa."
            }
        }
        Action("Batal", false, !vm.busy) {
            preview = JSONObject()
            incoming = JSONObject()
            pin = ""
        }
    }
    if (status.isNotBlank()) Label(status, fg)
}
