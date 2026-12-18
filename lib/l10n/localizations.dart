import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

/// Localization delegates for [MaterialApp] from `material_ui`.
///
/// The generated `AppLocalizations.localizationsDelegates` still references the
/// deprecated `flutter_localizations` delegates; keep app and tests on the
/// `material_ui` delegates explicitly so `flutter gen-l10n` can be re-run
/// without breaking localizations.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];
