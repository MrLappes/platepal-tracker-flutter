import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/themes/app_theme.dart';

double _ratio(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final List<AppTheme> themes = <AppTheme>[
    ...AppThemes.allThemes,
    AppThemes.oceanic.toDark(),
    AppThemes.forest.toDark(),
    AppThemes.platePal.toDark(),
    AppThemes.dark.toLight(),
  ];

  for (final AppTheme theme in themes) {
    group('${theme.name} ${theme.isDark ? 'dark' : 'light'}', () {
      final AppThemeColors c = theme.colors;
      final Map<String, Color> texts = <String, Color>{
        'text': c.text,
        'success': c.success,
        'warning': c.warning,
        'error': c.error,
      };
      for (final MapEntry<String, Color> e in texts.entries) {
        for (final MapEntry<String, Color> bg
            in <String, Color>{
              'background': c.background,
              'card': c.card,
            }.entries) {
          test('${e.key} on ${bg.key} reaches AA', () {
            expect(_ratio(e.value, bg.value), greaterThanOrEqualTo(4.5));
          });
        }
      }
      test('button label on primary reaches AA', () {
        final Color on = theme.materialTheme.colorScheme.onPrimary;
        expect(_ratio(on, c.primary), greaterThanOrEqualTo(4.5));
      });
      test('input outline reaches 3:1 on the surface', () {
        final Color outline =
            (theme.materialTheme.inputDecorationTheme.enabledBorder!
                    as OutlineInputBorder)
                .borderSide
                .color;
        expect(_ratio(outline, c.card), greaterThanOrEqualTo(3.0));
      });
    });
  }

  test('dark primary is readable on the near-black background', () {
    expect(
      _ratio(AppThemes.dark.colors.primary, AppThemes.dark.colors.background),
      greaterThan(10),
    );
  });

  test('macro colours reach AA on their surfaces', () {
    for (final (MacroColors m, AppTheme t) in <(MacroColors, AppTheme)>[
      (MacroColors.dark, AppThemes.dark),
      (MacroColors.light, AppThemes.light),
    ]) {
      for (final Color macro in <Color>[
        m.calories,
        m.protein,
        m.carbs,
        m.fat,
        m.fiber,
      ]) {
        expect(_ratio(macro, t.colors.card), greaterThanOrEqualTo(4.5));
      }
    }
  });
}
