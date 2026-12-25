import 'package:flutter/material.dart';

import '../../platform_caps.dart';
import '../theme/plate_theme.dart';
import 'default_action.dart';
import 'pressable.dart';

enum PtButtonTone {
  /// Filled herb green: the one main action on a surface.
  primary,

  /// Tinted green: secondary actions that still matter.
  soft,

  /// Hairline outline.
  outline,

  /// Text only.
  ghost,

  /// Tomato: destructive.
  danger,

  /// Saffron gradient: Premium.
  premium,
}

/// The app's button. Pill shaped, squishes on press, 48 dp minimum height,
/// shows a spinner instead of the icon while [loading].
class PtButton extends StatelessWidget {
  const PtButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = PtButtonTone.primary,
    this.expand = false,
    this.loading = false,
    this.compact = false,
    this.haptic = false,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PtButtonTone tone;

  /// Fill the available width.
  final bool expand;
  final bool loading;

  /// Smaller padding for inline/card actions (still 48 dp tall).
  final bool compact;
  final bool haptic;

  /// Overrides the accent (e.g. water blue on the water card).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final enabled = onPressed != null && !loading;
    final accent = color ?? p.primary;

    Color bg;
    Color fg;
    Gradient? gradient;
    BoxBorder? border;
    switch (tone) {
      case PtButtonTone.primary:
        bg = accent;
        fg = color == null ? p.onPrimary : Colors.white;
      case PtButtonTone.soft:
        bg = color == null ? p.primarySoft : accent.withValues(alpha: 0.14);
        fg = p.isDark ? accent : _darken(accent);
      case PtButtonTone.outline:
        bg = Colors.transparent;
        fg = p.isDark ? accent : _darken(accent);
        border = Border.all(color: p.border, width: 1.5);
      case PtButtonTone.ghost:
        bg = Colors.transparent;
        fg = p.isDark ? accent : _darken(accent);
      case PtButtonTone.danger:
        bg = p.dangerSoft;
        fg = p.dangerInk;
      case PtButtonTone.premium:
        bg = p.premium;
        gradient = Pt.premiumGradient(p);
        fg = const Color(0xFF3A2606);
    }

    final desk = PlatformCaps.desktop;
    final hPad = compact ? Pt.desk(16, 14) : Pt.desk(22, 18);
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: Pt.desk(20, 18), color: fg),
        if (loading || icon != null) SizedBox(width: Pt.desk(8, 6)),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: PtText.button(
              color: fg,
            ).copyWith(fontSize: compact ? Pt.desk(14.5, 13) : Pt.desk(16, 14)),
          ),
        ),
      ],
    );

    final button = Pressable(
      onTap: enabled ? onPressed : null,
      enabled: enabled,
      haptic: haptic,
      pressedScale: 0.96,
      semanticLabel: null,
      shape: tone == PtButtonTone.primary || tone == PtButtonTone.premium
          ? PressShape.filledPill
          : PressShape.pill,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: compact ? Pt.desk(Pt.tap, 32) : Pt.desk(54, 40),
          minWidth: Pt.tap,
        ),
        child: Container(
          width: expand ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: hPad,
            vertical: Pt.desk(10, 6),
          ),
          decoration: BoxDecoration(
            color: gradient == null ? bg : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(Pt.rPill),
            border: border,
            boxShadow: tone == PtButtonTone.primary && enabled && !p.isDark
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.28),
                      blurRadius: Pt.desk(14, 8),
                      offset: Offset(0, Pt.desk(6, 3)),
                    ),
                  ]
                : null,
          ),
          child: content,
        ),
      ),
    );
    final main =
        tone == PtButtonTone.primary ||
        tone == PtButtonTone.premium ||
        tone == PtButtonTone.danger;
    return desk && main
        ? DefaultAction(onPressed: enabled ? onPressed : null, child: button)
        : button;
  }

  static Color _darken(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness * 0.78).clamp(0.0, 1.0)).toColor();
  }
}

/// Round icon button with squish feedback, a 48 dp target and a tooltip.
class PtIconButton extends StatelessWidget {
  const PtIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.background,
    this.size = 44,
    this.iconSize = 22,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  /// Null draws the default surface chip; transparent for bare glyphs.
  final Color? background;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bg = background ?? p.surface;
    final desk = PlatformCaps.desktop;
    final size = desk ? (this.size * 0.76).roundToDouble() : this.size;
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onPressed,
        enabled: onPressed != null,
        pressedScale: 0.88,
        semanticLabel: tooltip,
        shape: PressShape.pill,
        child: SizedBox(
          width: desk ? size : Pt.tap,
          height: desk ? size : Pt.tap,
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                boxShadow: bg == Colors.transparent ? null : Pt.shadow(p, 0.5),
                border: p.isDark && bg != Colors.transparent
                    ? Border.all(color: p.border)
                    : null,
              ),
              child: Icon(
                icon,
                size: desk ? (iconSize * 0.84).roundToDouble() : iconSize,
                color: color ?? p.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
