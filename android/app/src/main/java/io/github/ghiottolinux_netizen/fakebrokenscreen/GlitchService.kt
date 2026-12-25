package io.github.ghiottolinux_netizen.fakebrokenscreen

import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.content.res.Configuration
import android.graphics.PixelFormat
import android.graphics.Point
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings.canDrawOverlays
import android.view.Gravity
import android.view.WindowManager
import android.view.WindowManager.LayoutParams

/** Waits for the phone to be unlocked, then covers the screen with the fault. */
class GlitchService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val breakLater = Runnable { breakScreen() }
    private val endTrial = Runnable { repair() }
    private var view: GlitchView? = null
    private var listening = false

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            handler.removeCallbacks(breakLater)
            val open = when (intent.action) {
                Intent.ACTION_USER_PRESENT -> true
                // No lock, or not locked yet: there will be no "user present" message.
                Intent.ACTION_SCREEN_ON -> !locked()
                else -> false
            }
            if (open) handler.postDelayed(breakLater, DELAY)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        showNotification()
        when (intent?.action ?: WAIT) {
            WAIT -> listen()
            BOOT -> {
                listen()
                // Android starts apps after the first unlock: that one has already gone by.
                if (!locked()) handler.postDelayed(breakLater, DELAY)
            }
            TRY -> {
                breakScreen()
                handler.removeCallbacks(endTrial)
                handler.postDelayed(endTrial, TRIAL)
            }
            OFF -> {
                Settings(this).on = false
                repair()
            }
        }
        return if (Settings(this).on) START_STICKY else START_NOT_STICKY
    }

    private fun listen() {
        if (listening) return
        listening = true
        val filter = IntentFilter(Intent.ACTION_USER_PRESENT)
        filter.addAction(Intent.ACTION_SCREEN_ON)
        filter.addAction(Intent.ACTION_SCREEN_OFF)
        // Only Android can send these messages, but "user present" comes from its lock screen,
        // which counts as another app: that is why the receiver must be open to other apps.
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(receiver, filter, RECEIVER_EXPORTED)
        else registerReceiver(receiver, filter)
    }

    private fun locked() = getSystemService(KeyguardManager::class.java).isKeyguardLocked

    // ---- the fault

    private fun breakScreen() {
        if (view != null || !canDrawOverlays(this)) return
        val glitch = GlitchView(this) { repair() }
        getSystemService(WindowManager::class.java).addView(glitch, wholeScreen())
        view = glitch
    }

    private fun wholeScreen(): LayoutParams {
        val size = Point(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT)
        // Before Android 11 that would leave out the strip with the buttons.
        @Suppress("DEPRECATION")
        if (Build.VERSION.SDK_INT < 30) getSystemService(WindowManager::class.java).defaultDisplay.getRealSize(size)
        val place = LayoutParams(
            size.x, size.y, LayoutParams.TYPE_APPLICATION_OVERLAY,
            LayoutParams.FLAG_LAYOUT_IN_SCREEN or LayoutParams.FLAG_LAYOUT_NO_LIMITS or LayoutParams.FLAG_HARDWARE_ACCELERATED,
            PixelFormat.TRANSLUCENT
        )
        place.gravity = Gravity.TOP or Gravity.LEFT
        if (Build.VERSION.SDK_INT >= 28) place.layoutInDisplayCutoutMode =
            if (Build.VERSION.SDK_INT >= 30) LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
            else LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        if (Build.VERSION.SDK_INT >= 30) place.fitInsetsTypes = 0
        return place
    }

    /** The phone has been turned on its side. */
    override fun onConfigurationChanged(configuration: Configuration) {
        super.onConfigurationChanged(configuration)
        view?.let { getSystemService(WindowManager::class.java).updateViewLayout(it, wholeScreen()) }
    }

    private fun repair() {
        handler.removeCallbacks(breakLater)
        handler.removeCallbacks(endTrial)
        view?.let { getSystemService(WindowManager::class.java).removeViewImmediate(it) }
        view = null
        if (!Settings(this).on) stopSelf()
    }

    override fun onDestroy() {
        repair()
        if (listening) unregisterReceiver(receiver)
        super.onDestroy()
    }

    // ---- the notification that Android requires; it is also the emergency exit

    private fun showNotification() {
        val texts = Settings.localized(this)
        val off = PendingIntent.getService(this, 0, Intent(this, GlitchService::class.java).setAction(OFF), PendingIntent.FLAG_IMMUTABLE)
        getSystemService(NotificationManager::class.java).createNotificationChannel(
            NotificationChannel(CHANNEL, getString(R.string.name), NotificationManager.IMPORTANCE_LOW))
        val builder = Notification.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(getString(R.string.name))
            .addAction(Notification.Action.Builder(null, texts.getString(R.string.turn_off), off).build())
            .setOngoing(true)
        if (Build.VERSION.SDK_INT >= 31) builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        val notification = builder.build()
        if (Build.VERSION.SDK_INT >= 34) startForeground(1, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        else startForeground(1, notification)
    }

    companion object {
        const val WAIT = "wait"
        const val BOOT = "boot"
        const val TRY = "try"
        const val OFF = "off"
        private const val CHANNEL = "wait"
        private const val DELAY = 3_000L        // of normal screen after unlocking
        private const val TRIAL = 30_000L

        fun send(context: Context, action: String) {
            context.startForegroundService(Intent(context, GlitchService::class.java).setAction(action))
        }
    }
}
