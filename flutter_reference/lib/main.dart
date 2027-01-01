import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'i18n/app_strings.dart';
import 'screens/cut_audio/cutting_workspace_screen.dart';
import 'screens/cut_audio/select_audio_screen.dart';
import 'screens/home_screen.dart';
import 'screens/join_cuts/join_cuts_screen.dart';
import 'screens/my_cuts/my_cuts_screen.dart';
import 'screens/permissions/permission_screen.dart';
import 'screens/ringtone/ringtone_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'services/app_preferences_service.dart';
import 'services/audio_preview_service.dart';
import 'services/device_audio_service.dart';
import 'services/my_cuts_repository.dart';
import 'services/permission_service.dart';
import 'theme/app_theme.dart';
import 'widgets/dialogs.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AudioCutterApp());
}

class AudioCutterApp extends StatefulWidget {
  const AudioCutterApp({super.key});

  @override
  State<AudioCutterApp> createState() => _AudioCutterAppState();
}

class _AudioCutterAppState extends State<AudioCutterApp> {
  final AppPreferencesService _prefsService = AppPreferencesService();
  AppPreferences _prefs = const AppPreferences();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final loaded = await _prefsService.load();
      if (!mounted) return;
      setState(() => _prefs = loaded);
    } catch (_) {
      // Fall back to default Hindi + Light theme gracefully
    }
  }

  Future<void> _updateLanguage(bool isHindi) async {
    setState(() => _prefs = _prefs.copyWith(isHindi: isHindi));
    try {
      await _prefsService.saveLanguage(isHindi);
    } catch (_) {}
  }

  Future<void> _updateTheme(bool isDarkMode) async {
    setState(() => _prefs = _prefs.copyWith(isDarkMode: isDarkMode));
    try {
      await _prefsService.saveTheme(isDarkMode);
    } catch (_) {}
  }

  Future<void> _updateSaveLocation(String locationId) async {
    setState(() => _prefs = _prefs.copyWith(saveLocationId: locationId));
    try {
      await _prefsService.saveLocation(locationId);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Audio Cutter',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: _prefs.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: AppNavigationShell(
        prefs: _prefs,
        onLanguageChanged: _updateLanguage,
        onThemeChanged: _updateTheme,
        onSaveLocationChanged: _updateSaveLocation,
        onRecordRecent: (path) async {
          try {
            await _prefsService.recordRecentPath(path);
            final updated = await _prefsService.load();
            if (!mounted) return;
            setState(() => _prefs = updated);
          } catch (_) {}
        },
      ),
    );
  }
}

class AppNavigationShell extends StatefulWidget {
  final AppPreferences prefs;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<String> onSaveLocationChanged;
  final ValueChanged<String> onRecordRecent;

  const AppNavigationShell({
    super.key,
    required this.prefs,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onSaveLocationChanged,
    required this.onRecordRecent,
  });

