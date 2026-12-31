import 'package:flutter/material.dart';
import 'screens/cut_audio/select_audio_screen.dart';
import 'screens/permissions/permission_screen.dart';
import 'screens/settings/settings_screen.dart';

void main() {
  runApp(const AudioCutterApp());
}

class AudioCutterApp extends StatefulWidget {
  const AudioCutterApp({super.key});

  @override
  State<AudioCutterApp> createState() => _AudioCutterAppState();
}

class _AudioCutterAppState extends State<AudioCutterApp> {
  bool _isHindi = true;
  bool _isDarkMode = false;

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF8B5FD6),
        secondary: const Color(0xFFE05697),
        brightness: brightness,
      ),
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF13101A) : const Color(0xFFF8F5FC),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Audio Cutter',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _PhaseEntryScreen(
        isHindi: _isHindi,
        isDarkMode: _isDarkMode,
        onLanguageChanged: (val) => setState(() => _isHindi = val),
        onThemeChanged: (val) => setState(() => _isDarkMode = val),
      ),
    );
  }
}

class _PhaseEntryScreen extends StatelessWidget {
  final bool isHindi;
  final bool isDarkMode;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;

  const _PhaseEntryScreen({
    required this.isHindi,
    required this.isDarkMode,
    required this.onLanguageChanged,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ऐप निर्माता: साहिल कुर्रे',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            Text('Audio Cutter'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    isHindi: isHindi,
                    isDarkMode: isDarkMode,
                    onLanguageChanged: onLanguageChanged,
                    onThemeChanged: onThemeChanged,
                    onOpenPermissions: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PermissionScreen(
                            isHindi: isHindi,
                            onGranted: () => Navigator.pop(context),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PermissionScreen(
                      isHindi: isHindi,
                      onGranted: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SelectAudioScreen(isHindi: isHindi),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.verified_user_outlined),
              label: Text(isHindi ? 'परमिशन और ऑडियो लोड करें' : 'Allow & Load Audio'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SelectAudioScreen(isHindi: isHindi),
                  ),
                );
              },
              icon: const Icon(Icons.library_music_outlined),
              label: Text(isHindi ? 'ऑडियो चुनें' : 'Select Audio'),
            ),
          ],
        ),
      ),
    );
  }
}
