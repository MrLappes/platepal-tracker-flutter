import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import '../../providers/chat_provider.dart';
import '../../services/account/platepal_account_service.dart';
import '../../services/chat/food_photo_settings.dart';
import '../../services/storage/storage_service_provider.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class ChatAgentSettingsScreen extends StatefulWidget {
  const ChatAgentSettingsScreen({super.key, this.refreshFoodPhotoAccess});

  /// Asks the account service whether this account may use the food photo
  /// model; replaceable in tests.
  final Future<void> Function()? refreshFoodPhotoAccess;

  @override
  State<ChatAgentSettingsScreen> createState() =>
      _ChatAgentSettingsScreenState();
}

class _ChatAgentSettingsScreenState extends State<ChatAgentSettingsScreen> {
  late bool agentModeEnabled;
  late bool deepSearchEnabled;
  bool recipeUrlConsentGranted = false;
  bool loading = false;

  /// The account may use the food photo model; the switch shows only then.
  bool foodPhotoAllowed = false;
  bool foodPhotoEnabled = true;

  @override
  void initState() {
    super.initState();
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    agentModeEnabled = chatProvider.isAgentModeEnabled;
    deepSearchEnabled = chatProvider.isDeepSearchEnabled;
    _loadRecipeUrlConsentStatus();
    _loadFoodPhoto();
  }

  /// Shows what is stored at once, then what the account says now, so an
  /// account that was signed in before the flag existed gets the switch
  /// without a new login.
  Future<void> _loadFoodPhoto() async {
    const settings = FoodPhotoSettings();
    await _showFoodPhoto(settings);
    await (widget.refreshFoodPhotoAccess ??
        PlatePalAccountService().refreshFoodPhotoAccess)();
    await _showFoodPhoto(settings);
  }

  Future<void> _showFoodPhoto(FoodPhotoSettings settings) async {
    final allowed = await settings.allowed();
    final enabled = await settings.enabled();
    if (!mounted) return;
    setState(() {
      foodPhotoAllowed = allowed;
      foodPhotoEnabled = enabled;
    });
  }

  Future<void> _loadRecipeUrlConsentStatus() async {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final hasConsent = await chatProvider.hasRecipeUrlConsent();
    if (!mounted) return;
    setState(() => recipeUrlConsentGranted = hasConsent);
  }

  Future<void> _saveSettings() async {
    setState(() => loading = true);
    try {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      final storageProvider = Provider.of<StorageServiceProvider>(
        context,
        listen: false,
      );

      final prefs = await storageProvider.getPrefs();
      await prefs.setBool('agent_mode_enabled', agentModeEnabled);
      await prefs.setBool('deep_search_enabled', deepSearchEnabled);

      await chatProvider.setAgentModeEnabled(agentModeEnabled);
      chatProvider.deepSearchEnabled = deepSearchEnabled;
      await chatProvider.reloadAgentSettings();
      if (foodPhotoAllowed) {
        await const FoodPhotoSettings().setEnabled(foodPhotoEnabled);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).screensSettingsChatAgentSettingsChatSettingsSaved,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).screensSettingsChatAgentSettingsSaveFailed,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _confirmAndResetRecipeUrlConsent() async {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context);
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            l10n.screensSettingsChatAgentSettingsUrlConsentResetTitle,
          ),
          content: Text(
            l10n.screensSettingsChatAgentSettingsUrlConsentResetBody,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                l10n.componentsChatBotProfileCustomizationDialogCancel,
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                l10n.screensSettingsChatAgentSettingsUrlConsentResetConfirm,
              ),
            ),
          ],
        );
      },
    );

    if (shouldReset != true) return;

    await chatProvider.resetRecipeUrlConsent();
    if (!mounted) return;

    setState(() => recipeUrlConsentGranted = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.screensSettingsChatAgentSettingsUrlConsentResetDone),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${localizations.screensSettingsChatAgentSettingsChatAgentSettingsTitle.toUpperCase()} //',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SwitchListTile.adaptive(
            title: Text(
              localizations
                  .screensSettingsChatAgentSettingsChatAgentEnableTitle,
            ),
            subtitle: Text(
              localizations
                  .screensSettingsChatAgentSettingsChatAgentEnableSubtitle,
            ),
            value: agentModeEnabled,
            onChanged: (value) {
              setState(() {
                agentModeEnabled = value;
                if (!value) deepSearchEnabled = false;
              });
            },
            activeThumbColor: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          SwitchListTile.adaptive(
            title: Text(
              localizations
                  .screensSettingsChatAgentSettingsChatAgentDeepSearchTitle,
            ),
            subtitle: Text(
              localizations
                  .screensSettingsChatAgentSettingsChatAgentDeepSearchSubtitle,
            ),
            value: deepSearchEnabled,
            onChanged:
                agentModeEnabled
                    ? (value) => setState(() => deepSearchEnabled = value)
                    : null,
            activeThumbColor: theme.colorScheme.primary,
          ),
          if (foodPhotoAllowed) ...[
            const SizedBox(height: 16),
            SwitchListTile.adaptive(
              key: const ValueKey('food-photo-switch'),
              title: Text(
                localizations.screensSettingsChatAgentSettingsFoodPhotoTitle,
              ),
              subtitle: Text(
                localizations
                    .screensSettingsChatAgentSettingsFoodPhotoSubtitle,
              ),
              value: foodPhotoEnabled,
              onChanged: (value) => setState(() => foodPhotoEnabled = value),
              activeThumbColor: theme.colorScheme.primary,
            ),
          ],
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: loading ? null : _saveSettings,
            icon:
                loading
                    ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : Icon(AppIcons.save),
            label: Text(
              localizations.componentsChatBotProfileCustomizationDialogSave,
            ),
          ),
          const SizedBox(height: 32),
          Card(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations
                        .screensSettingsChatAgentSettingsUrlConsentTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recipeUrlConsentGranted
                        ? localizations
                            .screensSettingsChatAgentSettingsUrlConsentGranted
                        : localizations
                            .screensSettingsChatAgentSettingsUrlConsentNotGranted,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed:
                        recipeUrlConsentGranted
                            ? _confirmAndResetRecipeUrlConsent
                            : null,
                    icon: const Icon(AppIcons.refresh),
                    label: Text(
                      localizations
                          .screensSettingsChatAgentSettingsUrlConsentReset,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Card(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations
                        .screensSettingsChatAgentSettingsChatAgentInfoTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizations
                        .screensSettingsChatAgentSettingsChatAgentInfoDescription,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
