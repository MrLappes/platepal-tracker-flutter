import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import '../components/ai/ai_consent_sheet.dart';
import '../providers/chat_provider.dart';
import '../services/ai/ai_consent_service.dart';
import '../components/chat/message_bubble.dart';
import '../components/chat/chat_input.dart';
import '../components/chat/chat_welcome.dart';
import '../components/chat/chat_header.dart';
import '../components/chat/user_profile_customization_dialog.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  late ChatProvider _chatProvider;
  bool _isUserAtBottom =
      true; // track whether user is currently at the bottom (or near it)
  bool _isActivatingManagedAi = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _chatProvider = ChatProvider();

    // Listen to user scroll to detect if they scrolled up (so we don't force-scroll)
    _scrollController.addListener(_onScroll);

    // Listen to chat provider changes so we can auto-scroll when new messages arrive
    _chatProvider.addListener(_onMessagesUpdated);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_onScroll);
    _chatProvider.removeListener(_onMessagesUpdated);
    _scrollController.dispose();
    // Dispose provider instance we created locally
    _chatProvider.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _chatProvider.refreshApiKeyConfiguration();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh API key configuration when screen is shown
    _chatProvider.refreshApiKeyConfiguration();
    // Don't add welcome message automatically to show the welcome screen

    // Ensure we scroll to bottom when the screen is opened (post frame so list is built)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Mark as at bottom on open so we behave like a real chat initially
      _isUserAtBottom = true;
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return ChangeNotifierProvider.value(
      value: _chatProvider,
      child: Scaffold(
        appBar: AppBar(
          title: Consumer<ChatProvider>(
            builder: (context, chatProvider, _) {
              final botProfile = chatProvider.currentBotProfile;
              return botProfile != null
                  ? ChatHeader(
                    botProfile: botProfile,
                    onBotProfileUpdated: (updatedProfile) {
                      chatProvider.updateBotProfile(updatedProfile);
                    },
                  )
                  : Text(
                    '${localizations.screensChatChatAssistant.toUpperCase()} //',
                  );
            },
          ),
          actions: [
            Consumer<ChatProvider>(
              builder: (context, chatProvider, _) {
                if (!chatProvider.hasMessages) return const SizedBox.shrink();
                return PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'clear') {
                      _showClearChatDialog(context, chatProvider);
                    } else if (value == 'edit_profile') {
                      _showUserProfileDialog(context, chatProvider);
                    }
                  },
                  itemBuilder:
                      (context) => [
                        PopupMenuItem(
                          value: 'edit_profile',
                          child: Row(
                            children: [
                              Icon(
                                AppIcons.person,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                localizations
                                    .componentsChatUserProfileCustomizationDialogEditUserProfile,
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'clear',
                          child: Row(
                            children: [
                              Icon(
                                AppIcons.clearAll,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              const SizedBox(width: 8),
                              Text(localizations.screensChatClearChat),
                            ],
                          ),
                        ),
                      ],
                );
              },
            ),
          ],
        ),
        body: Consumer<ChatProvider>(
          builder: (context, chatProvider, _) {
            if (!chatProvider.isApiKeyConfigured) {
              return _buildNoApiKeyState(context);
            }
            if (chatProvider.isAiLocked) return _buildAiLockedState(chatProvider);
            return _buildChatBody(context, chatProvider);
          },
        ),
      ),
    );
  }

  Widget _buildChatBody(BuildContext context, ChatProvider chatProvider) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.surface,
            Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child:
                chatProvider.hasMessages
                    ? _buildChatList(context, chatProvider)
                    : ChatWelcome(
                      onActionTap: (message) {
                        chatProvider.sendMessage(message, context: context);
                        _scrollToBottom();
                      },
                    ),
          ),
          if (chatProvider.isLoading &&
              chatProvider.currentTypingMessage != null)
            _buildThinkingIndicator(context, chatProvider),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(
                    context,
                  ).colorScheme.shadow.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: ChatInput(
              onSendMessage: (message, {imageUrl, ingredients}) {
                chatProvider.sendMessage(
                  message,
                  imageUrl: imageUrl,
                  context: context,
                  userIngredients: ingredients,
                );
                _scrollToBottom();
              },
              isLoading: chatProvider.isLoading,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiLockedState(ChatProvider chatProvider) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: AiLockedCard(
          onReview: () async {
            await showAiConsentSheet(context, mode: chatProvider.aiMode);
            if (!mounted) return;
            await chatProvider.refreshApiKeyConfiguration();
          },
        ),
      ),
    );
  }

  Widget _buildNoApiKeyState(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context);
    final readFailed = _chatProvider.apiKeyReadFailed;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.1),
            theme.colorScheme.surface,
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  readFailed ? AppIcons.errorCircle : AppIcons.keyOff,
                  size: 60,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                readFailed
                    ? localizations.screensChatApiKeyReadFailedTitle
                    : localizations.screensChatNoApiKeyConfigured,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                readFailed
                    ? localizations.screensChatApiKeyReadFailedMessage
                    : localizations.screensChatConfigureApiKeyToUseChat,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              if (!readFailed) ...[
                FilledButton.icon(
                  onPressed:
                      _isActivatingManagedAi
                          ? null
                          : () async {
                            // PlatePal AI needs the user's OK first.
                            if (!await AiConsentService.hasConsent(
                              AiMode.managed,
                            )) {
                              if (!context.mounted) return;
                              final accepted = await showAiConsentSheet(
                                context,
                                mode: AiMode.managed,
                              );
                              if (!accepted || !mounted) return;
                            }
                            setState(() => _isActivatingManagedAi = true);
                            final error =
                                await _chatProvider.activateManagedAi();
                            if (!mounted) return;
                            setState(() => _isActivatingManagedAi = false);
                            if (error != null) {
                              if (!context.mounted) return;
                              await context.push('/settings/account');
                              if (!mounted) return;
                              await _chatProvider.refreshApiKeyConfiguration();
                              return;
                            }
                          },
                  icon:
                      _isActivatingManagedAi
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(AppIcons.sparkles),
                  label: Text(localizations.screensChatTryManagedAi),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  localizations.screensChatManagedAiSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],
              ElevatedButton.icon(
                onPressed: () async {
                  await context.push('/settings/api-key');
                  if (!mounted) return;
                  await _chatProvider.refreshApiKeyConfiguration();
                },
                icon: const Icon(AppIcons.settings),
                label: Text(localizations.screensChatConfigureApiKeyButton),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatList(BuildContext context, ChatProvider chatProvider) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      itemCount: chatProvider.messages.length,
      itemBuilder: (context, index) {
        final message = chatProvider.messages[index];
        return MessageBubble(
          message: message,
          userProfile: chatProvider.currentUserProfile,
          botProfile: chatProvider.currentBotProfile,
          onRetry:
              message.hasFailed
                  ? () =>
                      chatProvider.retryMessage(message.id, context: context)
                  : null,
          onMealLogProposalStatusChanged:
              (index, status) => chatProvider.setMealLogProposalStatus(
                message.id,
                index,
                status,
              ),
          onMealPlanProposalStatusChanged:
              (index, status) => chatProvider.setMealPlanProposalStatus(
                message.id,
                index,
                status,
              ),
        );
      },
    );
  }

  Widget _buildThinkingIndicator(
    BuildContext context,
    ChatProvider chatProvider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentStep = chatProvider.currentAgentStep;
    final localizations = AppLocalizations.of(context);
    final message =
        chatProvider.currentTypingMessage ??
        localizations.providersChatProviderAiThinking;
    final thinkingSteps = chatProvider.currentThinkingSteps;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The Telemetry Header
          Row(
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                localizations.screensChatSystemAnalyzing,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  (currentStep ?? message).toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                    fontWeight: FontWeight.bold,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),

          if (thinkingSteps.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                    thinkingSteps
                        .take(5)
                        .map(
                          (step) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '> ${step.toUpperCase()}',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showClearChatDialog(BuildContext context, ChatProvider chatProvider) {
    final localizations = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(localizations.screensChatClearChat),
            content: Text(localizations.screensChatClearChatConfirmation),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  localizations
                      .componentsChatBotProfileCustomizationDialogCancel,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  chatProvider.clearChat(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(localizations.screensChatChatCleared),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: Text(localizations.screensChatClearChat),
              ),
            ],
          ),
    );
  }

  void _showUserProfileDialog(BuildContext context, ChatProvider chatProvider) {
    final userProfile = chatProvider.currentUserProfile;
    if (userProfile == null) return;

    showDialog(
      context: context,
      builder:
          (context) => UserProfileCustomizationDialog(
            initialProfile: userProfile,
            onProfileUpdated: (updatedProfile) {
              chatProvider.updateUserProfile(updatedProfile);
            },
          ),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients ||
        !_scrollController.position.hasContentDimensions) {
      return;
    }
    final max = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    // Consider "near bottom" within 120 pixels as still at bottom (slightly larger tolerance)
    final atBottom = (max - current) <= 120;
    if (atBottom != _isUserAtBottom) {
      setState(() {
        _isUserAtBottom = atBottom;
      });
    }
  }

  void _onMessagesUpdated() {
    if (!mounted) return;
    _showPendingNotices();
    // If user is at/near bottom, attempt to scroll to bottom. Use multiple attempts to
    // handle layout changes (e.g. thinking indicator or images that change the extent after build).
    if (_isUserAtBottom) {
      _scrollToBottom(retryAttempts: 3);
    }
  }

  void _showPendingNotices() {
    final notices = _chatProvider.takeNotices();
    if (notices.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    for (final notice in notices) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (notice) {
            ChatNotice.historyLoadFailed => l10n.screensChatHistoryLoadFailed,
            ChatNotice.historySaveFailed => l10n.screensChatHistorySaveFailed,
            ChatNotice.settingsFailed => l10n.screensChatSettingsFailed,
            ChatNotice.profilesLoadFailed => l10n.screensChatProfilesLoadFailed,
            ChatNotice.profileSaveFailed => l10n.screensChatProfileSaveFailed,
          }),
        ),
      );
    }
  }

  void _scrollToBottom({int retryAttempts = 1}) {
    // Schedule scrolling on next frame, and optionally retry after short delays to
    // account for async layout changes (images, indicator appearing etc.).
    Future<void> tryScroll(int remaining) async {
      if (!mounted) return;

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!_scrollController.hasClients) return;

        try {
          final target = _scrollController.position.maxScrollExtent;
          final current = _scrollController.position.pixels;

          // If we're already close to the bottom just jump to avoid long animations
          if ((target - current).abs() < 8) {
            _scrollController.jumpTo(target);
            return;
          }

          // Clamp target to valid range
          final clamped = target.clamp(
            _scrollController.position.minScrollExtent,
            _scrollController.position.maxScrollExtent,
          );

          await _scrollController.animateTo(
            clamped,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        } catch (e) {
          // ignore errors if controller not ready
        }

        if (remaining > 0) {
          // Small delay before retrying to let any late layout changes settle
          await Future.delayed(const Duration(milliseconds: 120));
          await tryScroll(remaining - 1);
        }
      });
    }

    tryScroll(retryAttempts - 1);
  }
}
