import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/widgets/brand/tilli.dart';

/// A snack bar for a happy moment (import finished, account created) with a
/// small Tilli next to the message. Never for errors with data at risk,
/// allergens, weight, AI notices or legal text.
SnackBar tilliSnackBar(
  String message, {
  TilliPose pose = TilliPose.cheer,
  Duration? duration,
}) {
  return SnackBar(
    duration: duration ?? const Duration(seconds: 4),
    content: Row(
      children: <Widget>[
        Tilli(pose: pose, size: 44, animate: false),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
      ],
    ),
  );
}
