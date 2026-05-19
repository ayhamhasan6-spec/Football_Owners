package com.example.football_owner

// ✅ IMPORTS MUST BE AT THE VERY TOP (before package or class)
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    
    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // 🔔 Create notification channel on Android 8.0+
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            createNotificationChannel()
        }
    }
    
    private fun createNotificationChannel() {
        val channelId = "high_importance_channel"
        val channelName = "Football Owner Alerts"
        val importance = NotificationManager.IMPORTANCE_HIGH
        
        val channel = NotificationChannel(channelId, channelName, importance).apply {
            description = "Important booking and club notifications"
            
            // 🔊 Custom sound (your MP3 file)
            val soundUri = Uri.parse("android.resource://${packageName}/raw/notification_sound")
            val audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            setSound(soundUri, audioAttributes)
            
            // 💡 Luxury gold light
            enableLights(true)
            lightColor = android.graphics.Color.parseColor("#C9A961")
            
            // 📳 Vibration pattern
            enableVibration(true)
            vibrationPattern = longArrayOf(0, 250, 250, 250)
            
            // 🔔 Show on lock screen
            lockscreenVisibility = NotificationCompat.VISIBILITY_PUBLIC
        }
        
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.createNotificationChannel(channel)
    }
}