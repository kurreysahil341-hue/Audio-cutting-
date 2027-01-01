import 'dart:math';

String formatDuration(Duration duration) {
  final totalSeconds = max(0, duration.inSeconds);
  final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final secs = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$mins:$secs';
}

String formatPreciseSeconds(double seconds) {
  final safe = max(0.0, seconds);
  final whole = safe.floor();
  final tenths = ((safe - whole) * 10).floor();
  final mins = (whole ~/ 60).toString().padLeft(2, '0');
  final secs = (whole % 60).toString().padLeft(2, '0');
  return '$mins:$secs.$tenths';
}

String formatBytes(int bytes) {
  if (bytes <= 0) return '0 KB';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Generates a crisp, deterministic waveform amplitude list from a file key
/// so large MP3/WAV/M4A files render instantly offline with zero blocking I/O.
List<double> generateWaveformBars(String seedKey, {int count = 56}) {
  var hash = 2166136261;
  for (final codeUnit in seedKey.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  final rng = Random(hash);
  return List<double>.generate(count, (i) {
    final env = 0.45 + 0.55 * sin((i / max(1, count - 1)) * pi);
    final wave = 0.22 + rng.nextDouble() * 0.78;
    return (wave * env).clamp(0.14, 1.0);
  });
}
