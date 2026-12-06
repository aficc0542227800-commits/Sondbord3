package com.example.soundboard

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Bundle
import android.widget.Button
import android.widget.GridLayout
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat

class MainActivity : AppCompatActivity() {

    private lateinit var audioManager: AudioManager
    private var player: MediaPlayer? = null
    private lateinit var statusView: TextView

    // שמות הקבצים בתיקייה res/raw, בלי הסיומת
    private val sounds = listOf("airhorn", "bruh", "vineboom", "sad")

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager

        val root = GridLayout(this).apply {
            columnCount = 2
            setPadding(24, 24, 24, 24)
        }
        statusView = TextView(this).apply { textSize = 16f }
        root.addView(statusView, GridLayout.LayoutParams().apply {
            columnSpec = GridLayout.spec(0, 2)
        })

        sounds.forEach { name ->
            root.addView(Button(this).apply {
                text = name
                setOnClickListener { playSound(name) }
            })
        }
        root.addView(Button(this).apply {
            text = "עצור"
            setOnClickListener { stopSound() }
        })
        setContentView(root)

        if (ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO)
            != PackageManager.PERMISSION_GRANTED) {
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.RECORD_AUDIO), 1)
        }
        refreshStatus()
    }

    private fun findUsbOutput(): AudioDeviceInfo? =
        audioManager.getDevices(AudioManager.GET_DEVICES_OUTPUTS).firstOrNull {
            it.type == AudioDeviceInfo.TYPE_USB_DEVICE ||
            it.type == AudioDeviceInfo.TYPE_USB_HEADSET ||
            it.type == AudioDeviceInfo.TYPE_USB_ACCESSORY
        }

    private fun refreshStatus() {
        val dev = findUsbOutput()
        statusView.text = if (dev != null) {
            "מחובר: ${dev.productName}"
        } else {
            "לא נמצא התקן USB, הסאונד ינוגן ברמקול"
        }
    }

    private fun playSound(name: String) {
        stopSound()
        refreshStatus()
        val resId = resources.getIdentifier(name, "raw", packageName)
        if (resId == 0) {
            statusView.text = "הקובץ $name לא נמצא בתיקייה raw"
            return
        }
        player = MediaPlayer.create(this, resId)?.apply {
            setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            findUsbOutput()?.let { setPreferredDevice(it) }
            setOnCompletionListener { stopSound() }
            start()
        }
    }

    private fun stopSound() {
        player?.release()
        player = null
    }

    override fun onDestroy() {
        stopSound()
        super.onDestroy()
    }
}
