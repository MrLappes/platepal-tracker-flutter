import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/community/report_sheet.dart';
import '../../components/modals/dish_log_modal.dart';
import '../../models/dish.dart';
import '../../models/showcase_post.dart';
import '../../services/community/community_store.dart';
import '../../services/community/showcase_api.dart';
import '../../services/data/dish_import_draft.dart';
import '../../services/data/platepal_share.dart';
import '../../services/storage/dish_service.dart';
import '../dish_create_screen.dart';

/// Opens [uri] outside the app. False when nothing handled it.
typedef PostUrlOpener = Future<bool> Function(Uri uri);

/// Saves the photo behind [url] on the device and returns its local path, or
/// null when it could not be fetched.
typedef PostImageSaver = Future<String?> Function(String url);

Future<bool> openExternally(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}

/// Downloads a post photo (5 MB at most) and copies it into the app's own
/// dish images, so the dish keeps it when the post is gone.
Future<String?> savePostImage(String url) async {
  final client = http.Client();
  File? temporary;
  try {
    temporary = await downloadProductImage(
      Uri.parse(url),
      temporaryDirectory: await getTemporaryDirectory(),
      client: client,
    );
    if (temporary == null) return null;
    return await persistDishImage(
      temporary,
      documentsDirectory: await getApplicationDocumentsDirectory(),
    );
  } on Object {
    return null;
  } finally {
    client.close();
    try {
      await temporary?.delete();
    } on Object {
      // The temporary copy is cleaned up with the cache anyway.
    }
  }
}

/// The post as a dish that has not been saved: only used to build the
/// "eat together" link, which carries the name, description and ingredient
/// names and nothing else.
Dish _dishForShare(ShowcasePost post) => Dish(
  id: 'post-${post.id}',
  name: post.title,
  description: post.caption,
  ingredients: post.ingredients,
  nutrition: const NutritionInfo(calories: 0, protein: 0, carbs: 0, fat: 0),
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

/// The web page that does what `platepal://create-plate` does, for devices
/// without the PlatePal app.
Uri _webCreatePlate(Uri appUri) => Uri.https(
  'use.plate-pal.de',
  '/create-plate',
  {'d': appUri.queryParameters['d']!},
);

/// Opens PlatePal with a plate form for this post (name, description and
/// ingredient names only; no values, no photo, no author). Without the app
/// the same link opens on the web.
Future<void> eatTogether(
  BuildContext context,
  ShowcasePost post, {
  PostUrlOpener opener = openExternally,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final uri = buildPlatePalCreateUri(_dishForShare(post));
  if (uri != null &&
      (await opener(uri) || await opener(_webCreatePlate(uri)))) {
    return;
  }
  messenger?.showSnackBar(
    SnackBar(content: Text(l10n.communityEatTogetherFailed)),
  );
}

enum _AgainChoice { update, addNew }

/// Adds [post] to the own dishes: opens the dish form with every ingredient
/// and amount filled in, so the user can change, delete or add before saving.
/// After the save the photo is kept on the device and the import is counted
/// once. Returns the saved dish, or null when the user left without saving.
Future<Dish?> importPost(
  BuildContext context,
  ShowcasePost post, {
  required ShowcaseApi api,
  required CommunityStore store,
  DishService? dishService,
  PostImageSaver imageSaver = savePostImage,
}) async {
  final l10n = AppLocalizations.of(context);
  final navigator = Navigator.of(context);
  final service = dishService ?? DishService();

  final previousId = await store.importedDishId(post.id);
  final previous =
      previousId == null ? null : await _dishOrNull(service, previousId);
  Dish? replaceDish;
  if (previous != null) {
    if (!context.mounted) return null;
    final choice = await showDialog<_AgainChoice>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(l10n.communityImportAgainTitle),
            content: Text(l10n.communityImportAgainText),
            actions: [
              TextButton(
                onPressed:
                    () => Navigator.pop(dialogContext, _AgainChoice.addNew),
                child: Text(l10n.communityImportAddAsNew),
              ),
              FilledButton(
                onPressed:
                    () => Navigator.pop(dialogContext, _AgainChoice.update),
                child: Text(l10n.communityImportUpdateCopy),
              ),
            ],
          ),
    );
    if (choice == null) return null;
    if (choice == _AgainChoice.update) replaceDish = previous;
  }
  if (!context.mounted) return null;

  Dish? saved;
  await navigator.push<bool>(
    MaterialPageRoute(
      builder:
          (_) => DishCreateScreenAdvanced(
            importedDraft: draftFromPost(
              post,
              attribution: l10n.communityImportAttribution(post.author.name),
            ),
            replaceDish: replaceDish,
            dishService: service,
            onDishCreated: (dish) => saved = dish,
          ),
    ),
  );
  final dish = saved;
  if (dish == null) return null;

  await store.recordImport(post.id, dish.id);
  if (previousId == null) {
    try {
      await api.markImported(post.id);
    } on Object {
      // The count is a courtesy to the author; the dish is saved either way.
    }
  }
  final photo = post.image?.full;
  if (photo != null && (dish.imageUrl == null || dish.imageUrl!.isEmpty)) {
    // In the background: a slow server must not hold the user up.
    unawaited(_attachPhoto(service, dish.id, photo, imageSaver));
  }
  return dish;
}

/// Saves the photo and adds it to the dish when it arrives, unless the dish
/// got a photo of its own meanwhile. Any failure leaves the dish as it is.
Future<void> _attachPhoto(
  DishService service,
  String dishId,
  String url,
  PostImageSaver imageSaver,
) async {
  try {
    final path = await imageSaver(url).timeout(productImageTimeout);
    if (path == null) return;
    final current = await service.getDishById(dishId);
    if (current == null || (current.imageUrl?.isNotEmpty ?? false)) return;
    await service.updateDish(current.copyWith(imageUrl: path));
  } on Object {
    // The dish stays without a photo.
  }
}

Future<Dish?> _dishOrNull(DishService service, String id) async {
  try {
    return await service.getDishById(id);
  } on Object {
    return null;
  }
}

/// Imports [post], then opens the log sheet for the saved dish.
Future<void> importAndLog(
  BuildContext context,
  ShowcasePost post, {
  required ShowcaseApi api,
  required CommunityStore store,
  DishService? dishService,
  PostImageSaver imageSaver = savePostImage,
}) async {
  final service = dishService ?? DishService();
  final dish = await importPost(
    context,
    post,
    api: api,
    store: store,
    dishService: service,
    imageSaver: imageSaver,
  );
  if (dish == null || !context.mounted) return;
  await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => DishLogModal(dish: dish, dishService: service),
  );
}

/// Reports [post]. [openedFromLink] lets the report through while the
/// community is off.
Future<void> reportPost(
  BuildContext context,
  ShowcasePost post, {
  ShowcaseApi? api,
  Future<String?> Function()? sessionToken,
  bool openedFromLink = false,
}) async {
  await showReportSheet(
    context,
    targetType: 'post',
    targetId: post.id,
    api: api,
    sessionToken: sessionToken,
    openedFromLink: openedFromLink,
  );
}
