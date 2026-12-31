import 'package:flutter/material.dart';
import '../../services/permission_service.dart';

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

  Future<void> _handleAllow() async {
    setState(() => _busy = true);
    final result = await _permissionService.requestAudioPermission();
    if (!mounted) return;
    setState(() {
      _state = result;
      _busy = false;
    });

    if (result == AudioPermissionState.granted) {
      widget.onGranted();
    }
  }

  Future<void> _openSettings() async {
    await _permissionService.openSystemAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final hi = widget.isHindi;
    final denied = _state == AudioPermissionState.denied ||
        _state == AudioPermissionState.permanentlyDenied;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ऐप निर्माता: साहिल कुर्रे',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            Text(
              hi ? 'ऑडियो स्टोरेज परमिशन' : 'Audio Storage Permission',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      denied ? Icons.warning_amber_rounded : Icons.folder_open_rounded,
                      size: 48,
                      color: denied ? const Color(0xFFE05697) : const Color(0xFF8B5FD6),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      denied
                          ? (hi ? 'परमिशन अस्वीकार की गई' : 'Permission Denied')
                          : (hi
                              ? 'डिवाइस ऑडियो पढ़ने की अनुमति दें'
                              : 'Allow Device Audio Access'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hi
                          ? 'Android 13+ पर READ_MEDIA_AUDIO और पुराने Android पर READ_EXTERNAL_STORAGE की आवश्यकता होती है। यह ऐप 100% ऑफ़लाइन है और आपकी मूल फ़ाइल सुरक्षित रहती है।'
                          : 'Uses READ_MEDIA_AUDIO on Android 13+ and READ_EXTERNAL_STORAGE on older versions. 100% offline; original files are never modified.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Save folder: Music/AudioCutter/MyCuts',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
            const Spacer(),
            if (_state == AudioPermissionState.permanentlyDenied)
              FilledButton.icon(
                onPressed: _openSettings,
                icon: const Icon(Icons.settings),
                label: Text(hi ? 'सेटिंग्स खोलें' : 'Open App Settings'),
              )
            else
              FilledButton.icon(
                onPressed: _busy ? null : _handleAllow,
                icon: const Icon(Icons.verified_user_outlined),
                label: Text(
                  denied
                      ? (hi ? 'फिर से कोशिश करें' : 'Try Again')
                      : (hi ? 'परमिशन दें' : 'Allow Permission'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
