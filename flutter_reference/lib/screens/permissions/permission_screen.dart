import 'package:flutter/material.dart';
import '../../i18n/app_strings.dart';
import '../../services/permission_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_top_header.dart';
import '../../widgets/dialogs.dart';

class PermissionScreen extends StatefulWidget {
  final bool isHindi;
  final VoidCallback onGranted;

  const PermissionScreen({
    super.key,
    required this.isHindi,
    required this.onGranted,
  });

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  final PermissionService _permissionService = PermissionService();
  AudioPermissionState _state = AudioPermissionState.unknown;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _checkCurrent();
  }

  Future<void> _checkCurrent() async {
    final current = await _permissionService.checkStatus();
    if (!mounted) return;
    setState(() => _state = current);
  }

  Future<void> _handleAllow() async {
    final s = AppStrings(widget.isHindi);
    setState(() => _busy = true);
    final result = await _permissionService.requestAudioPermission();
    if (!mounted) return;
    setState(() {
      _state = result;
      _busy = false;
    });

    if (result == AudioPermissionState.granted) {
      showAppToast(context, s.permissionGrantedTitle);
      widget.onGranted();
    } else {
      showAppToast(context, s.permissionDeniedTitle, isError: true);
    }
  }

  Future<void> _openSettings() async {
    await _permissionService.openSystemAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.isHindi);
    final palette = AppPalette.of(context);
    final denied = _state == AudioPermissionState.denied ||
        _state == AudioPermissionState.permanentlyDenied;
    final granted = _state == AudioPermissionState.granted;

    return Scaffold(
      body: Column(
        children: [
          AppTopHeader(title: s.permissionScreenTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: denied
                              ? palette.iconBgPink
                              : palette.iconBgPurple,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Icon(
                          granted
                              ? Icons.verified_user_rounded
                              : denied
                                  ? Icons.warning_amber_rounded
                                  : Icons.folder_open_rounded,
                          size: 36,
                          color: denied
                              ? palette.secondaryInk
                              : palette.primaryInk,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        granted
                            ? s.permissionGrantedTitle
                            : denied
                                ? s.permissionDeniedTitle
                                : s.permissionHeading,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.permissionDesc,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: palette.muted,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: palette.cardPurple,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.permissionAndroid13Title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'READ_MEDIA_AUDIO',
                        style: TextStyle(fontSize: 12.5, color: palette.muted),
                      ),
                      const SizedBox(height: 12),
                      Divider(color: palette.divider, height: 1),
                      const SizedBox(height: 12),
                      Text(
                        s.permissionOlderTitle,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'READ_EXTERNAL_STORAGE',
                        style: TextStyle(fontSize: 12.5, color: palette.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  s.safeFolderNotice,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (granted)
                    FilledButton.icon(
                      onPressed: widget.onGranted,
                      icon: const Icon(Icons.library_music_rounded),
                      label: Text(s.continueToAudioBtn),
                    )
                  else ...[
                    FilledButton.icon(
                      onPressed: _busy ? null : _handleAllow,
                      icon: const Icon(Icons.verified_user_outlined),
                      label: Text(
                        denied ? s.permissionRetryBtn : s.allowPermissionBtn,
                      ),
                    ),
                    if (denied) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _openSettings,
                        icon: const Icon(Icons.settings_outlined),
                        label: Text(s.openSettingsBtn),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
