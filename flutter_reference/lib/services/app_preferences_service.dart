import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  final bool isHindi;
  final bool isDarkMode;
  final String saveLocationId; // music | ringtones | downloads
  final List<String> recentPaths;

  const AppPreferences({
    this.isHindi = true,
    this.isDarkMode = false,
    this.saveLocationId = 'music',
    this.recentPaths = const [],
  });

  AppPreferences copyWith({
    bool? isHindi,
    bool? isDarkMode,
    String? saveLocationId,
    List<String>? recentPaths,
  }) {
    return AppPreferences(
      isHindi: isHindi ?? this.isHindi,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      saveLocationId: saveLocationId ?? this.saveLocationId,
      recentPaths: recentPaths ?? this.recentPaths,
    );
  }
}

class AppPreferencesService {
  static const _kHindi = 'ac_is_hindi';
  static const _kDark = 'ac_is_dark';
  static const _kSaveLoc = 'ac_save_location';
  static const _kRecent = 'ac_recent_paths';

  Future<AppPreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppPreferences(
      isHindi: prefs.getBool(_kHindi) ?? true,
      isDarkMode: prefs.getBool(_kDark) ?? false,
      saveLocationId: prefs.getString(_kSaveLoc) ?? 'music',
      recentPaths: prefs.getStringList(_kRecent) ?? const [],
    );
  }

  Future<void> saveLanguage(bool isHindi) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHindi, isHindi);
  }

  Future<void> saveTheme(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDark, isDarkMode);
  }

  Future<void> saveLocation(String locationId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSaveLoc, locationId);
  }

  Future<void> recordRecentPath(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final current = List<String>.from(prefs.getStringList(_kRecent) ?? []);
    current.remove(filePath);
    current.insert(0, filePath);
    if (current.length > 8) {
      current.removeRange(8, current.length);
    }
    await prefs.setStringList(_kRecent, current);
  }
}
