import 'dart:io';
import 'package:ffmpeg_kit_flutter_new_audio/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_audio/return_code.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'storage_path_service.dart';

class AudioProcessException implements Exception {
  final String code; // invalid_range | corrupted_file | low_storage | need_two | failed
  final String message;

  const AudioProcessException(this.code, this.message);

  @override
  String toString() => message;
}

class AudioProcessingService {
  final StoragePathService _storagePathService = StoragePathService();

  String _timestampedFileName(String prefix, String extension) {
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final cleanExt = extension.replaceAll('.', '').toLowerCase();
    return '${prefix}_$stamp.$cleanExt';
  }

  /// Phase 4: Offline audio trim without modifying or deleting the source file.
  Future<File> trimAudio({
    required String sourcePath,
    required Duration start,
    required Duration end,
    required Duration totalDuration,
    String outputExtension = 'mp3',
    String locationId = 'music',
  }) async {
    if (start.isNegative || end > totalDuration || end <= start) {
      throw const AudioProcessException(
        'invalid_range',
        'Start time must be less than end time and within audio duration.',
      );
    }

    final diffMs = end.inMilliseconds - start.inMilliseconds;
    if (diffMs < 500) {
      throw const AudioProcessException(
        'invalid_range',
        'Selected clip must be at least 0.5 seconds long.',
      );
    }

    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw const AudioProcessException(
        'corrupted_file',
        'Source audio file could not be read.',
      );
    }

    final outputDir = await _storagePathService.getMyCutsDirectory(
      locationId: locationId,
    );
    var outputName = _timestampedFileName('Clip', outputExtension);
    var outputPath = p.join(outputDir.path, outputName);

    // Guarantee output never overwrites source file
    if (p.normalize(outputPath) == p.normalize(sourcePath)) {
      outputName = _timestampedFileName('Clip_new', outputExtension);
      outputPath = p.join(outputDir.path, outputName);
    }

    final startSec = (start.inMilliseconds / 1000).toStringAsFixed(2);
    final durationSec = (diffMs / 1000).toStringAsFixed(2);

    // Offline FFmpeg trim — reads source strictly read-only, writes new file.
    final copyCmd =
        '-y -ss $startSec -i "$sourcePath" -t $durationSec -c copy "$outputPath"';
    var session = await FFmpegKit.execute(copyCmd);
    var returnCode = await session.getReturnCode();

    // Fallback to safe re-encode if container/codec does not support stream copy
    if (!ReturnCode.isSuccess(returnCode)) {
      final fallbackCmd =
          '-y -ss $startSec -i "$sourcePath" -t $durationSec -ar 44100 -ac 2 "$outputPath"';
      session = await FFmpegKit.execute(fallbackCmd);
      returnCode = await session.getReturnCode();
    }

    if (!ReturnCode.isSuccess(returnCode)) {
      final partial = File(outputPath);
      if (await partial.exists()) {
        await partial.delete();
      }
      final logs = (await session.getAllLogsAsString()) ?? '';
      if (logs.contains('No space left')) {
        throw const AudioProcessException(
          'low_storage',
          'Not enough storage space available.',
        );
      }
      throw const AudioProcessException(
        'corrupted_file',
        'Failed to trim audio. The file may be corrupted or unsupported.',
      );
    }

    return File(outputPath);
  }

  /// Phase 6: Offline merge of multiple clips into one new output file.
  /// Keeps every original clip intact inside Music/AudioCutter/MyCuts.
  Future<File> joinClips({
    required List<String> clipPaths,
    String? customBaseName,
    String locationId = 'music',
  }) async {
    if (clipPaths.length < 2) {
      throw const AudioProcessException(
        'need_two',
        'Select at least 2 clips to join.',
      );
    }

    final outputDir = await _storagePathService.getMyCutsDirectory(
      locationId: locationId,
    );
    final safeBase = (customBaseName ?? '').trim().isNotEmpty
        ? customBaseName!.trim().replaceAll(RegExp(r'[^\w\-]'), '_')
        : 'Joined_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}';
    final outputPath = p.join(outputDir.path, '$safeBase.mp3');

    final listFile = File(p.join(outputDir.path, '.join_manifest.txt'));
    try {
      final buffer = StringBuffer();
      for (final path in clipPaths) {
        final escaped = path.replaceAll("'", "'\\''");
        buffer.writeln("file '$escaped'");
      }
      await listFile.writeAsString(buffer.toString());

      // Normalize audio parameters cleanly so mixed formats/bitrates join seamlessly.
      final cmd =
          '-y -f concat -safe 0 -i "${listFile.path}" -ar 44100 -ac 2 -c:a libmp3lame -q:a 2 "$outputPath"';
      final session = await FFmpegKit.execute(cmd);
      final returnCode = await session.getReturnCode();

      if (!ReturnCode.isSuccess(returnCode)) {
        final partial = File(outputPath);
        if (await partial.exists()) {
          await partial.delete();
        }
        final logs = (await session.getAllLogsAsString()) ?? '';
        if (logs.contains('No space left')) {
          throw const AudioProcessException(
            'low_storage',
            'Not enough storage space available.',
          );
        }
        throw const AudioProcessException(
          'failed',
          'Could not merge selected audio clips.',
        );
      }

      return File(outputPath);
    } on FileSystemException {
      throw const AudioProcessException(
        'low_storage',
        'Insufficient storage space to create merged audio.',
      );
    } finally {
      if (await listFile.exists()) {
        await listFile.delete();
      }
    }
  }
}
