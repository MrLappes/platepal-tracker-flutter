import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/chat_message.dart';
import '../../models/chat_profile.dart';
import '../../models/dish_models.dart';
import '../../models/dish.dart';
import '../../models/user_ingredient.dart';
import '../../services/storage/dish_service.dart';
import '../../services/chat/openai_service.dart' show ChatErrorKind;
import '../../utils/number_parsing.dart';
import '../ai/ai_notice.dart';
import '../ai/report_ai_sheet.dart';
import '../modals/dish_log_modal.dart';
import 'agent_steps_modal.dart';
import 'dish_suggestion_card.dart';
import 'meal_log_proposal_card.dart';
import 'meal_plan_proposal_card.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onRetry;
  final ChatUserProfile? userProfile;
  final ChatBotProfile? botProfile;

  /// Persists that the user logged or dismissed a proposal card.
  final void Function(int index, String status)? onMealLogProposalStatusChanged;
  final void Function(int index, String status)?
  onMealPlanProposalStatusChanged;

  const MessageBubble({
    super.key,
    required this.message,
    this.onRetry,
    this.userProfile,
    this.botProfile,
    this.onMealLogProposalStatusChanged,
    this.onMealPlanProposalStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context);
    final isUser = message.isFromUser;
    final isDark =
        theme.brightness ==
        Brightness.dark; // Determine alignment and layout based on sender
    final avatar = _buildAvatar(context, theme, isUser);
    final nameAndTime = Expanded(
      child: Row(
        children: [
          Text(
            isUser
                ? (userProfile?.username ??
                    localizations.componentsChatMessageBubbleYou)
                : (botProfile?.name ??
                    localizations.componentsChatMessageBubbleAssistant),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (!isUser) ...[
            const SizedBox(width: 4),
            Text(
              localizations.componentsChatMessageBubbleBotTag,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const Spacer(),
          Text(
            _formatTime(context, message.timestamp),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    ); // Bubble content
    final bubble = Container(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 16),
      decoration: BoxDecoration(
        gradient: _getMessageGradient(isUser, isDark, theme),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.05),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () => _handleMessageTap(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.hasImage) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildImageWidget(
                  message.imageUrl!,
                  theme,
                  localizations.componentsChatChatInputImageAttached,
                ),
              ),
              const SizedBox(height: 12),
            ],
            GestureDetector(
              onLongPress:
                  () =>
                      isUser
                          ? _copyToClipboard(context, message.content)
                          : _showAssistantActions(context),
              child: SelectableText(
                message.content,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: _getTextColor(isUser, isDark, theme),
                  height: 1.4,
                ),
              ),
            ),
            if (isUser && _hasUserIngredients()) ...[
              const SizedBox(height: 12),
              _buildUserIngredientsDisplay(context, theme),
            ],
            if (!isUser && _hasModifications()) ...[
              const SizedBox(height: 8),
              _buildModificationHint(context, theme),
            ],
            if (message.isSending || message.hasFailed) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.isSending) ...[
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      localizations.componentsChatMessageBubbleSending,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ] else if (message.hasFailed) ...[
                    Flexible(child: _buildFailureActions(context, theme)),
                  ],
                ],
              ),
            ],
            for (final note in _responseNotes(localizations)) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    AppIcons.info,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      note,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (!isUser && _hasAgentMetadata()) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.thought,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      localizations
                          .componentsChatMessageBubbleTapToViewAgentSteps,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!isUser && _hasDishes()) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                      isDark
                          ? theme.colorScheme.surfaceContainer
                          : theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          AppIcons.plate,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          localizations
                              .componentsChatMessageBubbleSuggestedDishes,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._buildDishCards(context),
                  ],
                ),
              ),
            ],
            if (!isUser)
              for (final (index, proposal) in _mealLogProposals().indexed) ...[
                const SizedBox(height: 12),
                MealLogProposalCard(
                  key: ValueKey('${message.id}-proposal-$index'),
                  proposal: proposal,
                  status: _mealLogProposalStatus(index),
                  onStatusChanged:
                      (status) =>
                          onMealLogProposalStatusChanged?.call(index, status),
                ),
              ],
            if (!isUser)
              for (final (index, proposal) in _proposals(
                'mealPlanProposals',
              ).indexed) ...[
                const SizedBox(height: 12),
                MealPlanProposalCard(
                  key: ValueKey('${message.id}-plan-$index'),
                  proposal: proposal,
                  status: _proposalStatus('mealPlanProposalStatus', index),
                  onStatusChanged:
                      (status) =>
                          onMealPlanProposalStatusChanged?.call(index, status),
                  onOpenPlan: () => context.push('/meal-plan'),
                ),
              ],
            if (!isUser && _hasRecommendation()) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                      isDark
                          ? theme.colorScheme.secondaryContainer
                          : theme.colorScheme.secondaryContainer.withValues(
                            alpha: 0.3,
                          ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.secondary.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          AppIcons.lightbulb,
                          size: 18,
                          color: theme.colorScheme.secondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          localizations
                              .componentsChatMessageBubbleRecommendation,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getRecommendationText(context),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!isUser) ...[
              const SizedBox(height: 8),
              AiGeneratedLabel(
                trailing: IconButton(
                  tooltip: localizations.componentsAiReportTooltip,
                  iconSize: 18,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: Icon(
                    AppIcons.flag,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () => _reportMessage(context),
                ),
              ),
            ],
          ],
        ),
      ),
    ); // Layout: both user and bot messages are left-aligned
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name/time row with space for avatar
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 52), // Space for avatar
              nameAndTime,
            ],
          ),
          // Bubble with avatar overlay
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.8,
                ),
                margin: const EdgeInsets.only(left: 18),
                child: bubble,
              ),
              Positioned(top: -35, left: 0, child: avatar),
            ],
          ),
        ],
      ),
    );
  }

  /// Get gradient colors for message bubble based on user type, theme, and current theme colors
  LinearGradient _getMessageGradient(
    bool isUser,
    bool isDark,
    ThemeData theme,
  ) {
    if (isUser) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors:
            isDark
                ? [
                  // Dark theme user gradients - based on current theme's primary color
                  theme.colorScheme.primary.withValues(alpha: 0.3),
                  theme.colorScheme.primary.withValues(alpha: 0.2),
                ]
                : [
                  // Light theme user gradients - softer primary colors
                  theme.colorScheme.primary.withValues(alpha: 0.1),
                  theme.colorScheme.primary.withValues(alpha: 0.05),
                ],
      );
    } else {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors:
            isDark
                ? [
                  // Dark theme bot gradients
                  theme.colorScheme.surfaceContainer,
                  theme.colorScheme.surfaceContainerHigh,
                ]
                : [
                  // Light theme bot gradients
                  Colors.white,
                  theme.colorScheme.surfaceContainerLow,
                ],
      );
    }
  }

  /// Get text color based on message type and theme
  Color _getTextColor(bool isUser, bool isDark, ThemeData theme) {
    if (isUser) {
      return isDark
          ? Colors.white.withValues(alpha: 0.95)
          : theme.colorScheme.onSurface;
    } else {
      return theme.colorScheme.onSurface;
    }
  }

  /// Handle message tap for agent steps
  void _handleMessageTap(BuildContext context) {
    if (!message.isFromUser && _hasAgentMetadata()) {
      showDialog(
        context: context,
        builder: (context) => AgentStepsModal(metadata: message.metadata!),
      );
    }
  }

  void _reportMessage(BuildContext context) {
    showReportAiSheet(
      context,
      messageText: message.content,
      requestId: message.requestId,
      model: message.model,
    );
  }

  /// Long-press menu on an AI answer: copy or report it.
  void _showAssistantActions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder:
          (sheetContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(AppIcons.copy),
                  title: Text(l10n.componentsAiMenuCopy),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _copyToClipboard(context, message.content);
                  },
                ),
                ListTile(
                  leading: const Icon(AppIcons.flag),
                  title: Text(l10n.componentsAiReportTitle),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _reportMessage(context);
                  },
                ),
              ],
            ),
          ),
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).componentsChatMessageBubbleMessageCopied,
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatTime(BuildContext context, DateTime dateTime) {
    final localizations = AppLocalizations.of(context);
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(dateTime),
        alwaysUse24HourFormat: MediaQuery.of(context).alwaysUse24HourFormat,
      );
    } else if (difference.inDays == 1) {
      return localizations.componentsChatMessageBubbleYesterday;
    } else {
      return DateFormat.MMMd(localizations.localeName).format(dateTime);
    }
  }

  /// Why the message failed, Retry, and for key problems a settings shortcut.
  Widget _buildFailureActions(BuildContext context, ThemeData theme) {
    final localizations = AppLocalizations.of(context);
    final kind =
        ChatErrorKind.values.asNameMap()[message.metadata?['errorKind']];
    final guidance = switch (kind) {
      ChatErrorKind.auth => localizations.componentsChatMessageBubbleErrorAuth,
      ChatErrorKind.rateLimit =>
        localizations.componentsChatMessageBubbleErrorRateLimit,
      ChatErrorKind.budget =>
        localizations.componentsChatMessageBubbleErrorBudget,
      ChatErrorKind.network =>
        localizations.componentsChatMessageBubbleErrorNetwork,
      ChatErrorKind.server =>
        localizations.componentsChatMessageBubbleErrorServer,
      ChatErrorKind.keyUnreadable =>
        localizations.componentsChatMessageBubbleErrorKeyUnreadable,
      ChatErrorKind.emailUnverified =>
        localizations.componentsChatMessageBubbleErrorEmailUnverified,
      ChatErrorKind.consentRequired =>
        localizations.componentsChatMessageBubbleErrorConsentRequired,
      ChatErrorKind.unknown =>
        localizations.componentsChatMessageBubbleErrorUnknown,
      null => null, // History saved before error kinds existed.
    };
    final opensKeySettings =
        kind == ChatErrorKind.auth ||
        kind == ChatErrorKind.keyUnreadable ||
        kind == ChatErrorKind.budget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (guidance != null) ...[
          Text(
            guidance,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            TextButton.icon(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(AppIcons.refresh, size: 14),
              label: Text(
                localizations.componentsChatMessageBubbleRetryMessage,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onError,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (kind == ChatErrorKind.emailUnverified)
              TextButton.icon(
                onPressed: () => context.push('/settings/account'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                icon: const Icon(AppIcons.mailUnread, size: 14),
                label: Text(
                  localizations.componentsChatMessageBubbleOpenAccount,
                ),
              ),
            if (opensKeySettings)
              TextButton.icon(
                onPressed: () => context.push('/settings/api-key'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                icon: const Icon(AppIcons.key, size: 14),
                label: Text(
                  localizations.componentsChatMessageBubbleOpenApiKeySettings,
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Localized notes for assistant answers built from incomplete data.
  List<String> _responseNotes(AppLocalizations localizations) {
    final notes = message.metadata?['responseNotes'];
    if (message.isFromUser || notes is! List) return const [];
    return [
      if (notes.contains('contextIncomplete'))
        localizations.componentsChatMessageBubbleNoteContextIncomplete,
      if (notes.contains('imageNotAnalyzed'))
        localizations.componentsChatMessageBubbleNoteImageNotAnalyzed,
    ];
  }

  /// Check if this message has agent processing metadata
  bool _hasAgentMetadata() {
    return message.metadata != null &&
        (message.metadata!['mode'] == 'full_agent_pipeline' ||
            message.metadata!['mode'] == 'autonomous_verification_pipeline');
  }

  /// Check if this message has processed dishes
  bool _hasDishes() {
    final dishesProcessedRaw = message.metadata?['dishesProcessed'];
    if (dishesProcessedRaw == null ||
        dishesProcessedRaw is! Map<String, dynamic>) {
      return false;
    }

    final validatedDishes = dishesProcessedRaw['validatedDishes'];
    return validatedDishes is List && validatedDishes.isNotEmpty;
  }

  List<Map<String, dynamic>> _mealLogProposals() {
    final proposals = message.metadata?['mealLogProposals'];
    if (proposals is! List) return const [];
    return [
      for (final proposal in proposals)
        if (proposal is Map) Map<String, dynamic>.from(proposal),
    ];
  }

  List<Map<String, dynamic>> _proposals(String key) {
    final proposals = message.metadata?[key];
    if (proposals is! List) return const [];
    return [
      for (final proposal in proposals)
        if (proposal is Map) Map<String, dynamic>.from(proposal),
    ];
  }

  String? _proposalStatus(String key, int index) {
    final statuses = message.metadata?[key];
    return statuses is Map ? statuses['$index'] as String? : null;
  }

  String? _mealLogProposalStatus(int index) {
    final statuses = message.metadata?['mealLogProposalStatus'];
    return statuses is Map ? statuses['$index'] as String? : null;
  }

  /// Check if this message has user ingredients
  bool _hasUserIngredients() {
    final userIngredients = message.metadata?['userIngredients'];
    return userIngredients is List && userIngredients.isNotEmpty;
  }

  /// Check if this message has a recommendation
  bool _hasRecommendation() {
    final recommendation = message.metadata?['recommendation'];
    if (recommendation is String) {
      return recommendation.trim().isNotEmpty;
    } else if (recommendation is List<String>) {
      return recommendation.isNotEmpty;
    }
    return false;
  }

  /// Build dish suggestion cards from metadata
  List<Widget> _buildDishCards(BuildContext context) {
    final dishesProcessedRaw = message.metadata?['dishesProcessed'];
    if (dishesProcessedRaw == null ||
        dishesProcessedRaw is! Map<String, dynamic>) {
      return [];
    }

    final validatedDishes = dishesProcessedRaw['validatedDishes'];

    if (validatedDishes is! List || validatedDishes.isEmpty) {
      return [];
    }

    return validatedDishes.map((dishData) {
      try {
        // Convert the dish data back to ProcessedDish
        final dish = ProcessedDish.fromJson(dishData as Map<String, dynamic>);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: DishSuggestionCard(
            dish: dish,
            onLog: (dish) => _handleAddToMeals(context, dish),
            onInspect: (dish) => _handleViewDishDetailsAsync(context, dish),
          ),
        );
      } catch (e) {
        debugPrint('Invalid dish suggestion payload');
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(
                AppIcons.errorCircle,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).screensMealsErrorLoadingDishes,
                ),
              ),
              if (onRetry != null)
                TextButton(
                  onPressed: onRetry,
                  child: Text(
                    AppLocalizations.of(
                      context,
                    ).componentsChatMessageBubbleRetryMessage,
                  ),
                ),
            ],
          ),
        );
      }
    }).toList();
  }

  String _getRecommendationText(BuildContext context) {
    final recommendation = message.metadata?['recommendation'];
    if (recommendation is String) {
      return recommendation;
    } else if (recommendation is List<String>) {
      return recommendation.join(', ');
    } else {
      return AppLocalizations.of(
        context,
      ).componentsChatMessageBubbleNoRecommendationsAvailable;
    }
  }

  /// Convert ProcessedDish to Dish model
  Dish _convertToDish(ProcessedDish processedDish) {
    // Convert BasicNutrition to NutritionInfo
    final nutritionInfo = NutritionInfo(
      calories: processedDish.totalNutrition.calories,
      protein: processedDish.totalNutrition.protein,
      carbs: processedDish.totalNutrition.carbs,
      fat: processedDish.totalNutrition.fat,
      fiber: processedDish.totalNutrition.fiber,
      sugar: processedDish.totalNutrition.sugar,
      sodium: processedDish.totalNutrition.sodium,
    );

    // Convert ingredients
    final ingredients =
        processedDish.ingredients.map((ingredient) {
          return Ingredient(
            id: ingredient.id,
            name: ingredient.name,
            amount: ingredient.amount,
            unit: ingredient.unit,
            // Add basic nutrition if available or null
            nutrition:
                ingredient.nutrition != null
                    ? NutritionInfo(
                      calories: ingredient.nutrition!.calories,
                      protein: ingredient.nutrition!.protein,
                      carbs: ingredient.nutrition!.carbs,
                      fat: ingredient.nutrition!.fat,
                      fiber: ingredient.nutrition!.fiber,
                      sugar: ingredient.nutrition!.sugar,
                      sodium: ingredient.nutrition!.sodium,
                    )
                    : null,
          );
        }).toList();
    return Dish(
      id: processedDish.id,
      name: processedDish.name,
      description: processedDish.description,
      imageUrl: processedDish.imageUrl,
      ingredients: ingredients,
      nutrition: nutritionInfo,
      createdAt: processedDish.createdAt,
      updatedAt: processedDish.updatedAt,
      isFavorite: processedDish.isFavorite,
      category: processedDish.mealType?.toString().split('.').last,
      servings: processedDish.servings,
    );
  }

  /// Handle adding dish to meals by showing the dish log modal
  Future<void> _handleAddToMeals(
    BuildContext context,
    ProcessedDish processedDish,
  ) async {
    final dish = _convertToDish(processedDish);
    try {
      final dishService = DishService();
      final storedDish =
          await dishService.getDishById(dish.id) ??
          await dishService.saveDish(dish);
      if (!context.mounted) return;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => DishLogModal(dish: storedDish),
      );
    } catch (error) {
      debugPrint('Error saving suggested dish: ${error.runtimeType}');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).screensDishCreateErrorSavingDish,
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  /// Handle viewing dish details (async version for DishSuggestionCard)
  Future<ProcessedDish?> _handleViewDishDetailsAsync(
    BuildContext context,
    ProcessedDish dish,
  ) async {
    final localizations = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return await showDialog<ProcessedDish?>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(dish.name),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dish.description != null) ...[
                  Text(dish.description!),
                  const SizedBox(height: 12),
                ],
                Text(
                  '${localizations.componentsCalendarMacroSummaryCalories}: ${formatDecimal(dish.totalNutrition.calories, locale, fractionDigits: 0)}',
                ),
                Text(
                  '${localizations.componentsCalendarMacroSummaryProtein}: ${formatDecimal(dish.totalNutrition.protein, locale)}g',
                ),
                Text(
                  '${localizations.componentsCalendarMacroSummaryCarbs}: ${formatDecimal(dish.totalNutrition.carbs, locale)}g',
                ),
                Text(
                  '${localizations.componentsCalendarMacroSummaryFat}: ${formatDecimal(dish.totalNutrition.fat, locale)}g',
                ),
                if (dish.ingredients.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    '${localizations.componentsChatMessageBubbleIngredients}:',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...dish.ingredients.map((ing) => Text('• ${ing.name}')),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(localizations.componentsChatMessageBubbleClose),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(dish),
                child: Text(localizations.componentsChatMessageBubbleSelect),
              ),
            ],
          ),
    );
  }

  /// Build image widget that handles both local files and network URLs
  Widget _buildImageWidget(String imageUrl, ThemeData theme, String label) {
    // Check if it's a local file path
    if (imageUrl.startsWith('/') ||
        imageUrl.contains('\\') ||
        imageUrl.startsWith('file://')) {
      // Handle local file
      final file = File(imageUrl);
      return Image.file(
        file,
        semanticLabel: label,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: double.infinity,
            height: 200,
            color: theme.colorScheme.surfaceContainerHigh,
            child: const Icon(AppIcons.errorCircle),
          );
        },
      );
    } else {
      // Handle network URL
      return Image.network(
        imageUrl,
        semanticLabel: label,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: double.infinity,
            height: 200,
            color: theme.colorScheme.surfaceContainerHigh,
            child: const Icon(AppIcons.errorCircle),
          );
        },
      );
    }
  }

  /// Build avatar widget based on user/bot profile
  Widget _buildAvatar(BuildContext context, ThemeData theme, bool isUser) {
    final avatarUrl = isUser ? userProfile?.avatarUrl : botProfile?.avatarUrl;
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child:
              avatarUrl != null
                  ? _buildAvatarImage(avatarUrl, theme, isUser)
                  : _buildDefaultAvatar(theme, isUser),
        ),
      ),
    );
  }

  /// Build avatar image handling both local files and network URLs
  Widget _buildAvatarImage(String avatarUrl, ThemeData theme, bool isUser) {
    // Check if it's a local file path
    if (avatarUrl.startsWith('/') ||
        avatarUrl.contains('\\') ||
        avatarUrl.startsWith('file://')) {
      // Handle local file
      final file = File(avatarUrl);
      return Image.file(
        file,
        width: 36,
        height: 36,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Local avatar image failed to load');
          return _buildDefaultAvatar(theme, isUser);
        },
      );
    } else {
      // Handle network URL with CachedNetworkImage
      return CachedNetworkImage(
        imageUrl: avatarUrl,
        width: 36,
        height: 36,
        fit: BoxFit.cover,
        placeholder:
            (context, url) => Container(
              color:
                  isUser
                      ? theme.colorScheme.secondary.withValues(alpha: 0.3)
                      : theme.colorScheme.primary.withValues(alpha: 0.3),
              child: Icon(
                isUser ? AppIcons.person : AppIcons.robot,
                size: 20,
                color:
                    isUser
                        ? theme.colorScheme.secondary
                        : theme.colorScheme.primary,
              ),
            ),
        errorWidget: (context, url, error) {
          debugPrint('Network avatar image failed to load');
          return _buildDefaultAvatar(theme, isUser);
        },
      );
    }
  }

  Widget _buildDefaultAvatar(ThemeData theme, bool isUser) {
    return Container(
      color: isUser ? theme.colorScheme.secondary : theme.colorScheme.primary,
      child: Icon(
        isUser ? AppIcons.person : AppIcons.robot,
        size: 24,
        color:
            isUser
                ? theme.colorScheme.onSecondary
                : theme.colorScheme.onPrimary,
      ),
    );
  }

  /// Build user ingredients display
  Widget _buildUserIngredientsDisplay(BuildContext context, ThemeData theme) {
    final userIngredientsData = message.metadata?['userIngredients'] as List?;
    if (userIngredientsData == null || userIngredientsData.isEmpty) {
      return const SizedBox.shrink();
    }

    final localizations = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.cutlery,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                localizations.componentsChatChatInputIngredientsAdded,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children:
                userIngredientsData.map((ingredientData) {
                  final ingredient = UserIngredient.fromJson(
                    ingredientData as Map<String, dynamic>,
                  );
                  final quantityText = ingredient.quantity.toString();
                  final exponentIndex = quantityText.indexOf('e');
                  final decimalIndex = quantityText.indexOf('.');
                  final fractionDigits =
                      decimalIndex == -1
                          ? 0
                          : (exponentIndex == -1
                                  ? quantityText.length
                                  : exponentIndex) -
                              decimalIndex -
                              1;
                  final exponent =
                      exponentIndex == -1
                          ? 0
                          : int.parse(
                            quantityText.substring(exponentIndex + 1),
                          );
                  final digits = fractionDigits - exponent;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      '${ingredient.name} (${formatDecimal(ingredient.quantity, locale, fractionDigits: digits > 0 ? digits : 1)}${ingredient.unit})',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  /// Check if this message has pipeline modifications
  bool _hasModifications() {
    if (!_hasAgentMetadata()) return false;
    final modifications =
        message.metadata?['pipelineModifications'] as Map<String, dynamic>?;
    final summary = modifications?['summary'] as Map<String, dynamic>?;
    final totalMods = summary?['totalModifications'] as int? ?? 0;
    return totalMods > 0;
  }

  /// Build subtle modification hint
  Widget _buildModificationHint(BuildContext context, ThemeData theme) {
    final localizations = AppLocalizations.of(context);
    final modifications =
        message.metadata?['pipelineModifications'] as Map<String, dynamic>?;
    final summary = modifications?['summary'] as Map<String, dynamic>?;
    final totalMods = summary?['totalModifications'] as int? ?? 0;

    if (totalMods == 0) return const SizedBox.shrink();

    final hasEmergency = summary?['hasEmergencyOverrides'] as bool? ?? false;
    final hasAi = summary?['hasAiValidations'] as bool? ?? false;

    String emoji = '🔧';
    String text;
    Color color = Colors.green;

    if (hasEmergency) {
      emoji = '🚨';
      text = localizations.componentsChatMessageBubbleModificationEmergency(
        totalMods,
      );
      color = Colors.red;
    } else if (hasAi) {
      emoji = '🤖';
      text = localizations.componentsChatMessageBubbleModificationAi(totalMods);
      color = Colors.purple;
    } else {
      text = localizations.componentsChatMessageBubbleModificationAutomatic(
        totalMods,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
