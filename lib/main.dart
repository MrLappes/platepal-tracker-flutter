import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/diagnostic_log_service.dart';
import 'services/health_service.dart';
import 'screens/community/community_intro_screen.dart';
import 'models/showcase_post.dart';
import 'screens/community/community_screen.dart';
import 'screens/community/my_posts_screen.dart';
import 'screens/community/post_detail_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/onboarding/onboarding_gate.dart';
import 'services/onboarding_service.dart';
import 'screens/meals_screen.dart';
import 'screens/dish_create_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/meal_plan_screen.dart';
import 'screens/settings/about_screen.dart';
import 'screens/settings/app_icon_screen.dart';
import 'screens/settings/api_key_settings_screen.dart';
import 'screens/settings/macro_customization_screen.dart';
import 'screens/settings/profile_settings_screen.dart';
import 'screens/settings/statistics_screen.dart';
import 'screens/settings/contributors_screen.dart';
import 'screens/settings/export_data_screen.dart';
import 'screens/settings/import_data_screen.dart';
import 'screens/settings/chat_agent_settings_screen.dart';
import 'screens/settings/health_settings_screen.dart';
import 'screens/settings/habits_settings_screen.dart';
import 'screens/water_screen.dart';
import 'screens/settings/legal_screen.dart';
import 'screens/settings/privacy_policy_screen.dart';
import 'screens/settings/backup_settings_screen.dart';
import 'screens/settings/account_screen.dart';
import 'services/account/platepal_account_service.dart';
import 'screens/settings/cloud_dishes_screen.dart';
import 'screens/settings/platepal_inbox_screen.dart';
import 'screens/settings/platepal_link_screen.dart';
import 'components/ui/auto_backup_runner.dart';
import 'screens/platepal_import_screen.dart';
import 'services/community/showcase_links.dart';
import 'services/data/platepal_dish_import.dart';
import 'providers/meal_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/storage_provider.dart';
import 'providers/app_state_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DiagnosticLogService.instance.install();
  final prefs = await SharedPreferences.getInstance();
  _initHealthOnLaunch(); // fire-and-forget
  PlatePalAccountService().refreshFoodPhotoAccess(); // fire-and-forget

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs: prefs)),
        ChangeNotifierProvider(create: (_) => MealProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider(prefs: prefs)),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
      ],
      child: StorageProvider(child: const PlatePalApp()),
    ),
  );
}

/// Load health connection status and refresh calorie-burn cache on app launch.
Future<void> _initHealthOnLaunch() async {
  try {
    final healthService = HealthService();
    await healthService.loadConnectionStatus();
    if (healthService.isConnected) {
      healthService.refreshCaloriesBurnedCache(); // fire-and-forget
    }
  } catch (_) {
    // Non-critical – swallow errors so the app always starts
  }
}

class PlatePalApp extends StatelessWidget {
  const PlatePalApp({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer2<LocaleProvider, ThemeProvider>(
      builder: (context, localeProvider, themeProvider, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle:
              (context) => AppLocalizations.of(context).screensHomeAppTitle,
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: _getThemeMode(themeProvider.themePreference),
          locale: localeProvider.selectedLocale,
          localeResolutionCallback: (locale, supportedLocales) {
            if (locale != null) {
              for (final supportedLocale in supportedLocales) {
                if (supportedLocale.languageCode == locale.languageCode) {
                  return supportedLocale;
                }
              }
            }
            return const Locale('en');
          },
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _router,
          builder:
              (context, child) => AutoBackupRunner(
                onOpenSettings: () => _router.push('/settings/backup'),
                child: child ?? const SizedBox.shrink(),
              ),
        );
      },
    );
  }

  ThemeMode _getThemeMode(ThemePreference preference) {
    switch (preference) {
      case ThemePreference.light:
        return ThemeMode.light;
      case ThemePreference.dark:
        return ThemeMode.dark;
      case ThemePreference.system:
        return ThemeMode.system;
    }
  }
}

// Android hands a cold-start link over as the default route. go_router would
// drop its host, so PlatePal links are resolved here and made to win.
final GoRouter _router = createAppRouter(
  initialLocation: platePalInitialLocation(
    WidgetsBinding.instance.platformDispatcher.defaultRouteName,
  ),
);

