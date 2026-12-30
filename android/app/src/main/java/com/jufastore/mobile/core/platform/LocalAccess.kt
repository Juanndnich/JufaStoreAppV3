package com.jufastore.mobile

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.KeyStore
import java.security.MessageDigest
import javax.crypto.KeyGenerator
import javax.crypto.Mac

class LocalAccess(context: Context) {
    private val prefs = context.getSharedPreferences("local_access", Context.MODE_PRIVATE)
    private val alias = "jufa-local-pin-v1"
    val exists
        get() = prefs.contains("verifier")

    private fun tag(pin: String): ByteArray {
        val store = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        if (!store.containsAlias(alias)) {
            check(!exists) { "Kunci perangkat tidak tersedia." }
            KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_HMAC_SHA256, "AndroidKeyStore")
                .apply {
                    init(KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_SIGN).build())
                    generateKey()
                }
        }
        return Mac.getInstance("HmacSHA256").run {
            init(store.getKey(alias, null))
            doFinal(pin.toByteArray())
        }
    }

    @Synchronized
    fun setup(pin: String) {
        require(!exists && pin.matches(Regex("[0-9]{6}"))) { "Gunakan PIN 6 digit." }
        check(
            prefs
                .edit()
                .putString("verifier", Base64.encodeToString(tag(pin), Base64.NO_WRAP))
                .commit()
        )
    }

    @Synchronized
    fun verify(pin: String) {
        val time = System.currentTimeMillis()
        check(time >= prefs.getLong("until", 0)) { "Tunggu sebelum mencoba lagi." }
        val expected =
            Base64.decode(checkNotNull(prefs.getString("verifier", null)), Base64.NO_WRAP)
        if (!MessageDigest.isEqual(expected, tag(pin))) {
            val n = prefs.getInt("fail", 0) + 1
            prefs
                .edit()
                .putInt("fail", n)
                .putLong("until", time + if (n >= 5) 60000L else 0L)
                .commit()
            error(if (n >= 5) "PIN salah. Tunggu 1 menit." else "PIN salah.")
        }
        prefs.edit().remove("fail").remove("until").commit()
    }
}