  @override
  State<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends State<AppNavigationShell>
    with WidgetsBindingObserver {
  final PermissionService _permissionService = PermissionService();
  final DeviceAudioService _deviceAudioService = DeviceAudioService();
  final MyCutsRepository _cutsRepo = MyCutsRepository();
  final AudioPreviewService _previewService = AudioPreviewService();
  StreamSubscription<PlayerState>? _playerStateSub;

  int _activeIndex = 0; // 0: Home, 1: Cut, 2: My Cuts, 3: Join, 4: Ringtone
  AudioPermissionState _permissionState = AudioPermissionState.unknown;
  List<DeviceAudioTrack> _deviceTracks = [];
  List<SavedCutClip> _savedCuts = [];
  List<SavedCutClip> _joinQueue = [];
  RingtoneTargetAudio? _ringtoneTarget;
  bool _loadingTracks = false;
  bool _loadingCuts = false;
  String? _playingPath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _playerStateSub = _previewService.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.processingState == ProcessingState.completed) {
        setState(() => _playingPath = null);
      }
    });
    _bootstrapOfflineData();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshOnResume();
    }
  }

  Future<void> _refreshOnResume() async {
    try {
      final previous = _permissionState;
      final latest = await _permissionService.checkStatus();
      if (!mounted) return;
      if (latest != previous) {
        setState(() => _permissionState = latest);
      }
      if (latest == AudioPermissionState.granted &&
          (previous != AudioPermissionState.granted || _deviceTracks.isEmpty)) {
        await _loadDeviceTracks();
      }
      await _loadSavedCuts();
    } catch (_) {
      // Safe fallback when platform channels are unavailable
    }
  }

  @override
  void didUpdateWidget(covariant AppNavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.prefs.saveLocationId != widget.prefs.saveLocationId) {
      _loadSavedCuts();
    }
  }

  Future<void> _bootstrapOfflineData() async {
    await _loadSavedCuts();
    try {
      final status = await _permissionService.checkStatus();
      if (!mounted) return;
      setState(() => _permissionState = status);
      if (status == AudioPermissionState.granted) {
        await _loadDeviceTracks();
      }
    } catch (_) {
      // Safe fallback in environments without Android platform channels
    }
  }

  Future<void> _loadDeviceTracks() async {
    if (!mounted) return;
    setState(() => _loadingTracks = true);
    try {
      final tracks = await _deviceAudioService.loadSupportedAudioFiles();
      if (!mounted) return;
      setState(() {
        _deviceTracks = tracks;
        _loadingTracks = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingTracks = false);
    }
  }

  Future<void> _loadSavedCuts() async {
    if (!mounted) return;
    setState(() => _loadingCuts = true);
    try {
      final clips = await _cutsRepo.loadSavedClips(
        locationId: widget.prefs.saveLocationId,
      );
      if (!mounted) return;
      setState(() {
        _savedCuts = clips;
        _loadingCuts = false;
        final validPaths = clips.map((c) => c.filePath).toSet();
        _joinQueue = _joinQueue.where((c) => validPaths.contains(c.filePath)).toList();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingCuts = false);
    }
  }

  Future<void> _stopPlayback() async {
    await _previewService.stop();
    if (!mounted) return;
    setState(() => _playingPath = null);
  }

  Future<void> _togglePlayPath(String filePath) async {
    final s = AppStrings(widget.prefs.isHindi);
    final wasSame = _playingPath == filePath;
    try {
      await _previewService.togglePreview(filePath);
      if (!mounted) return;
      setState(() => _playingPath = wasSame ? null : filePath);
    } catch (_) {
      if (!mounted) return;
      setState(() => _playingPath = null);
      showAppToast(
        context,
        s.hi ? 'यह ऑडियो फ़ाइल नहीं चलाई जा सकी।' : 'Could not play audio file.',
        isError: true,
      );
    }
  }

  Future<void> _switchTab(int index) async {
    await _stopPlayback();
    if (!mounted) return;
    setState(() => _activeIndex = index);
    if (index == 1 &&
        _permissionState == AudioPermissionState.granted &&
        _deviceTracks.isEmpty) {
      await _loadDeviceTracks();
    }
    if (index == 2 || index == 3) {
      await _loadSavedCuts();
    }
  }

  Future<void> _openPermissions() async {
    await _stopPlayback();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PermissionScreen(
          isHindi: widget.prefs.isHindi,
          onGranted: () async {
            Navigator.pop(context);
            setState(() => _permissionState = AudioPermissionState.granted);
            await _loadDeviceTracks();
            if (!mounted) return;
            setState(() => _activeIndex = 1);
          },
        ),
      ),
    );
    try {
      final refreshed = await _permissionService.checkStatus();
      if (!mounted) return;
      setState(() => _permissionState = refreshed);
      if (refreshed == AudioPermissionState.granted) {
        await _loadDeviceTracks();
      }
    } catch (_) {}
  }

  Future<void> _openSettings() async {
    await _stopPlayback();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          isHindi: widget.prefs.isHindi,
          isDarkMode: widget.prefs.isDarkMode,
          saveLocationId: widget.prefs.saveLocationId,
          permissionState: _permissionState,
          onLanguageChanged: widget.onLanguageChanged,
          onThemeChanged: widget.onThemeChanged,
          onSaveLocationChanged: widget.onSaveLocationChanged,
          onOpenPermissions: _openPermissions,
        ),
      ),
    );
  }

  Future<void> _openTrackInCutter(DeviceAudioTrack track) async {
    await _stopPlayback();
    widget.onRecordRecent(track.filePath);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CuttingWorkspaceScreen(
          isHindi: widget.prefs.isHindi,
          sourceTrack: track,
          saveLocationId: widget.prefs.saveLocationId,
          onClipSaved: _loadSavedCuts,
          onSetRingtoneForFile: (File outFile) {
            final ext = p.extension(outFile.path).replaceFirst('.', '').toUpperCase();
            setState(() {
              _ringtoneTarget = RingtoneTargetAudio(
                filePath: outFile.path,
                title: p.basenameWithoutExtension(outFile.path),
                format: ext.isEmpty ? 'MP3' : ext,
              );
              _activeIndex = 4;
            });
          },
        ),
      ),
    );
    await _loadSavedCuts();
  }

  Future<void> _handleRenameClip(SavedCutClip clip, String newName) async {
    final s = AppStrings(widget.prefs.isHindi);
    try {
      await _cutsRepo.renameClip(clip, newName);
      await _loadSavedCuts();
      if (!mounted) return;
      showAppToast(context, s.renameSuccess);
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        s.hi ? 'नाम बदलने में त्रुटि आई।' : 'Failed to rename clip.',
        isError: true,
      );
    }
  }

  Future<void> _handleDeleteClip(SavedCutClip clip) async {
    final s = AppStrings(widget.prefs.isHindi);
    try {
      await _stopPlayback();
      await _cutsRepo.deleteClip(clip);
      await _loadSavedCuts();
      if (!mounted) return;
      showAppToast(context, s.deleteSuccess);
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        s.hi ? 'क्लिप हटाने में त्रुटि आई।' : 'Failed to delete clip.',
        isError: true,
      );
    }
  }

  List<DeviceAudioTrack> get _recentTracks {
    if (_deviceTracks.isEmpty) return const [];
    final map = {for (final t in _deviceTracks) t.filePath: t};
    final ordered = <DeviceAudioTrack>[];
    for (final path in widget.prefs.recentPaths) {
      final hit = map[path];
      if (hit != null) ordered.add(hit);
    }
    if (ordered.isEmpty) {
      return _deviceTracks.take(3).toList();
    }
    return ordered.take(3).toList();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _playerStateSub?.cancel();
    _previewService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.prefs.isHindi);
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = [
      HomeScreen(
        isHindi: widget.prefs.isHindi,
        savedClipsCount: _savedCuts.length,
        recentTracks: _recentTracks,
        recentCuts: _savedCuts.take(3).toList(),
        playingPath: _playingPath,
        onTogglePlayPath: _togglePlayPath,
        onOpenCutAudio: () => _switchTab(1),
        onOpenMyCuts: () => _switchTab(2),
        onOpenJoinCuts: () => _switchTab(3),
        onOpenRingtone: () => _switchTab(4),
        onOpenSettings: _openSettings,
        onOpenTrackInCutter: _openTrackInCutter,
      ),
      SelectAudioScreen(
        isHindi: widget.prefs.isHindi,
        tracks: _deviceTracks,
        isLoading: _loadingTracks,
        permissionState: _permissionState,
        playingPath: _playingPath,
        onRefresh: () async {
          if (_permissionState != AudioPermissionState.granted) {
            await _openPermissions();
          } else {
            await _loadDeviceTracks();
          }
        },
        onOpenPermissions: _openPermissions,
        onTogglePlayPath: _togglePlayPath,
        onSelectTrack: _openTrackInCutter,
      ),
      MyCutsScreen(
        isHindi: widget.prefs.isHindi,
        clips: _savedCuts,
        isLoading: _loadingCuts,
        playingPath: _playingPath,
        onRefresh: _loadSavedCuts,
        onTogglePlayPath: _togglePlayPath,
        onRenameClip: _handleRenameClip,
        onDeleteClip: _handleDeleteClip,
        onSendToJoin: (selectedClips) {
          setState(() {
            _joinQueue = List<SavedCutClip>.from(selectedClips);
            _activeIndex = 3;
          });
        },
        onSetRingtone: (clip) {
          setState(() {
            _ringtoneTarget = RingtoneTargetAudio(
              filePath: clip.filePath,
              title: clip.name,
              format: clip.format,
            );
            _activeIndex = 4;
          });
        },
        onGoCutAudio: () => _switchTab(1),
      ),
      JoinCutsScreen(
        isHindi: widget.prefs.isHindi,
        availableClips: _savedCuts,
        selectedClips: _joinQueue,
        saveLocationId: widget.prefs.saveLocationId,
        playingPath: _playingPath,
        onTogglePlayPath: _togglePlayPath,
        onClipsChanged: (next) => setState(() => _joinQueue = next),
        onMergedSaved: () async {
          await _loadSavedCuts();
          if (!mounted) return;
          setState(() => _activeIndex = 2);
        },
      ),
      RingtoneScreen(
        isHindi: widget.prefs.isHindi,
        myCuts: _savedCuts,
        deviceTracks: _deviceTracks,
        initialTarget: _ringtoneTarget,
        playingPath: _playingPath,
        onTogglePlayPath: _togglePlayPath,
      ),
    ];

    final navItems = [
      (icon: Icons.home_rounded, label: s.navHome),
      (icon: Icons.content_cut_rounded, label: s.navCut),
      (icon: Icons.folder_open_rounded, label: s.navMyCuts),
      (icon: Icons.layers_rounded, label: s.navJoin),
      (icon: Icons.notifications_active_rounded, label: s.navRingtone),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _activeIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.surface.withValues(alpha: isDark ? 0.96 : 0.95),
          border: Border(top: BorderSide(color: palette.divider, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: List.generate(navItems.length, (i) {
                final item = navItems[i];
                final active = _activeIndex == i;
                return Expanded(
                  child: InkWell(
                    onTap: () => _switchTab(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? palette.navActiveBg
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            item.icon,
                            size: 22,
                            color: active
                                ? palette.primary
                                : palette.navInactiveIcon,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight:
                                active ? FontWeight.w800 : FontWeight.w600,
                            color: active
                                ? palette.primaryInk
                                : palette.navInactiveIcon,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
