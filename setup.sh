#!/usr/bin/env bash
set -euo pipefail

echo "==> Creating Spot (com.spot.player) Android GeckoView project structure..."

mkdir -p \
  gradle/wrapper \
  app/src/main/java/com/spot/player \
  app/src/main/res/layout \
  app/src/main/res/values \
  app/src/main/res/drawable \
  app/src/main/res/mipmap-anydpi-v26 \
  app/src/main/assets/adblock

# ------------------------------------------------------------------------------
# 1. Root Gradle Configuration
# ------------------------------------------------------------------------------
cat <<'EOF' > settings.gradle
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        maven {
            url = uri("https://maven.mozilla.org/maven2/")
        }
    }
}

rootProject.name = "Spot"
include(":app")
EOF

cat <<'EOF' > build.gradle
plugins {
    id 'com.android.application' version '8.5.2' apply false
    id 'org.jetbrains.kotlin.android' version '1.9.24' apply false
}
EOF

cat <<'EOF' > gradle.properties
org.gradle.jvmargs=-Xmx3072m -Dfile.encoding=UTF-8
org.gradle.parallel=true
org.gradle.caching=true
android.useAndroidX=true
android.enableJetifier=false
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF

cat <<'EOF' > gradle/wrapper/gradle-wrapper.properties
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.7-bin.zip
networkTimeout=10000
validateDistributionUrl=true
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
EOF

# ------------------------------------------------------------------------------
# 2. App Module build.gradle
# ------------------------------------------------------------------------------
cat <<'EOF' > app/build.gradle
plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}

