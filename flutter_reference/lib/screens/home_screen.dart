import 'package:flutter/material.dart';
import '../i18n/app_strings.dart';
import '../services/device_audio_service.dart';
import '../services/my_cuts_repository.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../widgets/app_logo.dart';
import '../widgets/audio_card.dart';
import '../widgets/main_feature_card.dart';

class HomeScreen extends StatelessWidget {
  final bool isHindi;
  final int savedClipsCount;
  final List<DeviceAudioTrack> recentTracks;
  final List<SavedCutClip> recentCuts;
  final String? playingPath;
  final ValueChanged<String> onTogglePlayPath;
  final VoidCallback onOpenCutAudio;
  final VoidCallback onOpenMyCuts;
  final VoidCallback onOpenJoinCuts;
  final VoidCallback onOpenRingtone;
  final VoidCallback onOpenSettings;
  final ValueChanged<DeviceAudioTrack> onOpenTrackInCutter;

  const HomeScreen({
    super.key,
    required this.isHindi,
    required this.savedClipsCount,
    required this.recentTracks,
    required this.recentCuts,
    required this.playingPath,
    required this.onTogglePlayPath,
    required this.onOpenCutAudio,
    required this.onOpenMyCuts,
    required this.onOpenJoinCuts,
    required this.onOpenRingtone,
    required this.onOpenSettings,
    required this.onOpenTrackInCutter,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(isHindi);
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clean creator header bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: palette.divider, width: 1),
                ),
              ),
              child: Text(
                s.creatorHeader,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.primaryInk,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 16),

            // Top bar: Logo + App Name + Settings Icon
            Row(
              children: [
                const AppLogo(size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.appName,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.appSubtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.28)
                            : const Color(0xFF5B339B).withValues(alpha: 0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    onPressed: onOpenSettings,
                    tooltip: s.navSettings,
                    constraints: const BoxConstraints(
                      minWidth: 46,
                      minHeight: 46,
                    ),
                    icon: Icon(
                      Icons.settings_outlined,
                      color: palette.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Greeting headline
            Text(
              s.homeGreeting,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: palette.ink,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              s.homeSubtitle,
              style: TextStyle(
                fontSize: 14,
                color: palette.muted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),

            // 2x2 Large Main Feature Cards
            Row(
              children: [
                Expanded(
                  child: MainFeatureCard(
                    title: s.featureCutTitle,
                    description: s.featureCutDesc,
                    icon: Icons.content_cut_rounded,
                    accent: FeatureCardAccent.purple,
                    onTap: onOpenCutAudio,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: MainFeatureCard(
                    title: s.featureMyCutsTitle,
                    description: s.featureMyCutsDesc,
                    icon: Icons.folder_open_rounded,
                    accent: FeatureCardAccent.pink,
                    meta: '$savedClipsCount ${s.clipsCount}',
                    onTap: onOpenMyCuts,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: MainFeatureCard(
                    title: s.featureJoinTitle,
                    description: s.featureJoinDesc,
                    icon: Icons.layers_rounded,
                    accent: FeatureCardAccent.lavender,
                    onTap: onOpenJoinCuts,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: MainFeatureCard(
                    title: s.featureRingtoneTitle,
                    description: s.featureRingtoneDesc,
                    icon: Icons.notifications_active_rounded,
                    accent: FeatureCardAccent.rose,
                    onTap: onOpenRingtone,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Recently Used Audio Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.recentAudioTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: palette.ink,
                  ),
                ),
                TextButton(
                  onPressed: onOpenCutAudio,
                  child: Text(
                    s.viewAll,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: palette.primaryInk,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (recentTracks.isEmpty && recentCuts.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.library_music_outlined,
                      size: 36,
                      color: palette.muted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.recentAudioEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: palette.muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              for (var i = 0; i < recentTracks.take(3).length; i++) ...[
                AudioCard(
                  title: recentTracks[i].title,
                  metadata:
                      '${recentTracks[i].format} · ${recentTracks[i].formattedDuration} · ${formatBytes(recentTracks[i].sizeBytes)}',
                  isPinkAccent: i.isOdd,
                  isPlaying: playingPath == recentTracks[i].filePath,
                  onTogglePlay: () => onTogglePlayPath(recentTracks[i].filePath),
                  onTap: () => onOpenTrackInCutter(recentTracks[i]),
                  trailing: IconButton(
                    onPressed: () => onOpenTrackInCutter(recentTracks[i]),
                    tooltip: s.featureCutTitle,
                    icon: Icon(
                      Icons.content_cut_rounded,
                      color: palette.primaryInk,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (recentTracks.isEmpty)
                for (var i = 0; i < recentCuts.take(3).length; i++) ...[
                  AudioCard(
                    title: recentCuts[i].name,
                    metadata:
                        '${recentCuts[i].format} · ${formatBytes(recentCuts[i].sizeBytes)}',
                    isPinkAccent: i.isOdd,
                    isPlaying: playingPath == recentCuts[i].filePath,
                    onTogglePlay: () => onTogglePlayPath(recentCuts[i].filePath),
                    onTap: onOpenMyCuts,
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ],
        ),
      ),
    );
  }
}
