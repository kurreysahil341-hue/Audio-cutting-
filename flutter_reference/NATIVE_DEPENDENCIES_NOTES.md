# Native Dependencies Notes (Phase 4, 5 & 6 — Java Only, No Kotlin)

## 1. `ffmpeg_kit_flutter_new_audio`
- Maintained fork of the retired `ffmpeg_kit_flutter_audio` package (resolves Maven Central 404 errors on modern CI builds).
- Provides **100% offline** MP3, WAV, and M4A trimming and merging inside the Android app.
- No internet access, no backend server, no Firebase, no AI API.
- Requires Android `minSdkVersion 24` and `compileSdkVersion 35` in `android/app/build.gradle`.
- Original source audio files are opened **read-only** (`-i sourcePath`) and never overwritten or deleted.
- Outputs are written exclusively to `Music/AudioCutter/MyCuts/` using safe timestamped names:
  - Cut clip: `Clip_YYYYMMDD_HHMMSS.mp3` (or matching `.wav`/`.m4a`)
  - Joined clip: `Joined_YYYYMMDD_HHMMSS.mp3`

## 2. Java Entry Point (`MainActivity.java`)
Keep your existing Java `MainActivity.java` — **do not add Kotlin**:

```java
package com.sahilkurrey.audiocutter;

import io.flutter.embedding.android.FlutterActivity;

public class MainActivity extends FlutterActivity {
    // Phase 4, 5 & 6 audio processing runs offline via ffmpeg_kit_flutter_audio.
    // Phase 7 system ringtone setting is intentionally deferred.
}
```

## 3. Error Handling Coverage
- **Invalid range**: checks `start >= 0`, `end <= duration`, and `start < end` (minimum 0.5s) before invoking FFmpeg.
- **Corrupted/unreadable source file**: catches non-zero FFmpeg return codes and deletes any partial output file so My Cuts stays clean.
- **Low storage**: catches `FileSystemException` / `ENOSPC` logs and surfaces a friendly Hindi/English message without crashing.
- **Mixed codecs when joining**: uses audio re-encoding (`-ar 44100 -ac 2 -c:a libmp3lame`) when source formats differ so merging stays reliable.

## 4. Phase Scope Check
- Phase 7 (System Ringtone / Alarm / Notification / Contact Ringtone API via Java `RingtoneManager`) is **not** implemented yet.