android {
    namespace 'com.spot.player'
    compileSdk 34

    defaultConfig {
        applicationId "com.spot.player"
        minSdk 26
        targetSdk 34
        versionCode 1
        versionName "1.0.0"

        ndk {
            abiFilters "arm64-v8a"
        }
    }

    buildTypes {
        release {
            minifyEnabled false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
        debug {
            minifyEnabled false
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = '17'
    }

    packaging {
        resources {
            excludes += '/META-INF/{AL2.0,LGPL2.1}'
        }
    }
}

dependencies {
    implementation 'org.mozilla.geckoview:geckoview:133.0.+'
    implementation 'androidx.media:media:1.7.0'
    implementation 'androidx.core:core-ktx:1.13.1'
    implementation 'androidx.appcompat:appcompat:1.7.0'
    implementation 'androidx.activity:activity-ktx:1.9.2'
    implementation 'com.google.android.material:material:1.12.0'
}
EOF

cat <<'EOF' > app/proguard-rules.pro
-keep class org.mozilla.geckoview.** { *; }
-keep class com.spot.player.** { *; }
EOF

# ------------------------------------------------------------------------------
# 3. AndroidManifest.xml
# ------------------------------------------------------------------------------
cat <<'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <application
        android:name=".SpotApplication"
        android:allowBackup="true"
        android:hardwareAccelerated="true"
        android:icon="@mipmap/ic_launcher"
        android:label="@string/app_name"
        android:roundIcon="@mipmap/ic_launcher"
        android:supportsRtl="true"
        android:theme="@style/Theme.Spot"
        android:usesCleartextTraffic="false">

        <activity
            android:name=".MainActivity"
            android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize|keyboardHidden|keyboard|uiMode"
            android:exported="true"
            android:launchMode="singleTask"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service
            android:name=".MediaPlaybackService"
            android:exported="false"
            android:foregroundServiceType="mediaPlayback">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON" />
            </intent-filter>
        </service>

        <receiver
            android:name="androidx.media.session.MediaButtonReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON" />
            </intent-filter>
        </receiver>

    </application>
</manifest>
EOF

# ------------------------------------------------------------------------------
# 4. Resources (Layouts, Values, Vector Drawables, Adaptive Icon)
# ------------------------------------------------------------------------------
cat <<'EOF' > app/src/main/res/values/strings.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">Spot</string>
    <string name="notification_channel_name">Media Playback</string>
    <string name="notification_channel_desc">Persistent playback controls for Spot</string>
    <string name="action_previous">Previous</string>
    <string name="action_play">Play</string>
    <string name="action_pause">Pause</string>
    <string name="action_next">Next</string>
</resources>
EOF

cat <<'EOF' > app/src/main/res/values/colors.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="spot_background">#121212</color>
    <color name="spot_surface">#181818</color>
    <color name="spot_accent">#1DB954</color>
    <color name="spot_on_background">#FFFFFF</color>
</resources>
EOF

cat <<'EOF' > app/src/main/res/values/themes.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.Spot" parent="Theme.MaterialComponents.DayNight.NoActionBar">
        <item name="colorPrimary">@color/spot_accent</item>
        <item name="colorPrimaryVariant">@color/spot_background</item>
        <item name="colorOnPrimary">@color/spot_on_background</item>
        <item name="android:windowBackground">@color/spot_background</item>
        <item name="android:statusBarColor">@color/spot_background</item>
        <item name="android:navigationBarColor">@color/spot_background</item>
        <item name="android:windowLightStatusBar">false</item>
    </style>
</resources>
EOF

cat <<'EOF' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/root_container"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/spot_background"
    android:fitsSystemWindows="true">

    <org.mozilla.geckoview.GeckoView
        android:id="@+id/geckoview"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:background="@color/spot_background" />

</FrameLayout>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_music_note.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M12,3v10.55c-0.59,-0.34 -1.27,-0.55 -2,-0.55 -2.21,0 -4,1.79 -4,4s1.79,4 4,4 4,-1.79 4,-4V7h4V3h-6z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_play_arrow.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M8,5v14l11,-7z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_pause.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M6,19h4V5H6v14zM14,5v14h4V5h-4z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_skip_next.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M6,18l8.5,-6L6,6v12zM16,6v12h2V6h-2z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_skip_previous.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M6,6h2v12H6zM9.5,12l8.5,6V6z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_launcher_foreground.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#1DB954"
        android:pathData="M54,24A30,30 0 1,0 54,84A30,30 0 1,0 54,24Z" />
    <path
        android:fillColor="#121212"
        android:pathData="M41,45c9,-2.7 20.4,-2 28.2,2.4c1.2,0.7 1.6,2.2 0.9,3.4c-0.7,1.2 -2.2,1.6 -3.4,0.9c-6.5,-3.7 -16.4,-4.3 -24.2,-2c-1.3,0.4 -2.7,-0.4 -3.1,-1.7C39,46.7 39.7,45.4 41,45zM43.2,54.3c7.4,-2.2 16.5,-1.6 22.8,2c1,0.6 1.4,1.9 0.8,2.9c-0.6,1 -1.9,1.4 -2.9,0.8c-5.2,-3 -13,-3.5 -19.3,-1.6c-1.1,0.3 -2.3,-0.3 -2.6,-1.4C41.6,55.8 42.1,54.6 43.2,54.3zM45.1,63.2c5.9,-1.7 13.1,-1.2 18.2,1.6c0.9,0.5 1.2,1.6 0.7,2.4c-0.5,0.9 -1.6,1.2 -2.4,0.7c-4.1,-2.3 -10.3,-2.7 -15.3,-1.2c-0.9,0.3 -1.9,-0.2 -2.2,-1.1C43.8,64.5 44.2,63.5 45.1,63.2z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/spot_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF

# ------------------------------------------------------------------------------
# 5. Bundled WebExtension (Ad-Blocker & Mobile Viewport Scaling)
# ------------------------------------------------------------------------------
cat <<'EOF' > app/src/main/assets/adblock/manifest.json
{
  "manifest_version": 2,
  "name": "Spot AdBlock & Mobile UI",
  "version": "1.0.0",
  "description": "Blocks Spotify ad endpoints and scales the web player cleanly for mobile portrait screens.",
  "browser_specific_settings": {
    "gecko": {
      "id": "adblock@spot.player"
    }
  },
  "permissions": [
    "webRequest",
    "webRequestBlocking",
    "<all_urls>"
  ],
  "background": {
    "scripts": [
      "background.js"
    ]
  },
  "content_scripts": [
    {
      "matches": [
        "*://open.spotify.com/*",
        "*://play.spotify.com/*"
      ],
      "js": [
        "mobile_ui.js"
      ],
      "run_at": "document_idle"
    }
  ]
}
EOF

cat <<'EOF' > app/src/main/assets/adblock/background.js
"use strict";

const BLOCKED_AD_URLS = [
  "*://*.doubleclick.net/*",
  "*://*.googlesyndication.com/*",
  "*://*.googleadservices.com/*",
  "*://*.googletagmanager.com/*",
  "*://audio-ak-spotify-com.akamaized.net/ad/*",
  "*://audio-ec.spotify.com/ad/*",
  "*://adeventtracker.spotify.com/*",
  "*://ads-fa.spotify.com/*",
  "*://spclient.wg.spotify.com/ads/*",
  "*://spclient.wg.spotify.com/ad-logic/*",
  "*://spclient.wg.spotify.com/gabo-receiver-service/*",
  "*://log.spotify.com/*",
  "*://log2.spotify.com/*",
  "*://crashdump.spotify.com/*"
];

browser.webRequest.onBeforeRequest.addListener(
  function () {
    return { cancel: true };
  },
  { urls: BLOCKED_AD_URLS },
  ["blocking"]
);
EOF

cat <<'EOF' > app/src/main/assets/adblock/mobile_ui.js
"use strict";

(function applyMobileViewportAndStyles() {
  const STYLE_ID = "spot-mobile-ui-style";

  function ensureViewportMeta() {
    let viewport = document.querySelector('meta[name="viewport"]');
    if (!viewport) {
      viewport = document.createElement("meta");
      viewport.name = "viewport";
      document.head.appendChild(viewport);
    }
    viewport.content = "width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover";
  }

  function injectCss() {
    if (document.getElementById(STYLE_ID)) {
      return;
    }

    const style = document.createElement("style");
    style.id = STYLE_ID;
    style.textContent = `
      html, body, #main {
        max-width: 100vw !important;
        overflow-x: hidden !important;
        background-color: #121212 !important;
        -webkit-text-size-adjust: 100% !important;
      }

      /* Prevent horizontal overflow from desktop minimum widths */
      .Root__top-container,
      .Root__main-view,
      .Root__now-playing-bar,
      .main-view-container,
      .main-view-container__scroll-node,
      [data-testid="root"] {
        min-width: 0 !important;
        max-width: 100vw !important;
        box-sizing: border-box !important;
      }

      /* Compact portrait layout adjustments */
      @media (max-width: 768px) {
        .Root__top-container {
          grid-template-areas:
            "global-nav"
            "main-view"
            "now-playing-bar" !important;
          grid-template-columns: 1fr !important;
          padding: 0 !important;
          gap: 0 !important;
        }

        .Root__nav-bar,
        .Root__right-sidebar,
        aside[aria-label="Now playing view"],
        [data-testid="right-sidebar"] {
          display: none !important;
        }

        .Root__now-playing-bar {
          width: 100vw !important;
          padding: 4px 8px !important;
        }

        [data-testid="now-playing-bar"] {
          min-width: 0 !important;
          width: 100% !important;
          gap: 4px !important;
        }

        [data-testid="volume-bar"],
        [data-testid="fullscreen-mode-button"],
        [data-testid="pip-toggle-button"],
        [data-testid="lyrics-button"],
        [data-testid="control-button-connect-device"] {
          display: none !important;
        }

        /* Hide upgrade / install-app banners */
        a[href*="/download"],
        button[data-testid="upgrade-button"],
        [data-testid="install-app-banner"],
        [data-testid="billboard-ad"],
        [data-testid="ad-slot-container"] {
          display: none !important;
        }
      }
    `;

    (document.head || document.documentElement).appendChild(style);
  }

  ensureViewportMeta();
  injectCss();

  const observer = new MutationObserver(function () {
    if (!document.getElementById(STYLE_ID)) {
      injectCss();
    }
  });

  if (document.documentElement) {
    observer.observe(document.documentElement, { childList: true, subtree: true });
  }
})();
EOF

# ------------------------------------------------------------------------------
# 6. Kotlin Source Files
# ------------------------------------------------------------------------------
cat <<'EOF' > app/src/main/java/com/spot/player/SpotApplication.kt
package com.spot.player

import android.app.Application
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoRuntimeSettings

class SpotApplication : Application() {

    @Volatile
    private var runtime: GeckoRuntime? = null

    fun getGeckoRuntime(): GeckoRuntime {
        return runtime ?: synchronized(this) {
            runtime ?: run {
                val settings = GeckoRuntimeSettings.Builder()
                    .javaScriptEnabled(true)
                    .consoleOutput(false)
                    .automaticFontSizeAdjustment(true)
                    .preferredColorScheme(GeckoRuntimeSettings.COLOR_SCHEME_DARK)
                    .build()
                GeckoRuntime.create(this, settings).also { created ->
                    runtime = created
                }
            }
        }
    }
}
EOF

cat <<'EOF' > app/src/main/java/com/spot/player/MediaPlaybackService.kt
package com.spot.player

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.support.v4.media.MediaMetadataCompat
import android.support.v4.media.session.MediaSessionCompat
import android.support.v4.media.session.PlaybackStateCompat
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.media.app.NotificationCompat.MediaStyle
import androidx.media.session.MediaButtonReceiver
import org.mozilla.geckoview.MediaSession

class MediaPlaybackService : Service() {

    companion object {
        const val CHANNEL_ID = "spot_media_playback"
        const val NOTIFICATION_ID = 1001

        const val ACTION_START = "com.spot.player.action.START"
        const val ACTION_UPDATE_STATE = "com.spot.player.action.UPDATE_STATE"
        const val ACTION_UPDATE_METADATA = "com.spot.player.action.UPDATE_METADATA"
        const val ACTION_PLAY = "com.spot.player.action.PLAY"
        const val ACTION_PAUSE = "com.spot.player.action.PAUSE"
        const val ACTION_NEXT = "com.spot.player.action.NEXT"
        const val ACTION_PREVIOUS = "com.spot.player.action.PREVIOUS"
        const val ACTION_STOP = "com.spot.player.action.STOP"

        const val EXTRA_PLAYING = "extra_playing"
        const val EXTRA_TITLE = "extra_title"
        const val EXTRA_ARTIST = "extra_artist"
        const val EXTRA_ALBUM = "extra_album"
        const val EXTRA_FEATURES = "extra_features"
        const val EXTRA_DURATION_MS = "extra_duration_ms"
        const val EXTRA_POSITION_MS = "extra_position_ms"

        private val mainHandler = Handler(Looper.getMainLooper())

        @Volatile
        var activeGeckoMediaSession: MediaSession? = null

        @Volatile
        var currentArtwork: Bitmap? = null

        fun startForegroundPlayback(context: Context, isPlaying: Boolean) {
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_START
                putExtra(EXTRA_PLAYING, isPlaying)
            }
            ContextCompat.startForegroundService(context, intent)
        }

        fun updatePlaybackState(
            context: Context,
            isPlaying: Boolean,
            features: Long = -1L,
            positionMs: Long = PlaybackStateCompat.PLAYBACK_POSITION_UNKNOWN,
            durationMs: Long = -1L
        ) {
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_UPDATE_STATE
                putExtra(EXTRA_PLAYING, isPlaying)
                putExtra(EXTRA_FEATURES, features)
                putExtra(EXTRA_POSITION_MS, positionMs)
                putExtra(EXTRA_DURATION_MS, durationMs)
            }
            ContextCompat.startForegroundService(context, intent)
        }

        fun updateMetadata(
            context: Context,
            title: String?,
            artist: String?,
            album: String?,
            artwork: Bitmap? = currentArtwork
        ) {
            currentArtwork = artwork
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_UPDATE_METADATA
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_ARTIST, artist)
                putExtra(EXTRA_ALBUM, album)
            }
            ContextCompat.startForegroundService(context, intent)
        }

        fun stopPlaybackService(context: Context) {
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_STOP
            }
            context.startService(intent)
        }
    }

    private lateinit var mediaSession: MediaSessionCompat
    private lateinit var notificationManager: NotificationManager
    private var wakeLock: PowerManager.WakeLock? = null

    private var isPlaying: Boolean = false
    private var currentTitle: String = "Spot"
    private var currentArtist: String = "Spotify Web Player"
    private var currentAlbum: String = ""
    private var currentDurationMs: Long = -1L
    private var currentPositionMs: Long = PlaybackStateCompat.PLAYBACK_POSITION_UNKNOWN
    private var isForegroundStarted: Boolean = false

    override fun onCreate() {
        super.onCreate()
        notificationManager = getSystemService(NotificationManager::class.java)
        createNotificationChannel()

        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = powerManager.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "Spot::MediaPlaybackWakeLock"
        ).apply {
            setReferenceCounted(false)
        }

        mediaSession = MediaSessionCompat(this, "SpotMediaSession").apply {
            setCallback(object : MediaSessionCompat.Callback() {
                override fun onPlay() {
                    dispatchToGecko { it.play() }
                }

                override fun onPause() {
                    dispatchToGecko { it.pause() }
                }

                override fun onSkipToNext() {
                    dispatchToGecko { it.nextTrack() }
                }

                override fun onSkipToPrevious() {
                    dispatchToGecko { it.previousTrack() }
                }

                override fun onStop() {
                    dispatchToGecko { it.stop() }
                    stopForegroundAndSelf()
                }
            })
            isActive = true
        }

        updateSessionMetadata()
        updateSessionPlaybackState()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent != null) {
            MediaButtonReceiver.handleIntent(mediaSession, intent)
        }

        when (intent?.action) {
            ACTION_START -> {
                isPlaying = intent.getBooleanExtra(EXTRA_PLAYING, true)
                updateWakeLock(isPlaying)
                updateSessionPlaybackState()
                promoteToForegroundOrUpdate()
            }

            ACTION_UPDATE_STATE -> {
                isPlaying = intent.getBooleanExtra(EXTRA_PLAYING, isPlaying)
                val pos = intent.getLongExtra(EXTRA_POSITION_MS, currentPositionMs)
                if (pos >= 0L) {
                    currentPositionMs = pos
                }
                val dur = intent.getLongExtra(EXTRA_DURATION_MS, -1L)
                if (dur > 0L) {
                    currentDurationMs = dur
                    updateSessionMetadata()
                }
                updateWakeLock(isPlaying)
                updateSessionPlaybackState()
                promoteToForegroundOrUpdate()
            }

            ACTION_UPDATE_METADATA -> {
                val title = intent.getStringExtra(EXTRA_TITLE)
                val artist = intent.getStringExtra(EXTRA_ARTIST)
                val album = intent.getStringExtra(EXTRA_ALBUM)
                if (!title.isNullOrBlank()) currentTitle = title
                if (!artist.isNullOrBlank()) currentArtist = artist
                if (album != null) currentAlbum = album
                updateSessionMetadata()
                promoteToForegroundOrUpdate()
            }

            ACTION_PLAY -> {
                promoteToForegroundOrUpdate()
                dispatchToGecko { it.play() }
            }

            ACTION_PAUSE -> {
                promoteToForegroundOrUpdate()
                dispatchToGecko { it.pause() }
            }

            ACTION_NEXT -> {
                promoteToForegroundOrUpdate()
                dispatchToGecko { it.nextTrack() }
            }

            ACTION_PREVIOUS -> {
                promoteToForegroundOrUpdate()
                dispatchToGecko { it.previousTrack() }
            }

            ACTION_STOP -> {
                stopForegroundAndSelf()
                return START_NOT_STICKY
            }

            else -> {
                promoteToForegroundOrUpdate()
            }
        }

        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        releaseWakeLock()
        mediaSession.isActive = false
        mediaSession.release()
        isForegroundStarted = false
        super.onDestroy()
    }

    private fun dispatchToGecko(action: (MediaSession) -> Unit) {
        val geckoSession = activeGeckoMediaSession ?: return
        mainHandler.post {
            if (geckoSession.isActive) {
                action(geckoSession)
            }
        }
    }

    private fun updateWakeLock(playing: Boolean) {
        val lock = wakeLock ?: return
        if (playing) {
            if (!lock.isHeld) {
                lock.acquire(6 * 60 * 60 * 1000L)
            }
        } else {
            releaseWakeLock()
        }
    }

    private fun releaseWakeLock() {
        val lock = wakeLock ?: return
        if (lock.isHeld) {
            lock.release()
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                getString(R.string.notification_channel_name),
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = getString(R.string.notification_channel_desc)
                setShowBadge(false)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun updateSessionMetadata() {
        val builder = MediaMetadataCompat.Builder()
            .putString(MediaMetadataCompat.METADATA_KEY_TITLE, currentTitle)
            .putString(MediaMetadataCompat.METADATA_KEY_ARTIST, currentArtist)
            .putString(MediaMetadataCompat.METADATA_KEY_ALBUM, currentAlbum)

        if (currentDurationMs > 0L) {
            builder.putLong(MediaMetadataCompat.METADATA_KEY_DURATION, currentDurationMs)
        }

        currentArtwork?.let { bitmap ->
            builder.putBitmap(MediaMetadataCompat.METADATA_KEY_ALBUM_ART, bitmap)
        }

        mediaSession.setMetadata(builder.build())
    }

    private fun updateSessionPlaybackState() {
        val state = if (isPlaying) {
            PlaybackStateCompat.STATE_PLAYING
        } else {
            PlaybackStateCompat.STATE_PAUSED
        }

        val actions = PlaybackStateCompat.ACTION_PLAY or
            PlaybackStateCompat.ACTION_PAUSE or
            PlaybackStateCompat.ACTION_PLAY_PAUSE or
            PlaybackStateCompat.ACTION_SKIP_TO_NEXT or
            PlaybackStateCompat.ACTION_SKIP_TO_PREVIOUS or
            PlaybackStateCompat.ACTION_STOP

        val playbackState = PlaybackStateCompat.Builder()
            .setActions(actions)
            .setState(state, currentPositionMs, if (isPlaying) 1.0f else 0.0f)
            .build()

        mediaSession.setPlaybackState(playbackState)
    }

    private fun promoteToForegroundOrUpdate() {
        val notification = buildNotification()
        if (!isForegroundStarted) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
            isForegroundStarted = true
        } else {
            notificationManager.notify(NOTIFICATION_ID, notification)
        }
    }

    private fun buildNotification(): Notification {
        val contentIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val prevPendingIntent = createServicePendingIntent(ACTION_PREVIOUS, 101)
        val playPausePendingIntent = createServicePendingIntent(
            if (isPlaying) ACTION_PAUSE else ACTION_PLAY,
            102
        )
        val nextPendingIntent = createServicePendingIntent(ACTION_NEXT, 103)

        val playPauseIcon = if (isPlaying) R.drawable.ic_pause else R.drawable.ic_play_arrow
        val playPauseLabel = if (isPlaying) getString(R.string.action_pause) else getString(R.string.action_play)

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_music_note)
            .setContentTitle(currentTitle)
            .setContentText(currentArtist)
            .setSubText(currentAlbum.ifBlank { null })
            .setLargeIcon(currentArtwork)
            .setContentIntent(contentIntent)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(isPlaying)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .addAction(R.drawable.ic_skip_previous, getString(R.string.action_previous), prevPendingIntent)
            .addAction(playPauseIcon, playPauseLabel, playPausePendingIntent)
            .addAction(R.drawable.ic_skip_next, getString(R.string.action_next), nextPendingIntent)
            .setStyle(
                MediaStyle()
                    .setMediaSession(mediaSession.sessionToken)
                    .setShowActionsInCompactView(0, 1, 2)
            )

        return builder.build()
    }

    private fun createServicePendingIntent(action: String, requestCode: Int): PendingIntent {
        val intent = Intent(this, MediaPlaybackService::class.java).apply {
            this.action = action
        }
        return PendingIntent.getService(
            this,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun stopForegroundAndSelf() {
        releaseWakeLock()
        isPlaying = false
        isForegroundStarted = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }
}
EOF

cat <<'EOF' > app/src/main/java/com/spot/player/MainActivity.kt
package com.spot.player

import android.Manifest
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.Log
import androidx.activity.OnBackPressedCallback
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import androidx.core.view.WindowInsetsControllerCompat
import org.mozilla.geckoview.AllowOrDeny
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoSessionSettings
import org.mozilla.geckoview.GeckoView
import org.mozilla.geckoview.MediaSession

class MainActivity : AppCompatActivity() {

    companion object {
        private const val TAG = "SpotMainActivity"
        private const val SPOTIFY_WEB_PLAYER_URL = "https://open.spotify.com"
        private const val DESKTOP_FIREFOX_UA =
            "Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0"
        private const val ADBLOCK_EXTENSION_URI = "resource://android/assets/adblock/"
    }

    private lateinit var geckoView: GeckoView
    private lateinit var geckoRuntime: GeckoRuntime
    private lateinit var geckoSession: GeckoSession

    private var canGoBack: Boolean = false
    private var supportedFeatures: Long = 0L

    private val notificationPermissionLauncher = registerForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { granted ->
        Log.d(TAG, "POST_NOTIFICATIONS granted=$granted")
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        configureSystemBars()
        requestNotificationPermissionIfNeeded()

        geckoView = findViewById(R.id.geckoview)
        geckoRuntime = (application as SpotApplication).getGeckoRuntime()

        installBuiltInAdBlocker()
        initGeckoSession()
        registerBackNavigation()
    }

    override fun onDestroy() {
        if (isFinishing) {
            MediaPlaybackService.activeGeckoMediaSession = null
            MediaPlaybackService.stopPlaybackService(this)
            geckoSession.close()
        }
        super.onDestroy()
    }

    private fun configureSystemBars() {
        val darkColor = ContextCompat.getColor(this, R.color.spot_background)
        window.statusBarColor = darkColor
        window.navigationBarColor = darkColor
        val insetsController = WindowInsetsControllerCompat(window, window.decorView)
        insetsController.isAppearanceLightStatusBars = false
        insetsController.isAppearanceLightNavigationBars = false
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val status = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS
            )
            if (status != PackageManager.PERMISSION_GRANTED) {
                notificationPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
            }
        }
    }

    private fun installBuiltInAdBlocker() {
        geckoRuntime.webExtensionController
            .installBuiltIn(ADBLOCK_EXTENSION_URI)
            .accept(
                { ext -> Log.i(TAG, "Built-in WebExtension installed: ${ext?.id}") },
                { err -> Log.e(TAG, "Failed to install built-in WebExtension", err) }
            )
    }

    private fun initGeckoSession() {
        val sessionSettings = GeckoSessionSettings.Builder()
            .usePrivateMode(false)
            .allowJavascript(true)
            .userAgentOverride(DESKTOP_FIREFOX_UA)
            .build()

        geckoSession = GeckoSession(sessionSettings)

        geckoSession.permissionDelegate = createPermissionDelegate()
        geckoSession.navigationDelegate = createNavigationDelegate()
        geckoSession.mediaSessionDelegate = createMediaSessionDelegate()

        geckoSession.open(geckoRuntime)
        geckoView.setSession(geckoSession)
        geckoSession.loadUri(SPOTIFY_WEB_PLAYER_URL)
    }

    private fun createPermissionDelegate(): GeckoSession.PermissionDelegate {
        return object : GeckoSession.PermissionDelegate {
            override fun onContentPermissionRequest(
                session: GeckoSession,
                perm: GeckoSession.PermissionDelegate.ContentPermission
            ): GeckoResult<Int> {
                return when (perm.permission) {
                    GeckoSession.PermissionDelegate.PERMISSION_MEDIA_KEY_SYSTEM_ACCESS,
                    GeckoSession.PermissionDelegate.PERMISSION_AUTOPLAY_AUDIBLE,
                    GeckoSession.PermissionDelegate.PERMISSION_AUTOPLAY_INAUDIBLE -> {
                        GeckoResult.fromValue(
                            GeckoSession.PermissionDelegate.ContentPermission.VALUE_ALLOW
                        )
                    }

                    else -> {
                        GeckoResult.fromValue(
                            GeckoSession.PermissionDelegate.ContentPermission.VALUE_DENY
                        )
                    }
                }
            }
        }
    }

    private fun createNavigationDelegate(): GeckoSession.NavigationDelegate {
        return object : GeckoSession.NavigationDelegate {
            override fun onCanGoBack(session: GeckoSession, canGoBack: Boolean) {
                this@MainActivity.canGoBack = canGoBack
            }

            override fun onLoadRequest(
                session: GeckoSession,
                request: GeckoSession.NavigationDelegate.LoadRequest
            ): GeckoResult<AllowOrDeny> {
                applySmartUserAgent(session, request.uri)
                return GeckoResult.fromValue(AllowOrDeny.ALLOW)
            }

            override fun onNewSession(
                session: GeckoSession,
                uri: String
            ): GeckoResult<GeckoSession>? {
                applySmartUserAgent(session, uri)
                session.loadUri(uri)
                return null
            }
        }
    }

    private fun applySmartUserAgent(session: GeckoSession, url: String) {
        val host = Uri.parse(url).host?.lowercase() ?: return
        val isAuthDomain = host == "accounts.google.com" ||
            host.endsWith(".google.com") ||
            host == "google.com" ||
            host == "accounts.spotify.com" ||
            host == "login.spotify.com" ||
            host == "appleid.apple.com" ||
            host == "m.facebook.com" ||
            host == "www.facebook.com"

        val isSpotifyPlayerDomain = host == "open.spotify.com" ||
            host == "play.spotify.com" ||
            host == "spotify.com" ||
            host == "www.spotify.com"

        when {
            isAuthDomain -> {
                session.settings.userAgentOverride = null
            }
            isSpotifyPlayerDomain -> {
                session.settings.userAgentOverride = DESKTOP_FIREFOX_UA
            }
        }
    }

    private fun createMediaSessionDelegate(): MediaSession.Delegate {
        return object : MediaSession.Delegate {
            override fun onActivated(session: GeckoSession, mediaSession: MediaSession) {
                MediaPlaybackService.activeGeckoMediaSession = mediaSession
                MediaPlaybackService.startForegroundPlayback(this@MainActivity, isPlaying = true)
            }

            override fun onDeactivated(session: GeckoSession, mediaSession: MediaSession) {
                if (MediaPlaybackService.activeGeckoMediaSession === mediaSession) {
                    MediaPlaybackService.activeGeckoMediaSession = null
                }
                MediaPlaybackService.updatePlaybackState(this@MainActivity, isPlaying = false)
            }

            override fun onMetadata(
                session: GeckoSession,
                mediaSession: MediaSession,
                meta: MediaSession.Metadata
            ) {
                MediaPlaybackService.activeGeckoMediaSession = mediaSession
                MediaPlaybackService.updateMetadata(
                    context = this@MainActivity,
                    title = meta.title,
                    artist = meta.artist,
                    album = meta.album
                )

                meta.artwork?.getBitmap(512)?.accept(
                    { bitmap ->
                        if (bitmap != null) {
                            MediaPlaybackService.updateMetadata(
                                context = this@MainActivity,
                                title = meta.title,
                                artist = meta.artist,
                                album = meta.album,
                                artwork = bitmap
                            )
                        }
                    },
                    { err ->
                        Log.w(TAG, "Unable to decode album artwork bitmap", err)
                    }
                )
            }

            override fun onFeatures(
                session: GeckoSession,
                mediaSession: MediaSession,
                features: Long
            ) {
                supportedFeatures = features
            }

            override fun onPlay(session: GeckoSession, mediaSession: MediaSession) {
                MediaPlaybackService.activeGeckoMediaSession = mediaSession
                MediaPlaybackService.startForegroundPlayback(this@MainActivity, isPlaying = true)
                MediaPlaybackService.updatePlaybackState(
                    context = this@MainActivity,
                    isPlaying = true,
                    features = supportedFeatures
                )
            }

            override fun onPause(session: GeckoSession, mediaSession: MediaSession) {
                MediaPlaybackService.activeGeckoMediaSession = mediaSession
                MediaPlaybackService.updatePlaybackState(
                    context = this@MainActivity,
                    isPlaying = false,
                    features = supportedFeatures
                )
            }

            override fun onStop(session: GeckoSession, mediaSession: MediaSession) {
                MediaPlaybackService.updatePlaybackState(
                    context = this@MainActivity,
                    isPlaying = false,
                    features = supportedFeatures
                )
            }

            override fun onPositionState(
                session: GeckoSession,
                mediaSession: MediaSession,
                state: MediaSession.PositionState
            ) {
                val durationMs = if (state.duration > 0.0 && !state.duration.isInfinite()) {
                    (state.duration * 1000.0).toLong()
                } else {
                    -1L
                }
                val positionMs = if (state.position >= 0.0) {
                    (state.position * 1000.0).toLong()
                } else {
                    -1L
                }
                MediaPlaybackService.updatePlaybackState(
                    context = this@MainActivity,
                    isPlaying = mediaSession.isActive,
                    features = supportedFeatures,
                    positionMs = positionMs,
                    durationMs = durationMs
                )
            }
        }
    }

    private fun registerBackNavigation() {
        onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() {
                if (canGoBack) {
                    geckoSession.goBack()
                } else {
                    moveTaskToBack(true)
                }
            }
        })
    }
}
EOF

# ------------------------------------------------------------------------------
# 7. Bootstrap Gradle Wrapper (if gradle is installed on PATH)
# ------------------------------------------------------------------------------
if command -v gradle >/dev/null 2>&1; then
    echo "==> Generating Gradle Wrapper (8.7)..."
    gradle wrapper --gradle-version 8.7 --distribution-type bin
    chmod +x gradlew
else
    echo "==> Note: 'gradle' not found on PATH; wrapper will be generated when Gradle 8.7 is available."
fi

echo "==> Spot project setup complete."
