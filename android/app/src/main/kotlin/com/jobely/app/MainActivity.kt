package com.jobely.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Canal utilisé par l'API et déclaré dans le manifeste ; son nom est visible dans les réglages du téléphone.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel("jobely", "Notifications", NotificationManager.IMPORTANCE_DEFAULT),
            )
        }
    }
}
