package com.sahilkurrey.audiocutter;

import android.app.Activity;
import android.content.Intent;
import android.database.Cursor;
import android.net.Uri;
import android.provider.ContactsContract;

import androidx.annotation.NonNull;

import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "com.sahilkurrey.audiocutter/ringtone";
    private static final int REQUEST_PICK_CONTACT = 4107;
    private MethodChannel.Result pendingContactResult;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        final RingtoneBridge bridge = new RingtoneBridge(this);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
            .setMethodCallHandler((call, result) -> {
                switch (call.method) {
                    case "canWriteSettings":
                        result.success(bridge.canWriteSettings());
                        break;
                    case "openWriteSettings":
                        result.success(bridge.openWriteSettingsScreen());
                        break;
                    case "pickContact":
                        launchContactPicker(result);
                        break;
                    case "setSystemRingtone": {
                        String filePath = call.argument("filePath");
                        String title = call.argument("title");
                        String type = call.argument("type"); // phone | notification | alarm
                        bridge.setSystemRingtone(filePath, title, type, result);
                        break;
                    }
                    case "setContactRingtone": {
                        String filePath = call.argument("filePath");
                        String title = call.argument("title");
                        String contactLookupUri = call.argument("contactLookupUri");
                        bridge.setContactRingtone(filePath, title, contactLookupUri, result);
                        break;
                    }
                    default:
                        result.notImplemented();
                        break;
                }
            });
    }

    private void launchContactPicker(MethodChannel.Result result) {
        if (pendingContactResult != null) {
            pendingContactResult.error("PICKER_BUSY", "Contact picker is already open.", null);
            pendingContactResult = null;
        }
        try {
            pendingContactResult = result;
            Intent intent = new Intent(Intent.ACTION_PICK, ContactsContract.Contacts.CONTENT_URI);
            startActivityForResult(intent, REQUEST_PICK_CONTACT);
        } catch (Exception e) {
            pendingContactResult = null;
            result.error("PICKER_FAILED", "Could not open Android contacts picker.", null);
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != REQUEST_PICK_CONTACT || pendingContactResult == null) {
            return;
        }
        MethodChannel.Result callback = pendingContactResult;
        pendingContactResult = null;

        if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) {
            callback.success(null);
            return;
        }

        Uri contactUri = data.getData();
        String displayName = "Contact";
        Cursor cursor = null;
        try {
            cursor = getContentResolver().query(
                contactUri,
                new String[]{ContactsContract.Contacts.DISPLAY_NAME},
                null,
                null,
                null
            );
            if (cursor != null && cursor.moveToFirst()) {
                int idx = cursor.getColumnIndex(ContactsContract.Contacts.DISPLAY_NAME);
                if (idx >= 0) {
                    String name = cursor.getString(idx);
                    if (name != null && !name.trim().isEmpty()) {
                        displayName = name.trim();
                    }
                }
            }
        } catch (Exception ignored) {
            // Keep default label if display name cannot be queried
        } finally {
            if (cursor != null) {
                cursor.close();
            }
        }

        Map<String, String> payload = new HashMap<>();
        payload.put("displayName", displayName);
        payload.put("lookupUri", contactUri.toString());
        callback.success(payload);
    }
}
