# Ward (وِرد) R8 / ProGuard release keep rules

# App entrypoints and Android BroadcastReceivers
-keep class com.ward.quran.MainActivity { *; }
-keep class com.ward.quran.PrayerSystemChangeReceiver { *; }
-keep class * extends android.content.BroadcastReceiver
-keep class * extends android.app.Service

# audio_service & media session controls
-keep class com.ryanheise.audioservice.** { *; }
-keep class androidx.media.** { *; }
-keep class android.support.v4.media.** { *; }
-dontwarn com.ryanheise.audioservice.**

# just_audio / ExoPlayer / Media3
-keep class com.ryanheise.just_audio.** { *; }
-keep class androidx.media3.** { *; }
-keep class com.google.android.exoplayer2.** { *; }
-dontwarn androidx.media3.**
-dontwarn com.google.android.exoplayer2.**

# flutter_local_notifications & scheduled JSON serialization (Gson)
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keepclassmembers class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.** { *; }
-keepclassmembers,allowobfuscation class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Flutter embedding & error-safe keeps
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.embedding.**
