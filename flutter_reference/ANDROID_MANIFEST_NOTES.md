# Android Manifest & MethodChannel Notes (Phases 2–8 — Pure Java, No Kotlin)

Add the following permissions inside `<manifest ...>` in `android/app/src/main/AndroidManifest.xml` (above `<application>`):

```xml
<!-- Android 13 (API 33) and above: read audio files only -->
<uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />

<!-- Android 12 (API 32) and below: legacy external storage read -->
<uses-permission
    android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />

<!-- Android 9 (API 28) and below only: creating Music/AudioCutter/MyCuts -->
<uses-permission
    android:name="android.permission.WRITE_EXTERNAL_STORAGE"
    android:maxSdkVersion="28" />

<!-- Phase 7: Setting system Phone Ringtone, Notification, and Alarm sounds -->
<uses-permission android:name="android.permission.WRITE_SETTINGS" />

<!-- Phase 7: Assigning custom Contact Ringtone -->
<uses-permission android:name="android.permission.READ_CONTACTS" />
<uses-permission android:name="android.permission.WRITE_CONTACTS" />
```

## Offline & Safety Guarantees
- **No `INTERNET` permission** — the app is 100% offline.
- **No Kotlin** — `MainActivity.java` and `RingtoneBridge.java` are pure Java.
- **No `MANAGE_EXTERNAL_STORAGE`** needed.
- Original audio files and saved cuts inside `Music/AudioCutter/MyCuts` are **never overwritten or deleted**. When setting a ringtone, `RingtoneBridge.java` copies the selected audio safely into Android `MediaStore` (`Ringtones/AudioCutter`, `Notifications/AudioCutter`, or `Alarms/AudioCutter`).

## Java MethodChannel Contract
Channel name: `com.sahilkurrey.audiocutter/ringtone`

| Method | Arguments | Purpose |
| --- | --- | --- |
| `canWriteSettings` | none | Returns `boolean` via `Settings.System.canWrite(context)` |
| `openWriteSettings` | none | Opens Android `ACTION_MANAGE_WRITE_SETTINGS` screen for this app |
| `setSystemRingtone` | `filePath`, `title`, `type` (`phone` \| `notification` \| `alarm`) | Copies safely into `MediaStore` and calls `RingtoneManager.setActualDefaultRingtoneUri` |
| `setContactRingtone` | `filePath`, `title`, `contactLookupUri` | Copies safely into `MediaStore` and updates `ContactsContract.Contacts.CUSTOM_RINGTONE` |

## Packaging Checklist (Phase 8)
- `android/app/build.gradle`: set `minSdkVersion 24` (required by `ffmpeg_kit_flutter_new_audio`) and `compileSdkVersion 35`.
- Place `MainActivity.java` and `RingtoneBridge.java` inside `android/app/src/main/java/com/sahilkurrey/audiocutter/`.
- Run `.github/workflows/android-build.yml` via GitHub Actions to generate `app-debug.apk` cleanly in the cloud with no local PC required.
