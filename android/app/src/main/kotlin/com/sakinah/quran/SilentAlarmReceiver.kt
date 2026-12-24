package com.sakinah.quran

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** يشغّل/يفك الصامت في وقت الصلاة، ويعيد جدولة المنبهات بعد إعادة تشغيل الموبايل. */
class SilentAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_SILENCE -> SilentScheduler.applySilence(context)
            ACTION_RESTORE -> SilentScheduler.restore(context)
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED ->
                SilentScheduler.rearm(context)
        }
    }

    companion object {
        const val ACTION_SILENCE = "com.sakinah.quran.SILENCE"
        const val ACTION_RESTORE = "com.sakinah.quran.RESTORE"
    }
}
