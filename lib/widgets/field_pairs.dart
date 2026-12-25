import 'package:flutter/material.dart';

import '../platform_caps.dart';

/// Short number fields: under each other on a phone, in pairs in a window
/// with room for it. A last one without a partner gets the whole row.
class FieldPairs extends StatelessWidget {
  const FieldPairs(this.fields, {super.key});
  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: fields,
    );
    if (!PlatformCaps.desktop) return column;
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 270
          ? column
          : Column(
              children: [
                for (var i = 0; i < fields.length; i += 2)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: fields[i]),
                      if (i + 1 < fields.length) ...[
                        const SizedBox(width: 12),
                        Expanded(child: fields[i + 1]),
                      ],
                    ],
                  ),
              ],
            ),
    );
  }
}
