# Room Database & WorkManager (fixes R8 Full Mode startup crash on InitializationProvider / WorkDatabase_Impl)
-keep class * extends androidx.room.RoomDatabase {
    <init>();
}
-keep class androidx.room.** { *; }
-keep class androidx.work.** { *; }
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}
-keep class * extends androidx.work.InputMerger {
    <init>();
}
-keep class androidx.startup.InitializationProvider { *; }
-keep class * implements androidx.startup.Initializer {
    <init>();
}
-keep class com.jufastore.jufa_store.UpdateCheckBackgroundWorker { *; }
-keep class com.jufastore.jufa_store.MainActivity { *; }

# Biometric / local_auth
-keep class androidx.biometric.** { *; }
-keep class io.flutter.plugins.localauth.** { *; }

# Flutter Local Notifications
-keep class com.dexterous.** { *; }
