import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../i18n/app_strings.dart';
import '../../services/device_audio_service.dart';
import '../../services/my_cuts_repository.dart';
import '../../services/ringtone_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format_utils.dart';
import '../../widgets/app_top_header.dart';
import '../../widgets/audio_card.dart';
import '../../widgets/dialogs.dart';

class RingtoneTargetAudio {
  final String filePath;
  final String title;
  final String format;

  const RingtoneTargetAudio({
    required this.filePath,
    required this.title,
    required this.format,
  });
}

class RingtoneScreen extends StatefulWidget {
  final bool isHindi;
  final List<SavedCutClip> myCuts;
  final List<DeviceAudioTrack> deviceTracks;
  final RingtoneTargetAudio? initialTarget;
  final String? playingPath;
  final ValueChanged<String> onTogglePlayPath;

  const RingtoneScreen({
    super.key,
    required this.isHindi,
    required this.myCuts,
    required this.deviceTracks,
    required this.initialTarget,
    required this.playingPath,
    required this.onTogglePlayPath,
  });

  @override
  State<RingtoneScreen> createState() => _RingtoneScreenState();
}

class _RingtoneScreenState extends State<RingtoneScreen>
    with WidgetsBindingObserver {
  final RingtoneService _service = RingtoneService();
  RingtoneTargetAudio? _selected;
  bool _canWrite = false;
  bool _busy = false;
  bool _showDeviceTab = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _selected = widget.initialTarget ??
        (widget.myCuts.isNotEmpty
            ? RingtoneTargetAudio(
                filePath: widget.myCuts.first.filePath,
                title: widget.myCuts.first.name,
                format: widget.myCuts.first.format,
              )
            : widget.deviceTracks.isNotEmpty
                ? RingtoneTargetAudio(
                    filePath: widget.deviceTracks.first.filePath,
                    title: widget.deviceTracks.first.title,
                    format: widget.deviceTracks.first.format,
                  )
                : null);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermission();
    }
  }

  @override
  void didUpdateWidget(covariant RingtoneScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTarget != null &&
        widget.initialTarget?.filePath != oldWidget.initialTarget?.filePath) {
      _selected = widget.initialTarget;
    }
  }

  Future<void> _checkPermission() async {
    final allowed = await _service.canWriteSettings();
    if (!mounted) return;
    setState(() => _canWrite = allowed);
  }

  Future<void> _openWriteSettingsWithGuide() async {
    final s = AppStrings(widget.isHindi);
    final proceed = await showAppConfirmDialog(
      context,
      title: s.writeSettingsFallbackTitle,
      message: s.writeSettingsFallbackSteps,
      confirmLabel: s.openSystemSettingsBtn,
      cancelLabel: s.cancelBtn,
    );
    if (!proceed || !mounted) return;
    await _service.openWriteSettings();
    if (!mounted) return;
    await _checkPermission();
  }

  Future<void> _applyTarget(RingtoneTargetType type) async {
    final s = AppStrings(widget.isHindi);
    if (_selected == null) {
      showAppToast(context, s.ringtoneNoAudio, isError: true);
      return;
    }

    if (!_canWrite) {
      setState(() {
        _statusIsError = true;
        _statusMessage = s.writeSettingsDenied;
      });
      await _openWriteSettingsWithGuide();
      return;
    }

    PickedContact? pickedContact;
    if (type == RingtoneTargetType.contact) {
      final contactPerm = await Permission.contacts.request();
      if (!contactPerm.isGranted) {
        if (!mounted) return;
        setState(() {
          _statusIsError = true;
          _statusMessage = s.hi
              ? 'कॉन्टैक्ट रिंगटोन के लिए कॉन्टैक्ट्स अनुमति आवश्यक है।'
              : 'Contacts permission is required for contact ringtones.';
        });
        return;
      }
      try {
        pickedContact = await _service.pickContact();
      } on RingtoneBridgeException catch (e) {
        if (!mounted) return;
        setState(() {
          _statusIsError = true;
          _statusMessage = e.message;
        });
        return;
      }
      if (pickedContact == null || !mounted) return;
    }

    final confirmMsg = pickedContact != null
        ? '${_selected!.title} → ${pickedContact.displayName}\n${s.ringtoneOriginalSafe}'
        : '${_selected!.title}\n${s.ringtoneOriginalSafe}';

    final confirmed = await showAppConfirmDialog(
      context,
      title: s.confirmRingtoneTitle,
      message: confirmMsg,
      confirmLabel: s.confirmRingtoneApply,
      cancelLabel: s.cancelBtn,
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      if (type == RingtoneTargetType.contact && pickedContact != null) {
        await _service.applyContactRingtone(
          filePath: _selected!.filePath,
          title: _selected!.title,
          contactLookupUri: pickedContact.lookupUri,
        );
      } else {
        await _service.applySystemRingtone(
          filePath: _selected!.filePath,
          title: _selected!.title,
          type: type,
        );
      }
      if (!mounted) return;
      setState(() {
        _statusIsError = false;
        _statusMessage = s.ringtoneAppliedSuccess;
      });
      showAppToast(context, s.ringtoneAppliedSuccess);
    } on RingtoneBridgeException catch (e) {
      if (!mounted) return;
      setState(() {
        _statusIsError = true;
        _statusMessage = e.message;
      });
      showAppToast(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.isHindi);
    final palette = AppPalette.of(context);

    return Column(
      children: [
        AppTopHeader(
          title: s.ringtoneTitle,
          subtitle: s.selectedAudioLabel,
          showBack: false,
          trailing: IconButton(
            onPressed: _checkPermission,
            icon: Icon(Icons.refresh_rounded, color: palette.primaryInk),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
            children: [
              // WRITE_SETTINGS Permission Status Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _canWrite ? palette.cardPurple : palette.cardPink,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Icon(
                      _canWrite
                          ? Icons.verified_user_rounded
                          : Icons.warning_amber_rounded,
                      color: _canWrite
                          ? palette.primaryInk
                          : palette.secondaryInk,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.writeSettingsTitle,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                          Text(
                            _canWrite
                                ? s.writeSettingsGranted
                                : s.writeSettingsDenied,
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_canWrite)
                      TextButton(
                        onPressed: _openWriteSettingsWithGuide,
                        child: Text(s.writeSettingsAction),
                      ),
                  ],
                ),
              ),

              if (_statusMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _statusIsError ? palette.errorBg : palette.successBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _statusIsError
                            ? Icons.error_outline_rounded
                            : Icons.check_circle_outline_rounded,
                        color: _statusIsError
                            ? palette.secondaryInk
                            : palette.primaryInk,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _statusMessage!,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: palette.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Selected audio highlight
              if (_selected != null) ...[
                AudioCard(
                  title: _selected!.title,
                  metadata: '${_selected!.format} · ${s.selectedAudioLabel}',
                  isPlaying: widget.playingPath == _selected!.filePath,
                  onTogglePlay: () =>
                      widget.onTogglePlayPath(_selected!.filePath),
                ),
                const SizedBox(height: 16),
              ],

              // 4 Ringtone target options
              _RingtoneOptionTile(
                icon: Icons.phone_in_talk_rounded,
                title: s.ringtonePhoneTitle,
                subtitle: s.ringtonePhoneDesc,
                isPink: false,
                enabled: !_busy && _selected != null,
                onTap: () => _applyTarget(RingtoneTargetType.phone),
              ),
              const SizedBox(height: 10),
              _RingtoneOptionTile(
                icon: Icons.notifications_active_rounded,
                title: s.ringtoneNotifTitle,
                subtitle: s.ringtoneNotifDesc,
                isPink: true,
                enabled: !_busy && _selected != null,
                onTap: () => _applyTarget(RingtoneTargetType.notification),
              ),
              const SizedBox(height: 10),
              _RingtoneOptionTile(
                icon: Icons.alarm_rounded,
                title: s.ringtoneAlarmTitle,
                subtitle: s.ringtoneAlarmDesc,
                isPink: false,
                enabled: !_busy && _selected != null,
                onTap: () => _applyTarget(RingtoneTargetType.alarm),
              ),
              const SizedBox(height: 10),
              _RingtoneOptionTile(
                icon: Icons.person_rounded,
                title: s.ringtoneContactTitle,
                subtitle: s.ringtoneContactDesc,
                isPink: true,
                enabled: !_busy && _selected != null,
                onTap: () => _applyTarget(RingtoneTargetType.contact),
              ),
              const SizedBox(height: 22),

              // Tab switcher: My Cuts vs Device Audio
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: !_showDeviceTab
                            ? palette.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => setState(() => _showDeviceTab = false),
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 42,
                            child: Center(
                              child: Text(
                                s.tabMyCuts,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: !_showDeviceTab
                                      ? Colors.white
                                      : palette.muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Material(
                        color: _showDeviceTab
                            ? palette.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => setState(() => _showDeviceTab = true),
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 42,
                            child: Center(
                              child: Text(
                                s.tabDeviceAudio,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: _showDeviceTab
                                      ? Colors.white
                                      : palette.muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (!_showDeviceTab)
                if (widget.myCuts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      s.emptyCutsTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.muted),
                    ),
                  )
                else
                  ...widget.myCuts.map((clip) {
                    final active = _selected?.filePath == clip.filePath;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AudioCard(
                        title: clip.name,
                        metadata:
                            '${clip.format} · ${formatBytes(clip.sizeBytes)}',
                        isPlaying: widget.playingPath == clip.filePath,
                        onTogglePlay: () =>
                            widget.onTogglePlayPath(clip.filePath),
                        onTap: () => setState(() {
                          _selected = RingtoneTargetAudio(
                            filePath: clip.filePath,
                            title: clip.name,
                            format: clip.format,
                          );
                        }),
                        trailing: active
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: palette.primary,
                              )
                            : null,
                      ),
                    );
                  })
              else if (widget.deviceTracks.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    s.emptyDeviceAudioTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.muted),
                  ),
                )
              else
                ...widget.deviceTracks.map((track) {
                  final active = _selected?.filePath == track.filePath;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AudioCard(
                      title: track.title,
                      metadata:
                          '${track.format} · ${track.formattedDuration}',
                      isPinkAccent: true,
                      isPlaying: widget.playingPath == track.filePath,
                      onTogglePlay: () =>
                          widget.onTogglePlayPath(track.filePath),
                      onTap: () => setState(() {
                        _selected = RingtoneTargetAudio(
                          filePath: track.filePath,
                          title: track.title,
                          format: track.format,
                        );
                      }),
                      trailing: active
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: palette.secondary,
                            )
                          : null,
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}

class _RingtoneOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isPink;
  final bool enabled;
  final VoidCallback onTap;

  const _RingtoneOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isPink,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Opacity(
      opacity: enabled ? 1.0 : 0.55,
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isPink ? palette.iconBgPink : palette.iconBgPurple,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: isPink ? palette.secondaryInk : palette.primaryInk,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: palette.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
