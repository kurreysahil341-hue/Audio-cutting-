import 'package:flutter/material.dart';
import '../../i18n/app_strings.dart';
import '../../services/device_audio_service.dart';
import '../../services/permission_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format_utils.dart';
import '../../widgets/app_top_header.dart';
import '../../widgets/audio_card.dart';

class SelectAudioScreen extends StatefulWidget {
  final bool isHindi;
  final List<DeviceAudioTrack> tracks;
  final bool isLoading;
  final AudioPermissionState permissionState;
  final String? playingPath;
  final VoidCallback onRefresh;
  final VoidCallback onOpenPermissions;
  final ValueChanged<String> onTogglePlayPath;
  final ValueChanged<DeviceAudioTrack> onSelectTrack;
  final bool showBack;
  final VoidCallback? onBack;

  const SelectAudioScreen({
    super.key,
    required this.isHindi,
    required this.tracks,
    required this.isLoading,
    required this.permissionState,
    required this.playingPath,
    required this.onRefresh,
    required this.onOpenPermissions,
    required this.onTogglePlayPath,
    required this.onSelectTrack,
    this.showBack = false,
    this.onBack,
  });

  @override
  State<SelectAudioScreen> createState() => _SelectAudioScreenState();
}

class _SelectAudioScreenState extends State<SelectAudioScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFormat = 'ALL'; // ALL | MP3 | WAV | M4A

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.isHindi);
    final palette = AppPalette.of(context);
    final query = _searchController.text.trim().toLowerCase();

    final filtered = widget.tracks.where((t) {
      final matchesFormat =
          _selectedFormat == 'ALL' || t.format.toUpperCase() == _selectedFormat;
      final matchesQuery = query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          t.format.toLowerCase().contains(query);
      return matchesFormat && matchesQuery;
    }).toList();

    final needsPermission =
        widget.permissionState != AudioPermissionState.granted;

    return Column(
      children: [
        AppTopHeader(
          title: s.selectAudioTitle,
          subtitle: s.selectAudioHint,
          showBack: widget.showBack,
          onBack: widget.onBack,
          trailing: Material(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            child: IconButton(
              onPressed: widget.onRefresh,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              icon: Icon(Icons.refresh_rounded, color: palette.primaryInk),
            ),
          ),
        ),

        // Permission banner if not yet granted
        if (needsPermission)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.cardPink,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_open_rounded,
                    color: palette.secondaryInk,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.permissionHeading,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onOpenPermissions,
                    child: Text(s.allowPermissionBtn),
                  ),
                ],
              ),
            ),
          ),

        // Search input
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: s.searchAudioPlaceholder,
              prefixIcon: Icon(Icons.search_rounded, color: palette.muted),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: Icon(Icons.close_rounded, color: palette.muted),
                    )
                  : null,
              filled: true,
              fillColor: palette.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),

        // Segmented format filter
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: ['ALL', 'MP3', 'WAV', 'M4A'].map((fmt) {
              final active = _selectedFormat == fmt;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Material(
                    color: active ? palette.primary : palette.surface,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => setState(() => _selectedFormat = fmt),
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        height: 40,
                        child: Center(
                          child: Text(
                            fmt == 'ALL' ? s.filterAll : fmt,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: active ? Colors.white : palette.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // Audio List / Loading / Empty
        Expanded(
          child: widget.isLoading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: palette.iconBgPurple,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Icon(
                                Icons.music_off_rounded,
                                size: 34,
                                color: palette.primaryInk,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              query.isNotEmpty
                                  ? s.noSearchResults
                                  : s.emptyDeviceAudioTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: palette.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.emptyDeviceAudioDesc,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: palette.muted,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (query.isNotEmpty)
                              OutlinedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _selectedFormat = 'ALL');
                                },
                                child: Text(s.clearSearch),
                              )
                            else
                              FilledButton.icon(
                                onPressed: needsPermission
                                    ? widget.onOpenPermissions
                                    : widget.onRefresh,
                                icon: Icon(
                                  needsPermission
                                      ? Icons.verified_user_outlined
                                      : Icons.refresh_rounded,
                                ),
                                label: Text(
                                  needsPermission
                                      ? s.allowPermissionBtn
                                      : s.selectAudioTitle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final track = filtered[index];
                        return AudioCard(
                          title: track.title,
                          metadata:
                              '${track.format} · ${track.formattedDuration} · ${formatBytes(track.sizeBytes)}',
                          isPinkAccent: index.isOdd,
                          isPlaying: widget.playingPath == track.filePath,
                          onTogglePlay: () =>
                              widget.onTogglePlayPath(track.filePath),
                          onTap: () => widget.onSelectTrack(track),
                          trailing: FilledButton.tonal(
                            onPressed: () => widget.onSelectTrack(track),
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.iconBgPurple,
                              foregroundColor: palette.primaryInk,
                              minimumSize: const Size(44, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Icon(
                              Icons.content_cut_rounded,
                              size: 18,
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
