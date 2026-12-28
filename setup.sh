#!/usr/bin/env bash
set -euo pipefail

echo "==> Creating VYRE (com.spot.player) Android GeckoView project structure..."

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

rootProject.name = "VYRE"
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
        versionCode 8
        versionName "2.0.6"

        ndk {
            abiFilters "arm64-v8a"
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.debug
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
        android:roundIcon="@mipmap/ic_launcher_round"
        android:supportsRtl="true"
        android:theme="@style/Theme.Vyre"
        android:usesCleartextTraffic="false">

        <activity
            android:name=".MainActivity"
            android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize|keyboardHidden|keyboard|uiMode"
            android:exported="true"
            android:launchMode="singleTask"
            android:theme="@style/Theme.Vyre"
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
# 4. VYRE Brand Resources (Colors, styles.xml, Strings, Vector Icons)
# ------------------------------------------------------------------------------
cat <<'EOF' > app/src/main/res/values/strings.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">VYRE</string>
    <string name="app_tagline">Music without the noise.</string>
    <string name="notification_channel_name">VYRE Playback</string>
    <string name="notification_channel_desc">Persistent media playback controls for VYRE</string>
    <string name="action_previous">Previous</string>
    <string name="action_play">Play</string>
    <string name="action_pause">Pause</string>
    <string name="action_next">Next</string>
    <string name="tab_home">Home</string>
    <string name="tab_search">Search</string>
    <string name="tab_library">Library</string>
    <string name="tab_profile">Shlok</string>
</resources>
EOF

cat <<'EOF' > app/src/main/res/values/colors.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="vyre_obsidian">#09090B</color>
    <color name="vyre_charcoal">#141417</color>
    <color name="vyre_charcoal_elevated">#1C1C21</color>
    <color name="vyre_border">#242429</color>
    <color name="vyre_copper">#C88D6B</color>
    <color name="vyre_copper_dim">#40C88D6B</color>
    <color name="vyre_alabaster">#E8E3DD</color>
    <color name="vyre_muted">#8E8A85</color>
</resources>
EOF

# Remove legacy themes.xml if re-running setup.sh on an existing workspace
rm -f app/src/main/res/values/themes.xml

cat <<'EOF' > app/src/main/res/values/styles.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.Vyre" parent="Theme.MaterialComponents.DayNight.NoActionBar">
        <item name="colorPrimary">@color/vyre_copper</item>
        <item name="colorPrimaryVariant">@color/vyre_obsidian</item>
        <item name="colorOnPrimary">@color/vyre_obsidian</item>
        <item name="colorSecondary">@color/vyre_copper</item>
        <item name="android:windowBackground">#09090B</item>
        <item name="android:colorBackground">#09090B</item>
        <item name="android:statusBarColor">#09090B</item>
        <item name="android:navigationBarColor">#09090B</item>
        <item name="android:windowLightStatusBar">false</item>
        <item name="android:windowDisablePreview">false</item>
    </style>
</resources>
EOF

cat <<'EOF' > app/src/main/res/drawable/bg_mini_player.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/vyre_charcoal" />
    <corners android:radius="14dp" />
    <stroke
        android:width="1dp"
        android:color="@color/vyre_border" />
</shape>
EOF

cat <<'EOF' > app/src/main/res/drawable/bg_copper_circle.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="oval">
    <solid android:color="@color/vyre_copper" />
</shape>
EOF

cat <<'EOF' > app/src/main/res/drawable/bg_art_placeholder.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/vyre_charcoal_elevated" />
    <corners android:radius="8dp" />
</shape>
EOF

cat <<'EOF' > app/src/main/res/drawable/bg_aura_glow.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <gradient
        android:angle="270"
        android:startColor="#33C88D6B"
        android:centerColor="#12C88D6B"
        android:endColor="#0009090B"
        android:type="linear" />
</shape>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_music_note.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#E8E3DD"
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
        android:fillColor="#E8E3DD"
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
        android:fillColor="#E8E3DD"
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
        android:fillColor="#E8E3DD"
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
        android:fillColor="#E8E3DD"
        android:pathData="M6,6h2v12H6zM9.5,12l8.5,6V6z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_tab_home.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M12,3.17L4,9.6V20c0,0.55 0.45,1 1,1h5v-6h4v6h5c0.55,0 1,-0.45 1,-1V9.6L12,3.17z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_tab_search.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M15.5,14h-0.79l-0.28,-0.27A6.471,6.471 0 0,0 16,9.5 6.5,6.5 0 1,0 9.5,16c1.61,0 3.09,-0.59 4.23,-1.57l0.27,0.28v0.79l5,4.99L20.49,19l-4.99,-5zM9.5,14C7.01,14 5,11.99 5,9.5S7.01,5 9.5,5 14,7.01 14,9.5 11.99,14 9.5,14z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_tab_library.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M4,6h16v2H4V6zM4,11h16v2H4v-2zM4,16h12v2H4v-2z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/drawable/ic_tab_profile.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M12,12c2.21,0 4,-1.79 4,-4s-1.79,-4 -4,-4 -4,1.79 -4,4 1.79,4 4,4zM12,14c-2.67,0 -8,1.34 -8,4v2h16v-2c0,-2.66 -5.33,-4 -8,-4z" />
</vector>
EOF

# Asymmetric Folded V Ribbon Icon (Brushed Champagne Copper left wing, Smoked Dark Grey right wing)
cat <<'EOF' > app/src/main/res/drawable/ic_launcher_foreground.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">

    <!-- Smoked Dark Grey Right Wing (behind fold) -->
    <path
        android:pathData="M50.5,64.5 L68.8,31.2 C70.2,28.7 73.1,27.4 76.2,27.8 L82.6,28.6 L62.0,65.8 C59.8,69.6 55.0,70.2 52.2,67.2 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:startX="79"
                android:startY="28"
                android:endX="52"
                android:endY="69"
                android:type="linear">
                <item android:color="#7B7C82" android:offset="0.0" />
                <item android:color="#3A3B40" android:offset="0.52" />
                <item android:color="#19191D" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>

    <!-- Subtle inner metallic crease shadow -->
    <path
        android:fillColor="#111114"
        android:pathData="M43.2,40.5 L63.5,40.5 L53.2,59.5 Z" />

    <!-- Brushed Champagne Copper Left Wing (foreground fold) -->
    <path
        android:pathData="M25.4,28.6 L33.4,27.8 C36.5,27.5 39.3,29.1 40.7,31.8 L56.8,63.2 C58.9,67.2 61.8,68.8 64.5,69.0 C61.2,76.8 53.5,80.4 47.4,77.6 C44.9,76.4 42.9,74.2 41.5,71.4 L25.4,28.6 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:startX="26"
                android:startY="28"
                android:endX="61"
                android:endY="78"
                android:type="linear">
                <item android:color="#E8BFA0" android:offset="0.0" />
                <item android:color="#C88D6B" android:offset="0.48" />
                <item android:color="#8C5639" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>

    <!-- Crisp champagne edge highlight -->
    <path
        android:fillColor="#33FFF3E8"
        android:pathData="M26.2,29.0 L33.2,28.3 C35.9,28.1 38.4,29.5 39.6,31.9 L51.4,54.8 L49.4,55.8 L37.7,33.0 C36.7,31.0 34.8,30.0 32.6,30.1 L26.2,29.0 Z" />
</vector>
EOF

cat <<'EOF' > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/vyre_obsidian" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF

cat <<'EOF' > app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/vyre_obsidian" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF

# ------------------------------------------------------------------------------
# 5. Main Layout: GeckoView + 2-Tier VYRE Bottom Stack + Instant #09090B Splash Overlay
# ------------------------------------------------------------------------------
cat <<'EOF' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/root_container"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/vyre_obsidian"
    android:fitsSystemWindows="true">

    <!-- Primary VYRE Interface -->
    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:background="@color/vyre_obsidian"
        android:orientation="vertical">

        <!-- Web Player Viewport with Subtle Top Ambient Glow -->
        <FrameLayout
            android:layout_width="match_parent"
            android:layout_height="0dp"
            android:layout_weight="1"
            android:background="@color/vyre_obsidian">

            <org.mozilla.geckoview.GeckoView
                android:id="@+id/geckoview"
                android:layout_width="match_parent"
                android:layout_height="match_parent"
                android:background="@color/vyre_obsidian" />

            <View
                android:id="@+id/ambient_aura_overlay"
                android:layout_width="match_parent"
                android:layout_height="96dp"
                android:layout_gravity="top"
                android:alpha="0.55"
                android:background="@drawable/bg_aura_glow"
                android:clickable="false"
                android:focusable="false" />
        </FrameLayout>

        <!-- 2-Tier VYRE Bottom Stack (Floating Mini-Player + 4-Tab Bar) -->
        <LinearLayout
            android:id="@+id/vyre_bottom_stack"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:background="@color/vyre_obsidian"
            android:orientation="vertical">

            <!-- Tier 1: Floating Mini-Player -->
            <LinearLayout
                android:id="@+id/mini_player_card"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginStart="10dp"
                android:layout_marginTop="4dp"
                android:layout_marginEnd="10dp"
                android:layout_marginBottom="4dp"
                android:background="@drawable/bg_mini_player"
                android:clipToOutline="true"
                android:orientation="vertical"
                android:visibility="gone">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="60dp"
                    android:gravity="center_vertical"
                    android:orientation="horizontal"
                    android:paddingStart="10dp"
                    android:paddingEnd="10dp">

                    <ImageView
                        android:id="@+id/mini_player_art"
                        android:layout_width="42dp"
                        android:layout_height="42dp"
                        android:background="@drawable/bg_art_placeholder"
                        android:clipToOutline="true"
                        android:contentDescription="@string/app_name"
                        android:scaleType="centerCrop"
                        android:src="@drawable/ic_music_note" />

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="12dp"
                        android:layout_marginEnd="8dp"
                        android:layout_weight="1"
                        android:orientation="vertical">

                        <TextView
                            android:id="@+id/mini_player_title"
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:ellipsize="end"
                            android:maxLines="1"
                            android:text="@string/app_name"
                            android:textColor="@color/vyre_alabaster"
                            android:textSize="14sp"
                            android:textStyle="bold" />

                        <TextView
                            android:id="@+id/mini_player_artist"
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:ellipsize="end"
                            android:maxLines="1"
                            android:text="@string/app_tagline"
                            android:textColor="@color/vyre_muted"
                            android:textSize="12sp" />
                    </LinearLayout>

                    <ImageButton
                        android:id="@+id/mini_player_prev"
                        android:layout_width="34dp"
                        android:layout_height="34dp"
                        android:background="?attr/selectableItemBackgroundBorderless"
                        android:contentDescription="@string/action_previous"
                        android:padding="5dp"
                        android:scaleType="centerInside"
                        android:src="@drawable/ic_skip_previous"
                        app:tint="@color/vyre_alabaster" />

                    <ImageButton
                        android:id="@+id/mini_player_play_pause"
                        android:layout_width="40dp"
                        android:layout_height="40dp"
                        android:layout_marginStart="4dp"
                        android:layout_marginEnd="4dp"
                        android:background="@drawable/bg_copper_circle"
                        android:contentDescription="@string/action_play"
                        android:padding="8dp"
                        android:scaleType="centerInside"
                        android:src="@drawable/ic_play_arrow"
                        app:tint="@color/vyre_obsidian" />

                    <ImageButton
                        android:id="@+id/mini_player_next"
                        android:layout_width="34dp"
                        android:layout_height="34dp"
                        android:background="?attr/selectableItemBackgroundBorderless"
                        android:contentDescription="@string/action_next"
                        android:padding="5dp"
                        android:scaleType="centerInside"
                        android:src="@drawable/ic_skip_next"
                        app:tint="@color/vyre_alabaster" />
                </LinearLayout>

                <!-- Thin Champagne Copper Playback Progress Bar -->
                <ProgressBar
                    android:id="@+id/mini_player_progress"
                    style="?android:attr/progressBarStyleHorizontal"
                    android:layout_width="match_parent"
                    android:layout_height="2dp"
                    android:max="1000"
                    android:progress="0"
                    android:progressBackgroundTint="@color/vyre_charcoal_elevated"
                    android:progressTint="@color/vyre_copper" />
            </LinearLayout>

            <!-- Hairline Divider -->
            <View
                android:layout_width="match_parent"
                android:layout_height="1dp"
                android:background="@color/vyre_border" />

            <!-- Tier 2: 4-Tab Navigation Bar (Home, Search, Library, Shlok) -->
            <LinearLayout
                android:id="@+id/vyre_tab_bar"
                android:layout_width="match_parent"
                android:layout_height="58dp"
                android:background="@color/vyre_obsidian"
                android:baselineAligned="false"
                android:gravity="center"
                android:orientation="horizontal"
                android:paddingTop="4dp"
                android:paddingBottom="4dp">

                <LinearLayout
                    android:id="@+id/tab_home"
                    android:layout_width="0dp"
                    android:layout_height="match_parent"
                    android:layout_weight="1"
                    android:background="?attr/selectableItemBackgroundBorderless"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center"
                    android:orientation="vertical">

                    <ImageView
                        android:id="@+id/icon_tab_home"
                        android:layout_width="22dp"
                        android:layout_height="22dp"
                        android:contentDescription="@string/tab_home"
                        android:src="@drawable/ic_tab_home"
                        app:tint="@color/vyre_copper" />

                    <TextView
                        android:id="@+id/label_tab_home"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="2dp"
                        android:text="@string/tab_home"
                        android:textColor="@color/vyre_copper"
                        android:textSize="11sp" />
                </LinearLayout>

                <LinearLayout
                    android:id="@+id/tab_search"
                    android:layout_width="0dp"
                    android:layout_height="match_parent"
                    android:layout_weight="1"
                    android:background="?attr/selectableItemBackgroundBorderless"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center"
                    android:orientation="vertical">

                    <ImageView
                        android:id="@+id/icon_tab_search"
                        android:layout_width="22dp"
                        android:layout_height="22dp"
                        android:contentDescription="@string/tab_search"
                        android:src="@drawable/ic_tab_search"
                        app:tint="@color/vyre_muted" />

                    <TextView
                        android:id="@+id/label_tab_search"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="2dp"
                        android:text="@string/tab_search"
                        android:textColor="@color/vyre_muted"
                        android:textSize="11sp" />
                </LinearLayout>

                <LinearLayout
                    android:id="@+id/tab_library"
                    android:layout_width="0dp"
                    android:layout_height="match_parent"
                    android:layout_weight="1"
                    android:background="?attr/selectableItemBackgroundBorderless"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center"
                    android:orientation="vertical">

                    <ImageView
                        android:id="@+id/icon_tab_library"
                        android:layout_width="22dp"
                        android:layout_height="22dp"
                        android:contentDescription="@string/tab_library"
                        android:src="@drawable/ic_tab_library"
                        app:tint="@color/vyre_muted" />

                    <TextView
                        android:id="@+id/label_tab_library"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="2dp"
                        android:text="@string/tab_library"
                        android:textColor="@color/vyre_muted"
                        android:textSize="11sp" />
                </LinearLayout>

                <LinearLayout
                    android:id="@+id/tab_profile"
                    android:layout_width="0dp"
                    android:layout_height="match_parent"
                    android:layout_weight="1"
                    android:background="?attr/selectableItemBackgroundBorderless"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center"
                    android:orientation="vertical">

                    <ImageView
                        android:id="@+id/icon_tab_profile"
                        android:layout_width="22dp"
                        android:layout_height="22dp"
                        android:contentDescription="@string/tab_profile"
                        android:src="@drawable/ic_tab_profile"
                        app:tint="@color/vyre_muted" />

                    <TextView
                        android:id="@+id/label_tab_profile"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="2dp"
                        android:text="@string/tab_profile"
                        android:textColor="@color/vyre_muted"
                        android:textSize="11sp" />
                </LinearLayout>
            </LinearLayout>
        </LinearLayout>
    </LinearLayout>

    <!-- Instant Matte Obsidian (#09090B) Splash Overlay (Dismissed onFirstContentfulPaint) -->
    <LinearLayout
        android:id="@+id/vyre_splash_overlay"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:background="@color/vyre_obsidian"
        android:clickable="true"
        android:focusable="true"
        android:gravity="center"
        android:orientation="vertical">

        <ImageView
            android:layout_width="112dp"
            android:layout_height="112dp"
            android:contentDescription="@string/app_name"
            android:src="@drawable/ic_launcher_foreground" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="10dp"
            android:letterSpacing="0.38"
            android:text="@string/app_name"
            android:textColor="@color/vyre_alabaster"
            android:textSize="26sp"
            android:textStyle="bold" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="8dp"
            android:letterSpacing="0.14"
            android:text="@string/app_tagline"
            android:textColor="@color/vyre_muted"
            android:textSize="12sp" />

        <ProgressBar
            style="?android:attr/progressBarStyleSmall"
            android:layout_width="22dp"
            android:layout_height="22dp"
            android:layout_marginTop="28dp"
            android:indeterminate="true"
            android:indeterminateTint="@color/vyre_copper" />
    </LinearLayout>

</FrameLayout>
EOF

# ------------------------------------------------------------------------------
# 6. Bundled WebExtension (Ad-Blocker + VYRE Luxury Mobile Theme & Layout Fix)
# ------------------------------------------------------------------------------
cat <<'EOF' > app/src/main/assets/adblock/manifest.json
{
  "manifest_version": 2,
  "name": "VYRE AdBlock & Luxury Mobile UI",
  "version": "2.0.6",
  "description": "Blocks Spotify ad endpoints and transforms the web player with the VYRE Obsidian & Champagne Copper mobile interface.",
  "browser_specific_settings": {
    "gecko": {
      "id": "adblock@spot.player"
    }
  },
  "permissions": [
    "webRequest",
    "webRequestBlocking",
    "nativeMessaging",
    "nativeMessagingFromContent",
    "geckoViewAddons",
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
      "run_at": "document_start"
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
  "*://audio-akp-spotify-com.akamaized.net/ad/*",
  "*://audio-ec.spotify.com/ad/*",
  "*://adeventtracker.spotify.com/*",
  "*://ads-fa.spotify.com/*",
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

(function initVyreMobileExperience() {
  const STYLE_ID = "vyre-luxury-mobile-style";

  function ensureViewportMeta() {
    const parent = document.head || document.documentElement;
    if (!parent) return;
    let viewport = document.querySelector('meta[name="viewport"]');
    if (!viewport) {
      viewport = document.createElement("meta");
      viewport.name = "viewport";
      parent.appendChild(viewport);
    }
    viewport.content =
      "width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover";
  }

  function injectVyreStyles() {
    if (document.getElementById(STYLE_ID)) return;
    const target = document.head || document.documentElement;
    if (!target) return;

    const style = document.createElement("style");
    style.id = STYLE_ID;
    style.textContent = `
      :root,
      .encore-dark-theme,
      .encore-dark-theme .encore-base-set,
      .encore-dark-theme .encore-bright-accent-set {
        --background-base: #09090B !important;
        --background-highlight: #141417 !important;
        --background-press: #1C1C21 !important;
        --background-elevated-base: #141417 !important;
        --background-elevated-highlight: #1C1C21 !important;
        --background-elevated-press: #242429 !important;
        --background-tinted-base: rgba(200, 141, 107, 0.08) !important;
        --background-tinted-highlight: rgba(200, 141, 107, 0.14) !important;
        --background-tinted-press: rgba(200, 141, 107, 0.22) !important;
        --text-base: #E8E3DD !important;
        --text-subdued: #9E9993 !important;
        --text-bright-accent: #C88D6B !important;
        --essential-base: #E8E3DD !important;
        --essential-subdued: #6E6A65 !important;
        --essential-bright-accent: #C88D6B !important;
        --decorative-base: #E8E3DD !important;
        --decorative-subdued: #242429 !important;
      }

      html, body, #main, .Root {
        width: 100vw !important;
        max-width: 100vw !important;
        min-width: 0 !important;
        height: 100% !important;
        max-height: 100% !important;
        min-height: 0 !important;
        overflow: hidden !important;
        background-color: #09090B !important;
        color: #E8E3DD !important;
        -webkit-text-size-adjust: 100% !important;
        -webkit-tap-highlight-color: rgba(200, 141, 107, 0.18) !important;
      }

      /* Hide thick desktop OverlayScrollbars & native scrollbars */
      .os-scrollbar,
      .os-scrollbar-track,
      .os-scrollbar-handle {
        display: none !important;
        width: 0 !important;
        opacity: 0 !important;
      }

      * {
        scrollbar-width: none !important;
      }

      *::-webkit-scrollbar {
        display: none !important;
        width: 0 !important;
        height: 0 !important;
      }

      /* --------------------------------------------------------------------
         1. EDGE-TO-EDGE SINGLE-COLUMN CSS GRID (100vw, zero right column)
         -------------------------------------------------------------------- */
      .Root__top-container {
        display: grid !important;
        grid-template-areas:
          "global-nav"
          "main-view" !important;
        grid-template-columns: 100vw !important;
        grid-template-rows: auto minmax(0, 1fr) !important;
        width: 100vw !important;
        max-width: 100vw !important;
        min-width: 0 !important;
        height: 100% !important;
        max-height: 100% !important;
        min-height: 0 !important;
        overflow: hidden !important;
        padding: 0 !important;
        gap: 0 !important;
        background-color: #09090B !important;
      }

      .Root__main-view {
        grid-area: main-view !important;
        grid-column: 1 / -1 !important;
        width: 100vw !important;
        max-width: 100vw !important;
        min-width: 0 !important;
        min-height: 0 !important;
        height: 100% !important;
        overflow-y: auto !important;
        background-color: #09090B !important;
        margin: 0 !important;
        border-radius: 0 !important;
      }

      .main-view-container,
      .main-view-container__scroll-node,
      .main-view-container__scroll-node-child,
      .os-viewport,
      .os-content,
      main,
      section {
        width: 100% !important;
        max-width: 100vw !important;
        min-width: 0 !important;
        box-sizing: border-box !important;
        border-radius: 0 !important;
      }

      /* 120Hz GPU hardware compositing for smooth scrolling (zero backdrop-filter blur) */
      .main-view-container__scroll-node {
        transform: translateZ(0) !important;
        -webkit-overflow-scrolling: touch !important;
        will-change: scroll-position !important;
      }

      /* Kill Spotify's right panel container (#Desktop_PanelContainer_Id), sidebars, and desktop clutter */
      #Desktop_PanelContainer_Id,
      [data-testid="Desktop_PanelContainer_Id"],
      [id*="PanelContainer"],
      .Root__right-sidebar,
      [data-testid="right-sidebar"],
      [class*="right-sidebar"],
      .Root__top-container > aside,
      aside[aria-label="Now playing view"],
      aside[aria-label="Friend Activity"],
      #Desktop_LeftSidebar_Id,
      .Root__nav-bar,
      [data-testid="left-sidebar"],
      .LayoutResizer__resize-bar,
      [data-testid="friend-activity-button"],
      [data-testid="upgrade-button"],
      [data-testid="install-app-banner"],
      [data-testid="billboard-ad"],
      [data-testid="ad-slot-container"],
      a[href*="/download"] {
        display: none !important;
        width: 0 !important;
        max-width: 0 !important;
        min-width: 0 !important;
        flex: 0 0 0px !important;
      }

      /* Keep global nav crisp with solid Obsidian & hide Spotify logo */
      #global-nav-bar,
      [data-testid="global-nav-bar"] {
        grid-area: global-nav !important;
        grid-column: 1 / -1 !important;
        width: 100vw !important;
        max-width: 100vw !important;
        background-color: rgba(9, 9, 11, 0.96) !important;
        padding: 6px 12px !important;
        min-height: 48px !important;
        height: auto !important;
        display: flex !important;
        align-items: center !important;
        gap: 8px !important;
        box-sizing: border-box !important;
      }

      #global-nav-bar a[href="/"] svg {
        display: none !important;
      }

      [data-testid="global-nav-bar"] > div:first-child a {
        opacity: 0 !important;
        position: fixed !important;
        pointer-events: none !important;
        width: 1px !important;
        height: 1px !important;
        overflow: hidden !important;
      }

      #vyre-brand-pill {
        display: inline-flex !important;
        align-items: center !important;
        justify-content: center !important;
        padding: 5px 12px !important;
        border-radius: 999px !important;
        background-color: #141417 !important;
        border: 1px solid rgba(200, 141, 107, 0.48) !important;
        color: #C88D6B !important;
        font-size: 12px !important;
        font-weight: 700 !important;
        letter-spacing: 0.24em !important;
        text-indent: 0.24em !important;
        flex-shrink: 0 !important;
        user-select: none !important;
      }

      /* Keep Home button mounted invisibly so SPA .click() routing works with zero reloads */
      #global-nav-bar [data-testid="home-button"],
      [data-testid="browse-button"],
      [data-testid="whats-new-feed-button"] {
        opacity: 0 !important;
        position: fixed !important;
        pointer-events: none !important;
        width: 1px !important;
        height: 1px !important;
        overflow: hidden !important;
      }

      /* --------------------------------------------------------------------
         2. HIDE DESKTOP PLAYER BAR OFF-SCREEN (Native VYRE Mini-Player is active)
         -------------------------------------------------------------------- */
      #main .Root__now-playing-bar,
      .Root__now-playing-bar,
      [data-testid="now-playing-bar"] {
        position: fixed !important;
        bottom: -9999px !important;
        left: 0 !important;
        width: 1px !important;
        height: 1px !important;
        opacity: 0 !important;
        pointer-events: none !important;
        overflow: hidden !important;
      }

      [data-testid="control-button-playpause"] {
        background-color: #C88D6B !important;
        color: #09090B !important;
      }

      [data-testid="control-button-playpause"] svg {
        fill: #09090B !important;
      }

      [data-testid="progress-bar"] [data-testid="progress-bar-background"] > div > div {
        background-color: #C88D6B !important;
      }

      /* --------------------------------------------------------------------
         3. VYRE COLOR SYSTEM (Obsidian, Charcoal Cards, Champagne Copper)
         -------------------------------------------------------------------- */
      h1, h2, h3, h4,
      [data-testid="entityTitle"] h1,
      [data-testid="tracklist-row"] a,
      [data-testid="internal-track-link"] div {
        color: #E8E3DD !important;
      }

      [data-testid="grid-container"] > div,
      [data-testid="herocard-click-handler"],
      .Card,
      [data-testid="shortcuts-section"] > div > div {
        background-color: #141417 !important;
        border: 1px solid #1E1E23 !important;
        border-radius: 12px !important;
        transition: transform 0.2s cubic-bezier(0.22, 1, 0.36, 1) !important;
      }

      [data-testid="play-button"] span,
      [data-testid="play-button"] > span > span,
      button[data-testid="play-button"] {
        background-color: #C88D6B !important;
        color: #09090B !important;
        transition: transform 0.18s cubic-bezier(0.22, 1, 0.36, 1) !important;
      }

      [data-testid="play-button"] svg {
        fill: #09090B !important;
        color: #09090B !important;
      }

      button[role="checkbox"][aria-checked="true"] span,
      button[aria-pressed="true"] span,
      [data-testid="chip"][aria-checked="true"] {
        background-color: #C88D6B !important;
        color: #09090B !important;
      }

      [data-testid="add-button"][aria-checked="true"] svg,
      button[aria-label*="Remove from Your Library"] svg,
      [data-testid="tracklist-row"] [aria-current="true"],
      .encore-text-body-medium-bold[style*="1ed760"],
      .encore-text-body-medium-bold[style*="1db954"] {
        color: #C88D6B !important;
        fill: #C88D6B !important;
      }

      /* --------------------------------------------------------------------
         4. HERO GRADIENT FADE & ALWAYS-VISIBLE TRACK ACTIONS
         -------------------------------------------------------------------- */
      [data-testid="artist-page"] > section > div:first-child,
      [data-testid="playlist-page"] > section > div:first-child,
      [data-testid="album-page"] > section > div:first-child {
        position: relative !important;
        overflow: hidden !important;
      }

      [data-testid="artist-page"] > section > div:first-child::after,
      [data-testid="playlist-page"] > section > div:first-child::after,
      [data-testid="album-page"] > section > div:first-child::after {
        content: "" !important;
        position: absolute !important;
        inset: 0 !important;
        background: linear-gradient(
          180deg,
          rgba(9, 9, 11, 0.14) 0%,
          rgba(9, 9, 11, 0.58) 55%,
          #09090B 100%
        ) !important;
        pointer-events: none !important;
        z-index: 0 !important;
      }

      [data-testid="entityTitle"],
      [data-testid="artist-page"] h1,
      [data-testid="playlist-page"] h1,
      [data-testid="album-page"] h1 {
        position: relative !important;
        z-index: 2 !important;
        text-shadow: 0 2px 14px rgba(0, 0, 0, 0.72) !important;
        font-size: clamp(1.75rem, 8vw, 2.75rem) !important;
        line-height: 1.12 !important;
      }

      [data-testid="tracklist-row"] {
        content-visibility: auto !important;
        contain-intrinsic-size: 64px !important;
        padding-left: 10px !important;
        padding-right: 8px !important;
        gap: 8px !important;
      }

      [data-testid="tracklist-row"] [data-testid="add-button"],
      [data-testid="tracklist-row"] [data-testid="more-button"],
      [data-testid="tracklist-row"] button[aria-label*="More options"],
      [data-testid="tracklist-row"] button[aria-label*="Save to Your Library"],
      [data-testid="tracklist-row"] button[aria-label*="Add to Liked"] {
        opacity: 1 !important;
        visibility: visible !important;
        pointer-events: auto !important;
        min-width: 36px !important;
        min-height: 36px !important;
        display: inline-flex !important;
        align-items: center !important;
        justify-content: center !important;
      }

      /* --------------------------------------------------------------------
         5. HIGH-CONTRAST DARK CHARCOAL TOASTS & MENUS (Zero GPU blur lag)
         -------------------------------------------------------------------- */
      [role="status"],
      [role="alert"],
      [data-testid="snackbar"],
      #context-menu,
      [data-testid="context-menu"],
      [role="menu"],
      [role="dialog"] {
        background: rgba(20, 20, 23, 0.96) !important;
        color: #E8E3DD !important;
        border: 1px solid rgba(200, 141, 107, 0.28) !important;
        border-radius: 14px !important;
        box-shadow: 0 10px 28px rgba(0, 0, 0, 0.72) !important;
      }

      [role="status"] *,
      [role="alert"] *,
      [data-testid="snackbar"] *,
      #context-menu *,
      [role="menu"] * {
        color: #E8E3DD !important;
      }
    `;

    target.appendChild(style);
  }

  injectVyreStyles();
  ensureViewportMeta();

  function injectVyreBrandPill(attempt) {
    if (document.getElementById("vyre-brand-pill")) return;
    const navBar =
      document.getElementById("global-nav-bar") ||
      document.querySelector('[data-testid="global-nav-bar"]');
    if (navBar) {
      const pill = document.createElement("span");
      pill.id = "vyre-brand-pill";
      pill.textContent = "VYRE";
      pill.addEventListener("click", function () {
        navigateSpa("/");
      });
      navBar.insertBefore(pill, navBar.firstChild);
      return;
    }
    if (attempt < 15) {
      setTimeout(function () {
        injectVyreBrandPill(attempt + 1);
      }, 400);
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", function () {
      injectVyreStyles();
      ensureViewportMeta();
      injectVyreBrandPill(0);
    }, { once: true });
  } else {
    injectVyreBrandPill(0);
  }

  // Guaranteed React Router SPA navigation for all 4 tabs (zero page reloads)
  function navigateSpa(route) {
    if (!route) return;
    let target = null;
    if (route === "/") {
      target =
        document.querySelector('[data-testid="home-button"]') ||
        document.querySelector('a[href="/"]');
    } else if (route === "/search") {
      target =
        document.querySelector('[data-testid="search-input"]') ||
        document.querySelector('a[href="/search"]');
    } else {
      target = document.querySelector(`a[href="${route}"]`);
    }

    if (target && typeof target.click === "function") {
      target.click();
      if (route === "/search" && typeof target.focus === "function") {
        target.focus();
      }
      return;
    }

    try {
      const container = document.getElementById("main") || document.body;
      if (container) {
        const tempLink = document.createElement("a");
        tempLink.setAttribute("href", route);
        tempLink.style.display = "none";
        container.appendChild(tempLink);
        tempLink.dispatchEvent(
          new MouseEvent("click", {
            view: window,
            bubbles: true,
            cancelable: true,
            button: 0
          })
        );
        tempLink.remove();
      }
    } catch (_) {
      // Fallback handled below
    }

    setTimeout(function () {
      if (window.location.pathname !== route) {
        try {
          window.history.pushState({}, "", route);
          window.dispatchEvent(new PopStateEvent("popstate"));
        } catch (_) {
          window.location.assign("https://open.spotify.com" + route);
        }
      }
    }, 120);
  }

  // Auto-retrying Native Messaging port so vyre_nav is guaranteed connected
  let connectAttempts = 0;
  function connectNavPort() {
    try {
      const port = browser.runtime.connectNative("vyre_nav");
      port.onMessage.addListener(function (msg) {
        if (msg && typeof msg.route === "string") {
          navigateSpa(msg.route);
        }
      });
      port.onDisconnect.addListener(function () {
        if (connectAttempts < 15) {
          connectAttempts++;
          setTimeout(connectNavPort, 1000);
        }
      });
    } catch (_) {
      if (connectAttempts < 15) {
        connectAttempts++;
        setTimeout(connectNavPort, 1000);
      }
    }
  }

  connectNavPort();
})();
EOF
# ------------------------------------------------------------------------------
# 7. Kotlin Source Files (Early GeckoRuntime Warmup + Instant Splash Dismissal)
# ------------------------------------------------------------------------------
cat <<'EOF' > app/src/main/java/com/spot/player/SpotApplication.kt
package com.spot.player

import android.app.Application
import android.content.Context
import android.util.Log
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoRuntimeSettings
import org.mozilla.geckoview.WebExtension
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class SpotApplication : Application() {

    companion object {
        private const val TAG = "VyreApplication"
        private const val ADBLOCK_EXTENSION_URI = "resource://android/assets/adblock/"
        private const val CRASH_PREFS_NAME = "vyre_crash_reporter"
        private const val KEY_LAST_CRASH = "last_crash_stacktrace"
        private const val CRASH_FILE_NAME = "last_crash.txt"

        fun consumeLastCrashTrace(context: Context): String? {
            val crashFile = File(context.filesDir, CRASH_FILE_NAME)
            val fileTrace = try {
                if (crashFile.exists()) {
                    crashFile.readText().also { crashFile.delete() }
                } else {
                    null
                }
            } catch (e: Exception) {
                Log.w(TAG, "Unable to read crash file", e)
                null
            }

            val prefs = context.getSharedPreferences(CRASH_PREFS_NAME, Context.MODE_PRIVATE)
            val prefTrace = prefs.getString(KEY_LAST_CRASH, null)
            if (!prefTrace.isNullOrBlank()) {
                prefs.edit().remove(KEY_LAST_CRASH).apply()
            }

            return when {
                !fileTrace.isNullOrBlank() -> fileTrace
                !prefTrace.isNullOrBlank() -> prefTrace
                else -> null
            }
        }
    }

    @Volatile
    private var runtime: GeckoRuntime? = null

    @Volatile
    private var adBlockInstalling: Boolean = false

    @Volatile
    var builtInExtension: WebExtension? = null

    @Volatile
    private var pendingExtensionCallback: ((WebExtension) -> Unit)? = null

    override fun onCreate() {
        super.onCreate()
        installCrashReporter()
    }

    private fun installCrashReporter() {
        val previousHandler = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, throwable ->
            try {
                val timestamp = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(Date())
                val header = "Time: $timestamp\nThread: ${thread.name}\n\n"
                val stackTrace = header + Log.getStackTraceString(throwable)
                File(filesDir, CRASH_FILE_NAME).writeText(stackTrace)
                getSharedPreferences(CRASH_PREFS_NAME, Context.MODE_PRIVATE)
                    .edit()
                    .putString(KEY_LAST_CRASH, stackTrace)
                    .commit()
            } catch (e: Exception) {
                Log.e(TAG, "Failed to persist crash report", e)
            } finally {
                previousHandler?.uncaughtException(thread, throwable)
            }
        }
    }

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

    fun ensureBuiltInAdBlockerInstalled(
        geckoRuntime: GeckoRuntime = getGeckoRuntime(),
        onReady: ((WebExtension) -> Unit)? = null
    ) {
        builtInExtension?.let { existing ->
            onReady?.invoke(existing)
            return
        }
        if (onReady != null) {
            pendingExtensionCallback = onReady
        }
        if (adBlockInstalling) return
        adBlockInstalling = true
        geckoRuntime.webExtensionController
            .installBuiltIn(ADBLOCK_EXTENSION_URI)
            .accept(
                { ext ->
                    adBlockInstalling = false
                    if (ext != null) {
                        builtInExtension = ext
                        pendingExtensionCallback?.invoke(ext)
                        pendingExtensionCallback = null
                    }
                    Log.i(TAG, "Built-in WebExtension installed: ${ext?.id}")
                },
                { err ->
                    adBlockInstalling = false
                    Log.e(TAG, "Failed to install built-in WebExtension", err)
                }
            )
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
import android.util.Log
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
        const val CHANNEL_ID = "vyre_media_playback"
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

        private fun safeStartForegroundService(context: Context, intent: Intent) {
            try {
                ContextCompat.startForegroundService(context, intent)
            } catch (e: Exception) {
                Log.w("VyreMediaService", "Foreground service start blocked by OS", e)
            }
        }

        private fun safeStartService(context: Context, intent: Intent) {
            try {
                context.startService(intent)
            } catch (e: Exception) {
                Log.w("VyreMediaService", "Background service update skipped by OS", e)
            }
        }

        fun startForegroundPlayback(context: Context, isPlaying: Boolean) {
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_START
                putExtra(EXTRA_PLAYING, isPlaying)
            }
            safeStartForegroundService(context, intent)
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
            safeStartService(context, intent)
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
            safeStartService(context, intent)
        }

        fun stopPlaybackService(context: Context) {
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_STOP
            }
            try {
                context.startService(intent)
            } catch (e: Exception) {
                Log.w("VyreMediaService", "Unable to deliver stop intent to service", e)
            }
        }
    }

    private lateinit var mediaSession: MediaSessionCompat
    private lateinit var notificationManager: NotificationManager
    private var wakeLock: PowerManager.WakeLock? = null

    private var isPlaying: Boolean = false
    private var currentTitle: String = "VYRE"
    private var currentArtist: String = "Music without the noise."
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
            "VYRE::MediaPlaybackWakeLock"
        ).apply {
            setReferenceCounted(false)
        }

        mediaSession = MediaSessionCompat(this, "VyreMediaSession").apply {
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
        if (!isForegroundStarted) {
            promoteToForegroundOrUpdate()
        }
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
                dispatchToGecko { it.play() }
            }

            ACTION_PAUSE -> {
                dispatchToGecko { it.pause() }
            }

            ACTION_NEXT -> {
                dispatchToGecko { it.nextTrack() }
            }

            ACTION_PREVIOUS -> {
                dispatchToGecko { it.previousTrack() }
            }

            ACTION_STOP -> {
                stopForegroundAndSelf()
                return START_NOT_STICKY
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
            .setColor(ContextCompat.getColor(this, R.color.vyre_copper))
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
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.Typeface
import android.content.res.ColorStateList
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.hardware.display.DisplayManager
import android.view.Display
import android.view.View
import android.widget.ImageButton
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import androidx.activity.OnBackPressedCallback
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import org.mozilla.geckoview.AllowOrDeny
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoSessionSettings
import org.json.JSONObject
import org.mozilla.geckoview.GeckoView
import org.mozilla.geckoview.MediaSession
import org.mozilla.geckoview.WebExtension

class MainActivity : AppCompatActivity() {

    companion object {
        private const val TAG = "VyreMainActivity"
        private const val URL_HOME = "https://open.spotify.com/"
        private const val URL_SEARCH = "https://open.spotify.com/search"
        private const val URL_LIBRARY = "https://open.spotify.com/collection/tracks"
        private const val URL_PROFILE = "https://open.spotify.com/preferences"
        private const val DESKTOP_FIREFOX_UA =
            "Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0"
        private const val SPLASH_FALLBACK_TIMEOUT_MS = 10_000L
        private const val NATIVE_NAV_APP = "vyre_nav"
    }

    private enum class VyreTab { HOME, SEARCH, LIBRARY, PROFILE }

    private lateinit var geckoView: GeckoView
    private lateinit var geckoRuntime: GeckoRuntime
    private lateinit var geckoSession: GeckoSession

    private lateinit var splashOverlay: View
    private lateinit var ambientAuraOverlay: View
    private lateinit var bottomStack: LinearLayout
    private lateinit var miniPlayerCard: LinearLayout
    private lateinit var miniPlayerArt: ImageView
    private lateinit var miniPlayerTitle: TextView
    private lateinit var miniPlayerArtist: TextView
    private lateinit var miniPlayerPrev: ImageButton
    private lateinit var miniPlayerPlayPause: ImageButton
    private lateinit var miniPlayerNext: ImageButton
    private lateinit var miniPlayerProgress: ProgressBar

    private lateinit var iconHome: ImageView
    private lateinit var labelHome: TextView
    private lateinit var iconSearch: ImageView
    private lateinit var labelSearch: TextView
    private lateinit var iconLibrary: ImageView
    private lateinit var labelLibrary: TextView
    private lateinit var iconProfile: ImageView
    private lateinit var labelProfile: TextView

    private val mainHandler = Handler(Looper.getMainLooper())
    private var splashDismissed: Boolean = false
    private var canGoBack: Boolean = false
    private var supportedFeatures: Long = 0L
    private var isPlayingNow: Boolean = false
    private var isAuthPageVisible: Boolean = false
    private var isKeyboardVisible: Boolean = false
    private var currentUrl: String = URL_HOME
    private var navPort: WebExtension.Port? = null

    private val splashFallbackRunnable = Runnable {
        dismissSplashOverlay()
    }

    private val notificationPermissionLauncher = registerForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { granted ->
        Log.d(TAG, "POST_NOTIFICATIONS granted=$granted")
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        configureSystemBars()
        enableHighRefreshRate()
        bindVyreViews()
        setupKeyboardVisibilityListener()
        showLastCrashDialogIfNeeded()
        requestNotificationPermissionIfNeeded()

        geckoView = findViewById(R.id.geckoview)
        val app = application as SpotApplication
        geckoRuntime = app.getGeckoRuntime()

        initGeckoSession()
        var initialUrlLoaded = false
        fun loadHomeOnce() {
            if (!initialUrlLoaded) {
                initialUrlLoaded = true
                geckoSession.loadUri(URL_HOME)
            }
        }
        app.ensureBuiltInAdBlockerInstalled(geckoRuntime) { ext ->
            attachNavMessageDelegate(ext)
            loadHomeOnce()
        }
        mainHandler.postDelayed({ loadHomeOnce() }, 1500L)
        registerBackNavigation()

        // Safety fallback so the splash never blocks if the device launches offline
        mainHandler.postDelayed(splashFallbackRunnable, SPLASH_FALLBACK_TIMEOUT_MS)
    }

    override fun onDestroy() {
        mainHandler.removeCallbacks(splashFallbackRunnable)
        if (isFinishing) {
            MediaPlaybackService.activeGeckoMediaSession = null
            MediaPlaybackService.stopPlaybackService(this)
            geckoSession.close()
        }
        super.onDestroy()
    }

    private fun configureSystemBars() {
        val obsidian = ContextCompat.getColor(this, R.color.vyre_obsidian)
        window.statusBarColor = obsidian
        window.navigationBarColor = obsidian
        val insetsController = WindowInsetsControllerCompat(window, window.decorView)
        insetsController.isAppearanceLightStatusBars = false
        insetsController.isAppearanceLightNavigationBars = false
    }

    private fun enableHighRefreshRate() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                val displayManager = getSystemService(Context.DISPLAY_SERVICE) as? DisplayManager
                val currentDisplay = displayManager?.getDisplay(Display.DEFAULT_DISPLAY) ?: return
                val highestMode = currentDisplay.supportedModes
                    .maxByOrNull { it.refreshRate } ?: return
                val params = window.attributes
                if (params.preferredDisplayModeId != highestMode.modeId) {
                    params.preferredDisplayModeId = highestMode.modeId
                    window.attributes = params
                }
            } catch (e: Exception) {
                Log.w(TAG, "Unable to set high refresh rate display mode", e)
            }
        }
    }

    private fun setupKeyboardVisibilityListener() {
        val rootView = findViewById<View>(R.id.root_container)
        ViewCompat.setOnApplyWindowInsetsListener(rootView) { view: View, insets: WindowInsetsCompat ->
            val imeVisible = insets.isVisible(WindowInsetsCompat.Type.ime())
            if (imeVisible != isKeyboardVisible) {
                isKeyboardVisible = imeVisible
                updateBottomStackVisibility()
            }
            ViewCompat.onApplyWindowInsets(view, insets)
        }
    }

    private fun updateBottomStackVisibility() {
        bottomStack.visibility = if (isAuthPageVisible || isKeyboardVisible) {
            View.GONE
        } else {
            View.VISIBLE
        }
    }

    private fun bindVyreViews() {
        splashOverlay = findViewById(R.id.vyre_splash_overlay)
        ambientAuraOverlay = findViewById(R.id.ambient_aura_overlay)
        bottomStack = findViewById(R.id.vyre_bottom_stack)
        miniPlayerCard = findViewById(R.id.mini_player_card)
        miniPlayerArt = findViewById(R.id.mini_player_art)
        miniPlayerTitle = findViewById(R.id.mini_player_title)
        miniPlayerArtist = findViewById(R.id.mini_player_artist)
        miniPlayerPrev = findViewById(R.id.mini_player_prev)
        miniPlayerPlayPause = findViewById(R.id.mini_player_play_pause)
        miniPlayerNext = findViewById(R.id.mini_player_next)
        miniPlayerProgress = findViewById(R.id.mini_player_progress)

        iconHome = findViewById(R.id.icon_tab_home)
        labelHome = findViewById(R.id.label_tab_home)
        iconSearch = findViewById(R.id.icon_tab_search)
        labelSearch = findViewById(R.id.label_tab_search)
        iconLibrary = findViewById(R.id.icon_tab_library)
        labelLibrary = findViewById(R.id.label_tab_library)
        iconProfile = findViewById(R.id.icon_tab_profile)
        labelProfile = findViewById(R.id.label_tab_profile)

        findViewById<View>(R.id.tab_home).setOnClickListener {
            selectTab(VyreTab.HOME)
            navigateToSpotifyRoute("/", URL_HOME)
        }

        findViewById<View>(R.id.tab_search).setOnClickListener {
            selectTab(VyreTab.SEARCH)
            navigateToSpotifyRoute("/search", URL_SEARCH)
        }

        findViewById<View>(R.id.tab_library).setOnClickListener {
            selectTab(VyreTab.LIBRARY)
            navigateToSpotifyRoute("/collection/tracks", URL_LIBRARY)
        }

        findViewById<View>(R.id.tab_profile).setOnClickListener {
            selectTab(VyreTab.PROFILE)
            navigateToSpotifyRoute("/preferences", URL_PROFILE)
        }

        miniPlayerPrev.setOnClickListener {
            MediaPlaybackService.activeGeckoMediaSession?.previousTrack()
        }

        miniPlayerPlayPause.setOnClickListener {
            val activeSession = MediaPlaybackService.activeGeckoMediaSession ?: return@setOnClickListener
            if (isPlayingNow) {
                activeSession.pause()
            } else {
                activeSession.play()
            }
        }

        miniPlayerNext.setOnClickListener {
            MediaPlaybackService.activeGeckoMediaSession?.nextTrack()
        }
    }

    private fun dismissSplashOverlay() {
        if (splashDismissed) return
        splashDismissed = true
        mainHandler.removeCallbacks(splashFallbackRunnable)
        splashOverlay.animate()
            .alpha(0f)
            .setDuration(220L)
            .withEndAction {
                splashOverlay.visibility = View.GONE
            }
            .start()
    }

    private fun selectTab(tab: VyreTab) {
        val activeColor = ContextCompat.getColor(this, R.color.vyre_copper)
        val inactiveColor = ContextCompat.getColor(this, R.color.vyre_muted)

        val tabs = listOf(
            Triple(VyreTab.HOME, iconHome, labelHome),
            Triple(VyreTab.SEARCH, iconSearch, labelSearch),
            Triple(VyreTab.LIBRARY, iconLibrary, labelLibrary),
            Triple(VyreTab.PROFILE, iconProfile, labelProfile)
        )

        for ((itemTab, icon, label) in tabs) {
            val color = if (itemTab == tab) activeColor else inactiveColor
            icon.imageTintList = ColorStateList.valueOf(color)
            label.setTextColor(color)
        }
    }

    private fun updateMiniPlayerPlayState(playing: Boolean) {
        isPlayingNow = playing
        miniPlayerPlayPause.setImageResource(
            if (playing) R.drawable.ic_pause else R.drawable.ic_play_arrow
        )
        miniPlayerPlayPause.contentDescription = getString(
            if (playing) R.string.action_pause else R.string.action_play
        )
    }

    private fun updateAmbientAuraFromBitmap(bitmap: Bitmap) {
        try {
            val readableBitmap = if (bitmap.config == Bitmap.Config.HARDWARE) {
                bitmap.copy(Bitmap.Config.ARGB_8888, false) ?: return
            } else {
                bitmap
            }
            val scaled = Bitmap.createScaledBitmap(readableBitmap, 4, 4, true)
            var rSum = 0L
            var gSum = 0L
            var bSum = 0L
            val count = 16L
            for (x in 0 until 4) {
                for (y in 0 until 4) {
                    val px = scaled.getPixel(x, y)
                    rSum += Color.red(px)
                    gSum += Color.green(px)
                    bSum += Color.blue(px)
                }
            }
            val r = ((rSum / count) * 0.60 + 200 * 0.40).toInt().coerceIn(0, 255)
            val g = ((gSum / count) * 0.60 + 141 * 0.40).toInt().coerceIn(0, 255)
            val b = ((bSum / count) * 0.60 + 107 * 0.40).toInt().coerceIn(0, 255)

            val topColor = Color.argb(64, r, g, b)
            val midColor = Color.argb(20, r, g, b)
            val transparentObsidian = Color.argb(0, 9, 9, 11)

            val gradient = GradientDrawable(
                GradientDrawable.Orientation.TOP_BOTTOM,
                intArrayOf(topColor, midColor, transparentObsidian)
            )
            ambientAuraOverlay.background = gradient
        } catch (e: Exception) {
            Log.w(TAG, "Skipping ambient aura sampling for artwork bitmap", e)
        }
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

    private fun attachNavMessageDelegate(extension: WebExtension) {
        val messageDelegate = object : WebExtension.MessageDelegate {
            override fun onConnect(port: WebExtension.Port) {
                navPort = port
                port.setDelegate(object : WebExtension.PortDelegate {
                    override fun onDisconnect(disconnectedPort: WebExtension.Port) {
                        if (navPort === disconnectedPort) {
                            navPort = null
                        }
                    }
                })
            }
        }
        geckoSession.webExtensionController.setMessageDelegate(
            extension,
            messageDelegate,
            NATIVE_NAV_APP
        )
    }

    private fun navigateToSpotifyRoute(route: String, fallbackUrl: String) {
        val onSpotifyPlayer = currentUrl.startsWith("https://open.spotify.com")
        val port = navPort
        if (onSpotifyPlayer && port != null) {
            try {
                port.postMessage(JSONObject().put("route", route))
                return
            } catch (e: Exception) {
                Log.w(TAG, "WebExtension nav port failed, falling back to loadUri", e)
            }
        }
        geckoSession.loadUri(fallbackUrl)
    }

    private fun initGeckoSession() {
        val sessionSettings = GeckoSessionSettings.Builder()
            .usePrivateMode(false)
            .allowJavascript(true)
            .userAgentOverride(DESKTOP_FIREFOX_UA)
            .build()

        geckoSession = GeckoSession(sessionSettings)

        geckoSession.contentDelegate = createContentDelegate()
        geckoSession.permissionDelegate = createPermissionDelegate()
        geckoSession.navigationDelegate = createNavigationDelegate()
        geckoSession.mediaSessionDelegate = createMediaSessionDelegate()

        geckoSession.open(geckoRuntime)
        geckoView.setSession(geckoSession)
    }

    private fun createContentDelegate(): GeckoSession.ContentDelegate {
        return object : GeckoSession.ContentDelegate {
            override fun onFirstContentfulPaint(session: GeckoSession) {
                dismissSplashOverlay()
            }
        }
    }

    private fun showLastCrashDialogIfNeeded() {
        val crashTrace = SpotApplication.consumeLastCrashTrace(this) ?: return
        val obsidian = ContextCompat.getColor(this, R.color.vyre_charcoal)
        val alabaster = ContextCompat.getColor(this, R.color.vyre_alabaster)
        val copper = ContextCompat.getColor(this, R.color.vyre_copper)

        val traceView = TextView(this).apply {
            text = crashTrace
            setTextColor(alabaster)
            textSize = 11f
            typeface = Typeface.MONOSPACE
            setTextIsSelectable(true)
            setPadding(36, 24, 36, 24)
        }
        val scrollView = ScrollView(this).apply {
            setBackgroundColor(obsidian)
            addView(traceView)
        }

        val dialog = AlertDialog.Builder(this, android.R.style.Theme_Material_Dialog_Alert)
            .setTitle("VYRE Crash Report")
            .setView(scrollView)
            .setPositiveButton("Copy") { _, _ ->
                val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                clipboard.setPrimaryClip(ClipData.newPlainText("VYRE Crash Log", crashTrace))
                Toast.makeText(this, "Crash log copied", Toast.LENGTH_SHORT).show()
            }
            .setNegativeButton("Dismiss", null)
            .create()

        dialog.setOnShowListener {
            dialog.window?.decorView?.setBackgroundColor(obsidian)
            dialog.getButton(AlertDialog.BUTTON_POSITIVE)?.setTextColor(copper)
            dialog.getButton(AlertDialog.BUTTON_NEGATIVE)?.setTextColor(alabaster)
        }
        dialog.show()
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
                    GeckoSession.PermissionDelegate.PERMISSION_AUTOPLAY_INAUDIBLE,
                    GeckoSession.PermissionDelegate.PERMISSION_PERSISTENT_STORAGE,
                    GeckoSession.PermissionDelegate.PERMISSION_STORAGE_ACCESS -> {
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

            override fun onMediaPermissionRequest(
                session: GeckoSession,
                uri: String,
                video: Array<out GeckoSession.PermissionDelegate.MediaSource>?,
                audio: Array<out GeckoSession.PermissionDelegate.MediaSource>?,
                callback: GeckoSession.PermissionDelegate.MediaCallback
            ) {
                try {
                    callback.grant(
                        null as GeckoSession.PermissionDelegate.MediaSource?,
                        null as GeckoSession.PermissionDelegate.MediaSource?
                    )
                } catch (e: Exception) {
                    Log.w(TAG, "onMediaPermissionRequest grant fallback failed", e)
                    callback.reject()
                }
            }
        }
    }

    private fun createNavigationDelegate(): GeckoSession.NavigationDelegate {
        return object : GeckoSession.NavigationDelegate {
            override fun onCanGoBack(session: GeckoSession, canGoBack: Boolean) {
                this@MainActivity.canGoBack = canGoBack
            }

            override fun onLocationChange(
                session: GeckoSession,
                url: String?,
                perms: MutableList<GeckoSession.PermissionDelegate.ContentPermission>,
                hasUserGesture: Boolean
            ) {
                if (url.isNullOrBlank()) return
                currentUrl = url
                val uri = Uri.parse(url)
                val host = uri.host?.lowercase().orEmpty()
                val path = uri.path?.lowercase().orEmpty()

                val isAuthPage = host.contains("accounts.google.com") ||
                    host.contains("accounts.spotify.com") ||
                    host.contains("login.spotify.com") ||
                    host.contains("appleid.apple.com") ||
                    host.contains("facebook.com")

                isAuthPageVisible = isAuthPage
                updateBottomStackVisibility()

                if (!isAuthPage) {
                    when {
                        path.startsWith("/search") -> selectTab(VyreTab.SEARCH)
                        path.startsWith("/collection") -> selectTab(VyreTab.LIBRARY)
                        path.startsWith("/preferences") || path.startsWith("/user") -> selectTab(VyreTab.PROFILE)
                        else -> selectTab(VyreTab.HOME)
                    }
                }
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
                miniPlayerCard.visibility = View.VISIBLE
                updateMiniPlayerPlayState(true)
            }

            override fun onDeactivated(session: GeckoSession, mediaSession: MediaSession) {
                if (MediaPlaybackService.activeGeckoMediaSession === mediaSession) {
                    MediaPlaybackService.activeGeckoMediaSession = null
                }
                MediaPlaybackService.updatePlaybackState(this@MainActivity, isPlaying = false)
                updateMiniPlayerPlayState(false)
            }

            override fun onMetadata(
                session: GeckoSession,
                mediaSession: MediaSession,
                meta: MediaSession.Metadata
            ) {
                MediaPlaybackService.activeGeckoMediaSession = mediaSession
                miniPlayerCard.visibility = View.VISIBLE
                if (!meta.title.isNullOrBlank()) {
                    miniPlayerTitle.text = meta.title
                }
                if (!meta.artist.isNullOrBlank()) {
                    miniPlayerArtist.text = meta.artist
                }

                MediaPlaybackService.updateMetadata(
                    context = this@MainActivity,
                    title = meta.title,
                    artist = meta.artist,
                    album = meta.album
                )

                meta.artwork?.getBitmap(512)?.accept(
                    { bitmap ->
                        if (bitmap != null) {
                            miniPlayerArt.setImageBitmap(bitmap)
                            updateAmbientAuraFromBitmap(bitmap)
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
                miniPlayerCard.visibility = View.VISIBLE
                updateMiniPlayerPlayState(true)
            }

            override fun onPause(session: GeckoSession, mediaSession: MediaSession) {
                MediaPlaybackService.activeGeckoMediaSession = mediaSession
                MediaPlaybackService.updatePlaybackState(
                    context = this@MainActivity,
                    isPlaying = false,
                    features = supportedFeatures
                )
                updateMiniPlayerPlayState(false)
            }

            override fun onStop(session: GeckoSession, mediaSession: MediaSession) {
                MediaPlaybackService.updatePlaybackState(
                    context = this@MainActivity,
                    isPlaying = false,
                    features = supportedFeatures
                )
                updateMiniPlayerPlayState(false)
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

                if (durationMs > 0L && positionMs >= 0L) {
                    val progress = ((positionMs * 1000L) / durationMs).toInt().coerceIn(0, 1000)
                    miniPlayerProgress.progress = progress
                }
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
# 8. Bootstrap Gradle Wrapper (if gradle is installed on PATH)
# ------------------------------------------------------------------------------
if command -v gradle >/dev/null 2>&1; then
    echo "==> Generating Gradle Wrapper (8.7)..."
    gradle wrapper --gradle-version 8.7 --distribution-type bin
    chmod +x gradlew
else
    echo "==> Note: 'gradle' not found on PATH; wrapper will be generated when Gradle 8.7 is available."
fi

echo "==> VYRE project setup complete."