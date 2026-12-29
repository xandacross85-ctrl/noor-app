# Flutter & Mihrab ProGuard / R8 keep rules
-keep class com.noorapp.noor.** { *; }
-keepattributes *Annotation*, Signature
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
