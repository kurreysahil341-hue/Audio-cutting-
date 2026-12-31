package com.sahilkurrey.audiocutter;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.content.Intent;
import android.media.RingtoneManager;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.provider.ContactsContract;
import android.provider.MediaStore;
import android.provider.Settings;

import java.io.File;
import java.io.FileInputStream;
import java.io.OutputStream;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;

import io.flutter.plugin.common.MethodChannel;

/**
 * Pure Java offline bridge for system ringtones and contact ringtones.
 * Copies the selected audio safely into MediaStore without modifying or deleting the original file.
 */
public class RingtoneBridge {
    private static final Set<String> SUPPORTED_EXT = new HashSet<>(Arrays.asList("mp3", "wav", "m4a", "ogg"));
    private final Context context;

    public RingtoneBridge(Context context) {
        this.context = context;
    }

    public boolean canWriteSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            return Settings.System.canWrite(context);
        }
        return true;
    }

    public boolean openWriteSettingsScreen() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                Intent intent = new Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS);
                intent.setData(Uri.parse("package:" + context.getPackageName()));
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                context.startActivity(intent);
                return true;
            } catch (Exception primaryError) {
                try {
                    Intent fallback = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
                    fallback.setData(Uri.parse("package:" + context.getPackageName()));
                    fallback.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    context.startActivity(fallback);
                    return true;
                } catch (Exception ignored) {
                    return false;
                }
            }
        }
        return true;
    }

    public void setSystemRingtone(String filePath, String title, String type, MethodChannel.Result result) {
        if (!canWriteSettings()) {
            result.error("WRITE_SETTINGS_DENIED", "WRITE_SETTINGS permission is required.", null);
            return;
        }
        if (filePath == null || filePath.trim().isEmpty()) {
            result.error("INVALID_FILE", "Audio file path is missing.", null);
            return;
        }

        File sourceFile = new File(filePath);
        if (!sourceFile.exists() || !sourceFile.canRead()) {
            result.error("FILE_NOT_FOUND", "Selected audio file could not be read.", null);
            return;
        }

        String ext = getExtension(filePath);
        if (!SUPPORTED_EXT.contains(ext)) {
            result.error("UNSUPPORTED_FORMAT", "Unsupported audio format: " + ext, null);
            return;
        }

        int ringtoneType = mapRingtoneType(type);
        if (ringtoneType == -1) {
            result.error("INVALID_TYPE", "Invalid ringtone type: " + type, null);
            return;
        }

        try {
            Uri toneUri = insertCopyIntoMediaStore(sourceFile, title, ext, ringtoneType);
            if (toneUri == null) {
                result.error("MEDIASTORE_FAILED", "Could not register ringtone copy in MediaStore.", null);
                return;
            }
            RingtoneManager.setActualDefaultRingtoneUri(context, ringtoneType, toneUri);
            result.success(true);
        } catch (SecurityException se) {
            result.error("WRITE_SETTINGS_DENIED", se.getMessage(), null);
        } catch (Exception e) {
            result.error("RINGTONE_WRITE_FAILED", "Failed to apply ringtone safely.", null);
        }
    }

    public void setContactRingtone(String filePath, String title, String contactLookupUri, MethodChannel.Result result) {
        if (!canWriteSettings()) {
            result.error("WRITE_SETTINGS_DENIED", "WRITE_SETTINGS permission is required.", null);
            return;
        }
        if (contactLookupUri == null || contactLookupUri.trim().isEmpty()) {
            result.error("INVALID_CONTACT", "Contact URI is missing.", null);
            return;
        }
        File sourceFile = filePath != null ? new File(filePath) : null;
        if (sourceFile == null || !sourceFile.exists() || !sourceFile.canRead()) {
            result.error("FILE_NOT_FOUND", "Selected audio file could not be read.", null);
            return;
        }

        String ext = getExtension(filePath);
        if (!SUPPORTED_EXT.contains(ext)) {
            result.error("UNSUPPORTED_FORMAT", "Unsupported audio format: " + ext, null);
            return;
        }

        try {
            Uri toneUri = insertCopyIntoMediaStore(sourceFile, title, ext, RingtoneManager.TYPE_RINGTONE);
            if (toneUri == null) {
                result.error("MEDIASTORE_FAILED", "Could not register ringtone copy.", null);
                return;
            }

            ContentValues contactValues = new ContentValues();
            contactValues.put(ContactsContract.Contacts.CUSTOM_RINGTONE, toneUri.toString());
            int updated = context.getContentResolver().update(
                Uri.parse(contactLookupUri),
                contactValues,
                null,
                null
            );

            if (updated <= 0) {
                result.error("CONTACT_UPDATE_FAILED", "Could not update contact ringtone.", null);
                return;
            }
            result.success(true);
        } catch (SecurityException se) {
            result.error("CONTACTS_PERMISSION_DENIED", "Contacts permission is required.", null);
        } catch (Exception e) {
            result.error("CONTACT_RINGTONE_FAILED", "Failed to set contact ringtone.", null);
        }
    }

    private Uri insertCopyIntoMediaStore(File sourceFile, String title, String ext, int ringtoneType) throws Exception {
        ContentResolver resolver = context.getContentResolver();
        String safeTitle = (title != null && !title.trim().isEmpty()) ? title.trim() : sourceFile.getName();
        String mimeType = getMimeType(ext);
        String relativeFolder = getRelativeFolder(ringtoneType);

        ContentValues values = new ContentValues();
        values.put(MediaStore.MediaColumns.DISPLAY_NAME, safeTitle + "." + ext);
        values.put(MediaStore.MediaColumns.TITLE, safeTitle);
        values.put(MediaStore.MediaColumns.MIME_TYPE, mimeType);
        values.put(MediaStore.Audio.Media.IS_RINGTONE, ringtoneType == RingtoneManager.TYPE_RINGTONE);
        values.put(MediaStore.Audio.Media.IS_NOTIFICATION, ringtoneType == RingtoneManager.TYPE_NOTIFICATION);
        values.put(MediaStore.Audio.Media.IS_ALARM, ringtoneType == RingtoneManager.TYPE_ALARM);
        values.put(MediaStore.Audio.Media.IS_MUSIC, false);

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            values.put(MediaStore.MediaColumns.RELATIVE_PATH, relativeFolder);
            values.put(MediaStore.MediaColumns.IS_PENDING, 1);
        }

        Uri collection = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI;
        Uri targetUri = resolver.insert(collection, values);
        if (targetUri == null) {
            return null;
        }

        try (FileInputStream in = new FileInputStream(sourceFile);
             OutputStream out = resolver.openOutputStream(targetUri)) {
            if (out == null) {
                resolver.delete(targetUri, null, null);
                return null;
            }
            byte[] buffer = new byte[8192];
            int len;
            while ((len = in.read(buffer)) > 0) {
                out.write(buffer, 0, len);
            }
            out.flush();
        } catch (Exception copyError) {
            resolver.delete(targetUri, null, null);
            throw copyError;
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ContentValues doneValues = new ContentValues();
            doneValues.put(MediaStore.MediaColumns.IS_PENDING, 0);
            resolver.update(targetUri, doneValues, null, null);
        }

        return targetUri;
    }

    private int mapRingtoneType(String type) {
        if (type == null) return -1;
        switch (type) {
            case "phone":
                return RingtoneManager.TYPE_RINGTONE;
            case "notification":
                return RingtoneManager.TYPE_NOTIFICATION;
            case "alarm":
                return RingtoneManager.TYPE_ALARM;
            default:
                return -1;
        }
    }

    private String getRelativeFolder(int ringtoneType) {
        if (ringtoneType == RingtoneManager.TYPE_NOTIFICATION) {
            return Environment.DIRECTORY_NOTIFICATIONS + "/AudioCutter";
        }
        if (ringtoneType == RingtoneManager.TYPE_ALARM) {
            return Environment.DIRECTORY_ALARMS + "/AudioCutter";
        }
        return Environment.DIRECTORY_RINGTONES + "/AudioCutter";
    }

    private String getExtension(String path) {
        int idx = path.lastIndexOf('.');
        if (idx == -1 || idx == path.length() - 1) return "";
        return path.substring(idx + 1).toLowerCase(Locale.US);
    }

    private String getMimeType(String ext) {
        switch (ext) {
            case "wav":
                return "audio/wav";
            case "m4a":
                return "audio/mp4";
            case "ogg":
                return "audio/ogg";
            case "mp3":
            default:
                return "audio/mpeg";
        }
    }
}
