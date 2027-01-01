import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class StoragePathService {
  static const String relativeDisplayPath = 'Music/AudioCutter/MyCuts';

  static String displayPathForId(String locationId) {
    switch (locationId) {
      case 'ringtones':
        return 'Ringtones/AudioCutter/MyCuts';
      case 'downloads':
        return 'Download/AudioCutter/MyCuts';
      case 'music':
      default:
        return relativeDisplayPath;
    }
  }

  /// Returns the dedicated offline output directory without touching original audio files.
  Future<Directory> getMyCutsDirectory({String locationId = 'music'}) async {
    Directory baseDir;
    if (Platform.isAndroid) {
      final StorageDirectory type = switch (locationId) {
        'ringtones' => StorageDirectory.ringtones,
        'downloads' => StorageDirectory.downloads,
        _ => StorageDirectory.music,
      };
      final dirs = await getExternalStorageDirectories(type: type);
      baseDir = (dirs != null && dirs.isNotEmpty)
          ? dirs.first
          : await getApplicationDocumentsDirectory();
    } else {
      baseDir = await getApplicationDocumentsDirectory();
    }

    final target = Directory(p.join(baseDir.path, 'AudioCutter', 'MyCuts'));
    if (!await target.exists()) {
      await target.create(recursive: true);
    }
    return target;
  }

  Future<String> getDisplayPath({String locationId = 'music'}) async {
    final dir = await getMyCutsDirectory(locationId: locationId);
    final label = displayPathForId(locationId);
    if (Platform.isAndroid &&
        (dir.path.contains('Music') ||
            dir.path.contains('Ringtones') ||
            dir.path.contains('Download'))) {
      return label;
    }
    return dir.path;
  }
}
