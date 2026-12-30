package com.jufastore.mobile

import android.app.*
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

object Alerts {
    fun permitted(ctx: Context, id: Int): Boolean {
        val manager = ctx.getSystemService(NotificationManager::class.java)
        return (Build.VERSION.SDK_INT < 33 ||
            ctx.checkSelfPermission("android.permission.POST_NOTIFICATIONS") ==
                PackageManager.PERMISSION_GRANTED) &&
            manager.areNotificationsEnabled() &&
            manager.getNotificationChannel("jufa-$id")?.importance != NotificationManager.IMPORTANCE_NONE
    }

    fun stock(ctx: Context, qty: Long) =
        send(
            ctx,
            1,
            if (qty == 0L) "Stok habis" else "Stok menipis",
            "Periksa persediaan di Jufa Store.",
        )

    fun send(ctx: Context, id: Int, title: String, body: String): Boolean {
        if (
            Build.VERSION.SDK_INT >= 33 &&
                ctx.checkSelfPermission("android.permission.POST_NOTIFICATIONS") !=
                    PackageManager.PERMISSION_GRANTED
        )
            return false
        val nm = ctx.getSystemService(NotificationManager::class.java)
        if (!permitted(ctx, id)) return false
        val channel = "jufa-$id"
        nm.createNotificationChannel(
            NotificationChannel(
                channel,
                if (id == 1) "Stok" else "Pembaruan",
                NotificationManager.IMPORTANCE_DEFAULT,
            )
        )
        val intent =
            Intent(ctx, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra("update", id == 2)
            }
        val action =
            PendingIntent.getActivity(
                ctx,
                id,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        nm.notify(
            id,
            Notification.Builder(ctx, channel)
                .setVisibility(Notification.VISIBILITY_PRIVATE)
                .setSmallIcon(android.R.drawable.stat_notify_more)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setAutoCancel(true)
                .setContentIntent(action)
                .build(),
        )
        return true
    }
}
