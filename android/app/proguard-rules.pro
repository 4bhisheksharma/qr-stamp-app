# Rules for R8, which removes and renames code in release builds. Flutter and most plugins bring
# their own; these cover what is only reached by name, where R8 cannot see that it is used.

# Readable stack traces in the Play Console. The mapping file is uploaded with the app bundle.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Called from native code: Flutter itself, and the plugins that talk to Android through JNI.
-keepclasseswithmembernames,includedescriptorclasses class * {
    native <methods>;
}
-keep class io.flutter.util.PathUtils { *; }

# In-app updates.
-keep class com.google.android.play.core.appupdate.** { *; }
-keep class com.google.android.play.core.install.** { *; }

# Flutter mentions these for downloading parts of an app later, which this app does not do.
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
