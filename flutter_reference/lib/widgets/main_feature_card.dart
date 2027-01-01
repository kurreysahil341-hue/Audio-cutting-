import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum FeatureCardAccent { purple, pink, lavender, rose }

class MainFeatureCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final FeatureCardAccent accent;
  final String? meta;
  final VoidCallback onTap;

  const MainFeatureCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    this.meta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bg;
    final Color iconBg;
    final Color iconFg;
    final Color arrowColor;

    switch (accent) {
      case FeatureCardAccent.purple:
        bg = palette.cardPurple;
        iconBg = palette.primary;
        iconFg = isDark ? const Color(0xFF160F24) : Colors.white;
        arrowColor = palette.primaryInk;
        break;
      case FeatureCardAccent.pink:
        bg = palette.cardPink;
        iconBg = palette.secondary;
        iconFg = isDark ? const Color(0xFF230E1A) : Colors.white;
        arrowColor = palette.secondaryInk;
        break;
      case FeatureCardAccent.lavender:
        bg = palette.surface;
        iconBg = palette.iconBgPurple;
        iconFg = palette.primaryInk;
        arrowColor = palette.primaryInk;
        break;
      case FeatureCardAccent.rose:
        bg = palette.surface;
        iconBg = palette.iconBgPink;
        iconFg = palette.secondaryInk;
        arrowColor = palette.secondaryInk;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.28)
                : const Color(0xFF5B339B).withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 132),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(icon, color: iconFg, size: 24),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: arrowColor.withValues(alpha: 0.8),
                        size: 22,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.muted,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (meta != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          meta!,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: palette.primaryInk,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
