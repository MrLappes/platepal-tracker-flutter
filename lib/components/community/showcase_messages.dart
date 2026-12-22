import 'package:platepal_tracker/l10n/app_localizations.dart';

import '../../services/community/post_payload.dart';
import '../../services/community/showcase_api.dart';

/// The text for a dish that cannot be posted as it is.
String payloadErrorMessage(AppLocalizations l10n, PostPayloadError error) =>
    switch (error) {
      PostPayloadError.emptyTitle => l10n.payloadErrEmptyTitle,
      PostPayloadError.titleTooLong => l10n.payloadErrTitleTooLong,
      PostPayloadError.captionTooLong => l10n.payloadErrCaptionTooLong,
      PostPayloadError.noIngredients => l10n.payloadErrNoIngredients,
      PostPayloadError.tooManyIngredients => l10n.payloadErrTooManyIngredients,
      PostPayloadError.containsLink => l10n.payloadErrContainsLink,
      PostPayloadError.tooLarge => l10n.payloadErrTooLarge,
      PostPayloadError.invalidText => l10n.payloadErrInvalidText,
      PostPayloadError.invalidIngredient => l10n.payloadErrInvalidIngredient,
      PostPayloadError.valueTooLarge => l10n.payloadErrValueTooLarge,
    };

/// The text for a failed community call. The server's own English message is
/// never shown; unknown codes get the generic text.
String showcaseErrorMessage(AppLocalizations l10n, Object error) {
  if (error is PostPayloadException) {
    return payloadErrorMessage(l10n, error.error);
  }
  if (error is CommunityDisabledException) return l10n.showcaseErrOff;
  if (error is! ShowcaseException) return l10n.showcaseErrGeneric;
  return switch (error.code) {
    'platepal_image_too_large' => l10n.showcaseErrImageTooLarge,
    'platepal_bad_image' => l10n.showcaseErrBadImage,
    'platepal_showcase_rate_limit' => l10n.showcaseErrRateLimit,
    'platepal_post_limit' => l10n.showcaseErrPostLimit,
    'platepal_showcase_paused' => l10n.showcaseErrPaused,
    'platepal_profile_required' => l10n.showcaseErrProfileRequired,
    'platepal_post_exists' => l10n.showcaseErrPostExists,
    'platepal_handle_taken' => l10n.showcaseErrHandleTaken,
    'platepal_bad_profile' => l10n.showcaseErrBadProfile,
    'platepal_rules_required' => l10n.showcaseErrRulesRequired,
    'platepal_email_unverified' => l10n.showcaseErrEmailUnverified,
    'platepal_login_required' => l10n.showcaseErrLoginRequired,
    'platepal_review_queue_full' => l10n.showcaseErrQueueFull,
    'platepal_bad_post' => l10n.showcaseErrBadPost,
    'platepal_showcase_off' => l10n.showcaseErrOff,
    'platepal_network' || 'platepal_timeout' => l10n.showcaseErrNetwork,
    _ => l10n.showcaseErrGeneric,
  };
}
