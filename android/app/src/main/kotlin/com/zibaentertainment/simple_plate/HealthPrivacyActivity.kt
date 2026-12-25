package com.zibaentertainment.simple_plate

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle

/**
 * What Health Connect opens for "privacy policy" on its permission screen. It only offers PlateSimple
 * a permission at all when the app has an answer to that.
 */
class HealthPrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(POLICY)))
        } catch (_: ActivityNotFoundException) {
            // No browser: the app has the same link in its settings.
            startActivity(Intent(this, MainActivity::class.java))
        }
        finish()
    }

    private companion object {
        const val POLICY = "https://zibaentertainment.com/privacy-policy-platesimple.html"
    }
}
