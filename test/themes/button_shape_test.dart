import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/themes/app_theme.dart';

void main() {
  test('filled and elevated buttons are bevelled with a 4 px radius', () {
    for (final AppTheme theme in AppThemes.allThemes) {
      final ThemeData data = theme.materialTheme;
      for (final ButtonStyle? style in <ButtonStyle?>[
        data.filledButtonTheme.style,
        data.elevatedButtonTheme.style,
      ]) {
        final OutlinedBorder? shape = style?.shape?.resolve(<WidgetState>{});
        expect(shape, isA<BeveledRectangleBorder>(), reason: theme.name);
        expect(
          (shape! as BeveledRectangleBorder).borderRadius,
          const BorderRadius.all(Radius.circular(4)),
        );
      }
    }
  });
}
