import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.34),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF9F77E3), Color(0xFFE86CA6)]
              : const [Color(0xFF8B5FD6), Color(0xFFE05697)],
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.4)
                : const Color(0xFF8B5FD6).withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _bar(size * 0.085, size * 0.22, 0.88),
            SizedBox(width: size * 0.055),
            _bar(size * 0.085, size * 0.48, 1.0),
            SizedBox(width: size * 0.055),
            _bar(size * 0.085, size * 0.32, 0.92),
            SizedBox(width: size * 0.055),
            _bar(size * 0.085, size * 0.56, 1.0),
            SizedBox(width: size * 0.055),
            _bar(size * 0.075, size * 0.16, 0.72),
          ],
        ),
      ),
    );
  }

  Widget _bar(double width, double height, double opacity) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(width),
      ),
    );
  }
}
