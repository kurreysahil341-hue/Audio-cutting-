import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AudioCard extends StatelessWidget {
  final String title;
  final String metadata;
  final bool isPinkAccent;
  final bool isPlaying;
  final VoidCallback onTogglePlay;
  final VoidCallback? onTap;
  final Widget? leadingPrefix;
  final Widget? trailing;

  const AudioCard({
    super.key,
    required this.title,
    required this.metadata,
    this.isPinkAccent = false,
    required this.isPlaying,
    required this.onTogglePlay,
    this.onTap,
    this.leadingPrefix,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final playBg = isPlaying
        ? (isPinkAccent ? palette.secondary : palette.primary)
        : (isPinkAccent ? palette.iconBgPink : palette.iconBgPurple);
    final playFg = isPlaying
        ? (isDark ? const Color(0xFF160F24) : Colors.white)
        : (isPinkAccent ? palette.secondaryInk : palette.primaryInk);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.24)
                : const Color(0xFF5B339B).withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                if (leadingPrefix != null) ...[
                  leadingPrefix!,
                  const SizedBox(width: 4),
                ],
                Material(
                  color: playBg,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: onTogglePlay,
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 46,
                      height: 46,
                      child: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: playFg,
                        size: 26,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        metadata,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.muted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 6),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
