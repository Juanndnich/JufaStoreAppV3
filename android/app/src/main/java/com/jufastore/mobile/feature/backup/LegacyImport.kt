package com.jufastore.mobile

import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.Composable
import androidx.compose.ui.platform.LocalContext
import java.io.File
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject

internal object LegacyImport {
    private const val doublePrefix = "VGhpcyBpcyB0aGUgcHJlZml4IGZvciBEb3VibGUu"

    fun exists(ctx: Context) = File(ctx.dataDir, "app_flutter/jufa_store_v3_db.sqlite").isFile

    fun preferences(ctx: Context, fallback: JSONObject): JSONObject {
        val prefs = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).all
        fun text(key: String) = prefs["flutter.$key"]?.toString().orEmpty().trim()
        val rate = text("sell_rate").removePrefix(doublePrefix).ifBlank { "0" }
        return obj(
            "storeName" to text("store_name").ifBlank { fallback.optString("store") },
            "profileName" to text("profile_name").ifBlank { fallback.optString("owner") },
            "adminWhatsapp" to text("admin_whatsapp"),
            "profileBio" to text("profile_bio"),
            "sellRate" to
                requireNotNull(rate.toDoubleOrNull()) { "Periksa rate pada cadangan lama." },
            "lowStockThreshold" to text("low_stock_threshold").ifBlank { "1000" }.toLong(),
        )
    }
}

@Suppress("DEPRECATION")
@Composable
internal fun DeviceImport(vm: Store, inspect: suspend (JSONObject) -> Unit) {
    val ctx = LocalContext.current
    val credential =
        rememberLauncherForActivityResult(ActivityResultContracts.StartActivityForResult()) { result
            ->
            if (result.resultCode == Activity.RESULT_OK && vm.unlocked && vm.canImportLegacy) {
                vm.work {
                    val fallback = vm.profile
                    val prefs =
                        withContext(Dispatchers.IO) { LegacyImport.preferences(ctx, fallback) }
                    check(vm.unlocked)
                    val data = vm.call(obj("kind" to "readDevice", "preferences" to prefs))
                    if (vm.unlocked) inspect(data)
                }
            }
        }
    Action("Tinjau data dari HP ini", enabled = !vm.busy) {
        val manager = ctx.getSystemService(KeyguardManager::class.java)
        val intent =
            manager?.createConfirmDeviceCredentialIntent(
                "Jufa Store",
                "Konfirmasi kunci layar HP untuk membaca data versi lama.",
            )
        if (intent == null) {
            vm.error = "Aktifkan kunci layar HP untuk membaca data lama atau pilih cadangan JSON."
        } else {
            credential.launch(intent)
        }
    }
}
