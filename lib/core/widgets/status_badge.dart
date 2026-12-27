import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

enum BadgeTone { success, warning, danger, info, gold, neutral }

/// Accessible status pill that always pairs color with icon + text.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
    this.compact = false,
  });

  final String label;
  final BadgeTone tone;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg, border) = switch (tone) {
      BadgeTone.success => isDark
          ? (AppTokens.emeraldBgDark, const Color(0xFF6EE7B7), AppTokens.emeraldSuccess)
          : (AppTokens.emeraldBgLight, const Color(0xFF065F46), const Color(0xFFA7F3D0)),
      BadgeTone.warning => isDark
          ? (AppTokens.amberBgDark, const Color(0xFFFCD34D), AppTokens.amberWarning)
          : (AppTokens.amberBgLight, AppTokens.amberTextLight, const Color(0xFFFDE68A)),
      BadgeTone.danger => isDark
          ? (AppTokens.roseBgDark, const Color(0xFFFDA4AF), AppTokens.roseError)
          : (AppTokens.roseBgLight, const Color(0xFF9F1239), const Color(0xFFFECDD3)),
      BadgeTone.gold => isDark
          ? (const Color(0xFF4A3B0E), AppTokens.goldLight, AppTokens.goldAccent)
          : (const Color(0xFFFBF3D5), AppTokens.goldTextLight, AppTokens.goldAccent),
      BadgeTone.info => isDark
          ? (AppTokens.navyContainerDark, const Color(0xFFBFDBFE), const Color(0xFF60A5FA))
          : (const Color(0xFFEFF6FF), AppTokens.navyPrimary, const Color(0xFFBFDBFE)),
      BadgeTone.neutral => isDark
          ? (const Color(0xFF1F2937), const Color(0xFFD1D5DB), const Color(0xFF4B5563))
          : (const Color(0xFFF3F4F6), const Color(0xFF374151), const Color(0xFFD1D5DB)),
    };

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: compact ? 3 : 5,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 13 : 15, color: fg),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 11.5 : 12.5,
                    fontWeight: FontWeight.w700,
                    color: fg,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
