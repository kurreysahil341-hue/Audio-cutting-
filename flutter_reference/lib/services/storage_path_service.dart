import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class StoragePathService {
  static const String relativeDisplayPath = 'Music/AudioCutter/MyCuts';

  /// Returns the dedicated offline output directory without touching original audio files.
  Future<Directory> getMyCutsDirectory() async {
    Directory baseDir;
    if (Platform.isAndroid) {
      final musicDir = await getExternalStorageDirectories(
        type: StorageDirectory.music,
      );
      baseDir = (musicDir != null && musicDir.isNotEmpty)
          ? musicDir.first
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

  Future<String> getDisplayPath() async {
    final dir = await getMyCutsDirectory();
    return dir.path.contains('Music') ? relativeDisplayPath : dir.path;
  }
}
