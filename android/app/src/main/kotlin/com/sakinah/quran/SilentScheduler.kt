package com.sakinah.quran

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import org.json.JSONArray

/**
 * الصامت التلقائي وقت الصلاة.
 * دارت بتحسب نوافذ الصمت (بداية/نهاية) وتبعتها هنا، وهنا بنظبط منبهات دقيقة
 * بتفعّل وضع «الأذكار فقط/الصامت» وتفكّه لوحدها بعد النافذة.
 */
object SilentScheduler {
    const val CHANNEL = "com.sakinah.quran/silent"
    private const val PREFS = "sakinah_silent"
    private const val KEY_WINDOWS = "windows"
    private const val KEY_PREV_FILTER = "prev_filter"
    private const val REQ_BASE = 51000

    fun hasAccess(ctx: Context): Boolean {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return nm.isNotificationPolicyAccessGranted
    }

    fun openAccessSettings(ctx: Context) {
        val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        ctx.startActivity(intent)
    }

    private fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun alarmManager(ctx: Context) =
        ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    private fun pending(ctx: Context, requestCode: Int, action: String, endAt: Long): PendingIntent {
        val intent = Intent(ctx, SilentAlarmReceiver::class.java).apply {
            this.action = action
            putExtra("endAt", endAt)
        }
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }
        return PendingIntent.getBroadcast(ctx, requestCode, intent, flags)
    }

    private fun setExact(am: AlarmManager, at: Long, pi: PendingIntent) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            } else {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            }
        } catch (e: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
        }
    }

    /** يجدول كل النوافذ الجاية ويرجّع عدد المنبهات. */
    fun schedule(ctx: Context, windows: List<Pair<Long, Long>>): Int {
        cancel(ctx)
        val am = alarmManager(ctx)
        val now = System.currentTimeMillis()
        val arr = JSONArray()
        var count = 0
        var i = 0
        for ((start, end) in windows) {
            if (end <= now) continue
            if (start > now) {
                setExact(am, start, pending(ctx, REQ_BASE + i * 2, SilentAlarmReceiver.ACTION_SILENCE, end))
                count++
            }
            setExact(am, end, pending(ctx, REQ_BASE + i * 2 + 1, SilentAlarmReceiver.ACTION_RESTORE, end))
            count++
            arr.put(JSONArray().put(start).put(end))
            i++
        }
        prefs(ctx).edit().putString(KEY_WINDOWS, arr.toString()).apply()
        return count
    }

    fun cancel(ctx: Context) {
        val am = alarmManager(ctx)
        val stored = prefs(ctx).getString(KEY_WINDOWS, null)
        if (stored != null) {
            try {
                val arr = JSONArray(stored)
                for (i in 0 until arr.length()) {
                    val w = arr.getJSONArray(i)
                    val start = w.getLong(0)
                    val end = w.getLong(1)
                    am.cancel(pending(ctx, REQ_BASE + i * 2, SilentAlarmReceiver.ACTION_SILENCE, end))
                    am.cancel(pending(ctx, REQ_BASE + i * 2 + 1, SilentAlarmReceiver.ACTION_RESTORE, end))
                }
            } catch (_: Exception) {
            }
        }
        prefs(ctx).edit().putString(KEY_WINDOWS, "[]").apply()
    }

    /** بعد إعادة تشغيل الموبايل: يعيد جدولة النوافذ المحفوظة. */
    fun rearm(ctx: Context) {
        val stored = prefs(ctx).getString(KEY_WINDOWS, null) ?: return
        val windows = mutableListOf<Pair<Long, Long>>()
        try {
            val arr = JSONArray(stored)
            for (i in 0 until arr.length()) {
                val w = arr.getJSONArray(i)
                windows.add(w.getLong(0) to w.getLong(1))
            }
        } catch (_: Exception) {
            return
        }
        if (windows.isEmpty()) return
        schedule(ctx, windows)
    }

    fun scheduledCount(ctx: Context): Int {
        val stored = prefs(ctx).getString(KEY_WINDOWS, null) ?: return 0
        return try {
            val arr = JSONArray(stored)
            var n = 0
            val now = System.currentTimeMillis()
            for (i in 0 until arr.length()) {
                if (arr.getJSONArray(i).getLong(1) > now) n++
            }
            n
        } catch (_: Exception) {
            0
        }
    }

    /** يفعّل الصمت دلوقتي (ويفكّه لوحده بعد [minutes] دقيقة). */
    fun silenceNow(ctx: Context, minutes: Int) {
        applySilence(ctx)
        val end = System.currentTimeMillis() + minutes * 60_000L
        setExact(alarmManager(ctx), end, pending(ctx, REQ_BASE + 9999, SilentAlarmReceiver.ACTION_RESTORE, end))
    }

    /** يدخل وضع «الأذكار/المنبهات فقط» ويحفظ الوضع القديم. */
    fun applySilence(ctx: Context) {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!nm.isNotificationPolicyAccessGranted) return
        val p = prefs(ctx)
        if (!p.contains(KEY_PREV_FILTER)) {
            p.edit().putInt(KEY_PREV_FILTER, nm.currentInterruptionFilter).apply()
        }
        try {
            nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALARMS)
        } catch (_: SecurityException) {
        }
    }

    /** يرجّع الوضع اللي كان قبل الصمت (بس لو لسه إحنا اللي مفعّلينه). */
    fun restore(ctx: Context) {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val p = prefs(ctx)
        if (!p.contains(KEY_PREV_FILTER)) return
        val prev = p.getInt(KEY_PREV_FILTER, NotificationManager.INTERRUPTION_FILTER_ALL)
        p.edit().remove(KEY_PREV_FILTER).apply()
        if (!nm.isNotificationPolicyAccessGranted) return
        if (nm.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_ALARMS) return
        try {
            nm.setInterruptionFilter(prev)
        } catch (_: SecurityException) {
        }
    }
}