/// The app's routes. `/` is the onboarding gate around the main navigation,
/// so deep links pushed on top of it (PlatePal import) still work on a
/// first launch.
@visibleForTesting
GoRouter createAppRouter({
  String? initialLocation,
  OnboardingService? onboarding,
  bool? showHealthStep,
}) => GoRouter(
  initialLocation: initialLocation,
  // A link that started the app must beat the platform default route.
  overridePlatformDefaultLocation: initialLocation != null,
  // platepaltracker://import-dish?d=... arrives as a location with that
  // scheme and host; send it to the import route on top of home.
  redirect:
      (context, state) =>
          platePalImportRedirect(state.uri) ??
          platePalConnectRedirect(state.uri) ??
          showcaseRedirect(state.uri),
  routes: [
    GoRoute(
      path: '/',
      builder:
          (context, state) => OnboardingGate(
            service: onboarding,
            showHealthStep: showHealthStep,
            home:
                (context, {required bool logFirstMeal}) => MainNavigationScreen(
                  initialIndex: logFirstMeal ? 1 : 0,
                  openLogFoodOnStart: logFirstMeal,
                ),
          ),
      routes: [
        GoRoute(
          path: platePalImportRoute.substring(1),
          builder:
              (context, state) =>
                  PlatePalImportScreen(payload: state.uri.queryParameters['d']),
        ),
      ],
    ),
    GoRoute(path: '/meals', builder: (context, state) => const MealsScreen()),
    GoRoute(
      path: '/meal-plan',
      builder: (context, state) => const MealPlanScreen(),
    ),
    GoRoute(
      path: '/dishes/create',
      builder: (context, state) => const DishCreateScreenAdvanced(),
    ),
    GoRoute(path: '/menu', builder: (context, state) => const MenuScreen()),
    GoRoute(
      path: '/community',
      builder: (context, state) => const CommunityGate(),
      routes: [
        GoRoute(
          path: 'intro',
          builder: (context, state) => const CommunityIntroScreen(),
        ),
        GoRoute(
          path: 'my-posts',
          builder: (context, state) => const MyPostsScreen(),
        ),
        GoRoute(
          path: 'post/:id',
          builder:
              (context, state) => PostDetailScreen(
                postId: state.pathParameters['id']!,
                preloaded:
                    state.extra is ShowcasePost
                        ? state.extra! as ShowcasePost
                        : null,
                openedByLink: state.uri.queryParameters['link'] == '1',
              ),
        ),
      ],
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingReplayScreen(),
    ),
    GoRoute(
      path: '/privacy',
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      path: '/calendar',
      builder: (context, state) => const CalendarScreen(),
    ),
    GoRoute(path: '/chat', builder: (context, state) => const ChatScreen()),
    GoRoute(
      path: '/settings/statistics',
      builder: (context, state) => const StatisticsScreen(),
    ), // Settings routes
    GoRoute(
      path: '/settings/app-icon',
      builder: (context, state) => const AppIconScreen(),
    ),
    GoRoute(
      path: '/settings/about',
      builder: (context, state) => const AboutScreen(),
    ),
    GoRoute(
      path: '/settings/api-key',
      builder: (context, state) => const ApiKeySettingsScreen(),
    ),
    GoRoute(
      path: '/settings/profile',
      builder: (context, state) => const ProfileSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/macro-customization',
      builder: (context, state) => const MacroCustomizationScreen(),
    ),
    GoRoute(
      path: '/settings/contributors',
      builder: (context, state) => const ContributorsScreen(),
    ),
    GoRoute(
      path: '/settings/contributions',
      builder: (context, state) => const ContributorsScreen(),
    ),
    GoRoute(
      path: '/settings/export-data',
      builder: (context, state) => const ExportDataScreen(),
    ),
    GoRoute(
      path: '/settings/import-data',
      builder: (context, state) => const ImportDataScreen(),
    ),
    GoRoute(
      path: '/settings/chat-agent',
      builder: (context, state) => const ChatAgentSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/health',
      builder: (context, state) => const HealthSettingsScreen(),
    ),
    GoRoute(path: waterRoute, builder: buildWaterRoute),
    GoRoute(
      path: '/settings/habits',
      builder: (context, state) => const HabitsSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/backup',
      builder: (context, state) => const BackupSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/legal',
      builder: (context, state) => const LegalScreen(),
    ),
    GoRoute(
      path: '/settings/account',
      builder: (context, state) => const AccountScreen(),
    ),
    GoRoute(
      path: '/settings/platepal',
      builder: (context, state) => const PlatePalLinkScreen(),
    ),
    GoRoute(
      path: '/settings/platepal-inbox',
      builder: (context, state) => const PlatePalInboxScreen(),
    ),
    GoRoute(
      path: '/settings/cloud-dishes',
      builder: (context, state) => const CloudDishesScreen(),
    ),
  ],
);
