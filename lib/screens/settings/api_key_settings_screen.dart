import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import '../../services/account/platepal_account_service.dart';
import '../../services/ai/model_advisor.dart';
import '../../services/ai/model_check_service.dart';
import '../../services/chat/openai_service.dart';
import '../../services/secure_key_store.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class ApiKeySettingsScreen extends StatefulWidget {
  const ApiKeySettingsScreen({super.key});

  @override
  State<ApiKeySettingsScreen> createState() => _ApiKeySettingsScreenState();
}

class _ApiKeySettingsScreenState extends State<ApiKeySettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiKeyController = TextEditingController();
  final _customUrlController = TextEditingController();
  final _customModelController = TextEditingController();
  final _openAIService = OpenAIService();

  bool _isLoading = false;
  bool _isObscured = true;
  bool _hasApiKey = false;
  bool _isLoadingModels = false;
  bool _pasteSuccess = false;
  bool _isCompatibilityMode = false;

  String _selectedModel = 'gpt-4o';
  String? _errorMessage;
  String? _modelError;
  List<OpenAIModel> _availableModels = [];

  Timer? _modelFetchDebounce;
  // Incremented per fetch so a slow, older response can't overwrite a newer one.
  int _modelFetchGeneration = 0;

  bool _isManagedMode = false;
  bool _isLoadingManaged = false;
  ManagedUsage? _managedUsage;
  String? _managedError;
  bool _hasAccount = false;
  String? _accountEmail;

  final ModelCheckService _modelCheckService = ModelCheckService();
  ModelAdvice? _modelAdvice;
  ModelCheckFailure? _modelCheckFailure;
  bool _isCheckingModel = false;
  // Same guard for the model check: only the newest request may update the UI.
  int _modelCheckGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadDefaultModels();
    _loadSettings();
  }

  // Compatibility settings must be known before the saved key is used to
  // fetch models, or a custom-endpoint key would be sent to api.openai.com.
  Future<void> _loadSettings() async {
    await _loadAccountStatus();
    await _loadManagedMode();
    await _loadCompatibilitySettings();
    if (!_isManagedMode) await _loadSelectedModel();
    await _loadApiKey();
    await _runModelCheck();
  }

  Future<void> _loadAccountStatus() async {
    final token = await SecureKeyStore.readAccountToken();
    final email = await PlatePalAccountService().storedEmail();
    if (!mounted) return;
    setState(() {
      _hasAccount = token != null && token.isNotEmpty;
      _accountEmail = email;
    });
  }

  Future<void> _openAccount() async {
    await context.push('/settings/account');
    if (!mounted) return;
    await _loadAccountStatus();
    if (_isManagedMode) await _refreshManagedUsage();
  }

  Future<void> _loadManagedMode() async {
    final managed = await _openAIService.getIsManagedMode();
    if (!mounted) return;
    setState(() => _isManagedMode = managed);
    if (managed) await _refreshManagedUsage();
  }

  Future<void> _refreshManagedUsage() async {
    if (!mounted) return;
    setState(() {
      _isLoadingManaged = true;
      _managedError = null;
    });
    try {
      final usage = await _openAIService.getManagedUsage();
      if (!mounted) return;
      setState(() => _managedUsage = usage);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _managedError = OpenAIService.redactSecrets(error.toString()),
      );
    } finally {
      if (mounted) setState(() => _isLoadingManaged = false);
    }
  }

  Future<void> _enableManagedAi() async {
    if (_isLoadingManaged) return;
    if (!_hasAccount) {
      await _openAccount();
      if (!mounted || !_hasAccount) return;
    }
    final localizations = AppLocalizations.of(context);
    setState(() {
      _isLoadingManaged = true;
      _managedError = null;
    });
    try {
      final usage = await _openAIService.activateManagedAi();
      if (!mounted) return;
      setState(() {
        _isManagedMode = true;
        _managedUsage = usage;
      });
      _showSuccessSnackBar(localizations.screensSettingsManagedAiActive);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _managedError = OpenAIService.redactSecrets(error.toString()),
      );
    } finally {
      if (mounted) setState(() => _isLoadingManaged = false);
    }
  }

  @override
  void dispose() {
    _modelFetchDebounce?.cancel();
    _apiKeyController.dispose();
    _customUrlController.dispose();
    _customModelController.dispose();
    super.dispose();
  }

  Future<void> _loadApiKey() async {
    try {
      final apiKey = await SecureKeyStore.readApiKey();
      if (!mounted) return;
      if (apiKey != null && apiKey.isNotEmpty) {
        setState(() {
          _apiKeyController.text = apiKey;
          _hasApiKey = true;
        });

        // Load available models for existing API key
        if (!_isManagedMode) await _fetchAvailableModels(apiKey);
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      _showErrorSnackBar(
        localizations.screensSettingsApiKeySettingsFailedToLoadApiKey,
      );
    }
  }

  Future<void> _loadSelectedModel() async {
    final model = await _openAIService.getSelectedModel();
    if (!mounted) return;
    setState(() {
      _selectedModel = model;
      // Ensure the selected model is in the available models list
      if (!_availableModels.any((m) => m.id == _selectedModel) &&
          _availableModels.isNotEmpty) {
        _selectedModel = _availableModels.first.id;
      }
    });
  }

  Future<void> _loadCompatibilitySettings() async {
    try {
      final isCompatibility = await _openAIService.getIsCompatibilityMode();
      final customUrl = await _openAIService.getCustomBaseUrl();
      final customModel = await _openAIService.getCustomModel();
      if (!mounted) return;

      setState(() {
        _isCompatibilityMode = isCompatibility;
        _customUrlController.text = customUrl ?? '';
        _customModelController.text = customModel ?? '';
      });
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      _showErrorSnackBar(
        localizations.screensSettingsApiKeySettingsFailedToLoadApiKey,
      );
    }
  }

  void _loadDefaultModels() {
    setState(() {
      _availableModels = _openAIService.getDefaultModels();
      // Ensure the selected model is in the available models list
      if (!_availableModels.any((m) => m.id == _selectedModel) &&
          _availableModels.isNotEmpty) {
        _selectedModel = _availableModels.first.id;
      }
    });
  }

  void _scheduleModelFetch(String apiKey) {
    _modelFetchDebounce?.cancel();
    // The key changed, so any in-flight response belongs to an old key.
    _modelFetchGeneration++;
    if (_isLoadingModels) setState(() => _isLoadingModels = false);
    if (apiKey.trim().length < 30) return;
    _modelFetchDebounce = Timer(
      const Duration(milliseconds: 600),
      () => _fetchAvailableModels(apiKey),
    );
  }

  /// Asks the configured API (official or custom) which models it offers and
  /// compares them with the model the user selected. Runs automatically when
  /// the screen opens and after saving, so a retired model is noticed.
  Future<void> _runModelCheck() async {
    var apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      apiKey = (await SecureKeyStore.readApiKey())?.trim() ?? '';
    }
    final configuredModel =
        _isCompatibilityMode
            ? _customModelController.text.trim()
            : _selectedModel;
    final customBaseUrl =
        _isCompatibilityMode ? _customUrlController.text.trim() : null;
    // Never send a custom-endpoint key to api.openai.com just because the
    // base URL field is still empty.
    if (_isCompatibilityMode && (customBaseUrl == null || customBaseUrl.isEmpty)) {
      return;
    }
    if (apiKey.length < 10 || configuredModel.isEmpty) return;

    final generation = ++_modelCheckGeneration;
    bool isStale() => generation != _modelCheckGeneration;

    setState(() {
      _isCheckingModel = true;
      _modelCheckFailure = null;
    });
    try {
      final advice = await _modelCheckService.check(
        apiKey: apiKey,
        customBaseUrl: customBaseUrl,
        configuredModel: configuredModel,
      );
      if (!mounted || isStale()) return;
      setState(() => _modelAdvice = advice);
    } on ModelCheckException catch (error) {
      if (!mounted || isStale()) return;
      setState(() {
        _modelAdvice = null;
        _modelCheckFailure = error.failure;
      });
    } finally {
      if (mounted && !isStale()) {
        setState(() => _isCheckingModel = false);
      }
    }
  }

  Future<void> _useSuggestedModel(String modelId) async {
    if (_isCompatibilityMode) {
      setState(() => _customModelController.text = modelId);
      await _openAIService.setCustomModel(modelId);
    } else {
      setState(() {
        _selectedModel = modelId;
        if (!_availableModels.any((m) => m.id == modelId)) {
          _availableModels = [
            ..._availableModels,
            OpenAIModel(id: modelId, displayName: modelId),
          ];
        }
      });
      await _openAIService.setSelectedModel(modelId);
    }
    await _runModelCheck();
  }

  Widget _buildModelCheckCard(AppLocalizations localizations) {
    final advice = _modelAdvice;
    final colorScheme = Theme.of(context).colorScheme;
    final bool failed = _modelCheckFailure != null;
    final bool retired = advice?.isRetired ?? false;
    final bool update = advice?.hasUpdate ?? false;
    final ModelSuggestion? suggestion = update ? advice!.best : null;

    final Color accent =
        failed || retired
            ? colorScheme.error
            : update
            ? colorScheme.primary
            : colorScheme.outline;

    final String title;
    if (_isCheckingModel) {
      title = localizations.screensSettingsModelCheckChecking;
    } else if (failed) {
      title = localizations.screensSettingsModelCheckFailed;
    } else if (retired) {
      title = localizations.screensSettingsModelCheckRetired(
        advice!.configuredModel,
      );
    } else if (update && suggestion != null) {
      if (suggestion.newerGeneration && suggestion.smallerTier) {
        title = localizations.screensSettingsModelCheckNewerCheaper(
          suggestion.modelId,
        );
      } else if (suggestion.newerGeneration) {
        title = localizations.screensSettingsModelCheckNewer(
          suggestion.modelId,
        );
      } else {
        title = localizations.screensSettingsModelCheckCheaper(
          suggestion.modelId,
        );
      }
    } else if (advice?.status == ModelCheckStatus.unknown) {
      title = localizations.screensSettingsModelCheckUnknown;
    } else if (advice != null) {
      title = localizations.screensSettingsModelCheckCurrent(
        advice.configuredModel,
      );
    } else {
      title = localizations.screensSettingsModelCheckTitle;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (_isCheckingModel)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: accent,
                  ),
                )
              else
                Icon(
                  failed || retired
                      ? AppIcons.warning
                      : update
                      ? AppIcons.sparkles
                      : AppIcons.verified,
                  size: 20,
                  color: accent,
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!_isCheckingModel)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(AppIcons.refresh, size: 18),
                  tooltip: localizations.screensSettingsModelCheckRetry,
                  onPressed: _runModelCheck,
                ),
            ],
          ),
          if (suggestion != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed:
                    _isLoading
                        ? null
                        : () => _useSuggestedModel(suggestion.modelId),
                icon: const Icon(AppIcons.swap, size: 18),
                label: Text(
                  '${localizations.screensSettingsModelCheckUse} '
                  '${suggestion.modelId}',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _fetchAvailableModels(String apiKey) async {
    if (apiKey.trim().length < 30) return; // Only try if key looks valid
    // The model list is only shown for the official API.
    if (_isCompatibilityMode) return;

    final generation = ++_modelFetchGeneration;
    bool isStale() => generation != _modelFetchGeneration;

    setState(() {
      _isLoadingModels = true;
      _modelError = null;
    });

    try {
      final models = await _openAIService.getAvailableModels(apiKey);
      if (!mounted || isStale()) return;
      setState(() {
        _availableModels = models;

        // Set to first model if current selected model is not in the list
        if (!models.any((m) => m.id == _selectedModel) && models.isNotEmpty) {
          _selectedModel = models.first.id;
        }
      });
      // After models are loaded, reload selected model
      await _loadSelectedModel();
    } catch (e) {
      if (!mounted || isStale()) return;
      final localizations = AppLocalizations.of(context);
      setState(() {
        _modelError =
            localizations.screensSettingsApiKeySettingsCouldNotLoadModels;
        _availableModels = _openAIService.getDefaultModels();
      });
    } finally {
      if (mounted && !isStale()) {
        setState(() {
          _isLoadingModels = false;
        });
      }
    }
  }

  Future<void> _testAndSaveApiKey() async {
    if (!_formKey.currentState!.validate()) return;

    final rawApiKey = _apiKeyController.text.trim();
    // Clean the API key of any unwanted characters (null terminators, control chars)
    final apiKey = rawApiKey.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '');

    if (apiKey.isEmpty) {
      final localizations = AppLocalizations.of(context);
      setState(() {
        _errorMessage =
            _isCompatibilityMode
                ? localizations.screensSettingsApiKeySettingsCompatibilityKeyRequired
                : localizations.screensSettingsApiKeySettingsApiKeyMustStartWith;
      });
      return;
    }

    // Validate compatibility mode fields
    if (_isCompatibilityMode) {
      final customUrl = _customUrlController.text.trim();
      final customModel = _customModelController.text.trim();

      if (customUrl.isEmpty) {
        setState(() {
          _errorMessage = AppLocalizations.of(context)
              .screensSettingsApiKeySettingsBaseUrlRequired;
        });
        return;
      }

      if (customModel.isEmpty) {
        setState(() {
          _errorMessage = AppLocalizations.of(context)
              .screensSettingsApiKeySettingsModelNameRequired;
        });
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get the model to test
      final modelToTest =
          _isCompatibilityMode
              ? _customModelController.text.trim()
              : _selectedModel;
      final customUrl =
          _isCompatibilityMode ? _customUrlController.text.trim() : null;

      // Test API key with selected model
      final testResult = await _openAIService.testApiKey(
        apiKey,
        modelToTest,
        customBaseUrl: customUrl,
      );
      if (!mounted) return;

      if (!testResult.success) {
        setState(() {
          _errorMessage =
              testResult.failure == OpenAIFailure.invalidBaseUrl
                  ? AppLocalizations.of(context).screensSettingsApiKeySettingsInvalidBaseUrl
                  : testResult.message;
        });
        return;
      }

      // If successful, save all settings and switch back to BYOK mode
      await SecureKeyStore.writeApiKey(apiKey);
      await _openAIService.setIsManagedMode(false);
      await _openAIService.setIsCompatibilityMode(_isCompatibilityMode);

      if (_isCompatibilityMode) {
        await _openAIService.setCustomBaseUrl(_customUrlController.text.trim());
        await _openAIService.setCustomModel(_customModelController.text.trim());
      } else {
        await _openAIService.setSelectedModel(_selectedModel);
      }
      if (!mounted) return;

      setState(() {
        _hasApiKey = true;
        _isManagedMode = false;
      });
      unawaited(_runModelCheck());

      final localizations = AppLocalizations.of(context);
      _showSuccessDialog(
        localizations.screensSettingsApiKeySettingsApiKeySavedSuccessfully,
        testResult.message,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = OpenAIService.redactSecrets(error.toString(), apiKey);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _removeApiKey() async {
    final localizations = AppLocalizations.of(context);
    final confirm = await _showConfirmDialog(
      localizations.screensSettingsApiKeySettingsRemoveApiKey,
      localizations.screensSettingsApiKeySettingsRemoveApiKeyConfirmation,
    );

    if (!confirm || !mounted) return;

    setState(() => _isLoading = true);

    try {
      await SecureKeyStore.deleteApiKey();

      // Also clear compatibility mode settings
      await _openAIService.setIsCompatibilityMode(false);
      await _openAIService.setCustomBaseUrl(null);
      await _openAIService.setCustomModel(null);
      if (!mounted) return;

      setState(() {
        _apiKeyController.clear();
        _customUrlController.clear();
        _customModelController.clear();
        _hasApiKey = false;
        _isCompatibilityMode = false;
        _errorMessage = null;
      });

      if (mounted) {
        _showSuccessSnackBar(
          localizations.screensSettingsApiKeySettingsApiKeyRemovedSuccessfully,
        );
      }
    } catch (e) {
      _showErrorSnackBar(
        localizations.screensSettingsApiKeySettingsFailedToRemoveApiKey,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openApiKeyUrl() async {
    const url = 'https://platform.openai.com/api-keys';
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      _showErrorSnackBar(localizations.screensSettingsApiKeySettingsLinkError);
    }
  }

  Future<void> _pasteFromClipboard() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      if (!mounted) return;
      if (clipboardData?.text != null && clipboardData!.text!.isNotEmpty) {
        // Clean the pasted text of any unwanted characters
        final cleanedText = clipboardData.text!.trim().replaceAll(
          RegExp(r'[\x00-\x1F\x7F]'),
          '',
        );

        setState(() {
          _apiKeyController.text = cleanedText;
          _pasteSuccess = true;
        });

        // Show success message briefly
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _pasteSuccess = false;
            });
          }
        });

        // Fetch models if key looks valid
        _scheduleModelFetch(cleanedText);

        final localizations = AppLocalizations.of(context);
        _showSuccessSnackBar(
          localizations.screensSettingsApiKeySettingsPastedFromClipboard,
        );
      } else {
        final localizations = AppLocalizations.of(context);
        _showErrorSnackBar(
          localizations.screensSettingsApiKeySettingsClipboardEmpty,
        );
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      _showErrorSnackBar(
        localizations.screensSettingsApiKeySettingsFailedToAccessClipboard,
      );
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _showSuccessDialog(String title, String message) async {
    final localizations = AppLocalizations.of(context);
    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(); // Go back to settings
                },
                child: Text(localizations.screensCalendarOk),
              ),
            ],
          ),
    );
  }

  Future<bool> _showConfirmDialog(String title, String content) async {
    final localizations = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  localizations
                      .componentsChatBotProfileCustomizationDialogCancel,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(localizations.screensSettingsApiKeySettingsRemove),
              ),
            ],
          ),
    );
    return result ?? false;
  }

  String? _validateApiKey(String? value) {
    final localizations = AppLocalizations.of(context);
    if (value == null || value.trim().isEmpty) {
      return null; // Allow empty for removal
    }

    final trimmedValue = value.trim();

    // For compatibility mode, be more flexible with API key format
    if (_isCompatibilityMode) {
      if (trimmedValue.length < 10) {
        return localizations.screensSettingsApiKeySettingsCompatibilityKeyTooShort;
      }
      return null;
    }

    // For OpenAI mode, enforce OpenAI format
    if (!trimmedValue.startsWith('sk-')) {
      return localizations.screensSettingsApiKeySettingsApiKeyMustStartWith;
    }

    if (trimmedValue.length < 40) {
      return localizations.screensSettingsApiKeySettingsApiKeyTooShort;
    }

    return null;
  }

  String _getModelInfoText() {
    final localizations = AppLocalizations.of(context);
    if (_selectedModel.contains('gpt-4')) {
      return localizations.screensSettingsApiKeySettingsGpt4ModelsInfo;
    } else {
      return localizations.screensSettingsApiKeySettingsGpt35ModelsInfo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${localizations.screensMenuApiKeySettings.toUpperCase()} //',
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            AppIcons.info,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            localizations
                                .screensSettingsApiKeySettingsAboutOpenAiApiKey,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        localizations
                            .screensSettingsApiKeySettingsApiKeyDescription,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        localizations
                            .screensSettingsApiKeySettingsApiKeyBulletPoints,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24), // Status Card
              if (_hasApiKey || _isManagedMode) ...[
                Card(
                  color: Colors.green.withValues(alpha: 0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(AppIcons.checkCircleFilled, color: Colors.green),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isManagedMode
                                    ? localizations
                                        .screensSettingsManagedAiActive
                                    : localizations
                                        .screensSettingsApiKeySettingsApiKeyConfigured,
                                style: Theme.of(
                                  context,
                                ).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade700,
                                ),
                              ),
                              Text(
                                localizations
                                    .screensSettingsApiKeySettingsAiFeaturesEnabled,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: Colors.green.shade600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Compatibility Mode Toggle
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.screensSettingsApiKeySettingsApiMode,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        title: Text(
                          localizations.screensSettingsApiKeySettingsCompatibleApi,
                        ),
                        subtitle: Text(
                          _isCompatibilityMode
                              ? localizations.screensSettingsApiKeySettingsUsingCustomEndpoint
                              : localizations.screensSettingsApiKeySettingsUsingOfficialApi,
                        ),
                        value: _isCompatibilityMode,
                        onChanged: (value) {
                          setState(() {
                            _isCompatibilityMode = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Custom Base URL (only in compatibility mode)
              if (_isCompatibilityMode) ...[
                Text(
                  localizations.screensSettingsApiKeySettingsBaseUrl,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _customUrlController,
                  validator: (value) {
                    if (_isCompatibilityMode &&
                        (value == null || value.trim().isEmpty)) {
                      return localizations.screensSettingsApiKeySettingsBaseUrlRequired;
                    }
                    if (_isCompatibilityMode) {
                      try {
                        OpenAIService.normalizeBaseUrl(value);
                      } on OpenAIServiceException {
                        return AppLocalizations.of(context).screensSettingsApiKeySettingsInvalidBaseUrl;
                      }
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'https://api.example.com/v1',
                    helperText: localizations.screensSettingsApiKeySettingsBaseUrlHelper,
                    prefixIcon: const Icon(AppIcons.link),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // API Key Input
              Text(
                _isCompatibilityMode
                    ? localizations.screensSettingsApiKeySettingsApiKeyGeneric
                    : localizations.screensSettingsApiKeySettingsOpenAiApiKey,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _apiKeyController,
                obscureText: _isObscured,
                validator: _validateApiKey,
                onChanged: _scheduleModelFetch,
                decoration: InputDecoration(
                  hintText:
                      localizations
                          .screensSettingsApiKeySettingsApiKeyPlaceholder,
                  helperText:
                      _isCompatibilityMode
                        ? localizations.screensSettingsApiKeySettingsCompatibilityKeyHelper
                        : localizations.screensSettingsApiKeySettingsApiKeyHelperText,
                  prefixIcon: const Icon(AppIcons.key),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          _pasteSuccess ? AppIcons.check : AppIcons.paste,
                          color: _pasteSuccess ? Colors.green : null,
                        ),
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        onPressed: _isLoading ? null : _pasteFromClipboard,
                        tooltip:
                            localizations
                                .screensSettingsApiKeySettingsPasteFromClipboard,
                      ),
                      IconButton(
                        icon: Icon(
                          _isObscured ? AppIcons.eye : AppIcons.eyeOff,
                        ),
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        tooltip:
                            _isObscured
                                ? localizations.screensSettingsApiKeySettingsShowKey
                                : localizations.screensSettingsApiKeySettingsHideKey,
                        onPressed:
                            () => setState(() => _isObscured = !_isObscured),
                      ),
                      if (_hasApiKey)
                        IconButton(
                          icon: const Icon(AppIcons.trash, color: Colors.red),
                          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                          tooltip: localizations.screensSettingsApiKeySettingsDeleteKey,
                          onPressed: _isLoading ? null : _removeApiKey,
                        ),
                    ],
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Model Selection
              Text(
                _isCompatibilityMode
                    ? localizations.screensSettingsApiKeySettingsModelName
                    : localizations.screensSettingsApiKeySettingsSelectModel,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              if (_isCompatibilityMode) ...[
                // Custom model text field for compatibility mode
                TextFormField(
                  controller: _customModelController,
                  validator: (value) {
                    if (_isCompatibilityMode &&
                        (value == null || value.trim().isEmpty)) {
                      return localizations.screensSettingsApiKeySettingsModelNameRequired;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'gpt-4o-mini',
                    helperText: localizations.screensSettingsApiKeySettingsModelNameHelper,
                    prefixIcon: const Icon(AppIcons.chip),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ] else ...[
                // OpenAI model dropdown
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue:
                                  _availableModels.any(
                                        (m) => m.id == _selectedModel,
                                      )
                                      ? _selectedModel
                                      : (_availableModels.isNotEmpty
                                          ? _availableModels.first.id
                                          : null),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              items:
                                  _availableModels.map((model) {
                                    return DropdownMenuItem(
                                      value: model.id,
                                      child: Text(model.displayName),
                                    );
                                  }).toList(),
                              onChanged:
                                  _isLoading
                                      ? null
                                      : (value) async {
                                        if (value != null) {
                                          setState(() {
                                            _selectedModel = value;
                                          });
                                          // Save selected model immediately
                                          await _openAIService.setSelectedModel(
                                            value,
                                          );
                                          unawaited(_runModelCheck());
                                        }
                                      },
                            ),
                          ),
                          if (_isLoadingModels)
                            const Padding(
                              padding: EdgeInsets.only(right: 16),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_modelError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _modelError!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  _getModelInfoText(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
              if (_hasApiKey) ...[
                _buildModelCheckCard(localizations),
                const SizedBox(height: 24),
              ],

              // Error Message
              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Warning Text
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  localizations.screensSettingsApiKeySettingsApiKeyTestWarning,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Test & Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _testAndSaveApiKey,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child:
                      _isLoading
                          ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                localizations
                                    .screensSettingsApiKeySettingsTestingApiKey,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          )
                          : Text(
                            _hasApiKey
                                ? (localizations
                                    .screensSettingsApiKeySettingsUpdateApiKey)
                                : (localizations
                                    .screensSettingsApiKeySettingsTestAndSaveApiKey),
                            style: const TextStyle(fontSize: 16),
                          ),
                ),
              ),

              const SizedBox(height: 16),

              // Get API Key Button (only for OpenAI mode)
              if (!_isCompatibilityMode) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : _openApiKeyUrl,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(AppIcons.openExternal),
                        const SizedBox(width: 8),
                        Text(
                          localizations
                              .screensSettingsApiKeySettingsGetApiKeyFromOpenAi,
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),
              _buildManagedCard(localizations),
            ],
          ),
        ),
      ),
    );
  }

  String _formatResetDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    return raw.length >= 10 ? raw.substring(0, 10) : raw;
  }

  Widget _buildManagedCard(AppLocalizations localizations) {
    final theme = Theme.of(context);
    final usage = _managedUsage;
    final remaining = usage?.remainingUsd ?? usage?.limitUsd ?? 2.0;
    final limit = usage?.limitUsd ?? 2.0;
    final progress = limit > 0 ? (usage?.usedUsd ?? 0) / limit : 0.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.sparkles, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    localizations.screensSettingsManagedAiTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    localizations.screensSettingsManagedAiFreeBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              localizations.screensSettingsManagedAiDescription,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            if (_hasAccount)
              Row(
                children: [
                  Icon(
                    AppIcons.personCircle,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      localizations.screensSettingsManagedAiSignedInAs(
                        _accountEmail ?? '',
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              )
            else
              Text(
                localizations.screensSettingsManagedAiLoginRequired,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            const SizedBox(height: 12),
            if (_isManagedMode) ...[
              if (_isLoadingManaged && usage == null)
                Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(localizations.screensSettingsManagedAiLoading),
                  ],
                )
              else if (usage != null) ...[
                Text(
                  localizations.screensSettingsManagedAiActive,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0).toDouble(),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  localizations.screensSettingsManagedAiUsage(
                    '\$${remaining.toStringAsFixed(2)}',
                    '\$${limit.toStringAsFixed(2)}',
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (usage.resetsAt != null)
                  Text(
                    localizations.screensSettingsManagedAiResets(
                      _formatResetDate(usage.resetsAt),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                if (usage.defaultModel.isNotEmpty)
                  Text(
                    localizations.screensSettingsManagedAiModel(
                      usage.defaultModel,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                if (!usage.serviceAvailable)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      localizations.screensSettingsManagedAiUnavailable,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _isLoadingManaged ? null : _refreshManagedUsage,
                    icon: const Icon(AppIcons.refresh, size: 18),
                    label: Text(localizations.screensSettingsManagedAiRefresh),
                  ),
                ),
              ],
              if (_managedError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _managedError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed:
                      _isLoadingManaged
                          ? null
                          : (_hasAccount ? _enableManagedAi : _openAccount),
                  icon:
                      _isLoadingManaged
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Icon(
                            _hasAccount ? AppIcons.sparkles : AppIcons.login,
                          ),
                  label: Text(
                    _hasAccount
                        ? localizations.screensSettingsManagedAiActivate
                        : localizations.screensSettingsManagedAiSignIn,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              if (_managedError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _managedError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: null,
                icon: const Icon(AppIcons.lock, size: 18),
                label: Text(
                  localizations.screensSettingsManagedAiUpgrade,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              localizations.screensSettingsManagedAiUpgradeNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
