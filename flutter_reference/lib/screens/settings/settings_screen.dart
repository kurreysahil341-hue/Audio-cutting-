import 'package:flutter/material.dart';
import '../../i18n/app_strings.dart';
import '../../services/permission_service.dart';
import '../../services/storage_path_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_top_header.dart';

class SettingsScreen extends StatelessWidget {
  final bool isHindi;
  final bool isDarkMode;
  final String saveLocationId;
  final AudioPermissionState permissionState;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<String> onSaveLocationChanged;
  final VoidCallback onOpenPermissions;

  const SettingsScreen({
    super.key,
    required this.isHindi,
    required this.isDarkMode,
    required this.saveLocationId,
    required this.permissionState,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onSaveLocationChanged,
    required this.onOpenPermissions,
  });

  void _showInfo(BuildContext context, String title, String body) {
    final s = AppStrings(isHindi);
    final palette = AppPalette.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w800, color: palette.ink),
        ),
        content: Text(body, style: TextStyle(color: palette.muted, height: 1.5)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.closeBtn),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(isHindi);
    final palette = AppPalette.of(context);

    final permLabel = switch (permissionState) {
      AudioPermissionState.granted => s.permissionStatusGranted,
      AudioPermissionState.denied ||
      AudioPermissionState.permanentlyDenied =>
        s.permissionStatusDenied,
      AudioPermissionState.unknown => s.permissionStatusUnknown,
    };

    return Scaffold(
      body: Column(
        children: [
          AppTopHeader(title: s.settingsTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _SectionLabel(s.settingsAppearanceSection),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: Icon(
                          Icons.translate_rounded,
                          color: palette.primaryInk,
                        ),
                        title: Text(
                          s.languageLabel,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          isHindi ? 'हिंदी' : 'English',
                          style: TextStyle(color: palette.muted),
                        ),
                        value: isHindi,
                        onChanged: onLanguageChanged,
                      ),
                      Divider(color: palette.divider, height: 1),
                      SwitchListTile(
                        secondary: Icon(
                          isDarkMode
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: palette.secondaryInk,
                        ),
                        title: Text(
                          s.themeLabel,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          isDarkMode ? s.darkMode : s.lightMode,
                          style: TextStyle(color: palette.muted),
                        ),
                        value: isDarkMode,
                        onChanged: onThemeChanged,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                _SectionLabel(s.settingsStorageSection),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.saveLocationLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _locationOption(
                        context,
                        id: 'music',
                        label: s.locationMusic,
                        path: StoragePathService.displayPathForId('music'),
                      ),
                      _locationOption(
                        context,
                        id: 'ringtones',
                        label: s.locationRingtones,
                        path: StoragePathService.displayPathForId('ringtones'),
                      ),
                      _locationOption(
                        context,
                        id: 'downloads',
                        label: s.locationDownloads,
                        path: StoragePathService.displayPathForId('downloads'),
                      ),
                      Divider(color: palette.divider, height: 18),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.verified_user_outlined,
                          color: palette.primaryInk,
                        ),
                        title: Text(
                          s.permissionRowLabel,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(permLabel),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: onOpenPermissions,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                _SectionLabel(s.settingsInfoSection),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.info_outline_rounded,
                          color: palette.primaryInk,
                        ),
                        title: Text(
                          s.aboutAppLabel,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            _showInfo(context, s.aboutAppLabel, s.aboutAppBody),
                      ),
                      Divider(color: palette.divider, height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.shield_outlined,
                          color: palette.secondaryInk,
                        ),
                        title: Text(
                          s.privacyLabel,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            _showInfo(context, s.privacyLabel, s.privacyBody),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationOption(
    BuildContext context, {
    required String id,
    required String label,
    required String path,
  }) {
    final palette = AppPalette.of(context);
    final selected = saveLocationId == id;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        selected
            ? Icons.radio_button_checked_rounded
            : Icons.radio_button_unchecked_rounded,
        color: selected ? palette.primary : palette.muted,
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        path,
        style: TextStyle(fontSize: 12, color: palette.muted),
      ),
      onTap: () => onSaveLocationChanged(id),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: palette.primaryInk,
        ),
      ),
    );
  }
}
