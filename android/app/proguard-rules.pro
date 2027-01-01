-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn com.google.android.play.core.**
-keepclassmembers enum * { *; }

# Native ad factory: referenced from MainActivity and instantiated by the
# google_mobile_ads plugin, so R8 must not rename or strip it.
-keep class com.roidnet.az104prep.ListTileNativeAdFactory { *; }
-keepclassmembers class * implements io.flutter.plugins.googlemobileads.NativeAdFactory { *; }

# WorkManager's Room database is created by reflection through its no-argument
# constructor. R8 keeps the class and strips the constructor, and the app dies in
# androidx.startup before any Dart runs ("Failed to create an instance of
# androidx.work.impl.WorkDatabase"). google_mobile_ads pulls WorkManager in.
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
-keep class androidx.work.** { *; }
