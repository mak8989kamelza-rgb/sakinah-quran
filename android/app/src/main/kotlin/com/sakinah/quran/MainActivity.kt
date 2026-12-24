package com.sakinah.quran

import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// AudioServiceActivity عشان تشغيل التلاوة يفضل شغال مع إشعار ميديا (play/pause) من بره.
class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SilentScheduler.CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(
                        mapOf(
                            "granted" to SilentScheduler.hasAccess(this),
                            "windows" to SilentScheduler.scheduledCount(this)
                        )
                    )
                    "requestAccess" -> {
                        SilentScheduler.openAccessSettings(this)
                        result.success(true)
                    }
                    "schedule" -> {
                        @Suppress("UNCHECKED_CAST")
                        val raw = call.argument<List<List<Number>>>("windows") ?: emptyList()
                        val windows = raw
                            .filter { it.size >= 2 }
                            .map { it[0].toLong() to it[1].toLong() }
                        result.success(SilentScheduler.schedule(this, windows))
                    }
                    "cancel" -> {
                        SilentScheduler.cancel(this)
                        result.success(true)
                    }
                    "silenceNow" -> {
                        val minutes = call.argument<Int>("minutes") ?: 15
                        SilentScheduler.silenceNow(this, minutes)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
