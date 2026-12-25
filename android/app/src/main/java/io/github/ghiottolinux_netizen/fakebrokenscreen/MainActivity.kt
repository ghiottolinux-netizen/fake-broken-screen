package io.github.ghiottolinux_netizen.fakebrokenscreen

import android.Manifest
import android.app.Activity
import android.app.AlertDialog
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.AdapterView
import android.widget.ArrayAdapter
import android.widget.Button
import android.widget.Spinner
import android.widget.TextView
import android.provider.Settings as SystemSettings

class MainActivity : Activity() {
    private lateinit var settings: Settings
    private var pending: String? = null         // what to do once the permission has been given

    override fun attachBaseContext(base: Context) = super.attachBaseContext(Settings.localized(base))

    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        settings = Settings(this)
        pending = state?.getString("pending")
        setContentView(R.layout.main)

        val codes = Settings.LANGUAGES.keys.toList()
        findViewById<Spinner>(R.id.language).apply {
            adapter = ArrayAdapter(context, R.layout.language, Settings.LANGUAGES.values.toList())
                .apply { setDropDownViewResource(R.layout.language_choice) }
            setSelection(codes.indexOf(settings.language))
            onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
                override fun onItemSelected(parent: AdapterView<*>?, view: View?, position: Int, id: Long) {
                    if (codes[position] != settings.language) {
                        settings.language = codes[position]
                        recreate()
                    }
                }
                override fun onNothingSelected(parent: AdapterView<*>?) = Unit
            }
        }
        findViewById<View>(R.id.try_it).setOnClickListener { act(GlitchService.TRY) }
        findViewById<View>(R.id.turn).setOnClickListener { act(if (settings.on) GlitchService.OFF else GlitchService.WAIT) }
    }

    override fun onSaveInstanceState(state: Bundle) {
        super.onSaveInstanceState(state)
        state.putString("pending", pending)
    }

    override fun onResume() {
        super.onResume()
        refresh()
        goOn(5)
    }

    // Back from the permission page. Android 8 takes a moment to notice that it has been given.
    private fun goOn(attempts: Int) {
        val action = pending ?: return
        if (SystemSettings.canDrawOverlays(this)) {
            pending = null
            act(action)
        } else if (attempts > 0) window.decorView.postDelayed({ goOn(attempts - 1) }, 500)
        else pending = null
    }

    private fun act(action: String) {
        if (action != GlitchService.OFF && !SystemSettings.canDrawOverlays(this)) {
            askForPermission(action)
            return
        }
        // Without this permission everything works, but the notification with "Turn off" is hidden.
        if (action == GlitchService.WAIT && Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED)
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 0)
        if (action != GlitchService.TRY) settings.on = action == GlitchService.WAIT
        GlitchService.send(this, action)
        refresh()
    }

    // Android shows the notification only if it is sent again after the permission has been given.
    override fun onRequestPermissionsResult(request: Int, permissions: Array<String>, results: IntArray) {
        super.onRequestPermissionsResult(request, permissions, results)
        if (settings.on) GlitchService.send(this, GlitchService.WAIT)
    }

    private fun askForPermission(action: String) {
        AlertDialog.Builder(this)
            .setTitle(R.string.permission_title)
            .setMessage(R.string.permission_text)
            .setNegativeButton(R.string.not_now, null)
            .setPositiveButton(R.string.go_on) { _, _ ->
                pending = action
                startActivity(Intent(SystemSettings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")))
            }
            .show()
    }

    private fun refresh() {
        findViewById<TextView>(R.id.state).setText(if (settings.on) R.string.state_on else R.string.state_off)
        findViewById<Button>(R.id.turn).setText(if (settings.on) R.string.turn_off else R.string.turn_on)
    }
}
