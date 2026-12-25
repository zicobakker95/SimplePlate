import 'package:flutter/material.dart';

import '../../platform_caps.dart';
import '../theme/plate_theme.dart';

/// Mac only: the shape of the wash under the pointer and of the focus ring.
@immutable
class PressShape {
  const PressShape({
    this.radius = Pt.rSm,
    this.inset = EdgeInsets.zero,
    this.ringGap = 0,
    this.filled = false,
  });

  /// Buttons and chips: the ring sits around them, with air in between.
  static const pill = PressShape(radius: Pt.rPill, ringGap: 2);

  /// The same on a strong colour, where a dark wash would look dirty.
  static const filledPill = PressShape(
    radius: Pt.rPill,
    ringGap: 2,
    filled: true,
  );

  /// Rows that run from edge to edge in a card: a highlight of their own,
  /// clear of the card's rounded corners.
  static const row = PressShape(
    radius: 10,
    inset: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
  );

  final double radius;
  final EdgeInsets inset;

  /// How far outside the shape the focus ring is drawn; 0 keeps it inside.
  final double ringGap;

  /// Lightens instead of darkens under the pointer.
  final bool filled;
}

/// Tap feedback used everywhere: the child squishes while pressed and
/// springs back on release. Feedback starts on pointer-down so taps feel
/// instant; [onTap] fires on release as usual.
///
/// On the Mac it is also what a mouse and a keyboard expect: a hand, a wash
/// under the pointer, a stop for Tab with a ring around it, Space and Return
/// to press it, and the right mouse button for a menu.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.onContextMenu,
    this.pressedScale = 0.96,
    this.haptic = false,
    this.enabled = true,
    this.behavior = HitTestBehavior.opaque,
    this.semanticLabel,
    this.button = true,
    this.shape = const PressShape(),
    this.focusNode,
    this.canFocus = true,
    this.onHover,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Mac only: right-click or Control-click, with the place it happened.
  /// Without it a right-click does what [onLongPress] does.
  final ValueChanged<Offset>? onContextMenu;
  final double pressedScale;

  /// Light selection click on press (logging actions only).
  final bool haptic;
  final bool enabled;
  final HitTestBehavior behavior;
  final String? semanticLabel;

  /// Announce as a button (off for rows that carry their own semantics).
  final bool button;

  /// Mac only.
  final PressShape shape;
  final FocusNode? focusNode;

  /// Mac only: off for a mouse shortcut to something the keyboard already
  /// reaches in another way.
  final bool canFocus;

  /// Mac only: the pointer or the keyboard focus came or went.
  final ValueChanged<bool>? onHover;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _hover = false;
  bool _focus = false;

  bool get _active =>
      widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  void _set(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  void _pointed({bool? hover, bool? focus}) {
    if (!mounted) return;
    final before = _hover || _focus;
    setState(() {
      _hover = hover ?? _hover;
      _focus = focus ?? _focus;
    });
    if (before != (_hover || _focus)) widget.onHover?.call(_hover || _focus);
  }

  void _activate() {
    if (!_active) return;
    (widget.onTap ?? widget.onLongPress)?.call();
  }

  void _contextMenu(TapUpDetails d) {
    final menu = widget.onContextMenu;
    menu != null ? menu(d.globalPosition) : widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    final desk = PlatformCaps.desktop;
    final still = context.reduceMotion;
    // A pointer needs less of a push than a thumb, which covers what it hits.
    final scale = desk
        ? 1 - (1 - widget.pressedScale) * 0.5
        : widget.pressedScale;
    final menu =
        desk &&
        widget.enabled &&
        (widget.onContextMenu != null || widget.onLongPress != null);
    Widget child = AnimatedScale(
      scale: _down && !still ? scale : 1,
      duration: _down ? const Duration(milliseconds: 80) : Pt.base,
      curve: _down ? Curves.easeOut : Pt.spring,
      child: AnimatedOpacity(
        opacity: widget.enabled ? 1 : 0.45,
        duration: Pt.fast,
        child: desk ? _pointerLook(context) : widget.child,
      ),
    );
    child = GestureDetector(
      behavior: widget.behavior,
      onTapDown: _active
          ? (_) {
              _set(true);
              if (widget.haptic) Haptics.selection();
            }
          : null,
      onTapUp: _active ? (_) => _set(false) : null,
      onTapCancel: _active ? () => _set(false) : null,
      onTap: widget.enabled ? widget.onTap : null,
      onLongPress: widget.enabled && !desk ? widget.onLongPress : null,
      onSecondaryTapUp: menu ? _contextMenu : null,
      child: child,
    );
    if (desk) {
      child = FocusableActionDetector(
        enabled: _active,
        focusNode: widget.focusNode,
        mouseCursor: _active ? SystemMouseCursors.click : MouseCursor.defer,
        descendantsAreFocusable: true,
        onShowHoverHighlight: (v) => _pointed(hover: v),
        onShowFocusHighlight: (v) => _pointed(focus: v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
        },
        child: child,
      );
      if (!widget.canFocus) child = ExcludeFocus(child: child);
    }
    return Semantics(
      button: widget.button,
      enabled: _active,
      label: widget.semanticLabel,
      child: child,
    );
  }

  Widget _pointerLook(BuildContext context) {
    final p = context.pal;
    final wash = !_active
        ? 0.0
        : _down
        ? 1.0
        : _hover
        ? 0.6
        : 0.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: wash),
      duration: Pt.fast,
      child: widget.child,
      builder: (context, t, child) => CustomPaint(
        foregroundPainter: _PointerPainter(
          shape: widget.shape,
          wash: widget.shape.filled
              ? Colors.white.withValues(alpha: 0.2 * t)
              : p.text.withValues(alpha: (p.isDark ? 0.09 : 0.075) * t),
          ring: _focus ? p.primary : null,
        ),
        child: child,
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  _PointerPainter({
    required this.shape,
    required this.wash,
    required this.ring,
  });

  final PressShape shape;
  final Color wash;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final box = shape.inset.deflateRect(Offset.zero & size);
    final radius = shape.radius.clamp(0.0, box.shortestSide / 2);
    if (wash.a > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, Radius.circular(radius)),
        Paint()..color = wash,
      );
    }
    final ring = this.ring;
    if (ring == null) return;
    const width = 2.0;
    final out = shape.ringGap > 0 ? shape.ringGap + width / 2 : -width / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        box.inflate(out),
        Radius.circular((radius + out).clamp(0, double.infinity)),
      ),
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_PointerPainter old) =>
      old.wash != wash || old.ring != ring || old.shape != shape;
}
