import 'package:flutter/material.dart';

/// Maps a stored Material icon [codePoint] to a compile-time constant [IconData]
/// so Flutter icon tree-shaking and static analysis remain intact.
IconData resolveLessonIcon(int codePoint) {
  switch (codePoint) {
    case 0xf49a:
      return Icons.view_quilt_outlined;
    case 0xf24f:
      return Icons.palette_outlined;
    case 0xf021e:
      return Icons.text_fields_rounded;
    case 0xf453:
      return Icons.touch_app_outlined;
    case 0xf653:
      return Icons.code_rounded;
    case 0xf02ff:
      return Icons.data_object_rounded;
    case 0xf5ca:
      return Icons.bolt_rounded;
    case 0xee36:
      return Icons.account_tree_outlined;
    case 0xf4c7:
      return Icons.widgets_outlined;
    case 0xf157:
      return Icons.layers_outlined;
    case 0xf564:
      return Icons.animation_rounded;
    case 0xf01b5:
      return Icons.speed_rounded;
    case 0xee81:
      return Icons.architecture_outlined;
    case 0xf0204:
      return Icons.sync_alt_rounded;
    case 0xef04:
      return Icons.bug_report_outlined;
    default:
      return Icons.auto_stories_outlined;
  }
}
