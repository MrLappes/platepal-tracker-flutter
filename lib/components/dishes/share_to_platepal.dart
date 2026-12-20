import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/dish.dart';
import '../../services/data/platepal_share.dart';

typedef ExternalUrlOpener = Future<bool> Function(Uri uri);

Future<bool> _openExternally(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// Opens PlatePal with a plate form prefilled from [dish]; offers the Play
/// Store listing when PlatePal isn't installed. Nothing is published: the
/// user reviews the draft in PlatePal.
Future<void> shareDishToPlatePal(
  BuildContext context,
  Dish dish, {
  ExternalUrlOpener opener = _openExternally,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final uri = buildPlatePalCreateUri(dish);
  if (uri == null) {
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.screensMealsPlatePalShareFailed)),
    );
    return;
  }
  if (await opener(uri) || !context.mounted) return;
  final install =
      await showDialog<bool>(
        context: context,
        builder:
            (dialogContext) => AlertDialog(
              title: Text(l10n.screensMealsPlatePalNotInstalledTitle),
              content: Text(l10n.screensMealsPlatePalNotInstalledMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(
                    l10n.componentsChatBotProfileCustomizationDialogCancel,
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l10n.screensMealsPlatePalGetApp),
                ),
              ],
            ),
      ) ??
      false;
  if (!install) return;
  if (!await opener(platePalPlayStoreUri)) {
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.screensMealsPlatePalOpenFailed)),
    );
  }
}
