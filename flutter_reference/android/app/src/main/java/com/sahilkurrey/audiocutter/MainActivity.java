package com.sahilkurrey.audiocutter;

import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "com.sahilkurrey.audiocutter/ringtone";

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
}
