import 'package:flutter/material.dart';

import '../theme/plate_theme.dart';

/// One line of a [showPtMenu]; null in the list draws a divider.
class PtMenuItem {
  const PtMenuItem(
    this.label, {
    required this.icon,
    required this.onSelected,
    this.destructive = false,
    this.checked = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onSelected;
  final bool destructive;

  /// Where this already is; shown with a tick and does nothing.
  final bool checked;
}

/// The menu under the right mouse button, at [position] in the window.
Future<void> showPtMenu(
  BuildContext context,
  Offset position,
  List<PtMenuItem?> items,
) async {
  final p = context.pal;
  final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
  final at = overlay.globalToLocal(position);
  final chosen = await showMenu<PtMenuItem>(
    context: context,
    position: RelativeRect.fromLTRB(
      at.dx,
      at.dy,
      overlay.size.width - at.dx,
      overlay.size.height - at.dy,
    ),
    constraints: const BoxConstraints(minWidth: 190, maxWidth: 320),
    popUpAnimationStyle: AnimationStyle.noAnimation,
    items: [
      for (final item in items)
        if (item == null)
          const PopupMenuDivider(height: 9)
        else
          PopupMenuItem(
            value: item,
            height: 32,
            enabled: !item.checked,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(
                  item.checked ? Icons.check_rounded : item.icon,
                  size: 16,
                  color: item.destructive ? p.dangerInk : p.textMuted,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PtText.small(
                      color: item.destructive
                          ? p.dangerInk
                          : item.checked
                          ? p.textMuted
                          : p.text,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
    ],
  );
  chosen?.onSelected();
}
