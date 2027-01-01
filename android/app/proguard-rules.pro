-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn com.google.android.play.core.**
-keepclassmembers enum * { *; }

# Native ad factory: referenced from MainActivity and instantiated by the
# google_mobile_ads plugin, so R8 must not rename or strip it.
-keep class com.roidnet.az104prep.ListTileNativeAdFactory { *; }
-keepclassmembers class * implements io.flutter.plugins.googlemobileads.NativeAdFactory { *; }
