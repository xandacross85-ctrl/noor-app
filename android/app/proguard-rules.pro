# Flutter & Mihrab ProGuard / R8 keep rules
-keep class com.noorapp.noor.** { *; }
-keep class com.noorapp.noor.MihrabWidgetProvider { *; }
-keepattributes *Annotation*, Signature
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
