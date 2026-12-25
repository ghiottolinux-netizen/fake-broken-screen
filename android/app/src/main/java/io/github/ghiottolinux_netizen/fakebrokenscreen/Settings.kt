package io.github.ghiottolinux_netizen.fakebrokenscreen

import android.content.Context
import android.content.res.Configuration
import java.util.Locale

/** What the user has chosen: whether the fault is on, and the language of the app. */
class Settings(context: Context) {
    private val store = context.getSharedPreferences("settings", Context.MODE_PRIVATE)

    var on: Boolean
        get() = store.getBoolean("on", false)
        set(value) = store.edit().putBoolean("on", value).apply()

    var language: String
        get() = store.getString("language", null)
            ?: Locale.getDefault().language.takeIf { it in LANGUAGES } ?: "en"
        set(value) = store.edit().putString("language", value).apply()

    companion object {
        /** To add a language: add it here, and translate res/values/strings.xml. */
        val LANGUAGES = linkedMapOf(
            "en" to "English", "it" to "Italiano", "es" to "Español",
            "fr" to "Français", "de" to "Deutsch", "pt" to "Português"
        )

        /** The same context, with texts in the chosen language. */
        fun localized(context: Context): Context {
            val configuration = Configuration(context.resources.configuration)
            configuration.setLocale(Locale(Settings(context).language))
            return context.createConfigurationContext(configuration)
        }
    }
}
