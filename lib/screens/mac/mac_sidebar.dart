import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../services/subscription_service.dart';
import '../../ui/kit.dart';
import '../premium/premium_screen.dart';
import 'mac_desk.dart';

const kMacSidebar = 208.0;

/// What is left of it in a narrow window.
const kMacIconBar = 72.0;

/// The sections of the app down the left side of the Mac window; icons only
/// when [compact].
class MacSidebar extends StatelessWidget {
  const MacSidebar({super.key, required this.desk, required this.compact});

  final MacDesk desk;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final l10n = context.l10n;
    Widget section(
      MacSection section,
      IconData icon,
      IconData selected,
      String label,
      String key,
    ) => ListenableBuilder(
      listenable: desk,
      builder: (context, _) {
        final on = desk.section == section;
        return _SidebarRow(
          icon: on ? selected : icon,
          label: label,
          shortcut: key,
          selected: on,
          compact: compact,
          onTap: () => desk.open(section),
        );
      },
    );

    return Container(
      width: compact ? kMacIconBar : kMacSidebar,
      decoration: BoxDecoration(
        color: p.bgDeep,
        border: BorderDirectional(end: BorderSide(color: p.border)),
      ),
      child: FocusTraversalGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The window buttons are here.
            const SizedBox(height: 44),
            _AppMark(compact: compact),
            const SizedBox(height: 18),
            section(
              MacSection.today,
              Icons.restaurant_menu_outlined,
              Icons.restaurant_menu_rounded,
              l10n.navToday,
              '⌘1',
            ),
            section(
              MacSection.history,
              Icons.calendar_month_outlined,
              Icons.calendar_month_rounded,
              l10n.navHistory,
              '⌘2',
            ),
            section(
              MacSection.goals,
              Icons.flag_outlined,
              Icons.flag_rounded,
              l10n.navGoals,
              '⌘3',
            ),
            const Spacer(),
            ListenableBuilder(
              listenable: SubscriptionService.instance,
              builder: (context, _) => SubscriptionService.instance.isPremium
                  ? const SizedBox.shrink()
                  : _SidebarRow(
                      icon: Icons.workspace_premium_outlined,
                      label: l10n.premiumTag,
                      color: p.premiumInk,
                      compact: compact,
                      onTap: () =>
                          PremiumScreen.show(context, source: 'sidebar'),
                    ),
            ),
            section(
              MacSection.settings,
              Icons.settings_outlined,
              Icons.settings_rounded,
              l10n.macSettings,
              '⌘,',
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _AppMark extends StatelessWidget {
  const _AppMark({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final mark = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        'assets/icon/icon.png',
        width: 30,
        height: 30,
        cacheWidth: 120,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
    if (compact) return Center(child: mark);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          mark,
          const SizedBox(width: 10),
          Expanded(
            child: OneLine(
              'PlateSimple',
              style: PtText.headline(color: context.pal.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarRow extends StatelessWidget {
  const _SidebarRow({
    required this.icon,
    required this.label,
    required this.compact,
    required this.onTap,
    this.selected = false,
    this.shortcut,
    this.color,
  });

  final IconData icon;
  final String label;
  final bool compact;
  final VoidCallback onTap;
  final bool selected;
  final String? shortcut;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ink = selected ? p.primary : color ?? p.text;
    final row = Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        pressedScale: 0.98,
        shape: const PressShape(radius: 10),
        child: AnimatedContainer(
          duration: Pt.fast,
          constraints: const BoxConstraints(minHeight: 36),
          padding: compact
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? p.primarySoft
                : p.primarySoft.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(10),
          ),
          child: compact
              ? Icon(icon, size: 20, color: ink)
              : Row(
                  children: [
                    Icon(
                      icon,
                      size: 19,
                      color: selected ? p.primary : color ?? p.textMuted,
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: PtText.body(
                          color: ink,
                          weight: selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (shortcut != null)
                      ExcludeSemantics(
                        child: Text(
                          shortcut!,
                          style: PtText.tiny(color: p.textFaint),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 10, vertical: 1),
      child: compact
          ? Tooltip(
              message: [label, ?shortcut].join('  '),
              excludeFromSemantics: true,
              child: row,
            )
          : row,
    );
  }
}
