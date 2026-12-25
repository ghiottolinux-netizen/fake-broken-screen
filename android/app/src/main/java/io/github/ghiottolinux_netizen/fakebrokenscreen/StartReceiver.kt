package io.github.ghiottolinux_netizen.fakebrokenscreen

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** After a restart or an update, goes back to waiting if the fault was on. */
class StartReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val expected = intent.action == Intent.ACTION_BOOT_COMPLETED || intent.action == Intent.ACTION_MY_PACKAGE_REPLACED
        if (expected && Settings(context).on) GlitchService.send(context, GlitchService.WAIT)
    }
}
