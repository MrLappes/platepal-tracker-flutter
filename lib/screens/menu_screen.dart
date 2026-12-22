import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/theme_provider.dart';
import '../services/app_icon_service.dart';
import '../providers/locale_provider.dart';
import '../services/diagnostic_log_service.dart';
import '../services/health_service.dart';
import '../utils/feedback_mail.dart';
import '../utils/link_handler.dart';
import 'package:platepal_tracker/themes/app_icons.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, this.diagnostics});

  /// Local error log, defaulting to the app-wide instance.
  final DiagnosticLogService? diagnostics;

  DiagnosticLogService get _diagnostics =>
      diagnostics ?? DiagnosticLogService.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context).componentsUiCustomTabBarMenu.toUpperCase()} //',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // App Logo Section
          _buildAppLogoSection(context),
          const SizedBox(height: 24),

          // Settings Sections
          _buildSettingsSection(
            context,
            title: AppLocalizations.of(context).screensMenuProfile,
            icon: AppIcons.person,
            children: [
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuUserProfile,
                subtitle:
                    AppLocalizations.of(context).screensMenuEditPersonalInfo,
                icon: AppIcons.personCircle,
                onTap: () => context.push('/settings/profile'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuNutritionGoals,
                subtitle:
                    AppLocalizations.of(context).screensMenuSetNutritionTargets,
                icon: AppIcons.target,
                onTap: () => context.push('/settings/macro-customization'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuViewStatistics,
                subtitle: AppLocalizations.of(context).screensMenuCurrentStats,
                icon: AppIcons.chartBars,
                onTap: () => context.push('/settings/statistics'),
              ),
            ],
          ),

          _buildSettingsSection(
            context,
            title: AppLocalizations.of(context).screensMenuAppearance,
            icon: AppIcons.palette,
            children: [
              _buildThemeSelector(context),
              if (AppIconService.isSupported)
                _buildSettingsTile(
                  context,
                  title: AppLocalizations.of(context).screensAppIconTitle,
                  subtitle: AppLocalizations.of(context).screensAppIconSubtitle,
                  icon: AppIcons.plate,
                  onTap: () => context.push('/settings/app-icon'),
                ),
              _buildLanguageSelector(context),
            ],
          ),

          // AI & Features Section
          _buildSettingsSection(
            context,
            title: AppLocalizations.of(context).screensMenuAiFeatures,
            icon: AppIcons.robot,
            children: [
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuApiKeySettings,
                subtitle:
                    AppLocalizations.of(context).screensMenuConfigureApiKey,
                icon: AppIcons.key,
                onTap: () => context.push('/settings/api-key'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuChatAgentOptions,
                subtitle:
                    AppLocalizations.of(
                      context,
                    ).screensMenuEnableAgentModeDeepSearch,
                icon: AppIcons.thought,
                onTap: () => context.push('/settings/chat-agent'),
              ),
            ],
          ),

          _buildSettingsSection(
            context,
            title: AppLocalizations.of(context).screensMenuDataManagement,
            icon: AppIcons.database,
            children: [
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuAccount,
                subtitle:
                    AppLocalizations.of(context).screensMenuAccountSubtitle,
                icon: AppIcons.personCircle,
                onTap: () => context.push('/settings/account'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuCloudDishes,
                subtitle:
                    AppLocalizations.of(context).screensMenuCloudDishesSubtitle,
                icon: AppIcons.cloud,
                onTap: () => context.push('/settings/cloud-dishes'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuExportData,
                subtitle:
                    AppLocalizations.of(context).screensMenuExportMealData,
                icon: AppIcons.download,
                onTap: () => context.push('/settings/export-data'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuImportData,
                subtitle:
                    AppLocalizations.of(
                      context,
                    ).screensMenuImportMealDataBackup,
                icon: AppIcons.upload,
                onTap: () => context.push('/settings/import-data'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensBackupTitle,
                subtitle:
                    AppLocalizations.of(context).screensMenuBackupSubtitle,
                icon: AppIcons.cloudUpload,
                onTap: () => context.push('/settings/backup'),
              ),
            ],
          ),
          _buildSettingsSection(
            context,
            title: AppLocalizations.of(context).screensMenuHealthAndFitness,
            icon: AppIcons.shieldHeart,
            children: [
              _buildHealthTile(context),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensHabitsTitle,
                subtitle: AppLocalizations.of(context).screensHabitsMenuSubtitle,
                icon: AppIcons.glass,
                onTap: () => context.push('/settings/habits'),
              ),
            ],
          ),
          _buildSettingsSection(
            context,
            title: AppLocalizations.of(context).screensMenuSupport,
            icon: AppIcons.headset,
            children: [
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuSendFeedback,
                subtitle:
                    AppLocalizations.of(context).screensMenuSendFeedbackSubtitle,
                icon: AppIcons.mail,
                onTap: () => _sendFeedback(context),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuReportProblem,
                subtitle:
                    AppLocalizations.of(
                      context,
                    ).screensMenuReportProblemSubtitle,
                icon: AppIcons.bug,
                onTap: () => _reportProblem(context),
              ),
              _buildSettingsTile(
                context,
                title:
                    AppLocalizations.of(context).screensMenuClearDiagnosticLog,
                subtitle:
                    AppLocalizations.of(
                      context,
                    ).screensMenuClearDiagnosticLogSubtitle,
                icon: AppIcons.trash,
                onTap: () => _clearDiagnosticLog(context),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  AppLocalizations.of(context).screensMenuDiagnosticsNote,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
          _buildSettingsSection(
            context,
            title: AppLocalizations.of(context).screensMenuInformation,
            icon: AppIcons.info,
            children: [
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuReplayOnboarding,
                subtitle:
                    AppLocalizations.of(
                      context,
                    ).screensMenuReplayOnboardingSubtitle,
                icon: AppIcons.sparkles,
                onTap: () => context.push('/onboarding'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuAbout,
                subtitle:
                    AppLocalizations.of(context).screensMenuLearnMorePlatePal,
                icon: AppIcons.info,
                onTap: () => context.push('/settings/about'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensPrivacyTitle,
                subtitle: AppLocalizations.of(context).screensPrivacyMenuSubtitle,
                icon: AppIcons.shieldInfo,
                onTap: () => context.push('/privacy'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensLegalTitle,
                subtitle: AppLocalizations.of(context).screensLegalMenuSubtitle,
                icon: AppIcons.gavel,
                onTap: () => context.push('/settings/legal'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuContributors,
                subtitle:
                    AppLocalizations.of(context).screensMenuViewContributors,
                icon: AppIcons.people,
                onTap: () => context.push('/settings/contributions'),
              ),
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).screensMenuPlatePalPromo,
                subtitle:
                    AppLocalizations.of(context).screensMenuPlatePalPromoSubtitle,
                icon: AppIcons.people,
                onTap: () => LinkHandler.openPlatePalPlayStore(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Community: always listed, silent until the user opens it.
          _buildSettingsSection(
            context,
            title: AppLocalizations.of(context).communityMenuTitle,
            icon: AppIcons.people,
            children: [
              _buildSettingsTile(
                context,
                title: AppLocalizations.of(context).communityMenuTitle,
                subtitle: AppLocalizations.of(context).communityMenuSubtitle,
                icon: AppIcons.globe,
                onTap: () => context.push('/community'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _sendFeedback(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final version = await _diagnostics.appVersion();
    try {
      if (await launchUrl(
        feedbackMailUri(l10n.screensMenuFeedbackSubject(version)),
      )) {
        return;
      }
    } catch (_) {}
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.screensMenuNoEmailApp(developerContactEmail)),
      ),
    );
  }

  Future<void> _reportProblem(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await _diagnostics.shareableFile();
      if (file == null) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.screensMenuDiagnosticLogEmpty)),
        );
        return;
      }
      final version = await _diagnostics.appVersion();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/plain')],
          subject: l10n.screensMenuReportProblemSubject(version),
          text: l10n.screensMenuReportProblemShareText(developerContactEmail),
        ),
      );
    } catch (e) {
      debugPrint('Diagnostic log share failed (${e.runtimeType})');
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.screensMenuDiagnosticLogShareFailed)),
      );
    }
  }

  Future<void> _clearDiagnosticLog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _diagnostics.clear();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.screensMenuDiagnosticLogCleared)),
      );
    } catch (e) {
      debugPrint('Diagnostic log clear failed (${e.runtimeType})');
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.screensMenuDiagnosticLogClearFailed)),
      );
    }
  }

  Widget _buildHealthTile(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isConnected = HealthService().isConnected;

    return InkWell(
      onTap: () => context.push('/settings/health'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outline.withValues(alpha: 0.2),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                Icon(
                  AppIcons.shieldHeart,
                  size: 18,
                  color: colorScheme.primary,
                ),
                if (isConnected)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.green,
                        border: Border.all(
                          color: colorScheme.surface,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).screensMenuHealthConnect,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isConnected
                        ? AppLocalizations.of(
                          context,
                        ).screensMenuHealthConnectedSubtitle
                        : AppLocalizations.of(
                          context,
                        ).screensMenuHealthDisconnectedSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              AppIcons.arrowForward,
              size: 14,
              color: colorScheme.primary.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppLogoSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          // App Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: colorScheme.outline.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: Image.asset(
                'assets/icons/icon.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Icon(
                      AppIcons.plate,
                      size: 40,
                      color: colorScheme.primary,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'PLATEPAL TRACKER',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context).screensMenuMadeBy.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.5),
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(children: children),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outline.withValues(alpha: 0.2),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              AppIcons.arrowForward,
              size: 14,
              color: colorScheme.primary.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSelector(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        // Filter out Light and Dark themes, only show base themes
        final baseThemes =
            themeProvider.availableThemes
                .where((themeName) => !['Light', 'Dark'].contains(themeName))
                .toList();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: colorScheme.outline.withValues(alpha: 0.2),
                width: 0.5,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(AppIcons.palette, size: 18, color: colorScheme.primary),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          ).screensMenuTheme.toUpperCase(),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _localizedThemeName(
                            context,
                            themeProvider.currentThemeName,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Theme Mode Selection
              Row(
                children: [
                  Expanded(
                    child: _buildThemeModeButton(
                      context,
                      AppLocalizations.of(context).screensMenuLight,
                      AppIcons.sun,
                      ThemePreference.light,
                      themeProvider,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildThemeModeButton(
                      context,
                      AppLocalizations.of(context).screensMenuDark,
                      AppIcons.moon,
                      ThemePreference.dark,
                      themeProvider,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildThemeModeButton(
                      context,
                      AppLocalizations.of(context).screensMenuSystem,
                      AppIcons.contrast,
                      ThemePreference.system,
                      themeProvider,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Theme Color Selection (only base themes)
              Column(
                children:
                    baseThemes.map((themeName) {
                      final isSelected =
                          themeProvider.currentThemeName == themeName;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              themeProvider.setThemeByName(themeName);
                            },
                            borderRadius: BorderRadius.circular(4),
                            child: Ink(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? colorScheme.primary
                                        : colorScheme.surface,
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? colorScheme.primary
                                          : colorScheme.outline.withValues(
                                            alpha: 0.5,
                                          ),
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _localizedThemeName(
                                  context,
                                  themeName,
                                ).toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color:
                                      isSelected
                                          ? colorScheme.onPrimary
                                          : colorScheme.onSurface,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10,
                                  letterSpacing: 1.0,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  String _localizedThemeName(BuildContext context, String themeName) {
    final l10n = AppLocalizations.of(context);
    return switch (themeName) {
      'Light' => l10n.screensMenuLight,
      'Dark' => l10n.screensMenuDark,
      'Oceanic' => l10n.screensMenuOceanic,
      'Forest' => l10n.screensMenuForest,
      'PlatePal' => l10n.screensMenuPlatePal,
      _ => themeName,
    };
  }

  Widget _buildThemeModeButton(
    BuildContext context,
    String label,
    IconData icon,
    ThemePreference preference,
    ThemeProvider themeProvider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = themeProvider.themePreference == preference;

    return Semantics(
      label: label,
      button: true,
      selected: isSelected,
      onTap: () => themeProvider.setThemePreference(preference),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => themeProvider.setThemePreference(preference),
          borderRadius: BorderRadius.circular(4),
          child: Ink(
            decoration: BoxDecoration(
              color: isSelected ? colorScheme.primary : colorScheme.surface,
              border: Border.all(
                color:
                    isSelected
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.5),
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color:
                        isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color:
                          isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context) {
    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, child) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(AppIcons.globe, size: 18, color: colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(
                        context,
                      ).screensMenuLanguage.toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      localeProvider.selectedLocale == null
                          ? AppLocalizations.of(
                            context,
                          ).screensMenuSystemDefault
                          : _getLanguageName(
                            localeProvider.selectedLocale!.languageCode,
                          ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: colorScheme.outline.withValues(alpha: 0.5),
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: DropdownButton<String>(
                  value:
                      localeProvider.selectedLocale?.languageCode ?? 'system',
                  underline: const SizedBox(),
                  isDense: true,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'system',
                      child: Text(
                        AppLocalizations.of(context).screensMenuSystemDefault,
                      ),
                    ),
                    const DropdownMenuItem(value: 'en', child: Text('EN')),
                    const DropdownMenuItem(value: 'es', child: Text('ES')),
                    const DropdownMenuItem(value: 'de', child: Text('DE')),
                  ],
                  selectedItemBuilder:
                      (context) => [
                        Text(AppLocalizations.of(context).screensMenuSystem),
                        const Text('EN'),
                        const Text('ES'),
                        const Text('DE'),
                      ],
                  onChanged: (String? languageCode) {
                    if (languageCode != null) {
                      localeProvider.setLocale(
                        languageCode == 'system' ? null : Locale(languageCode),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'es':
        return 'Español';
      case 'de':
        return 'Deutsch';
      default:
        return 'English';
    }
  }
}
