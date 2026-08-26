# Keep rules for ArogyaPath.
#
# Not currently applied: `isMinifyEnabled` is false in build.gradle.kts,
# because R8 broke the splash video and location on release builds while
# leaving debug and iOS untouched. These rules are what shrinking would need
# to be switched back on safely for a Play Store build, and must be verified
# on a real device before trusting them.
#
# The common thread is reflection. R8 traces direct calls, so anything the
# libraries look up by name at runtime looks unreachable to it.

# ---------------------------------------------------------------- location
# Geolocator reaches Play Services location through
# LocationServices.getFusedLocationProviderClient(). R8 deleted
# FusedLocationProviderClient entirely, so every fix failed at runtime and
# the app quietly fell back to its default centre.
-keep class com.google.android.gms.location.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class com.baseflow.geolocator.** { *; }
-dontwarn com.google.android.gms.**

# ------------------------------------------------------------------- video
# ExoPlayer picks its extractors and renderers by reflection, so the MP4
# path the splash video needs is invisible to static analysis.
-keep class androidx.media3.** { *; }
-keep interface androidx.media3.** { *; }
-keep class io.flutter.plugins.videoplayer.** { *; }
-dontwarn androidx.media3.**

# ----------------------------------------------------------------- flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.embedding.**

# Plugins that register themselves by name.
-keep class io.flutter.plugins.** { *; }

# Annotations that drive runtime behaviour in the above.
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
