import 'package:flutter/material.dart';

import '../ui/kit.dart';

/// A row with a time that opens a time picker.
class TimeTile extends StatelessWidget {
  const TimeTile({
    super.key,
    required this.title,
    required this.time,
    required this.onTap,
    this.semanticLabel,
  });

  final String title;
  final TimeOfDay time;
  final VoidCallback onTap;

  /// Read aloud instead of [title], where that says too little.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final tile = PtTile(
      leading: IconBadge(Icons.access_time_rounded, color: p.primary, size: 40),
      title: title,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: p.primarySoft,
          borderRadius: BorderRadius.circular(Pt.rPill),
        ),
        child: Text(
          time.format(context),
          style: PtText.number(16, color: p.primary),
        ),
      ),
      onTap: onTap,
    );
    final label = semanticLabel;
    if (label == null) return tile;
    return Semantics(
      button: true,
      label: label,
      value: time.format(context),
      onTap: onTap,
      excludeSemantics: true,
      child: tile,
    );
  }
}
