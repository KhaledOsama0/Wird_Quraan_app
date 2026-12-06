package com.example.quran

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver

/**
 * Reschedules queued local notifications after device timezone or clock shifts
 * and marks SharedPreferences so Dart recalculates the 7-day prayer window on open.
 */
class PrayerSystemChangeReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        if (action == Intent.ACTION_TIMEZONE_CHANGED ||
            action == Intent.ACTION_TIME_CHANGED ||
            action == "android.intent.action.TIME_SET"
        ) {
            try {
                ScheduledNotificationBootReceiver().onReceive(
                    context,
                    Intent(Intent.ACTION_BOOT_COMPLETED),
                )
            } catch (_: Throwable) {
                // Safe no-op if notification cache is empty.
            }
            val prefs = context.getSharedPreferences(
                "FlutterSharedPreferences",
                Context.MODE_PRIVATE,
            )
            prefs.edit()
                .putBoolean("flutter.ward_prayer_needs_resync", true)
                .apply()
        }
    }
}
