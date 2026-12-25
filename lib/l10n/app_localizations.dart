import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
  ];

  /// Appended to a calendar day's accessible date when meals or water are logged
  ///
  /// In en, this message translates to:
  /// **'has entries logged'**
  String get screensCalendarHasMealsLogged;

  /// Error loading meal markers for the visible week
  ///
  /// In en, this message translates to:
  /// **'Could not load calendar dates'**
  String get screensCalendarFailedToLoadDates;

  /// Error loading the selected day's nutrition summary
  ///
  /// In en, this message translates to:
  /// **'Could not load nutrition summary'**
  String get screensCalendarFailedToLoadSummary;

  /// Calendar prompt shown when there is no calorie target
  ///
  /// In en, this message translates to:
  /// **'Set up your profile to get daily targets'**
  String get screensCalendarProfileNudge;

  /// Opens profile settings from the calendar
  ///
  /// In en, this message translates to:
  /// **'Set up profile'**
  String get screensCalendarSetUpProfile;

  /// Opens the calendar quick-log dish picker
  ///
  /// In en, this message translates to:
  /// **'Log meal'**
  String get screensCalendarLogMeal;

  /// Empty state for today in the calendar when no meal is logged
  ///
  /// In en, this message translates to:
  /// **'Nothing logged today yet. What did you have?'**
  String get screensCalendarEmptyToday;

  /// Empty state for a past day in the calendar
  ///
  /// In en, this message translates to:
  /// **'Nothing logged on this day. That\'s perfectly fine.'**
  String get screensCalendarEmptyPast;

  /// Empty state for a future day in the calendar
  ///
  /// In en, this message translates to:
  /// **'This day is still open.'**
  String get screensCalendarEmptyFuture;

  /// Calories in a dish serving in the calendar picker
  ///
  /// In en, this message translates to:
  /// **'{calories} kcal per serving'**
  String screensCalendarCaloriesPerServing(int calories);

  /// Error shown when the selected day's meal logs cannot be loaded
  ///
  /// In en, this message translates to:
  /// **'Could not load meals for this day'**
  String get componentsCalendarCalendarDayDetailErrorLoadingMeals;

  /// Message shown when no meals are logged for selected day
  ///
  /// In en, this message translates to:
  /// **'No meals logged for this day'**
  String get componentsCalendarCalendarDayDetailNoMealsLoggedForDay;

  /// Label for dish when name is not available
  ///
  /// In en, this message translates to:
  /// **'Unknown Dish'**
  String get componentsCalendarCalendarDayDetailUnknownDish;

  /// Calories label
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get componentsCalendarMacroSummaryCalories;

  /// Carbs label
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get componentsCalendarMacroSummaryCarbs;

  /// Title for estimated calories info dialog
  ///
  /// In en, this message translates to:
  /// **'Estimated Calories'**
  String get componentsCalendarMacroSummaryEstimatedCalories;

  /// Message explaining estimated calories for past dates
  ///
  /// In en, this message translates to:
  /// **'This data is estimated based on your profile settings and activity level since health data wasn\'t available for this date.'**
  String get componentsCalendarMacroSummaryEstimatedCaloriesMessage;

  /// Title for estimated calories info dialog for today
  ///
  /// In en, this message translates to:
  /// **'Estimated Calories (Today)'**
  String get componentsCalendarMacroSummaryEstimatedCaloriesToday;

  /// Message explaining estimated calories for today
  ///
  /// In en, this message translates to:
  /// **'This is your estimated calorie expenditure for today based on your activity level. Since the day isn\'t complete yet, this represents your base metabolic rate plus estimated activity. Your actual calories burned may be higher if you do more activities today.'**
  String get componentsCalendarMacroSummaryEstimatedCaloriesTodayMessage;

  /// Fat label
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get componentsCalendarMacroSummaryFat;

  /// Fiber nutrition label
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get componentsCalendarMacroSummaryFiber;

  /// Button text to get AI nutrition tip
  ///
  /// In en, this message translates to:
  /// **'Get AI Tip'**
  String get componentsCalendarMacroSummaryGetAiTip;

  /// Progress toward a daily nutrition goal
  ///
  /// In en, this message translates to:
  /// **'{percent}% of goal'**
  String componentsCalendarMacroSummaryPercentOfGoal(int percent);

  /// Nutrition amount above a daily goal
  ///
  /// In en, this message translates to:
  /// **'Over goal by {amount} {unit}'**
  String componentsCalendarMacroSummaryOverBy(String amount, String unit);

  /// Message explaining health data source for complete days
  ///
  /// In en, this message translates to:
  /// **'This data was gathered from health data on your phone, providing accurate calories burned information from your fitness activities for this complete day.'**
  String get componentsCalendarMacroSummaryHealthDataMessage;

  /// Title for health data info dialog
  ///
  /// In en, this message translates to:
  /// **'Health Data'**
  String get componentsCalendarMacroSummaryHealthDataTitle;

  /// Message explaining health data source for today's partial data
  ///
  /// In en, this message translates to:
  /// **'This data was gathered from health data on your phone. Since today isn\'t complete yet, this represents calories burned so far today. Your total may increase as you continue activities throughout the day.'**
  String get componentsCalendarMacroSummaryHealthDataTodayMessage;

  /// Title for health data info dialog when viewing today's partial data
  ///
  /// In en, this message translates to:
  /// **'Health Data (Today - Partial)'**
  String get componentsCalendarMacroSummaryHealthDataTodayPartial;

  /// Title for nutrition summary section
  ///
  /// In en, this message translates to:
  /// **'Nutrition Summary'**
  String get componentsCalendarMacroSummaryNutritionSummary;

  /// Protein label
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get componentsCalendarMacroSummaryProtein;

  /// Short label for protein used in compact macro view
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get componentsCalendarMacroSummaryCompactProtein;

  /// Short label for carbs used in compact macro view
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get componentsCalendarMacroSummaryCompactCarbs;

  /// Short label for fat used in compact macro view
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get componentsCalendarMacroSummaryCompactFat;

  /// Common OK button label
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get componentsCommonOk;

  /// Title for agent steps modal
  ///
  /// In en, this message translates to:
  /// **'Agent Processing Steps'**
  String get componentsChatAgentStepsModalAgentProcessingSteps;

  /// Snack bar text after copying
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get componentsChatAgentStepsModalCopiedToClipboard;

  /// Button text to copy all
  ///
  /// In en, this message translates to:
  /// **'Copy All'**
  String get componentsChatAgentStepsModalCopyAll;

  /// Button text to view full data
  ///
  /// In en, this message translates to:
  /// **'View Full Data'**
  String get componentsChatAgentStepsModalViewFullData;

  /// Button text to view full prompt
  ///
  /// In en, this message translates to:
  /// **'View Full Prompt'**
  String get componentsChatAgentStepsModalViewFullPrompt;

  /// Title for thinking process section
  ///
  /// In en, this message translates to:
  /// **'🧠 Thinking Process'**
  String get componentsChatAgentStepsModalThinkingProcessTitle;

  /// Subtitle for thinking process section
  ///
  /// In en, this message translates to:
  /// **'Real-time agent thinking steps'**
  String get componentsChatAgentStepsModalThinkingProcessSubtitle;

  /// Title for processing steps section
  ///
  /// In en, this message translates to:
  /// **'⚙️ Processing Steps'**
  String get componentsChatAgentStepsModalProcessingStepsTitle;

  /// Subtitle for processing steps section
  ///
  /// In en, this message translates to:
  /// **'Detailed step-by-step execution'**
  String get componentsChatAgentStepsModalProcessingStepsSubtitle;

  /// Title for processing summary card
  ///
  /// In en, this message translates to:
  /// **'Processing Summary'**
  String get componentsChatAgentStepsModalProcessingSummary;

  /// Tooltip for copying summary
  ///
  /// In en, this message translates to:
  /// **'Copy summary data'**
  String get componentsChatAgentStepsModalCopySummaryTooltip;

  /// Label for processing time
  ///
  /// In en, this message translates to:
  /// **'Processing Time'**
  String get componentsChatAgentStepsModalProcessingTime;

  /// Label for bot type
  ///
  /// In en, this message translates to:
  /// **'Bot Type'**
  String get componentsChatAgentStepsModalBotType;

  /// Label for total steps
  ///
  /// In en, this message translates to:
  /// **'Total Steps'**
  String get componentsChatAgentStepsModalTotalSteps;

  /// Label for skipped steps
  ///
  /// In en, this message translates to:
  /// **'Skipped Steps'**
  String get componentsChatAgentStepsModalSkippedSteps;

  /// Label for failed steps
  ///
  /// In en, this message translates to:
  /// **'Failed Steps'**
  String get componentsChatAgentStepsModalFailedSteps;

  /// Label for error recovery stats
  ///
  /// In en, this message translates to:
  /// **'Error Recovery'**
  String get componentsChatAgentStepsModalErrorRecovery;

  /// Label for completed steps
  ///
  /// In en, this message translates to:
  /// **'Completed Steps'**
  String get componentsChatAgentStepsModalCompletedSteps;

  /// Label for deep search setting
  ///
  /// In en, this message translates to:
  /// **'Deep Search'**
  String get componentsChatAgentStepsModalDeepSearch;

  /// Enabled label
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get componentsChatAgentStepsModalEnabled;

  /// Disabled label
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get componentsChatAgentStepsModalDisabled;

  /// Label for modifications section
  ///
  /// In en, this message translates to:
  /// **'Modifications'**
  String get componentsChatAgentStepsModalModifications;

  /// Text when no modifications were needed
  ///
  /// In en, this message translates to:
  /// **'None needed ✨'**
  String get componentsChatAgentStepsModalNoModifications;

  /// Detailed text when no modifications were needed
  ///
  /// In en, this message translates to:
  /// **'Perfect processing! No corrections or modifications were needed.'**
  String get componentsChatAgentStepsModalPerfectProcessing;

  /// Title for pipeline modifications section
  ///
  /// In en, this message translates to:
  /// **'✨ Pipeline Modifications'**
  String get componentsChatAgentStepsModalPipelineModificationsTitle;

  /// Subtitle for pipeline modifications when none
  ///
  /// In en, this message translates to:
  /// **'No modifications were needed - your request was processed smoothly!'**
  String get componentsChatAgentStepsModalPipelineModificationsSubtitle;

  /// Title for step-level modifications
  ///
  /// In en, this message translates to:
  /// **'🔧 Step Modifications'**
  String get componentsChatAgentStepsModalStepModifications;

  /// Tooltip to copy modifications
  ///
  /// In en, this message translates to:
  /// **'Copy modifications'**
  String get componentsChatAgentStepsModalCopyModifications;

  /// Summary label with placeholder
  ///
  /// In en, this message translates to:
  /// **'Summary: {summary}'**
  String componentsChatAgentStepsModalSummaryLabel(String summary);

  /// Title for enhanced system prompt
  ///
  /// In en, this message translates to:
  /// **'🤖 Enhanced System Prompt'**
  String get componentsChatAgentStepsModalEnhancedSystemPrompt;

  /// Tooltip to copy enhanced system prompt
  ///
  /// In en, this message translates to:
  /// **'Copy enhanced system prompt'**
  String get componentsChatAgentStepsModalCopyEnhancedPrompt;

  /// Title for high protein dish
  ///
  /// In en, this message translates to:
  /// **'High protein dish'**
  String get componentsChatDishSuggestionCardHighProtein;

  /// Title for high carb dish
  ///
  /// In en, this message translates to:
  /// **'High carb dish'**
  String get componentsChatDishSuggestionCardHighCarb;

  /// Title for high fat dish
  ///
  /// In en, this message translates to:
  /// **'High fat dish'**
  String get componentsChatDishSuggestionCardHighFat;

  /// Title for balanced dish
  ///
  /// In en, this message translates to:
  /// **'Balanced dish'**
  String get componentsChatDishSuggestionCardBalanced;

  /// Title for unbalanced dish
  ///
  /// In en, this message translates to:
  /// **'Unbalanced dish'**
  String get componentsChatDishSuggestionCardUnbalanced;

  /// Protein label for nutrition bar
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get componentsChatDishSuggestionCardProtein;

  /// Carbs label for nutrition bar
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get componentsChatDishSuggestionCardCarbs;

  /// Fat label for nutrition bar
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get componentsChatDishSuggestionCardFat;

  /// Label for the user in the message bubble
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get componentsChatMessageBubbleYou;

  /// Label for the assistant in the message bubble
  ///
  /// In en, this message translates to:
  /// **'Tilli'**
  String get componentsChatMessageBubbleAssistant;

  /// Tag to identify the bot in the message bubble
  ///
  /// In en, this message translates to:
  /// **'Bot'**
  String get componentsChatMessageBubbleBotTag;

  /// Text shown while a message is being sent
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get componentsChatMessageBubbleSending;

  /// Title for the suggested dishes section
  ///
  /// In en, this message translates to:
  /// **'Suggested Dishes'**
  String get componentsChatMessageBubbleSuggestedDishes;

  /// Label for a recommendation in the message bubble
  ///
  /// In en, this message translates to:
  /// **'Recommendation'**
  String get componentsChatMessageBubbleRecommendation;

  /// Text shown when no recommendations are available
  ///
  /// In en, this message translates to:
  /// **'No recommendations available.'**
  String get componentsChatMessageBubbleNoRecommendationsAvailable;

  /// Length label with placeholder
  ///
  /// In en, this message translates to:
  /// **'Length: {count} characters'**
  String componentsChatAgentStepsModalLengthLabel(int count);

  /// Header for technical details in modification item
  ///
  /// In en, this message translates to:
  /// **'Technical Details'**
  String get componentsChatAgentStepsModalTechnicalDetails;

  /// Header for before/after data changes
  ///
  /// In en, this message translates to:
  /// **'Data Changes'**
  String get componentsChatAgentStepsModalDataChanges;

  /// Label for before data column
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get componentsChatAgentStepsModalBefore;

  /// Label for after data column
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get componentsChatAgentStepsModalAfter;

  /// Status label for skipped steps
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get componentsChatAgentStepsModalStatusSkipped;

  /// Status label when an error was recovered
  ///
  /// In en, this message translates to:
  /// **'Error recovered'**
  String get componentsChatAgentStepsModalStatusErrorRecovered;

  /// Status label when error handling failed
  ///
  /// In en, this message translates to:
  /// **'Error handling failed'**
  String get componentsChatAgentStepsModalStatusErrorHandlingFailed;

  /// Status label for successful completion
  ///
  /// In en, this message translates to:
  /// **'Completed successfully'**
  String get componentsChatAgentStepsModalStatusCompletedSuccessfully;

  /// Generic failed label
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get componentsChatAgentStepsModalFailed;

  /// Low severity label for agent modifications
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get componentsChatAgentStepsModalSeverityLow;

  /// Medium severity label for agent modifications
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get componentsChatAgentStepsModalSeverityMedium;

  /// High severity label for agent modifications
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get componentsChatAgentStepsModalSeverityHigh;

  /// Critical severity label for agent modifications
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get componentsChatAgentStepsModalSeverityCritical;

  /// Label for emergency override badge
  ///
  /// In en, this message translates to:
  /// **'Emergency overrides'**
  String get componentsChatAgentStepsModalBadgeEmergencyOverrides;

  /// Label for AI validations badge
  ///
  /// In en, this message translates to:
  /// **'AI validations'**
  String get componentsChatAgentStepsModalBadgeAiValidations;

  /// Label for automatic fixes badge
  ///
  /// In en, this message translates to:
  /// **'Automatic fixes'**
  String get componentsChatAgentStepsModalBadgeAutomaticFixes;

  /// Total modifications text with placeholder
  ///
  /// In en, this message translates to:
  /// **'Total modifications: {count}'**
  String componentsChatAgentStepsModalTotalModifications(int count);

  /// Header for skip details section
  ///
  /// In en, this message translates to:
  /// **'⏭️ Skip Details'**
  String get componentsChatAgentStepsModalSkipDetails;

  /// Header for metadata section
  ///
  /// In en, this message translates to:
  /// **'📊 Metadata'**
  String get componentsChatAgentStepsModalMetadata;

  /// Header for data output section
  ///
  /// In en, this message translates to:
  /// **'📤 Data Output'**
  String get componentsChatAgentStepsModalDataOutput;

  /// Header for error details section
  ///
  /// In en, this message translates to:
  /// **'❌ Error Details'**
  String get componentsChatAgentStepsModalErrorDetails;

  /// Header for raw step data section
  ///
  /// In en, this message translates to:
  /// **'🔍 Raw Step Data'**
  String get componentsChatAgentStepsModalRawStepData;

  /// ID label with placeholder
  ///
  /// In en, this message translates to:
  /// **'ID: {id}'**
  String componentsChatAgentStepsModalIdLabel(String id);

  /// Time label with placeholder
  ///
  /// In en, this message translates to:
  /// **'Time: {time}'**
  String componentsChatAgentStepsModalTimeLabel(String time);

  /// Fallback label when a processing step has no name
  ///
  /// In en, this message translates to:
  /// **'Unknown Step'**
  String get componentsChatAgentStepsModalUnknownStep;

  /// Fallback explanation for a skipped processing step
  ///
  /// In en, this message translates to:
  /// **'No reason provided'**
  String get componentsChatAgentStepsModalNoReasonProvided;

  /// Fallback when a processing step has no modification summary
  ///
  /// In en, this message translates to:
  /// **'No summary available'**
  String get componentsChatAgentStepsModalNoSummaryAvailable;

  /// Summary of a list value in agent data
  ///
  /// In en, this message translates to:
  /// **'List with {count} items'**
  String componentsChatAgentStepsModalListItems(int count);

  /// Summary of a map value in agent data
  ///
  /// In en, this message translates to:
  /// **'Map with {count} keys'**
  String componentsChatAgentStepsModalMapKeys(int count);

  /// Summary of additional hidden agent data entries
  ///
  /// In en, this message translates to:
  /// **'... and {count} more items'**
  String componentsChatAgentStepsModalMoreItems(int count);

  /// Common tooltip for copy to clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get componentsCommonCopyToClipboard;

  /// Angry Greg personality type
  ///
  /// In en, this message translates to:
  /// **'Angry Greg'**
  String get componentsChatBotProfileCustomizationDialogAngryGreg;

  /// Bot name field label
  ///
  /// In en, this message translates to:
  /// **'Bot Name'**
  String get componentsChatBotProfileCustomizationDialogBotName;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get componentsChatBotProfileCustomizationDialogCancel;

  /// Casual gym bro personality type
  ///
  /// In en, this message translates to:
  /// **'Casual Gym Bro'**
  String get componentsChatBotProfileCustomizationDialogCasualGymBro;

  /// Change avatar button text
  ///
  /// In en, this message translates to:
  /// **'Change Avatar'**
  String get componentsChatBotProfileCustomizationDialogChangeAvatar;

  /// Choose from gallery option
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get componentsChatBotProfileCustomizationDialogChooseFromGallery;

  /// Edit bot profile dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit Bot Profile'**
  String get componentsChatBotProfileCustomizationDialogEditBotProfile;

  /// Fitness coach personality type
  ///
  /// In en, this message translates to:
  /// **'Fitness Coach'**
  String get componentsChatBotProfileCustomizationDialogFitnessCoach;

  /// Nice and friendly personality type
  ///
  /// In en, this message translates to:
  /// **'Nice & Friendly'**
  String get componentsChatBotProfileCustomizationDialogNiceAndFriendly;

  /// Personality field label
  ///
  /// In en, this message translates to:
  /// **'Personality'**
  String get componentsChatBotProfileCustomizationDialogPersonality;

  /// Professional nutritionist personality type
  ///
  /// In en, this message translates to:
  /// **'Professional Nutritionist'**
  String
  get componentsChatBotProfileCustomizationDialogProfessionalNutritionist;

  /// Profile save success message
  ///
  /// In en, this message translates to:
  /// **'Profile saved successfully'**
  String get componentsChatBotProfileCustomizationDialogProfileSaved;

  /// Profile save error message
  ///
  /// In en, this message translates to:
  /// **'Failed to save profile'**
  String get componentsChatBotProfileCustomizationDialogProfileSaveFailed;

  /// Remove avatar button text
  ///
  /// In en, this message translates to:
  /// **'Remove Avatar'**
  String get componentsChatBotProfileCustomizationDialogRemoveAvatar;

  /// Required field validation message
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get componentsChatBotProfileCustomizationDialogRequiredField;

  /// Save button text
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get componentsChatBotProfileCustomizationDialogSave;

  /// Take photo option
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get componentsChatBotProfileCustomizationDialogTakePhoto;

  /// Very angry bro personality type
  ///
  /// In en, this message translates to:
  /// **'Very Angry Bro'**
  String get componentsChatBotProfileCustomizationDialogVeryAngryBro;

  /// Personality description for nutritionist bot
  ///
  /// In en, this message translates to:
  /// **'Professional & Evidence-based'**
  String get componentsChatBotPersonalityDescriptionNutritionist;

  /// Personality description for casual gymbro
  ///
  /// In en, this message translates to:
  /// **'Casual & Motivational'**
  String get componentsChatBotPersonalityDescriptionCasualGymbro;

  /// Personality description for angry Greg
  ///
  /// In en, this message translates to:
  /// **'Intense & Supplement-focused'**
  String get componentsChatBotPersonalityDescriptionAngryGreg;

  /// Personality description for very angry bro
  ///
  /// In en, this message translates to:
  /// **'Extremely Intense'**
  String get componentsChatBotPersonalityDescriptionVeryAngryBro;

  /// Personality description for fitness coach
  ///
  /// In en, this message translates to:
  /// **'Encouraging & Supportive'**
  String get componentsChatBotPersonalityDescriptionFitnessCoach;

  /// Personality description for nice bot
  ///
  /// In en, this message translates to:
  /// **'Friendly & Helpful'**
  String get componentsChatBotPersonalityDescriptionNice;

  /// Tooltip for edit bot profile button
  ///
  /// In en, this message translates to:
  /// **'Edit Bot Profile'**
  String get componentsChatEditBotProfileTooltip;

  /// Error message when image picker fails
  ///
  /// In en, this message translates to:
  /// **'Error picking image: {error}'**
  String componentsChatChatInputErrorPickingImage(Object error);

  /// Message bubble hint for emergency modifications
  ///
  /// In en, this message translates to:
  /// **'{count} emergency fixes applied'**
  String componentsChatMessageBubbleModificationEmergency(int count);

  /// Message bubble hint for AI modifications
  ///
  /// In en, this message translates to:
  /// **'{count} AI enhancements applied'**
  String componentsChatMessageBubbleModificationAi(int count);

  /// Message bubble hint for automatic modifications
  ///
  /// In en, this message translates to:
  /// **'{count} automatic improvements applied'**
  String componentsChatMessageBubbleModificationAutomatic(int count);

  /// Image attached confirmation
  ///
  /// In en, this message translates to:
  /// **'Image attached'**
  String get componentsChatChatInputImageAttached;

  /// Label for added ingredients preview in chat
  ///
  /// In en, this message translates to:
  /// **'Ingredients Added'**
  String get componentsChatChatInputIngredientsAdded;

  /// Tooltip for removing an attached chat ingredient
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String componentsChatChatInputRemoveIngredient(String name);

  /// Confirmation after adding a product as a chat ingredient
  ///
  /// In en, this message translates to:
  /// **'Ingredient added to chat'**
  String get componentsChatChatInputIngredientAdded;

  /// Accessibility label for opening the chat attachment menu
  ///
  /// In en, this message translates to:
  /// **'Add attachments'**
  String get componentsChatChatInputAttachments;

  /// Scan barcode button text
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get componentsChatChatInputScanBarcode;

  /// Search product button text
  ///
  /// In en, this message translates to:
  /// **'Search Product'**
  String get componentsChatChatInputSearchProduct;

  /// Send message button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get componentsChatChatInputSendMessage;

  /// Chat input placeholder
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get componentsChatChatInputTypeMessage;

  /// Analyze nutrition quick action
  ///
  /// In en, this message translates to:
  /// **'Analyze nutrition'**
  String get componentsChatChatWelcomeAnalyzeNutrition;

  /// Calculate macros quick action
  ///
  /// In en, this message translates to:
  /// **'Calculate macros'**
  String get componentsChatChatWelcomeCalculateMacros;

  /// Chat welcome screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Your AI nutrition assistant. Ask me anything about food.'**
  String get componentsChatChatWelcomeChatWelcomeSubtitle;

  /// Chat welcome headline: the assistant introduces itself by name
  ///
  /// In en, this message translates to:
  /// **'Hey, I\'m {name}'**
  String componentsChatChatWelcomeChatWelcomeTitle(String name);

  /// Chat welcome subtitle of the Nutritionist persona; must say it is an AI
  ///
  /// In en, this message translates to:
  /// **'Your AI nutrition assistant: factual, thorough and evidence-minded.'**
  String get componentsChatChatWelcomeSubtitleNutritionist;

  /// Chat welcome subtitle of the CasualGymbro persona; must say it is an AI
  ///
  /// In en, this message translates to:
  /// **'Your AI nutrition assistant. Stay loose, eat well, keep showing up.'**
  String get componentsChatChatWelcomeSubtitleCasualGymbro;

  /// Chat welcome subtitle of the AngryGreg persona; must say it is an AI
  ///
  /// In en, this message translates to:
  /// **'Your AI nutrition assistant. Straight talk, plenty of protein, no excuses.'**
  String get componentsChatChatWelcomeSubtitleAngryGreg;

  /// Chat welcome subtitle of the VeryAngryBro persona; must say it is an AI
  ///
  /// In en, this message translates to:
  /// **'Your AI nutrition assistant. Full intensity. So, what are you eating today?'**
  String get componentsChatChatWelcomeSubtitleVeryAngryBro;

  /// Chat welcome subtitle of the FitnessCoach persona; must say it is an AI
  ///
  /// In en, this message translates to:
  /// **'Your AI nutrition assistant. One step at a time, I\'m in your corner.'**
  String get componentsChatChatWelcomeSubtitleFitnessCoach;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Avocado'**
  String get componentsChatUserAvatarBuddyAvocado;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Strawberry'**
  String get componentsChatUserAvatarBuddyStrawberry;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Lemon'**
  String get componentsChatUserAvatarBuddyLemon;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Carrot'**
  String get componentsChatUserAvatarBuddyCarrot;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Blueberry'**
  String get componentsChatUserAvatarBuddyBlueberry;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Toast'**
  String get componentsChatUserAvatarBuddyToast;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Egg'**
  String get componentsChatUserAvatarBuddyEgg;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Rice ball'**
  String get componentsChatUserAvatarBuddyOnigiri;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Broccoli'**
  String get componentsChatUserAvatarBuddyBroccoli;

  /// Name of a ready-made user avatar
  ///
  /// In en, this message translates to:
  /// **'Mushroom'**
  String get componentsChatUserAvatarBuddyMushroom;

  /// Label above the ready-made user avatars
  ///
  /// In en, this message translates to:
  /// **'Choose an avatar'**
  String get componentsChatUserAvatarChoose;

  /// Button to pick an own avatar picture
  ///
  /// In en, this message translates to:
  /// **'Upload your own picture'**
  String get componentsChatUserAvatarUpload;

  /// Hint that the own avatar picture is only stored on the device
  ///
  /// In en, this message translates to:
  /// **'Your picture stays on this device.'**
  String get componentsChatUserAvatarLocalHint;

  /// Screen reader label of an own avatar picture
  ///
  /// In en, this message translates to:
  /// **'Your own picture'**
  String get componentsChatUserAvatarOwnPicture;

  /// Find alternatives quick action
  ///
  /// In en, this message translates to:
  /// **'Find alternatives'**
  String get componentsChatChatWelcomeFindAlternatives;

  /// Get started section title
  ///
  /// In en, this message translates to:
  /// **'Get started today'**
  String get componentsChatChatWelcomeGetStartedToday;

  /// Ingredient info quick action
  ///
  /// In en, this message translates to:
  /// **'Ingredient info'**
  String get componentsChatChatWelcomeIngredientInfo;

  /// Meal plan help quick action
  ///
  /// In en, this message translates to:
  /// **'Meal plan help'**
  String get componentsChatChatWelcomeMealPlan;

  /// Suggest meal quick action
  ///
  /// In en, this message translates to:
  /// **'Suggest a meal'**
  String get componentsChatChatWelcomeSuggestMeal;

  /// Subtitle for suggest a meal
  ///
  /// In en, this message translates to:
  /// **'Get personalized meal recommendations'**
  String get componentsChatChatWelcomeSuggestMealSubtitle;

  /// Message when tapping on suggest a meal
  ///
  /// In en, this message translates to:
  /// **'Suggest a healthy meal based on my fitness goals'**
  String get componentsChatChatWelcomeSuggestMealMessage;

  /// Subtitle for nutrition analysis
  ///
  /// In en, this message translates to:
  /// **'Analyze the nutritional values of your meals'**
  String get componentsChatChatWelcomeAnalyzeNutritionSubtitle;

  /// Message when tapping on nutrition analysis
  ///
  /// In en, this message translates to:
  /// **'Help me analyze the nutritional values in my meal'**
  String get componentsChatChatWelcomeAnalyzeNutritionMessage;

  /// Subtitle for find alternatives
  ///
  /// In en, this message translates to:
  /// **'Discover healthy food alternatives'**
  String get componentsChatChatWelcomeFindAlternativesSubtitle;

  /// Message when tapping on find alternatives
  ///
  /// In en, this message translates to:
  /// **'Find healthy alternatives to my current meal'**
  String get componentsChatChatWelcomeFindAlternativesMessage;

  /// Subtitle for calculate macros
  ///
  /// In en, this message translates to:
  /// **'Calculate macros for your meals'**
  String get componentsChatChatWelcomeCalculateMacrosSubtitle;

  /// Message when tapping on calculate macros
  ///
  /// In en, this message translates to:
  /// **'Help me calculate the macros for my meals'**
  String get componentsChatChatWelcomeCalculateMacrosMessage;

  /// Subtitle for meal plan
  ///
  /// In en, this message translates to:
  /// **'Create weekly meal plans'**
  String get componentsChatChatWelcomeMealPlanSubtitle;

  /// Message when tapping on meal plan
  ///
  /// In en, this message translates to:
  /// **'Help me create a weekly meal plan'**
  String get componentsChatChatWelcomeMealPlanMessage;

  /// Subtitle for ingredient info
  ///
  /// In en, this message translates to:
  /// **'Learn more about ingredients and their benefits'**
  String get componentsChatChatWelcomeIngredientInfoSubtitle;

  /// Message when tapping on ingredient info
  ///
  /// In en, this message translates to:
  /// **'Tell me about the nutritional benefits of ingredients'**
  String get componentsChatChatWelcomeIngredientInfoMessage;

  /// Help options question
  ///
  /// In en, this message translates to:
  /// **'What can I help you with?'**
  String get componentsChatChatWelcomeWhatCanIHelpWith;

  /// Details button text
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get componentsChatDishSuggestionCardDetails;

  /// Error message when dish screen fails to open
  ///
  /// In en, this message translates to:
  /// **'Error opening dish screen: {error}'**
  String componentsChatDishSuggestionCardErrorOpeningDishScreen(Object error);

  /// Button text to log a dish
  ///
  /// In en, this message translates to:
  /// **'Log Dish'**
  String get componentsChatDishSuggestionCardLogDish;

  /// Question above the weight chips on a dish card
  ///
  /// In en, this message translates to:
  /// **'How much was it?'**
  String get componentsChatDishSuggestionCardWeightCheckTitle;

  /// Screen reader label of a weight chip
  ///
  /// In en, this message translates to:
  /// **'{grams} grams'**
  String componentsChatDishSuggestionCardWeightCheckChipLabel(String grams);

  /// Screen reader label of the chip with the estimated weight
  ///
  /// In en, this message translates to:
  /// **'about {grams} grams'**
  String componentsChatDishSuggestionCardWeightCheckEstimateChipLabel(
    String grams,
  );

  /// Hint for the 400 g chip
  ///
  /// In en, this message translates to:
  /// **'400 g is about a full plate'**
  String get componentsChatDishSuggestionCardWeightCheckFullPlateHint;

  /// Chip that opens a field for the exact total weight
  ///
  /// In en, this message translates to:
  /// **'Enter weight'**
  String get componentsChatDishSuggestionCardWeightCheckEnterWeight;

  /// Chip text after the user typed a weight
  ///
  /// In en, this message translates to:
  /// **'{grams} g (yours)'**
  String componentsChatDishSuggestionCardWeightCheckTypedWeight(String grams);

  /// Title of the dialog for typing the total weight
  ///
  /// In en, this message translates to:
  /// **'Total weight'**
  String get componentsChatDishSuggestionCardWeightCheckDialogTitle;

  /// Label of the field for the total weight
  ///
  /// In en, this message translates to:
  /// **'Weight in grams'**
  String get componentsChatDishSuggestionCardWeightCheckDialogField;

  /// Button that applies the typed weight
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get componentsChatDishSuggestionCardWeightCheckApply;

  /// Total weight of the dish after the chips
  ///
  /// In en, this message translates to:
  /// **'{grams} g in total'**
  String componentsChatDishSuggestionCardWeightCheckTotal(String grams);

  /// Heading of the closed list of ingredient amounts
  ///
  /// In en, this message translates to:
  /// **'Adjust ingredients'**
  String get componentsChatDishSuggestionCardWeightCheckAdjustIngredients;

  /// Screen reader label of the minus button of an ingredient
  ///
  /// In en, this message translates to:
  /// **'Less {name}'**
  String componentsChatDishSuggestionCardWeightCheckLess(String name);

  /// Screen reader label of the plus button of an ingredient
  ///
  /// In en, this message translates to:
  /// **'More {name}'**
  String componentsChatDishSuggestionCardWeightCheckMore(String name);

  /// Screen reader label of the amount field of an ingredient
  ///
  /// In en, this message translates to:
  /// **'Amount of {name}'**
  String componentsChatDishSuggestionCardWeightCheckAmount(String name);

  /// Screen reader label of calories that are still an estimate
  ///
  /// In en, this message translates to:
  /// **'about {kcal} kcal'**
  String componentsChatDishSuggestionCardWeightCheckCaloriesApprox(String kcal);

  /// Close button text
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get componentsChatMessageBubbleClose;

  /// Ingredients data type
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get componentsChatMessageBubbleIngredients;

  /// Message copied success message
  ///
  /// In en, this message translates to:
  /// **'Message copied to clipboard'**
  String get componentsChatMessageBubbleMessageCopied;

  /// Retry message button text
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get componentsChatMessageBubbleRetryMessage;

  /// Generic select button text
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get componentsChatMessageBubbleSelect;

  /// Agent steps tap instruction
  ///
  /// In en, this message translates to:
  /// **'Tap to view agent steps'**
  String get componentsChatMessageBubbleTapToViewAgentSteps;

  /// Label for yesterday in date formatting
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get componentsChatMessageBubbleYesterday;

  /// Dish name label
  ///
  /// In en, this message translates to:
  /// **'Dish Name'**
  String get componentsChatNutritionAnalysisCardDishName;

  /// Nutrition analysis section title
  ///
  /// In en, this message translates to:
  /// **'Nutrition Analysis'**
  String get componentsChatNutritionAnalysisCardNutritionAnalysis;

  /// Quick actions section title
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get componentsChatQuickActionsQuickActions;

  /// Edit user profile dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit User Profile'**
  String get componentsChatUserProfileCustomizationDialogEditUserProfile;

  /// Username field label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get componentsChatUserProfileCustomizationDialogUsername;

  /// Delete button text
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get componentsDishesDishCardDelete;

  /// Menu item text to edit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get componentsDishesDishCardEdit;

  /// Button text to add ingredient
  ///
  /// In en, this message translates to:
  /// **'Add Ingredient'**
  String get componentsDishesDishFormIngredientFormModalAddIngredient;

  /// Edit Ingredient
  ///
  /// In en, this message translates to:
  /// **'Edit Ingredient'**
  String get componentsDishesDishFormIngredientFormModalEditIngredient;

  /// g
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get componentsDishesDishFormIngredientFormModalGrams;

  /// Label for ingredient name field
  ///
  /// In en, this message translates to:
  /// **'Ingredient Name'**
  String get componentsDishesDishFormIngredientFormModalIngredientName;

  /// Enter ingredient name
  ///
  /// In en, this message translates to:
  /// **'Enter ingredient name'**
  String
  get componentsDishesDishFormIngredientFormModalIngredientNamePlaceholder;

  /// kcal
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get componentsDishesDishFormIngredientFormModalKcal;

  /// Nutrition Information
  ///
  /// In en, this message translates to:
  /// **'Nutrition Information'**
  String get componentsDishesDishFormIngredientFormModalNutritionInformation;

  /// Nutrition information per 100g label
  ///
  /// In en, this message translates to:
  /// **'Nutrition per 100g'**
  String get componentsDishesDishFormIngredientFormModalNutritionPer100g;

  /// Validation message for empty ingredient name
  ///
  /// In en, this message translates to:
  /// **'Please enter an ingredient name'**
  String
  get componentsDishesDishFormIngredientFormModalPleaseEnterIngredientName;

  /// Please enter a quantity
  ///
  /// In en, this message translates to:
  /// **'Please enter a quantity'**
  String get componentsDishesDishFormIngredientFormModalPleaseEnterQuantity;

  /// Please enter a valid number
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get componentsDishesDishFormIngredientFormModalPleaseEnterValidNumber;

  /// Product quantity label
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get componentsDishesDishFormIngredientFormModalQuantity;

  /// Enter quantity
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get componentsDishesDishFormIngredientFormModalQuantityPlaceholder;

  /// Nutritional Information
  ///
  /// In en, this message translates to:
  /// **'Nutritional Information'**
  String get componentsDishesDishFormSmartNutritionCardNutritionalInformation;

  /// Placeholder text for notes field
  ///
  /// In en, this message translates to:
  /// **'Add notes (optional)'**
  String get componentsModalsDishLogModalAddNotes;

  /// Breakfast meal type
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get componentsModalsDishLogModalBreakfast;

  /// Label for calculated nutrition section
  ///
  /// In en, this message translates to:
  /// **'Calculated Nutrition'**
  String get componentsModalsDishLogModalCalculatedNutrition;

  /// Dinner meal type
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get componentsModalsDishLogModalDinner;

  /// Success message when dish is logged
  ///
  /// In en, this message translates to:
  /// **'Dish logged successfully!'**
  String get componentsModalsDishLogModalDishLoggedSuccessfully;

  /// Warning for dish logging errors
  ///
  /// In en, this message translates to:
  /// **'There was an error logging the dish'**
  String get componentsModalsDishLogModalErrorLoggingDish;

  /// Title for the log dish modal
  ///
  /// In en, this message translates to:
  /// **'Log Dish'**
  String get componentsModalsDishLogModalLogDishTitle;

  /// Lunch meal type
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get componentsModalsDishLogModalLunch;

  /// Label for notes field
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get componentsModalsDishLogModalNotes;

  /// Label for portion size
  ///
  /// In en, this message translates to:
  /// **'Portion Size'**
  String get componentsModalsDishLogModalPortionSize;

  /// Button text to select date
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get componentsModalsDishLogModalSelectDate;

  /// Label for meal type selection
  ///
  /// In en, this message translates to:
  /// **'Select Meal Type'**
  String get componentsModalsDishLogModalSelectMealType;

  /// Label for selecting the time of a dish log
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get componentsModalsDishLogModalSelectTime;

  /// Snack meal type
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get componentsModalsDishLogModalSnack;

  /// Barcode scanner title
  ///
  /// In en, this message translates to:
  /// **'Barcode Scanner'**
  String get componentsScannerBarcodeScannerBarcodeScanner;

  /// Error message for barcode scanning
  ///
  /// In en, this message translates to:
  /// **'Error scanning barcode: {error}'**
  String componentsScannerBarcodeScannerErrorScanningBarcode(String error);

  /// Open settings button text
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get componentsScannerBarcodeScannerOpenSettings;

  /// Message when product is not found
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get componentsScannerBarcodeScannerProductNotFound;

  /// Instruction text for barcode scanning
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode to quickly add products'**
  String get componentsScannerBarcodeScannerScanBarcodeToAddProduct;

  /// Status message while scanning
  ///
  /// In en, this message translates to:
  /// **'Scanning barcode...'**
  String get componentsScannerBarcodeScannerScanningBarcode;

  /// Close scanner after camera permission is denied
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get componentsScannerBarcodeScannerClose;

  /// Instructions when camera permission is denied
  ///
  /// In en, this message translates to:
  /// **'Allow camera access for this app in system settings.'**
  String get componentsScannerBarcodeScannerPermissionHint;

  /// Camera scanner error
  ///
  /// In en, this message translates to:
  /// **'Scanner error: {errorCode}'**
  String componentsScannerBarcodeScannerScannerError(String errorCode);

  /// Barcode product service failed
  ///
  /// In en, this message translates to:
  /// **'Food data is unavailable. Try again.'**
  String get componentsScannerBarcodeScannerServiceUnavailable;

  /// Turn on the scanner flashlight
  ///
  /// In en, this message translates to:
  /// **'Turn flashlight on'**
  String get componentsScannerBarcodeScannerTorchOn;

  /// Turn off the scanner flashlight
  ///
  /// In en, this message translates to:
  /// **'Turn flashlight off'**
  String get componentsScannerBarcodeScannerTorchOff;

  /// Placeholder text for product search
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get componentsScannerProductSearchSearchProducts;

  /// Open product filters and sorting
  ///
  /// In en, this message translates to:
  /// **'Filters & Sort'**
  String get componentsScannerProductSearchFiltersAndSort;

  /// Nutrition grade filter heading
  ///
  /// In en, this message translates to:
  /// **'NUTRI-SCORE'**
  String get componentsScannerProductSearchNutriScore;

  /// Any nutrition grade
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get componentsScannerProductSearchAny;

  /// Sorting heading
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get componentsScannerProductSearchSortBy;

  /// Popular products section
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get componentsScannerProductSearchPopular;

  /// Search results heading
  ///
  /// In en, this message translates to:
  /// **'Results for \"{query}\"'**
  String componentsScannerProductSearchResultsFor(String query);

  /// Locally saved items section
  ///
  /// In en, this message translates to:
  /// **'My database'**
  String get componentsScannerProductSearchMyDatabase;

  /// Open Food Facts products section
  ///
  /// In en, this message translates to:
  /// **'Global feed'**
  String get componentsScannerProductSearchGlobalFeed;

  /// Last page of search results
  ///
  /// In en, this message translates to:
  /// **'End of results'**
  String get componentsScannerProductSearchEndOfResults;

  /// Empty browse screen prompt
  ///
  /// In en, this message translates to:
  /// **'Select a category or type to search'**
  String get componentsScannerProductSearchSelectCategoryOrSearch;

  /// Empty search results prompt
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String componentsScannerProductSearchNoResultsFor(String query);

  /// Unnamed product
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get componentsScannerProductSearchUnknown;

  /// Calories unit
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get componentsScannerProductSearchKcal;

  /// Protein abbreviation in result summaries
  ///
  /// In en, this message translates to:
  /// **'P:'**
  String get componentsScannerProductSearchProteinAbbreviation;

  /// Carbohydrate abbreviation in result summaries
  ///
  /// In en, this message translates to:
  /// **'C:'**
  String get componentsScannerProductSearchCarbsAbbreviation;

  /// Fat abbreviation in result summaries
  ///
  /// In en, this message translates to:
  /// **'F:'**
  String get componentsScannerProductSearchFatAbbreviation;

  /// Gram unit in result summaries
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get componentsScannerProductSearchGramsAbbreviation;

  /// Local ingredient result type
  ///
  /// In en, this message translates to:
  /// **'Ingredient'**
  String get componentsScannerProductSearchIngredient;

  /// Number of ingredients in a local dish result
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient — dish} other{{count} ingredients — dish}}'**
  String componentsScannerProductSearchDishIngredients(int count);

  /// Failed to load browse results
  ///
  /// In en, this message translates to:
  /// **'Products are unavailable. Try again.'**
  String get componentsScannerProductSearchBrowseUnavailable;

  /// Name of a product with no identifying data
  ///
  /// In en, this message translates to:
  /// **'Unknown product'**
  String get componentsScannerProductSearchUnknownProduct;

  /// All product categories
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get componentsScannerProductSearchCategoryAll;

  /// Fruit category
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get componentsScannerProductSearchCategoryFruits;

  /// Vegetable category
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get componentsScannerProductSearchCategoryVegetables;

  /// Dairy category
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get componentsScannerProductSearchCategoryDairy;

  /// Meat category
  ///
  /// In en, this message translates to:
  /// **'Meat'**
  String get componentsScannerProductSearchCategoryMeat;

  /// Seafood category
  ///
  /// In en, this message translates to:
  /// **'Seafood'**
  String get componentsScannerProductSearchCategorySeafood;

  /// Beverage category
  ///
  /// In en, this message translates to:
  /// **'Beverages'**
  String get componentsScannerProductSearchCategoryBeverages;

  /// Cereal category
  ///
  /// In en, this message translates to:
  /// **'Cereals'**
  String get componentsScannerProductSearchCategoryCereals;

  /// Bread category
  ///
  /// In en, this message translates to:
  /// **'Breads'**
  String get componentsScannerProductSearchCategoryBreads;

  /// Snack category
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get componentsScannerProductSearchCategorySnacks;

  /// Sweets category
  ///
  /// In en, this message translates to:
  /// **'Sweets'**
  String get componentsScannerProductSearchCategorySweets;

  /// Legume category
  ///
  /// In en, this message translates to:
  /// **'Legumes'**
  String get componentsScannerProductSearchCategoryLegumes;

  /// Nut category
  ///
  /// In en, this message translates to:
  /// **'Nuts'**
  String get componentsScannerProductSearchCategoryNuts;

  /// Condiment category
  ///
  /// In en, this message translates to:
  /// **'Condiments'**
  String get componentsScannerProductSearchCategoryCondiments;

  /// Oil and fat category
  ///
  /// In en, this message translates to:
  /// **'Oils & Fats'**
  String get componentsScannerProductSearchCategoryOilsAndFats;

  /// Frozen foods category
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get componentsScannerProductSearchCategoryFrozen;

  /// Prepared meals category
  ///
  /// In en, this message translates to:
  /// **'Ready Meals'**
  String get componentsScannerProductSearchCategoryReadyMeals;

  /// Baby food category
  ///
  /// In en, this message translates to:
  /// **'Baby Foods'**
  String get componentsScannerProductSearchCategoryBabyFoods;

  /// Sort by popularity
  ///
  /// In en, this message translates to:
  /// **'Most Popular'**
  String get componentsScannerProductSearchSortPopularity;

  /// Sort by name
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get componentsScannerProductSearchSortName;

  /// Sort by date
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get componentsScannerProductSearchSortNewest;

  /// Sort by completeness
  ///
  /// In en, this message translates to:
  /// **'Most Complete'**
  String get componentsScannerProductSearchSortCompleteness;

  /// Retry button text
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get componentsSharedErrorDisplayRetry;

  /// Calendar label
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get componentsUiCustomTabBarCalendar;

  /// Chat label
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get componentsUiCustomTabBarChat;

  /// Meals label
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get componentsUiCustomTabBarMeals;

  /// Menu label
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get componentsUiCustomTabBarMenu;

  /// AI thinking status message
  ///
  /// In en, this message translates to:
  /// **'AI is thinking...'**
  String get providersChatProviderAiThinking;

  /// Default chat message when only ingredients are attached
  ///
  /// In en, this message translates to:
  /// **'What can I make with these ingredients?'**
  String get providersChatProviderIngredientsPrompt;

  /// Test response message when no API key is configured
  ///
  /// In en, this message translates to:
  /// **'Thanks for trying PlatePal! This is a test response to show you how our AI assistant works. To get real nutrition advice and meal suggestions, please configure your OpenAI API key in settings.'**
  String get providersChatProviderTestChatResponse;

  /// Welcome message for test chat mode
  ///
  /// In en, this message translates to:
  /// **'This is test mode! I can help you explore PlatePal\'s features. Try asking me about nutrition, meal planning, or food recommendations.'**
  String get providersChatProviderTestChatWelcome;

  /// Welcome message for chat
  ///
  /// In en, this message translates to:
  /// **'Welcome to your AI nutrition assistant! Ask me anything about meals, nutrition, or your fitness goals.'**
  String get providersChatProviderWelcomeToChat;

  /// Title for AI nutrition tips
  ///
  /// In en, this message translates to:
  /// **'AI Nutrition Tip'**
  String get screensCalendarAiNutritionTip;

  /// Prompt to configure API key for AI tips
  ///
  /// In en, this message translates to:
  /// **'Please configure your OpenAI API key in settings to use AI tips'**
  String get screensCalendarConfigureApiKeyForAiTips;

  /// Title for delete log dialog
  ///
  /// In en, this message translates to:
  /// **'Delete Log'**
  String get screensCalendarDeleteLog;

  /// Confirmation message for deleting a meal log
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this logged meal?'**
  String get screensCalendarDeleteLogConfirmation;

  /// Error message when meal log deletion fails
  ///
  /// In en, this message translates to:
  /// **'Failed to delete meal log'**
  String get screensCalendarFailedToDeleteMealLog;

  /// Error getting AI tip
  ///
  /// In en, this message translates to:
  /// **'Failed to get AI tip. Please try again.'**
  String get screensCalendarFailedToGetAiTip;

  /// Success message after deleting a meal log
  ///
  /// In en, this message translates to:
  /// **'Meal log deleted successfully'**
  String get screensCalendarMealLogDeletedSuccessfully;

  /// OK button text
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get screensCalendarOk;

  /// Chat assistant title
  ///
  /// In en, this message translates to:
  /// **'AI Chat Assistant'**
  String get screensChatChatAssistant;

  /// Header for the chat processing indicator
  ///
  /// In en, this message translates to:
  /// **'SYSTEM ANALYZING ::'**
  String get screensChatSystemAnalyzing;

  /// Chat cleared success message
  ///
  /// In en, this message translates to:
  /// **'Chat history cleared'**
  String get screensChatChatCleared;

  /// Clear chat button text
  ///
  /// In en, this message translates to:
  /// **'Clear Chat'**
  String get screensChatClearChat;

  /// Clear chat confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear the chat history? This action cannot be undone.'**
  String get screensChatClearChatConfirmation;

  /// Configure API key button text
  ///
  /// In en, this message translates to:
  /// **'Configure API Key'**
  String get screensChatConfigureApiKeyButton;

  /// No API key error message
  ///
  /// In en, this message translates to:
  /// **'Please configure your OpenAI API key in settings to use the AI chat assistant.'**
  String get screensChatConfigureApiKeyToUseChat;

  /// Loading message
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get screensChatLoading;

  /// No API key error title
  ///
  /// In en, this message translates to:
  /// **'No API key configured'**
  String get screensChatNoApiKeyConfigured;

  /// Basic Information
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get screensDishCreateBasicInfo;

  /// Camera
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get screensDishCreateCamera;

  /// Category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get screensDishCreateCategory;

  /// Are you sure you want to delete this ingredient?
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this ingredient?'**
  String get screensDishCreateConfirmDeleteIngredient;

  /// Button text to create new dish
  ///
  /// In en, this message translates to:
  /// **'Create Dish'**
  String get screensDishCreateCreateDish;

  /// Delete Ingredient
  ///
  /// In en, this message translates to:
  /// **'Delete Ingredient'**
  String get screensDishCreateDeleteIngredient;

  /// Description
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get screensDishCreateDescription;

  /// Enter description (optional)
  ///
  /// In en, this message translates to:
  /// **'Enter description (optional)'**
  String get screensDishCreateDescriptionPlaceholder;

  /// Success message for dish creation
  ///
  /// In en, this message translates to:
  /// **'Dish created successfully'**
  String get screensDishCreateDishCreatedSuccessfully;

  /// Enter dish name
  ///
  /// In en, this message translates to:
  /// **'Enter dish name'**
  String get screensDishCreateDishNamePlaceholder;

  /// Success message for dish update
  ///
  /// In en, this message translates to:
  /// **'Dish updated successfully'**
  String get screensDishCreateDishUpdatedSuccessfully;

  /// Title for editing dish screen
  ///
  /// In en, this message translates to:
  /// **'Edit Dish'**
  String get screensDishCreateEditDish;

  /// Error message for dish save failure
  ///
  /// In en, this message translates to:
  /// **'Error saving dish'**
  String get screensDishCreateErrorSavingDish;

  /// Favorite toggle label
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get screensDishCreateFavorite;

  /// Gallery
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get screensDishCreateGallery;

  /// Ingredient deleted
  ///
  /// In en, this message translates to:
  /// **'Ingredient deleted'**
  String get screensDishCreateIngredientDeleted;

  /// Description for favorite toggle
  ///
  /// In en, this message translates to:
  /// **'Mark as favorite dish'**
  String get screensDishCreateMarkAsFavorite;

  /// Empty state text for ingredients list
  ///
  /// In en, this message translates to:
  /// **'No ingredients added yet'**
  String get screensDishCreateNoIngredientsAdded;

  /// Nutrition recalculated from ingredients
  ///
  /// In en, this message translates to:
  /// **'Nutrition recalculated from ingredients'**
  String get screensDishCreateNutritionRecalculated;

  /// Section title for dish options
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get screensDishCreateOptions;

  /// Validation message for empty dish name
  ///
  /// In en, this message translates to:
  /// **'Please enter a dish name'**
  String get screensDishCreatePleaseEnterDishName;

  /// Success message when product is added
  ///
  /// In en, this message translates to:
  /// **'Product added successfully'**
  String get screensDishCreateProductAddedSuccessfully;

  /// Remove image button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get screensDishCreateRemoveImage;

  /// Save Dish
  ///
  /// In en, this message translates to:
  /// **'Save Dish'**
  String get screensDishCreateSaveDish;

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'PlatePal Tracker'**
  String get screensHomeAppTitle;

  /// Message when local data storage fails to initialize
  ///
  /// In en, this message translates to:
  /// **'Unable to load your data.'**
  String get providersStorageError;

  /// Button to retry initializing local data storage
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get providersStorageRetry;

  /// Success message when dish added to favorites
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get screensMealsAddedToFavorites;

  /// Menu item to add dish to favorites
  ///
  /// In en, this message translates to:
  /// **'Add to Favorites'**
  String get screensMealsAddToFavorites;

  /// Filter option to show all categories
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get screensMealsAllCategories;

  /// Empty state subtitle encouraging dish creation
  ///
  /// In en, this message translates to:
  /// **'Add your first one: scan a barcode, search a product or type it in.'**
  String get screensMealsCreateFirstDish;

  /// Dialog title for dish deletion
  ///
  /// In en, this message translates to:
  /// **'Delete Dish'**
  String get screensMealsDeleteDish;

  /// Confirmation message for dish deletion
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{dishName}\"?'**
  String screensMealsDeleteDishConfirmation(String dishName);

  /// Success message after dish deletion
  ///
  /// In en, this message translates to:
  /// **'Dish deleted successfully'**
  String get screensMealsDishDeletedSuccessfully;

  /// Error message when dishes fail to load
  ///
  /// In en, this message translates to:
  /// **'Error loading dishes'**
  String get screensMealsErrorLoadingDishes;

  /// Advice shown after a meal list load error
  ///
  /// In en, this message translates to:
  /// **'Could not load your dishes. Please try again.'**
  String get screensMealsLoadFailedHint;

  /// Error message when dish update fails
  ///
  /// In en, this message translates to:
  /// **'Error updating dish'**
  String get screensMealsErrorUpdatingDish;

  /// Error message when dish deletion fails
  ///
  /// In en, this message translates to:
  /// **'Failed to delete dish'**
  String get screensMealsFailedToDeleteDish;

  /// Empty state title when no dishes exist
  ///
  /// In en, this message translates to:
  /// **'No dishes yet'**
  String get screensMealsNoDishesCreated;

  /// Message when search returns no results
  ///
  /// In en, this message translates to:
  /// **'No dishes found'**
  String get screensMealsNoDishesFound;

  /// Dish category shown when no meal category is assigned
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get screensMealsOtherCategory;

  /// Success message when dish removed from favorites
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get screensMealsRemovedFromFavorites;

  /// Menu item to remove dish from favorites
  ///
  /// In en, this message translates to:
  /// **'Remove from Favorites'**
  String get screensMealsRemoveFromFavorites;

  /// Placeholder text for dish search field
  ///
  /// In en, this message translates to:
  /// **'Search dishes...'**
  String get screensMealsSearchDishes;

  /// Suggestion when no search results found
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search terms'**
  String get screensMealsTryAdjustingSearch;

  /// About option
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get screensMenuAbout;

  /// AI and features settings section
  ///
  /// In en, this message translates to:
  /// **'AI & Features'**
  String get screensMenuAiFeatures;

  /// API key settings
  ///
  /// In en, this message translates to:
  /// **'AI Settings'**
  String get screensMenuApiKeySettings;

  /// Appearance settings section
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get screensMenuAppearance;

  /// Chat agent options title
  ///
  /// In en, this message translates to:
  /// **'Chat Agent Options'**
  String get screensMenuChatAgentOptions;

  /// Subtitle for API key settings
  ///
  /// In en, this message translates to:
  /// **'PlatePal AI (\$2 free/month) or your own API key'**
  String get screensMenuConfigureApiKey;

  /// Contributors option
  ///
  /// In en, this message translates to:
  /// **'Contributors'**
  String get screensMenuContributors;

  /// Current stats section title
  ///
  /// In en, this message translates to:
  /// **'Current Stats'**
  String get screensMenuCurrentStats;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get screensMenuDark;

  /// Data management settings section
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get screensMenuDataManagement;

  /// Subtitle for user profile settings
  ///
  /// In en, this message translates to:
  /// **'Edit your personal information'**
  String get screensMenuEditPersonalInfo;

  /// Chat agent options subtitle
  ///
  /// In en, this message translates to:
  /// **'Enable agent mode, deep search, and more'**
  String get screensMenuEnableAgentModeDeepSearch;

  /// Export data option
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get screensMenuExportData;

  /// Subtitle for export data option
  ///
  /// In en, this message translates to:
  /// **'Export your meal data'**
  String get screensMenuExportMealData;

  /// Import data option
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get screensMenuImportData;

  /// Subtitle for import data option
  ///
  /// In en, this message translates to:
  /// **'Import meal data from backup'**
  String get screensMenuImportMealDataBackup;

  /// Information settings section
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get screensMenuInformation;

  /// Language selector label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get screensMenuLanguage;

  /// Language choice that follows the device language
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get screensMenuSystemDefault;

  /// Subtitle for about option
  ///
  /// In en, this message translates to:
  /// **'Learn more about PlatePal'**
  String get screensMenuLearnMorePlatePal;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get screensMenuLight;

  /// App creator credit
  ///
  /// In en, this message translates to:
  /// **'Made by MrLappes'**
  String get screensMenuMadeBy;

  /// Nutrition goals settings
  ///
  /// In en, this message translates to:
  /// **'Nutrition Goals'**
  String get screensMenuNutritionGoals;

  /// Display name of the Oceanic color theme
  ///
  /// In en, this message translates to:
  /// **'Oceanic'**
  String get screensMenuOceanic;

  /// Display name of the Forest color theme
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get screensMenuForest;

  /// Display name of the PlatePal color theme
  ///
  /// In en, this message translates to:
  /// **'PlatePal'**
  String get screensMenuPlatePal;

  /// Profile label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get screensMenuProfile;

  /// Subtitle for nutrition goals settings
  ///
  /// In en, this message translates to:
  /// **'Set your daily nutrition targets'**
  String get screensMenuSetNutritionTargets;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get screensMenuSystem;

  /// Theme selector label
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get screensMenuTheme;

  /// User profile settings
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get screensMenuUserProfile;

  /// Subtitle for contributors option
  ///
  /// In en, this message translates to:
  /// **'View project contributors'**
  String get screensMenuViewContributors;

  /// View statistics button text
  ///
  /// In en, this message translates to:
  /// **'View Statistics'**
  String get screensMenuViewStatistics;

  /// Title of the in-app privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get screensPrivacyTitle;

  /// Effective date of the privacy policy
  ///
  /// In en, this message translates to:
  /// **'Effective date: 2026-12-19'**
  String get screensPrivacyEffectiveDate;

  /// Privacy policy overview heading
  ///
  /// In en, this message translates to:
  /// **'At a glance'**
  String get screensPrivacyOverviewTitle;

  /// Privacy policy overview
  ///
  /// In en, this message translates to:
  /// **'PlatePal Tracker is an offline-first nutrition tracker. Local meals and your own API key need no account, and the app has no analytics, advertising, or tracking SDKs. Optional PlatePal accounts, managed AI and online dishes contact our backend only when you choose them; other network features contact their providers when used.'**
  String get screensPrivacyOverviewBody;

  /// Local storage section heading
  ///
  /// In en, this message translates to:
  /// **'Data on your device'**
  String get screensPrivacyStorageTitle;

  /// Local storage and API key handling
  ///
  /// In en, this message translates to:
  /// **'Dishes, meal logs, profile information (including body measurements), goals, chat history, and settings are stored on your device in SQLite or SharedPreferences. Saved food photos may also be kept in app storage. The API key you enter is stored using the platform\'s secure storage and is never sent to our backend; legacy keys in SharedPreferences are migrated when possible. A PlatePal account session token is also kept in secure storage, and your account email is kept in app preferences.'**
  String get screensPrivacyStorageBody;

  /// Optional AI chat section heading
  ///
  /// In en, this message translates to:
  /// **'AI chat'**
  String get screensPrivacyAiTitle;

  /// Privacy policy section about optional AI chat modes
  ///
  /// In en, this message translates to:
  /// **'AI is optional and asks for your consent before first use, separately for each mode. With PlatePal AI, your messages, meal photos you attach and the profile and meal context needed to answer go to the PlatePal server (hosted by Hostinger in Frankfurt, Germany), then to OpenRouter and a model provider such as Google, which may process them outside the EU. We ask OpenRouter to use only providers that do not store prompts or train on them (data_collection=deny); we store your account email, monthly usage cost and request metadata, not your chat content. With your own API key, your key stays in platform secure storage and your data goes directly from your phone to the provider you chose, under that provider\'s terms; we do not receive those requests. AI answers are generated automatically and may be wrong; they are not medical advice. You can report an answer in the app, and you can withdraw your consent under Legal & privacy at any time. Fill in nutrition with AI sends the dish name, description, ingredient names and servings only when you tap it, and only after you agreed.'**
  String get screensPrivacyAiBody;

  /// Privacy policy section about accounts and online dishes
  ///
  /// In en, this message translates to:
  /// **'PlatePal accounts and online dishes'**
  String get screensPrivacyAccountTitle;

  /// Privacy policy section about optional accounts and online dishes
  ///
  /// In en, this message translates to:
  /// **'Using PlatePal AI requires a PlatePal account with your email and password; optional online dishes use the same email across PlatePal apps. On our backend we store your email, a password hash, session tokens and monthly AI usage cost; cloud dish contents are encrypted at rest with AES-256-GCM. Passwords are hashed, never stored in plain text. Your own API key is never sent to or stored on our server. Dishes are uploaded only when you turn on online sync for your account; turning it off removes your online dishes and shares from the server. Sharing a dish sends it to the account with the email you enter. You can change your password, request an email reset when email delivery is configured, or delete your account in the app. Account deletion removes the account, online dishes, shares and AI usage history. If you connect a PlatePal account, our server keeps a pseudonymous reference to it (no name or email) and the plates you send to your inbox for 30 days or until you add or remove them; disconnecting deletes both. On Android, Google Play Integrity may check on sign-in and PlatePal AI that the request comes from the genuine app: Google Play services creates a token on your device, our server sends it to Google to be checked and does not store the result.'**
  String get screensPrivacyAccountBody;

  /// Open Food Facts section heading
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts'**
  String get screensPrivacyFoodFactsTitle;

  /// Food lookup data sharing
  ///
  /// In en, this message translates to:
  /// **'When you search for food or scan a barcode, the app sends your search text or barcode number and selected filters to world.openfoodfacts.org. Product information and images can be downloaded from Open Food Facts.'**
  String get screensPrivacyFoodFactsBody;

  /// Health integration section heading
  ///
  /// In en, this message translates to:
  /// **'Health Connect and Apple Health'**
  String get screensPrivacyHealthTitle;

  /// Health access and local use
  ///
  /// In en, this message translates to:
  /// **'With your permission, the app reads calories burned (total and active on Android, active and basal on iOS) from Health Connect or Apple Health and writes nutrition for meals you log to that service. Readings are cached on this device and used for in-app energy and goal calculations; the app does not include Health readings in AI requests or send them to a developer server. Health Connect and Apple Health control their own stored records. Disconnect health data in Health settings or under Legal and privacy: the app then stops all reads and writes, deletes its cached readings and withdraws the permission (on iOS you remove access in the Health app).'**
  String get screensPrivacyHealthBody;

  /// External content section heading
  ///
  /// In en, this message translates to:
  /// **'External links and images'**
  String get screensPrivacyExternalTitle;

  /// Third-party images and links
  ///
  /// In en, this message translates to:
  /// **'The Contributors screen loads avatar images from GitHub\'s avatars.githubusercontent.com. Opening GitHub, the online policy, other external websites, or remote product images contacts those services, which may see your IP address and process requests under their own policies.'**
  String get screensPrivacyExternalBody;

  /// Manual export and import section heading
  ///
  /// In en, this message translates to:
  /// **'Export and import'**
  String get screensPrivacyExportTitle;

  /// Export, import, and pre-import backups
  ///
  /// In en, this message translates to:
  /// **'Export files (JSON, CSV, or a ZIP full backup that also contains your dish photos) are created locally when you choose to export; you can share them using your device. Import reads a file you choose and creates a local pre-import backup first, unless you explicitly continue when backup creation fails. Nothing is uploaded to us. If you turn on automatic backup, the app also writes full ZIP backups to a folder you choose (or to app storage) when one is due and keeps the newest five. Links from the PlatePal app only fill in a new dish form; nothing is saved until you save it.'**
  String get screensPrivacyExportBody;

  /// Android operating system backup section heading
  ///
  /// In en, this message translates to:
  /// **'Android backup'**
  String get screensPrivacyBackupTitle;

  /// Possible Google backup of app data and Health cache
  ///
  /// In en, this message translates to:
  /// **'Android cloud backup does not include the app\'s database, preferences (which hold your chat history and cached Health calorie readings) or files, and the secure-storage files with your API key and session token are always excluded. Android\'s device-to-device transfer may still move the database and preferences to a new phone during a phone upgrade. Use the app\'s own export or backup to keep a copy.'**
  String get screensPrivacyBackupBody;

  /// Data deletion section heading
  ///
  /// In en, this message translates to:
  /// **'Delete your data'**
  String get screensPrivacyDeletionTitle;

  /// Reset, uninstall, and remaining copies
  ///
  /// In en, this message translates to:
  /// **'In Profile, Reset App deletes the SQLite database, SharedPreferences, and saved API key on this device. Uninstalling removes app-private data. Reset does not remove saved images, exported or pre-import backup files, copies shared elsewhere, Health Connect or Apple Health records already written, or system backups; remove those separately where applicable. Reset also does not delete your PlatePal account, online dishes stored on our server or AI usage history; use Delete account in the app to remove them, or contact us if you cannot sign in.'**
  String get screensPrivacyDeletionBody;

  /// Children's privacy section heading
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get screensPrivacyChildrenTitle;

  /// Children's privacy notice
  ///
  /// In en, this message translates to:
  /// **'The local food diary works for everyone without an account. Creating an account and using PlatePal AI need you to be 16 or older, or to have your parents\' agreement; the app asks you to confirm this and does not verify your age. Parents and guardians are welcome to supervise use, especially before enabling external services or sharing sensitive information.'**
  String get screensPrivacyChildrenBody;

  /// Policy changes section heading
  ///
  /// In en, this message translates to:
  /// **'Changes to this policy'**
  String get screensPrivacyChangesTitle;

  /// How changes to the policy are announced
  ///
  /// In en, this message translates to:
  /// **'We may update this policy when the app changes. The effective date above shows when this version took effect; review the current policy in the app or GitHub repository.'**
  String get screensPrivacyChangesBody;

  /// Privacy contact section heading
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get screensPrivacyContactTitle;

  /// How to contact the project about privacy
  ///
  /// In en, this message translates to:
  /// **'For privacy questions, email info@plate-pal.de or open a GitHub issue at github.com/MrLappes/platepal-tracker-flutter/issues. We cannot access data kept only on your device; use the app and platform controls above to delete it. For account or online-dish deletion, contact us at the address above.'**
  String get screensPrivacyContactBody;

  /// Privacy policy menu subtitle
  ///
  /// In en, this message translates to:
  /// **'What leaves the device and how to control your data'**
  String get screensPrivacyMenuSubtitle;

  /// Button to open the privacy policy on GitHub
  ///
  /// In en, this message translates to:
  /// **'View online'**
  String get screensPrivacyViewOnline;

  /// Error shown when the online privacy policy cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Could not open the privacy policy.'**
  String get screensPrivacyLinkError;

  /// About the app title
  ///
  /// In en, this message translates to:
  /// **'About the App'**
  String get screensSettingsAboutAboutAppTitle;

  /// App description
  ///
  /// In en, this message translates to:
  /// **'PlatePal Tracker was created to provide a privacy-focused, open-source alternative to expensive nutrition tracking apps. We believe in putting control in your hands: no subscriptions, no ads, and your data stays on your device unless you choose an online feature.'**
  String get screensSettingsAboutAboutDescription;

  /// App motto
  ///
  /// In en, this message translates to:
  /// **'Made by gym guys for gym guys that hate paid apps'**
  String get screensSettingsAboutAppMotto;

  /// Privacy feature
  ///
  /// In en, this message translates to:
  /// **'Your data stays on your device'**
  String get screensSettingsAboutDataStaysOnDevice;

  /// Open source feature
  ///
  /// In en, this message translates to:
  /// **'100% free and open source'**
  String get screensSettingsAboutFreeOpenSource;

  /// GitHub repository URL
  ///
  /// In en, this message translates to:
  /// **'github.com/MrLappes/platepal-tracker-flutter'**
  String get screensSettingsAboutGithubRepository;

  /// AI key feature
  ///
  /// In en, this message translates to:
  /// **'Use your own AI key for full control'**
  String get screensSettingsAboutUseOwnAiKey;

  /// Website URL
  ///
  /// In en, this message translates to:
  /// **'plate-pal.de'**
  String get screensSettingsAboutWebsite;

  /// Why PlatePal section title
  ///
  /// In en, this message translates to:
  /// **'Why PlatePal?'**
  String get screensSettingsAboutWhyPlatePal;

  /// Section title for API key information
  ///
  /// In en, this message translates to:
  /// **'About OpenAI API Key'**
  String get screensSettingsApiKeySettingsAboutOpenAiApiKey;

  /// Status message when AI features are available
  ///
  /// In en, this message translates to:
  /// **'AI features are enabled'**
  String get screensSettingsApiKeySettingsAiFeaturesEnabled;

  /// Bullet points explaining API key usage
  ///
  /// In en, this message translates to:
  /// **'• Get your API key from platform.openai.com\n• Your key is stored locally on your device\n• Usage charges apply directly to your OpenAI account'**
  String get screensSettingsApiKeySettingsApiKeyBulletPoints;

  /// Status message when API key is set up
  ///
  /// In en, this message translates to:
  /// **'API Key Configured'**
  String get screensSettingsApiKeySettingsApiKeyConfigured;

  /// Description of what the API key is used for
  ///
  /// In en, this message translates to:
  /// **'To use AI features like meal analysis and suggestions, you need to provide your own OpenAI API key. This ensures your data stays private and you have full control.'**
  String get screensSettingsApiKeySettingsApiKeyDescription;

  /// Helper text for API key input field
  ///
  /// In en, this message translates to:
  /// **'Enter your OpenAI API key or leave empty to disable AI features'**
  String get screensSettingsApiKeySettingsApiKeyHelperText;

  /// Validation error for invalid API key format
  ///
  /// In en, this message translates to:
  /// **'API key must start with \"sk-\"'**
  String get screensSettingsApiKeySettingsApiKeyMustStartWith;

  /// Placeholder text for API key input
  ///
  /// In en, this message translates to:
  /// **'sk-...'**
  String get screensSettingsApiKeySettingsApiKeyPlaceholder;

  /// Success message for removing API key
  ///
  /// In en, this message translates to:
  /// **'API key removed successfully'**
  String get screensSettingsApiKeySettingsApiKeyRemovedSuccessfully;

  /// Success message for saving API key
  ///
  /// In en, this message translates to:
  /// **'API key saved successfully'**
  String get screensSettingsApiKeySettingsApiKeySavedSuccessfully;

  /// Warning message about API key testing
  ///
  /// In en, this message translates to:
  /// **'Your API key will be tested with a small request to verify it works. The key is only stored on your device and never sent to our servers'**
  String get screensSettingsApiKeySettingsApiKeyTestWarning;

  /// Validation error for API key length
  ///
  /// In en, this message translates to:
  /// **'API key appears to be too short'**
  String get screensSettingsApiKeySettingsApiKeyTooShort;

  /// Error message when clipboard is empty
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty'**
  String get screensSettingsApiKeySettingsClipboardEmpty;

  /// Error message when model loading fails
  ///
  /// In en, this message translates to:
  /// **'Could not load available models. Using default model list'**
  String get screensSettingsApiKeySettingsCouldNotLoadModels;

  /// Error message when clipboard access fails
  ///
  /// In en, this message translates to:
  /// **'Failed to access clipboard'**
  String get screensSettingsApiKeySettingsFailedToAccessClipboard;

  /// Error message for loading API key
  ///
  /// In en, this message translates to:
  /// **'Failed to load API key'**
  String get screensSettingsApiKeySettingsFailedToLoadApiKey;

  /// Error message for removing API key
  ///
  /// In en, this message translates to:
  /// **'Failed to remove API key'**
  String get screensSettingsApiKeySettingsFailedToRemoveApiKey;

  /// Error message for an insecure or invalid base URL
  ///
  /// In en, this message translates to:
  /// **'Base URL must start with https:// (http:// is only allowed for localhost)'**
  String get screensSettingsApiKeySettingsInvalidBaseUrl;

  /// Button text for opening OpenAI platform
  ///
  /// In en, this message translates to:
  /// **'Get API Key from OpenAI'**
  String get screensSettingsApiKeySettingsGetApiKeyFromOpenAi;

  /// Information about GPT-3.5 models
  ///
  /// In en, this message translates to:
  /// **'GPT-3.5 models are more cost-effective for basic analysis'**
  String get screensSettingsApiKeySettingsGpt35ModelsInfo;

  /// Information about GPT-4 models
  ///
  /// In en, this message translates to:
  /// **'GPT-4 models provide the best analysis but cost more'**
  String get screensSettingsApiKeySettingsGpt4ModelsInfo;

  /// Error message for link opening failure
  ///
  /// In en, this message translates to:
  /// **'An error occurred opening the link'**
  String get screensSettingsApiKeySettingsLinkError;

  /// Label for API key input field
  ///
  /// In en, this message translates to:
  /// **'OpenAI API Key'**
  String get screensSettingsApiKeySettingsOpenAiApiKey;

  /// Success message when pasting from clipboard
  ///
  /// In en, this message translates to:
  /// **'Pasted from clipboard'**
  String get screensSettingsApiKeySettingsPastedFromClipboard;

  /// Button text for pasting API key from clipboard
  ///
  /// In en, this message translates to:
  /// **'Paste from Clipboard'**
  String get screensSettingsApiKeySettingsPasteFromClipboard;

  /// Remove button text
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get screensSettingsApiKeySettingsRemove;

  /// Title for remove API key confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Remove API Key'**
  String get screensSettingsApiKeySettingsRemoveApiKey;

  /// Tooltip for revealing the API key
  ///
  /// In en, this message translates to:
  /// **'Show API key'**
  String get screensSettingsApiKeySettingsShowKey;

  /// Tooltip for concealing the API key
  ///
  /// In en, this message translates to:
  /// **'Hide API key'**
  String get screensSettingsApiKeySettingsHideKey;

  /// Tooltip for deleting the saved API key
  ///
  /// In en, this message translates to:
  /// **'Delete API key'**
  String get screensSettingsApiKeySettingsDeleteKey;

  /// Confirmation message for removing API key
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove your API key? This will disable AI features.'**
  String get screensSettingsApiKeySettingsRemoveApiKeyConfirmation;

  /// Label for model selection dropdown
  ///
  /// In en, this message translates to:
  /// **'Select Model'**
  String get screensSettingsApiKeySettingsSelectModel;

  /// Button text for testing and saving API key
  ///
  /// In en, this message translates to:
  /// **'Test & Save API Key'**
  String get screensSettingsApiKeySettingsTestAndSaveApiKey;

  /// Loading message while testing API key
  ///
  /// In en, this message translates to:
  /// **'Testing API key...'**
  String get screensSettingsApiKeySettingsTestingApiKey;

  /// Button text for updating existing API key
  ///
  /// In en, this message translates to:
  /// **'Update API Key'**
  String get screensSettingsApiKeySettingsUpdateApiKey;

  /// API mode section title
  ///
  /// In en, this message translates to:
  /// **'API Mode'**
  String get screensSettingsApiKeySettingsApiMode;

  /// Compatibility mode toggle label
  ///
  /// In en, this message translates to:
  /// **'OpenAI Compatible API'**
  String get screensSettingsApiKeySettingsCompatibleApi;

  /// Compatibility mode enabled description
  ///
  /// In en, this message translates to:
  /// **'Using custom OpenAI-compatible API endpoint'**
  String get screensSettingsApiKeySettingsUsingCustomEndpoint;

  /// Compatibility mode disabled description
  ///
  /// In en, this message translates to:
  /// **'Using official OpenAI API'**
  String get screensSettingsApiKeySettingsUsingOfficialApi;

  /// Custom API base URL label
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get screensSettingsApiKeySettingsBaseUrl;

  /// Custom API base URL helper
  ///
  /// In en, this message translates to:
  /// **'Enter the base URL for your OpenAI-compatible API'**
  String get screensSettingsApiKeySettingsBaseUrlHelper;

  /// Custom API base URL required error
  ///
  /// In en, this message translates to:
  /// **'Base URL is required for compatibility mode'**
  String get screensSettingsApiKeySettingsBaseUrlRequired;

  /// Generic API key label for compatible endpoints
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get screensSettingsApiKeySettingsApiKeyGeneric;

  /// Compatible API key helper
  ///
  /// In en, this message translates to:
  /// **'Enter your API key or leave empty to disable AI features'**
  String get screensSettingsApiKeySettingsCompatibilityKeyHelper;

  /// Compatible API key required error
  ///
  /// In en, this message translates to:
  /// **'API key is required for compatibility mode'**
  String get screensSettingsApiKeySettingsCompatibilityKeyRequired;

  /// Compatible API key length error
  ///
  /// In en, this message translates to:
  /// **'API key seems too short'**
  String get screensSettingsApiKeySettingsCompatibilityKeyTooShort;

  /// Custom API model name label
  ///
  /// In en, this message translates to:
  /// **'Model Name'**
  String get screensSettingsApiKeySettingsModelName;

  /// Custom API model name helper
  ///
  /// In en, this message translates to:
  /// **'Enter the exact model name supported by your API'**
  String get screensSettingsApiKeySettingsModelNameHelper;

  /// Custom API model required error
  ///
  /// In en, this message translates to:
  /// **'Model name is required for compatibility mode'**
  String get screensSettingsApiKeySettingsModelNameRequired;

  /// Switch subtitle for enabling deep search
  ///
  /// In en, this message translates to:
  /// **'Allow the agent to use deep search for more accurate answers'**
  String get screensSettingsChatAgentSettingsChatAgentDeepSearchSubtitle;

  /// Switch title for enabling deep search
  ///
  /// In en, this message translates to:
  /// **'Enable Deep Search'**
  String get screensSettingsChatAgentSettingsChatAgentDeepSearchTitle;

  /// Switch subtitle for enabling agent mode
  ///
  /// In en, this message translates to:
  /// **'Use the multi-step agent pipeline for chat'**
  String get screensSettingsChatAgentSettingsChatAgentEnableSubtitle;

  /// Switch title for enabling agent mode
  ///
  /// In en, this message translates to:
  /// **'Enable Agent Mode'**
  String get screensSettingsChatAgentSettingsChatAgentEnableTitle;

  /// Card description for agent mode explanation
  ///
  /// In en, this message translates to:
  /// **'Agent mode enables PlatePal\'s advanced multi-step reasoning pipeline for chat. This allows the assistant to analyze your query, gather context, and provide more accurate, explainable answers. Deep Search lets the agent use more data for even better results.'**
  String get screensSettingsChatAgentSettingsChatAgentInfoDescription;

  /// Card title for agent mode explanation
  ///
  /// In en, this message translates to:
  /// **'What is Agent Mode?'**
  String get screensSettingsChatAgentSettingsChatAgentInfoTitle;

  /// Title for chat agent settings screen
  ///
  /// In en, this message translates to:
  /// **'Chat Agent Settings'**
  String get screensSettingsChatAgentSettingsChatAgentSettingsTitle;

  /// Snackbar message when chat settings are saved
  ///
  /// In en, this message translates to:
  /// **'Chat settings saved successfully'**
  String get screensSettingsChatAgentSettingsChatSettingsSaved;

  /// Snackbar message when saving chat settings fails
  ///
  /// In en, this message translates to:
  /// **'Failed to save chat settings'**
  String get screensSettingsChatAgentSettingsSaveFailed;

  /// Tooltip on a contributor profile link
  ///
  /// In en, this message translates to:
  /// **'Open {name} on GitHub'**
  String screensSettingsContributorsOpenGitHubProfile(String name);

  /// Thank you message for contributors
  ///
  /// In en, this message translates to:
  /// **'Thanks to everyone who has contributed to making PlatePal Tracker possible!'**
  String get screensSettingsContributorsContributorsThankYou;

  /// Open source invitation message
  ///
  /// In en, this message translates to:
  /// **'PlatePal Tracker is open source - join us on GitHub!'**
  String get screensSettingsContributorsOpenSourceMessage;

  /// All data option
  ///
  /// In en, this message translates to:
  /// **'All Data'**
  String get screensSettingsExportDataAllData;

  /// Dishes data type
  ///
  /// In en, this message translates to:
  /// **'Dishes'**
  String get screensSettingsExportDataDishes;

  /// Export as CSV option
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get screensSettingsExportDataExportAsCsv;

  /// Export as JSON option
  ///
  /// In en, this message translates to:
  /// **'Export as JSON'**
  String get screensSettingsExportDataExportAsJson;

  /// Shows how many items were exported
  ///
  /// In en, this message translates to:
  /// **'Exported {count} items'**
  String screensSettingsExportDataExportedItemsCount(int count);

  /// Export progress message
  ///
  /// In en, this message translates to:
  /// **'Exporting data...'**
  String get screensSettingsExportDataExportProgress;

  /// Meal logs data type
  ///
  /// In en, this message translates to:
  /// **'Meal Logs'**
  String get screensSettingsExportDataMealLogs;

  /// Nutrition goals data type
  ///
  /// In en, this message translates to:
  /// **'Nutrition Goals'**
  String get screensSettingsExportDataNutritionGoalsData;

  /// Title for export data selection
  ///
  /// In en, this message translates to:
  /// **'Select data to export'**
  String get screensSettingsExportDataSelectDataToExport;

  /// User profiles data type
  ///
  /// In en, this message translates to:
  /// **'User Profiles'**
  String get screensSettingsExportDataUserProfiles;

  /// Question about handling duplicate items
  ///
  /// In en, this message translates to:
  /// **'How to handle duplicates?'**
  String get screensSettingsImportDataHowToHandleDuplicates;

  /// Shows how many items were imported
  ///
  /// In en, this message translates to:
  /// **'Imported {count} items'**
  String screensSettingsImportDataImportedItemsCount(int count);

  /// Import failed message
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get screensSettingsImportDataImportFailed;

  /// Import from file option
  ///
  /// In en, this message translates to:
  /// **'Import from File'**
  String get screensSettingsImportDataImportFromFile;

  /// Import progress message
  ///
  /// In en, this message translates to:
  /// **'Importing data...'**
  String get screensSettingsImportDataImportProgress;

  /// Merge duplicates option
  ///
  /// In en, this message translates to:
  /// **'Merge Duplicates'**
  String get screensSettingsImportDataMergeDuplicates;

  /// Overwrite duplicates option
  ///
  /// In en, this message translates to:
  /// **'Overwrite Duplicates'**
  String get screensSettingsImportDataOverwriteDuplicates;

  /// Title for import data selection
  ///
  /// In en, this message translates to:
  /// **'Select data to import'**
  String get screensSettingsImportDataSelectDataToImport;

  /// Button text to select a file
  ///
  /// In en, this message translates to:
  /// **'Select File'**
  String get screensSettingsImportDataSelectFile;

  /// Skip duplicates option
  ///
  /// In en, this message translates to:
  /// **'Skip Duplicates'**
  String get screensSettingsImportDataSkipDuplicates;

  /// Export preparation status
  ///
  /// In en, this message translates to:
  /// **'Preparing your data...'**
  String get screensSettingsExportDataPreparing;

  /// Export preview heading
  ///
  /// In en, this message translates to:
  /// **'Export preview'**
  String get screensSettingsExportDataPreview;

  /// Selected export format
  ///
  /// In en, this message translates to:
  /// **'Format: {format}'**
  String screensSettingsExportDataFormatLabel(String format);

  /// Number of selected export sections
  ///
  /// In en, this message translates to:
  /// **'Selected data types: {count, plural, =1{1 type} other{{count} types}}'**
  String screensSettingsExportDataTypesSelected(int count);

  /// Export preview status
  ///
  /// In en, this message translates to:
  /// **'Ready to export'**
  String get screensSettingsExportDataReady;

  /// Dishes section description
  ///
  /// In en, this message translates to:
  /// **'Your saved recipes and dishes'**
  String get screensSettingsExportDataDishesDescription;

  /// Meal logs section description
  ///
  /// In en, this message translates to:
  /// **'Your meal history and nutrition logs'**
  String get screensSettingsExportDataMealLogsDescription;

  /// User profiles section description
  ///
  /// In en, this message translates to:
  /// **'User profile and preferences'**
  String get screensSettingsExportDataUserProfilesDescription;

  /// Ingredients section description
  ///
  /// In en, this message translates to:
  /// **'Ingredient database'**
  String get screensSettingsExportDataIngredientsDescription;

  /// Goals section description
  ///
  /// In en, this message translates to:
  /// **'Fitness and nutrition goals'**
  String get screensSettingsExportDataFitnessGoalsDescription;

  /// All data export description
  ///
  /// In en, this message translates to:
  /// **'Export all your data'**
  String get screensSettingsExportDataAllDataDescription;

  /// Format selection heading
  ///
  /// In en, this message translates to:
  /// **'Export format'**
  String get screensSettingsExportDataFormatTitle;

  /// JSON format description
  ///
  /// In en, this message translates to:
  /// **'Structured format, best for backups'**
  String get screensSettingsExportDataJsonDescription;

  /// CSV format description
  ///
  /// In en, this message translates to:
  /// **'ZIP of spreadsheet files (CSV) for Excel, Numbers or Sheets, one per kind of data'**
  String get screensSettingsExportDataCsvDescription;

  /// Export error heading
  ///
  /// In en, this message translates to:
  /// **'Export error'**
  String get screensSettingsExportDataError;

  /// Export results heading
  ///
  /// In en, this message translates to:
  /// **'Export results'**
  String get screensSettingsExportDataResults;

  /// Export or import file name
  ///
  /// In en, this message translates to:
  /// **'File: {fileName}'**
  String screensSettingsExportDataFileLabel(String fileName);

  /// Export file path
  ///
  /// In en, this message translates to:
  /// **'Location: {path}'**
  String screensSettingsExportDataLocationLabel(String path);

  /// Export results count label
  ///
  /// In en, this message translates to:
  /// **'Items exported:'**
  String get screensSettingsExportDataItemsExported;

  /// Share exported file button
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get screensSettingsExportDataShare;

  /// Show export path button
  ///
  /// In en, this message translates to:
  /// **'Show file location'**
  String get screensSettingsExportDataShowFileLocation;

  /// Export path dialog title
  ///
  /// In en, this message translates to:
  /// **'Export location'**
  String get screensSettingsExportDataLocationTitle;

  /// Export path dialog description
  ///
  /// In en, this message translates to:
  /// **'Your exported file is located at:'**
  String get screensSettingsExportDataLocationDescription;

  /// Sharing before an export exists
  ///
  /// In en, this message translates to:
  /// **'No file to share. Export your data first.'**
  String get screensSettingsExportDataNoFileToShare;

  /// Missing exported file message
  ///
  /// In en, this message translates to:
  /// **'Export file not found. Export your data again.'**
  String get screensSettingsExportDataFileNotFound;

  /// Sharing error
  ///
  /// In en, this message translates to:
  /// **'Could not share file: {error}'**
  String screensSettingsExportDataShareFailed(String error);

  /// Shared export text
  ///
  /// In en, this message translates to:
  /// **'PlatePal data export - {fileName}'**
  String screensSettingsExportDataShareText(String fileName);

  /// Shared export subject
  ///
  /// In en, this message translates to:
  /// **'PlatePal data export'**
  String get screensSettingsExportDataShareSubject;

  /// Export failure with technical details
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String screensSettingsExportDataFailedDetail(String error);

  /// Export stopped when a selected section cannot be read
  ///
  /// In en, this message translates to:
  /// **'Could not export the selected data. No file was created. Please try again.'**
  String get screensSettingsExportDataSectionFailed;

  /// Export file write failed
  ///
  /// In en, this message translates to:
  /// **'Could not save the export file. Please try again.'**
  String get screensSettingsExportDataWriteFailed;

  /// Failure when sharing the exported file
  ///
  /// In en, this message translates to:
  /// **'Could not share the file. Please try again.'**
  String get screensSettingsExportDataShareProblem;

  /// Restore progress heading
  ///
  /// In en, this message translates to:
  /// **'Restoring from backup...'**
  String get screensSettingsImportDataRestoring;

  /// Import progress count
  ///
  /// In en, this message translates to:
  /// **'Processing {current} of {total} items'**
  String screensSettingsImportDataProcessingItems(int current, int total);

  /// Currently imported data section
  ///
  /// In en, this message translates to:
  /// **'Current: {type}'**
  String screensSettingsImportDataCurrentType(String type);

  /// Restore progress detail
  ///
  /// In en, this message translates to:
  /// **'Undoing the last import...'**
  String get screensSettingsImportDataUndoing;

  /// File picker section heading
  ///
  /// In en, this message translates to:
  /// **'File selection'**
  String get screensSettingsImportDataFileSelection;

  /// Tooltip for clearing the selected import file
  ///
  /// In en, this message translates to:
  /// **'Remove selected file'**
  String get screensSettingsImportDataRemoveFile;

  /// Replace selected import file
  ///
  /// In en, this message translates to:
  /// **'Change file'**
  String get screensSettingsImportDataChangeFile;

  /// Accepted import file formats
  ///
  /// In en, this message translates to:
  /// **'Supported formats: JSON, CSV, ZIP (full backup)'**
  String get screensSettingsImportDataSupportedFormats;

  /// All data import description
  ///
  /// In en, this message translates to:
  /// **'Import everything from the file'**
  String get screensSettingsImportDataAllDataDescription;

  /// Skip duplicates description
  ///
  /// In en, this message translates to:
  /// **'Keep existing data; skip imported duplicates'**
  String get screensSettingsImportDataSkipDescription;

  /// Overwrite duplicates description
  ///
  /// In en, this message translates to:
  /// **'Replace existing data with imported data'**
  String get screensSettingsImportDataOverwriteDescription;

  /// Import advanced options heading
  ///
  /// In en, this message translates to:
  /// **'Advanced options'**
  String get screensSettingsImportDataAdvancedOptions;

  /// Import error heading
  ///
  /// In en, this message translates to:
  /// **'Import issues'**
  String get screensSettingsImportDataIssues;

  /// Import error list heading
  ///
  /// In en, this message translates to:
  /// **'Detailed errors:'**
  String get screensSettingsImportDataDetailedErrors;

  /// Introduces untranslated details from an imported file
  ///
  /// In en, this message translates to:
  /// **'File and row details (may appear in English):'**
  String get screensSettingsImportDataTechnicalDetails;

  /// Successful import results heading
  ///
  /// In en, this message translates to:
  /// **'Import results'**
  String get screensSettingsImportDataResults;

  /// Partial import warning heading
  ///
  /// In en, this message translates to:
  /// **'Import completed with skipped items'**
  String get screensSettingsImportDataPartialResults;

  /// Partial import totals
  ///
  /// In en, this message translates to:
  /// **'Imported {imported}, skipped {skipped}'**
  String screensSettingsImportDataImportedSkipped(int imported, int skipped);

  /// Expand skipped item reasons
  ///
  /// In en, this message translates to:
  /// **'Show reasons'**
  String get screensSettingsImportDataShowReasons;

  /// Count of import errors left out of the reasons list
  ///
  /// In en, this message translates to:
  /// **'…and {count} more'**
  String screensSettingsImportDataMoreReasons(int count);

  /// Section that could not be imported
  ///
  /// In en, this message translates to:
  /// **'Failed section: {section}'**
  String screensSettingsImportDataFailedSection(String section);

  /// Import confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Confirm import'**
  String get screensSettingsImportDataConfirmTitle;

  /// Import confirmation section list label
  ///
  /// In en, this message translates to:
  /// **'Selected sections:'**
  String get screensSettingsImportDataSelectedSections;

  /// Import confirmation duplicate handling
  ///
  /// In en, this message translates to:
  /// **'Duplicates: {strategy}'**
  String screensSettingsImportDataDuplicatesLabel(String strategy);

  /// Confirm import button
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get screensSettingsImportDataConfirmAction;

  /// Failed safety backup dialog title
  ///
  /// In en, this message translates to:
  /// **'Backup failed'**
  String get screensSettingsImportDataBackupFailedTitle;

  /// Failed safety backup warning
  ///
  /// In en, this message translates to:
  /// **'The automatic backup could not be created. Continue importing without a backup?'**
  String get screensSettingsImportDataBackupFailedDescription;

  /// Explicit unsafe import action
  ///
  /// In en, this message translates to:
  /// **'Continue without backup'**
  String get screensSettingsImportDataContinueWithoutBackup;

  /// File picker error
  ///
  /// In en, this message translates to:
  /// **'Error selecting file: {error}'**
  String screensSettingsImportDataFileSelectionFailed(String error);

  /// Import failure count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import completed with 1 error} other{Import completed with {count} errors}}'**
  String screensSettingsImportDataCompletedWithErrors(int count);

  /// Import failure with technical details
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String screensSettingsImportDataFailedDetail(String error);

  /// Last import backup heading
  ///
  /// In en, this message translates to:
  /// **'Backup available'**
  String get screensSettingsImportDataBackupAvailable;

  /// Last import backup description
  ///
  /// In en, this message translates to:
  /// **'A backup from your last import is available.'**
  String get screensSettingsImportDataBackupAvailableDescription;

  /// Backup creation time
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String screensSettingsImportDataBackupCreated(String date);

  /// Backup size in kilobytes
  ///
  /// In en, this message translates to:
  /// **'Size: {size} KB'**
  String screensSettingsImportDataBackupSize(String size);

  /// Restore backup button
  ///
  /// In en, this message translates to:
  /// **'Undo last import'**
  String get screensSettingsImportDataUndoLastImport;

  /// Minutes since backup
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String screensSettingsImportDataMinutesAgo(int count);

  /// Hours since backup
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String screensSettingsImportDataHoursAgo(int count);

  /// Days since backup
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String screensSettingsImportDataDaysAgo(int count);

  /// Restore confirmation title
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get screensSettingsImportDataRestoreTitle;

  /// Restore confirmation warning
  ///
  /// In en, this message translates to:
  /// **'This will restore your data to the state before the last import. All changes made since then will be lost. Are you sure?'**
  String get screensSettingsImportDataRestoreWarning;

  /// Confirm restore button
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get screensSettingsImportDataRestoreAction;

  /// Successful restore message
  ///
  /// In en, this message translates to:
  /// **'Successfully restored from backup!'**
  String get screensSettingsImportDataRestoreSuccess;

  /// Restore error details
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String screensSettingsImportDataRestoreFailedDetail(String error);

  /// Selected import file has disappeared
  ///
  /// In en, this message translates to:
  /// **'Import file not found. Select it again.'**
  String get screensSettingsImportDataFileMissing;

  /// Import file size limit
  ///
  /// In en, this message translates to:
  /// **'This file is too large. Select a file of at most {maxSize} MB.'**
  String screensSettingsImportDataFileTooLarge(int maxSize);

  /// Invalid JSON import file
  ///
  /// In en, this message translates to:
  /// **'This file is not valid JSON. Check it and try again.'**
  String get screensSettingsImportDataInvalidJson;

  /// Import requires a supported file extension
  ///
  /// In en, this message translates to:
  /// **'Unsupported file format. Select a JSON, CSV or ZIP file.'**
  String get screensSettingsImportDataUnsupportedFormat;

  /// Import failed validation before writing any data
  ///
  /// In en, this message translates to:
  /// **'The file contains invalid data. Check the details and try again.'**
  String get screensSettingsImportDataInvalidData;

  /// File picker failure without technical details
  ///
  /// In en, this message translates to:
  /// **'Could not select a file. Please try again.'**
  String get screensSettingsImportDataFileSelectionProblem;

  /// Last import backup unavailable
  ///
  /// In en, this message translates to:
  /// **'No backup was found to restore.'**
  String get screensSettingsImportDataBackupMissing;

  /// Restore stopped before changing data
  ///
  /// In en, this message translates to:
  /// **'The backup could not be read. Nothing was changed.'**
  String get screensSettingsImportDataBackupUnreadable;

  /// Restore stopped when a safety snapshot failed
  ///
  /// In en, this message translates to:
  /// **'Could not protect your current data. Nothing was changed.'**
  String get screensSettingsImportDataSnapshotFailed;

  /// Generic restore failure without exposing exception details
  ///
  /// In en, this message translates to:
  /// **'Could not restore your backup. Check your data before trying again.'**
  String get screensSettingsImportDataRestoreProblem;

  /// Restore failed and the safety rollback succeeded
  ///
  /// In en, this message translates to:
  /// **'Restore failed, but your previous data was left unchanged.'**
  String get screensSettingsImportDataRestoreRolledBack;

  /// Restore and rollback failed; location of safety copy
  ///
  /// In en, this message translates to:
  /// **'Restore failed and your previous data may be incomplete. A recovery copy is saved at {path}.'**
  String screensSettingsImportDataRestoreCopySaved(String path);

  /// Activity level field label
  ///
  /// In en, this message translates to:
  /// **'Activity Level'**
  String get screensSettingsImportProfileCompletionActivityLevel;

  /// Age field label
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get screensSettingsImportProfileCompletionAge;

  /// Age range validation message
  ///
  /// In en, this message translates to:
  /// **'Age must be between 13 and 120'**
  String get screensSettingsImportProfileCompletionAgeRange;

  /// Build muscle fitness goal
  ///
  /// In en, this message translates to:
  /// **'Build Muscle'**
  String get screensSettingsImportProfileCompletionBuildMuscle;

  /// Extra active activity level
  ///
  /// In en, this message translates to:
  /// **'Extra Active'**
  String get screensSettingsImportProfileCompletionExtraActive;

  /// Female gender option
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get screensSettingsImportProfileCompletionFemale;

  /// Fitness goal field label
  ///
  /// In en, this message translates to:
  /// **'Fitness Goal'**
  String get screensSettingsImportProfileCompletionFitnessGoal;

  /// Gain weight fitness goal
  ///
  /// In en, this message translates to:
  /// **'Gain Weight'**
  String get screensSettingsImportProfileCompletionGainWeight;

  /// Gender field label
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get screensSettingsImportProfileCompletionGender;

  /// Height field label
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get screensSettingsImportProfileCompletionHeight;

  /// Height range validation message
  ///
  /// In en, this message translates to:
  /// **'Height must be between 100-250 cm'**
  String get screensSettingsImportProfileCompletionHeightRange;

  /// Imperial unit system option
  ///
  /// In en, this message translates to:
  /// **'Imperial (lb, ft)'**
  String get screensSettingsImportProfileCompletionImperial;

  /// Lightly active activity level
  ///
  /// In en, this message translates to:
  /// **'Lightly Active'**
  String get screensSettingsImportProfileCompletionLightlyActive;

  /// Lose weight fitness goal
  ///
  /// In en, this message translates to:
  /// **'Lose Weight'**
  String get screensSettingsImportProfileCompletionLoseWeight;

  /// Maintain weight fitness goal
  ///
  /// In en, this message translates to:
  /// **'Maintain Weight'**
  String get screensSettingsImportProfileCompletionMaintainWeight;

  /// Male gender option
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get screensSettingsImportProfileCompletionMale;

  /// Metric unit system option
  ///
  /// In en, this message translates to:
  /// **'Metric (kg, cm)'**
  String get screensSettingsImportProfileCompletionMetric;

  /// Moderately active activity level
  ///
  /// In en, this message translates to:
  /// **'Moderately Active'**
  String get screensSettingsImportProfileCompletionModeratelyActive;

  /// Name field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get screensSettingsImportProfileCompletionName;

  /// Other gender option
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get screensSettingsImportProfileCompletionOther;

  /// Personal information section title
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get screensSettingsImportProfileCompletionPersonalInformation;

  /// Preferences section title
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get screensSettingsImportProfileCompletionPreferences;

  /// Sedentary activity level
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get screensSettingsImportProfileCompletionSedentary;

  /// Unit system field label
  ///
  /// In en, this message translates to:
  /// **'Unit System'**
  String get screensSettingsImportProfileCompletionUnitSystem;

  /// Very active activity level
  ///
  /// In en, this message translates to:
  /// **'Very Active'**
  String get screensSettingsImportProfileCompletionVeryActive;

  /// Weight field label
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get screensSettingsImportProfileCompletionWeight;

  /// Weight range validation message
  ///
  /// In en, this message translates to:
  /// **'Weight must be between 30-300 kg'**
  String get screensSettingsImportProfileCompletionWeightRange;

  /// Discard changes button text
  ///
  /// In en, this message translates to:
  /// **'Discard Changes'**
  String get screensSettingsMacroCustomizationDiscardChanges;

  /// Title for macro customization screen
  ///
  /// In en, this message translates to:
  /// **'Macro Customization'**
  String get screensSettingsMacroCustomizationMacroCustomization;

  /// Information text explaining macro customization
  ///
  /// In en, this message translates to:
  /// **'Customize your macro targets. All percentages must add up to 100%.'**
  String get screensSettingsMacroCustomizationMacroCustomizationInfo;

  /// Success message when macro targets are saved
  ///
  /// In en, this message translates to:
  /// **'Macro targets updated successfully'**
  String get screensSettingsMacroCustomizationMacroTargetsUpdated;

  /// Reset to default values button text
  ///
  /// In en, this message translates to:
  /// **'Reset to Defaults'**
  String get screensSettingsMacroCustomizationResetToDefaults;

  /// Save changes button text
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get screensSettingsMacroCustomizationSaveChanges;

  /// Unsaved changes dialog title
  ///
  /// In en, this message translates to:
  /// **'Unsaved Changes'**
  String get screensSettingsMacroCustomizationUnsavedChanges;

  /// Unsaved changes dialog message
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Do you want to save them before leaving?'**
  String get screensSettingsMacroCustomizationUnsavedChangesMessage;

  /// Button text to analyze calorie targets
  ///
  /// In en, this message translates to:
  /// **'Analyze Targets'**
  String get screensSettingsProfileSettingsAnalyzeTargets;

  /// BMI label
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get screensSettingsProfileSettingsBmi;

  /// Connect to health button text
  ///
  /// In en, this message translates to:
  /// **'Connect to Health'**
  String get screensSettingsProfileSettingsConnectToHealth;

  /// Section title for dangerous operations
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get screensSettingsProfileSettingsDangerZone;

  /// Button text to disconnect from health services
  ///
  /// In en, this message translates to:
  /// **'Disconnect Health'**
  String get screensSettingsProfileSettingsDisconnectHealth;

  /// Fitness goals section title
  ///
  /// In en, this message translates to:
  /// **'Fitness Goals'**
  String get screensSettingsProfileSettingsFitnessGoals;

  /// Health data connected status message
  ///
  /// In en, this message translates to:
  /// **'Health data connected'**
  String get screensSettingsProfileSettingsHealthConnected;

  /// Health data sync section title
  ///
  /// In en, this message translates to:
  /// **'Health Data Sync'**
  String get screensSettingsProfileSettingsHealthDataSync;

  /// Health data disconnected status message
  ///
  /// In en, this message translates to:
  /// **'Health data not connected'**
  String get screensSettingsProfileSettingsHealthDisconnected;

  /// Health data not available dialog title
  ///
  /// In en, this message translates to:
  /// **'Health Data Not Available'**
  String get screensSettingsProfileSettingsHealthNotAvailable;

  /// Health data not available dialog message
  ///
  /// In en, this message translates to:
  /// **'Health data is not available on this device. Make sure you have Health Connect (Android) or Health app (iOS) installed and configured.'**
  String get screensSettingsProfileSettingsHealthNotAvailableMessage;

  /// Health permission denied dialog title
  ///
  /// In en, this message translates to:
  /// **'Health Permission Denied'**
  String get screensSettingsProfileSettingsHealthPermissionDenied;

  /// Health permission denied dialog message
  ///
  /// In en, this message translates to:
  /// **'To sync your health data, PlatePal needs access to your health information. You can grant permissions in your phone\'s settings.'**
  String get screensSettingsProfileSettingsHealthPermissionDeniedMessage;

  /// Health sync failed message
  ///
  /// In en, this message translates to:
  /// **'Failed to sync health data'**
  String get screensSettingsProfileSettingsHealthSyncFailed;

  /// Health sync success message
  ///
  /// In en, this message translates to:
  /// **'Health data synced successfully'**
  String get screensSettingsProfileSettingsHealthSyncSuccess;

  /// Profile settings screen title
  ///
  /// In en, this message translates to:
  /// **'Profile Settings'**
  String get screensSettingsProfileSettingsProfileSettings;

  /// Profile update success message
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get screensSettingsProfileSettingsProfileUpdated;

  /// Button to reset the entire application
  ///
  /// In en, this message translates to:
  /// **'Reset App'**
  String get screensSettingsProfileSettingsResetApp;

  /// Cancel button for app reset dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get screensSettingsProfileSettingsResetAppCancel;

  /// Confirmation button for app reset
  ///
  /// In en, this message translates to:
  /// **'Yes, Delete Everything'**
  String get screensSettingsProfileSettingsResetAppConfirm;

  /// Description of what will be deleted when resetting the app
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete ALL your data including:\n\n• Your profile information\n• All meal logs and nutrition data\n• All preferences and settings\n• All stored information\n\nThis action cannot be undone. Are you sure you want to continue?'**
  String get screensSettingsProfileSettingsResetAppDescription;

  /// Error message when app reset fails
  ///
  /// In en, this message translates to:
  /// **'Failed to reset application data'**
  String get screensSettingsProfileSettingsResetAppError;

  /// Success message after app reset
  ///
  /// In en, this message translates to:
  /// **'Application data has been reset successfully'**
  String get screensSettingsProfileSettingsResetAppSuccess;

  /// Title for reset app confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Reset Application Data'**
  String get screensSettingsProfileSettingsResetAppTitle;

  /// Sync health data button text
  ///
  /// In en, this message translates to:
  /// **'Sync Health Data'**
  String get screensSettingsProfileSettingsSyncHealthData;

  /// Target weight field label
  ///
  /// In en, this message translates to:
  /// **'Target Weight'**
  String get screensSettingsProfileSettingsTargetWeight;

  /// All time range option
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get screensSettingsStatisticsAllTime;

  /// BMI history chart title
  ///
  /// In en, this message translates to:
  /// **'BMI History'**
  String get screensSettingsStatisticsBmiHistory;

  /// BMI category: Normal
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get screensSettingsStatisticsBmiNormal;

  /// BMI category: Obese
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get screensSettingsStatisticsBmiObese;

  /// BMI category: Overweight
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get screensSettingsStatisticsBmiOverweight;

  /// Tooltip for BMI statistics
  ///
  /// In en, this message translates to:
  /// **'Body Mass Index (BMI) is calculated from your weight and height measurements.'**
  String get screensSettingsStatisticsBmiStatsTip;

  /// BMI category: Underweight
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get screensSettingsStatisticsBmiUnderweight;

  /// Body fat field label
  ///
  /// In en, this message translates to:
  /// **'Body Fat'**
  String get screensSettingsStatisticsBodyFat;

  /// Body fat history chart title
  ///
  /// In en, this message translates to:
  /// **'Body Fat History'**
  String get screensSettingsStatisticsBodyFatHistory;

  /// Tooltip for body fat statistics
  ///
  /// In en, this message translates to:
  /// **'Body fat percentage helps track your body composition beyond just weight.'**
  String get screensSettingsStatisticsBodyFatStatsTip;

  /// Bulking phase label
  ///
  /// In en, this message translates to:
  /// **'Bulking'**
  String get screensSettingsStatisticsBulking;

  /// Calorie balance tooltip with health data
  ///
  /// In en, this message translates to:
  /// **'Track your actual calorie balance using health data. Green = maintenance, Blue = deficit, Orange = surplus.'**
  String get screensSettingsStatisticsCalorieBalanceTip;

  /// Calorie balance chart title with health data
  ///
  /// In en, this message translates to:
  /// **'Calorie Balance (Intake vs Expenditure)'**
  String get screensSettingsStatisticsCalorieBalanceTitle;

  /// Calorie intake history chart title
  ///
  /// In en, this message translates to:
  /// **'Calorie Intake vs Maintenance'**
  String get screensSettingsStatisticsCalorieIntakeHistory;

  /// Tooltip for calorie statistics
  ///
  /// In en, this message translates to:
  /// **'Compare your daily calorie intake to your maintenance calories. Green indicates maintenance, blue is cutting phase, orange is bulking phase.'**
  String get screensSettingsStatisticsCalorieStatsTip;

  /// Message when BMI cannot be calculated from available data
  ///
  /// In en, this message translates to:
  /// **'Cannot calculate BMI from available data'**
  String get screensSettingsStatisticsCannotCalculateBmiFromData;

  /// Cutting phase label
  ///
  /// In en, this message translates to:
  /// **'Cutting'**
  String get screensSettingsStatisticsCutting;

  /// Error message when data loading fails
  ///
  /// In en, this message translates to:
  /// **'Error loading data'**
  String get screensSettingsStatisticsErrorLoadingData;

  /// Retry guidance after statistics load fails
  ///
  /// In en, this message translates to:
  /// **'Could not load your statistics. Please try again.'**
  String get screensSettingsStatisticsLoadFailedHint;

  /// Estimated balance label
  ///
  /// In en, this message translates to:
  /// **'Estimated Balance'**
  String get screensSettingsStatisticsEstimatedBalance;

  /// Extreme deficit warning message
  ///
  /// In en, this message translates to:
  /// **'Warning: Frequent extreme calorie deficits may slow metabolism and cause muscle loss.'**
  String get screensSettingsStatisticsExtremeDeficitWarning;

  /// Generate test data button
  ///
  /// In en, this message translates to:
  /// **'Generate Test Data'**
  String get screensSettingsStatisticsGenerateTestData;

  /// Health data active message
  ///
  /// In en, this message translates to:
  /// **'Using your health app data to provide more accurate deficit/surplus analysis.'**
  String get screensSettingsStatisticsHealthDataActive;

  /// Health data alert message
  ///
  /// In en, this message translates to:
  /// **'Health Data Alert: {days} day(s) with very large calorie deficits (>1000 cal) based on actual expenditure.'**
  String screensSettingsStatisticsHealthDataAlert(String days);

  /// Health data inactive message
  ///
  /// In en, this message translates to:
  /// **'Enable health data sync in Profile Settings for more accurate analysis.'**
  String get screensSettingsStatisticsHealthDataInactive;

  /// Health data integration title
  ///
  /// In en, this message translates to:
  /// **'Health Data Integration'**
  String get screensSettingsStatisticsHealthDataIntegration;

  /// Inconsistent deficit warning message
  ///
  /// In en, this message translates to:
  /// **'Warning: Your calorie deficit varies significantly day-to-day (variance: {variance} cal). Consider more consistent intake.'**
  String screensSettingsStatisticsInconsistentDeficitWarning(String variance);

  /// Last month time range option
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get screensSettingsStatisticsLastMonth;

  /// Last six months time range option
  ///
  /// In en, this message translates to:
  /// **'Last 6 Months'**
  String get screensSettingsStatisticsLastSixMonths;

  /// Last three months time range option
  ///
  /// In en, this message translates to:
  /// **'Last 3 Months'**
  String get screensSettingsStatisticsLastThreeMonths;

  /// Last week time range option
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get screensSettingsStatisticsLastWeek;

  /// Last year time range option
  ///
  /// In en, this message translates to:
  /// **'Last Year'**
  String get screensSettingsStatisticsLastYear;

  /// Maintenance phase label
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get screensSettingsStatisticsMaintenance;

  /// Message when no BMI data is available
  ///
  /// In en, this message translates to:
  /// **'No BMI data available'**
  String get screensSettingsStatisticsNoBmiDataAvailable;

  /// Message when no body fat data is available
  ///
  /// In en, this message translates to:
  /// **'No body fat data available'**
  String get screensSettingsStatisticsNoBodyFatDataAvailable;

  /// Message when no calorie data is available
  ///
  /// In en, this message translates to:
  /// **'No calorie data available'**
  String get screensSettingsStatisticsNoCalorieDataAvailable;

  /// Title when insufficient data for statistics
  ///
  /// In en, this message translates to:
  /// **'Not Enough Data'**
  String get screensSettingsStatisticsNotEnoughDataTitle;

  /// Message when no weight data is available
  ///
  /// In en, this message translates to:
  /// **'No weight data available'**
  String get screensSettingsStatisticsNoWeightDataAvailable;

  /// Phase analysis section title
  ///
  /// In en, this message translates to:
  /// **'Phase Analysis'**
  String get screensSettingsStatisticsPhaseAnalysis;

  /// Real data button text
  ///
  /// In en, this message translates to:
  /// **'Real Data'**
  String get screensSettingsStatisticsRealData;

  /// Refresh button tooltip
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get screensSettingsStatisticsRefresh;

  /// Statistics page title
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get screensSettingsStatisticsStatistics;

  /// Description when insufficient data for statistics
  ///
  /// In en, this message translates to:
  /// **'I need a few more days for a chart: at least 4 weight entries. Check back soon.'**
  String get screensSettingsStatisticsStatisticsEmptyDescription;

  /// Test data description text
  ///
  /// In en, this message translates to:
  /// **'For demonstration purposes, you can generate sample data to see how the statistics look.'**
  String get screensSettingsStatisticsTestDataDescription;

  /// Time range selector label
  ///
  /// In en, this message translates to:
  /// **'Time Range'**
  String get screensSettingsStatisticsTimeRange;

  /// Try again button text
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get screensSettingsStatisticsTryAgain;

  /// Button to update metrics
  ///
  /// In en, this message translates to:
  /// **'Update Metrics Now'**
  String get screensSettingsStatisticsUpdateMetricsNow;

  /// Very high calorie notice message
  ///
  /// In en, this message translates to:
  /// **'Notice: {days} day(s) with very high calorie intake (>1000 cal above maintenance).'**
  String screensSettingsStatisticsVeryHighCalorieNotice(String days);

  /// Very low calorie warning message
  ///
  /// In en, this message translates to:
  /// **'Warning: {days} day(s) with extremely low calorie intake (<1000 cal). This may be unhealthy.'**
  String screensSettingsStatisticsVeryLowCalorieWarning(String days);

  /// vs expenditure text
  ///
  /// In en, this message translates to:
  /// **'vs expenditure'**
  String get screensSettingsStatisticsVsExpenditure;

  /// Weekly average label
  ///
  /// In en, this message translates to:
  /// **'Weekly Average'**
  String get screensSettingsStatisticsWeeklyAverage;

  /// Weight history chart title
  ///
  /// In en, this message translates to:
  /// **'Weight History'**
  String get screensSettingsStatisticsWeightHistory;

  /// Tooltip for weight statistics
  ///
  /// In en, this message translates to:
  /// **'The graph shows median weekly weight to account for daily fluctuations due to water weight.'**
  String get screensSettingsStatisticsWeightStatsTip;

  /// Error message when URL cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String utilsLinkHandlerCouldNotOpenUrl(String url);

  /// Link availability false
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get utilsLinkHandlerNotAvailable;

  /// Loading message for opening external link
  ///
  /// In en, this message translates to:
  /// **'Opening Buy Me Creatine page...'**
  String get utilsLinkHandlerOpeningLink;

  /// No description provided for @screensSettingsIndustrialSystemInfo.
  ///
  /// In en, this message translates to:
  /// **'SYSTEM INFO //'**
  String get screensSettingsIndustrialSystemInfo;

  /// No description provided for @screensSettingsIndustrialProjectSchematics.
  ///
  /// In en, this message translates to:
  /// **'PROJECT SCHEMATICS'**
  String get screensSettingsIndustrialProjectSchematics;

  /// No description provided for @screensSettingsIndustrialNetworkLinks.
  ///
  /// In en, this message translates to:
  /// **'NETWORK_LINKS'**
  String get screensSettingsIndustrialNetworkLinks;

  /// No description provided for @screensSettingsIndustrialNetworkOperatives.
  ///
  /// In en, this message translates to:
  /// **'NETWORK OPERATIVES'**
  String get screensSettingsIndustrialNetworkOperatives;

  /// No description provided for @screensSettingsIndustrialSourceRepository.
  ///
  /// In en, this message translates to:
  /// **'SOURCE REPOSITORY'**
  String get screensSettingsIndustrialSourceRepository;

  /// No description provided for @screensSettingsIndustrialOfficialDomain.
  ///
  /// In en, this message translates to:
  /// **'OFFICIAL DOMAIN'**
  String get screensSettingsIndustrialOfficialDomain;

  /// No description provided for @screensSettingsIndustrialWantToContribute.
  ///
  /// In en, this message translates to:
  /// **'WANT TO CONTRIBUTE?'**
  String get screensSettingsIndustrialWantToContribute;

  /// No description provided for @screensSettingsIndustrialSourceCode.
  ///
  /// In en, this message translates to:
  /// **'SOURCE_CODE'**
  String get screensSettingsIndustrialSourceCode;

  /// Label for build version
  ///
  /// In en, this message translates to:
  /// **'STABLE_BUILD_{version}'**
  String screensSettingsIndustrialStableBuild(Object version);

  /// No description provided for @screensSettingsContributorsHansRole.
  ///
  /// In en, this message translates to:
  /// **'AI Co-pilot & Resident Hacker'**
  String get screensSettingsContributorsHansRole;

  /// No description provided for @screensSettingsContributorsHansDesc.
  ///
  /// In en, this message translates to:
  /// **'Automating the grind and keeping the telemetry crisp. Cyber-minimalism architect.'**
  String get screensSettingsContributorsHansDesc;

  /// No description provided for @screensSettingsContributorsMrLappesRole.
  ///
  /// In en, this message translates to:
  /// **'Creator & Developer'**
  String get screensSettingsContributorsMrLappesRole;

  /// No description provided for @screensSettingsContributorsMrLappesDesc.
  ///
  /// In en, this message translates to:
  /// **'Created PlatePal Tracker with the vision of making a free, privacy-focused nutrition app for everyone.'**
  String get screensSettingsContributorsMrLappesDesc;

  /// No description provided for @screensSettingsHealthSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'HEALTH CONNECT //'**
  String get screensSettingsHealthSettingsTitle;

  /// No description provided for @screensSettingsHealthSettingsConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get screensSettingsHealthSettingsConnected;

  /// No description provided for @screensSettingsHealthSettingsNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not Connected'**
  String get screensSettingsHealthSettingsNotConnected;

  /// No description provided for @screensSettingsHealthSettingsLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String screensSettingsHealthSettingsLastSynced(String time);

  /// No description provided for @screensSettingsHealthSettingsNotAvailableOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Health Connect is not available on this device.'**
  String get screensSettingsHealthSettingsNotAvailableOnDevice;

  /// No description provided for @screensSettingsHealthSettingsDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Health'**
  String get screensSettingsHealthSettingsDisconnectTitle;

  /// No description provided for @screensSettingsHealthSettingsDisconnectMessage.
  ///
  /// In en, this message translates to:
  /// **'This stops reading calories burned and writing meals, deletes PlatePal\'s cached copy of your calories burned and withdraws the permission. Data already in Health Connect or Apple Health is not deleted.'**
  String get screensSettingsHealthSettingsDisconnectMessage;

  /// No description provided for @screensSettingsHealthSettingsDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get screensSettingsHealthSettingsDisconnect;

  /// No description provided for @screensSettingsHealthSettingsDataOverview.
  ///
  /// In en, this message translates to:
  /// **'DATA OVERVIEW'**
  String get screensSettingsHealthSettingsDataOverview;

  /// No description provided for @screensSettingsHealthSettingsTodaysBurned.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Burned'**
  String get screensSettingsHealthSettingsTodaysBurned;

  /// No description provided for @screensSettingsHealthSettingsNoDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get screensSettingsHealthSettingsNoDataYet;

  /// No description provided for @screensSettingsHealthSettingsDaysCached.
  ///
  /// In en, this message translates to:
  /// **'{count} days of data cached'**
  String screensSettingsHealthSettingsDaysCached(int count);

  /// No description provided for @screensSettingsHealthSettingsSyncControls.
  ///
  /// In en, this message translates to:
  /// **'SYNC CONTROLS'**
  String get screensSettingsHealthSettingsSyncControls;

  /// No description provided for @screensSettingsHealthSettingsSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Pulls the latest calories burned data from Health Connect for the past 7 days.'**
  String get screensSettingsHealthSettingsSyncDescription;

  /// No description provided for @screensSettingsHealthSettingsOpenHealthConnect.
  ///
  /// In en, this message translates to:
  /// **'Open Health Connect'**
  String get screensSettingsHealthSettingsOpenHealthConnect;

  /// No description provided for @screensSettingsHealthSettingsWriteBehavior.
  ///
  /// In en, this message translates to:
  /// **'WRITE BEHAVIOR'**
  String get screensSettingsHealthSettingsWriteBehavior;

  /// No description provided for @screensSettingsHealthSettingsWriteMeals.
  ///
  /// In en, this message translates to:
  /// **'Write meals to Health Connect'**
  String get screensSettingsHealthSettingsWriteMeals;

  /// No description provided for @screensSettingsHealthSettingsWriteMealsDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically log nutrition when you save a meal'**
  String get screensSettingsHealthSettingsWriteMealsDescription;

  /// No description provided for @screensSettingsHealthSettingsTargetAnalysis.
  ///
  /// In en, this message translates to:
  /// **'TARGET ANALYSIS'**
  String get screensSettingsHealthSettingsTargetAnalysis;

  /// No description provided for @screensSettingsHealthSettingsTargetAnalysisDescription.
  ///
  /// In en, this message translates to:
  /// **'Compare your calorie expenditure from Health Connect with your current calorie targets to see if adjustments are needed.'**
  String get screensSettingsHealthSettingsTargetAnalysisDescription;

  /// No description provided for @screensSettingsHealthSettingsCurrentTarget.
  ///
  /// In en, this message translates to:
  /// **'Current Target'**
  String get screensSettingsHealthSettingsCurrentTarget;

  /// No description provided for @screensSettingsHealthSettingsAvgExpenditure.
  ///
  /// In en, this message translates to:
  /// **'Avg. Expenditure'**
  String get screensSettingsHealthSettingsAvgExpenditure;

  /// No description provided for @screensSettingsHealthSettingsSuggestedTarget.
  ///
  /// In en, this message translates to:
  /// **'Suggested Target'**
  String get screensSettingsHealthSettingsSuggestedTarget;

  /// No description provided for @screensSettingsHealthSettingsDaysAnalyzed.
  ///
  /// In en, this message translates to:
  /// **'Days Analyzed'**
  String get screensSettingsHealthSettingsDaysAnalyzed;

  /// No description provided for @screensSettingsHealthSettingsApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get screensSettingsHealthSettingsApply;

  /// No description provided for @screensSettingsHealthSettingsCalorieTargetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Calorie target updated to {target} kcal'**
  String screensSettingsHealthSettingsCalorieTargetUpdated(String target);

  /// No description provided for @screensSettingsHealthSettingsCalorieTargetUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update calorie target'**
  String get screensSettingsHealthSettingsCalorieTargetUpdateFailed;

  /// No description provided for @screensSettingsHealthSettingsAnalysisFailed.
  ///
  /// In en, this message translates to:
  /// **'Analysis failed: {error}'**
  String screensSettingsHealthSettingsAnalysisFailed(String error);

  /// No description provided for @screensSettingsHealthSettingsAboutHealthConnect.
  ///
  /// In en, this message translates to:
  /// **'ABOUT HEALTH CONNECT'**
  String get screensSettingsHealthSettingsAboutHealthConnect;

  /// No description provided for @screensSettingsHealthSettingsAboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect PlatePal to Health Connect (Google Fit) to:'**
  String get screensSettingsHealthSettingsAboutDescription;

  /// No description provided for @screensSettingsHealthSettingsFeatureReadCalories.
  ///
  /// In en, this message translates to:
  /// **'Read your actual calories burned from fitness tracking'**
  String get screensSettingsHealthSettingsFeatureReadCalories;

  /// No description provided for @screensSettingsHealthSettingsFeatureWriteMeals.
  ///
  /// In en, this message translates to:
  /// **'Automatically write meal nutrition data to Health Connect'**
  String get screensSettingsHealthSettingsFeatureWriteMeals;

  /// No description provided for @screensSettingsHealthSettingsFeatureNetBalance.
  ///
  /// In en, this message translates to:
  /// **'See accurate net calorie balance (consumed vs burned)'**
  String get screensSettingsHealthSettingsFeatureNetBalance;

  /// No description provided for @screensSettingsHealthSettingsFeatureRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Get calorie target recommendations based on real expenditure'**
  String get screensSettingsHealthSettingsFeatureRecommendations;

  /// No description provided for @screensSettingsHealthSettingsAboutNote.
  ///
  /// In en, this message translates to:
  /// **'When connected, Health Connect becomes the single source of truth for calories burned — no estimated values.'**
  String get screensSettingsHealthSettingsAboutNote;

  /// No description provided for @screensSettingsHealthSettingsJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get screensSettingsHealthSettingsJustNow;

  /// No description provided for @screensSettingsHealthSettingsMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String screensSettingsHealthSettingsMinutesAgo(int minutes);

  /// No description provided for @screensSettingsHealthSettingsHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String screensSettingsHealthSettingsHoursAgo(int hours);

  /// No description provided for @screensSettingsHealthSettingsDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String screensSettingsHealthSettingsDaysAgo(int days);

  /// No description provided for @screensMenuHealthAndFitness.
  ///
  /// In en, this message translates to:
  /// **'Health & Fitness'**
  String get screensMenuHealthAndFitness;

  /// No description provided for @screensMenuHealthConnect.
  ///
  /// In en, this message translates to:
  /// **'HEALTH CONNECT'**
  String get screensMenuHealthConnect;

  /// No description provided for @screensMenuHealthConnectedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connected — syncing with Google Fit'**
  String get screensMenuHealthConnectedSubtitle;

  /// No description provided for @screensMenuHealthDisconnectedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync with Google Fit & Health Connect'**
  String get screensMenuHealthDisconnectedSubtitle;

  /// No description provided for @componentsCalendarMacroSummaryBurned.
  ///
  /// In en, this message translates to:
  /// **'{calories} burned'**
  String componentsCalendarMacroSummaryBurned(String calories);

  /// No description provided for @componentsCalendarMacroSummaryNetCalories.
  ///
  /// In en, this message translates to:
  /// **'Net: {value}'**
  String componentsCalendarMacroSummaryNetCalories(String value);

  /// No description provided for @componentsCalendarMacroSummaryNoBurnData.
  ///
  /// In en, this message translates to:
  /// **'No burn data for this day'**
  String get componentsCalendarMacroSummaryNoBurnData;

  /// No description provided for @screensCalendarHealthDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'The nutrition entry in Health Connect will not be removed. You can delete it manually in the Health Connect app.'**
  String get screensCalendarHealthDeleteWarning;

  /// No description provided for @screensSettingsProfileSettingsManageHealthConnect.
  ///
  /// In en, this message translates to:
  /// **'Manage Health Connect'**
  String get screensSettingsProfileSettingsManageHealthConnect;

  /// No description provided for @screensSettingsProfileSettingsLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String screensSettingsProfileSettingsLastSynced(String time);

  /// Fallback reply shown when the agent fails to parse the user request
  ///
  /// In en, this message translates to:
  /// **'I apologize, but I\'m having trouble processing your request right now. Could you please try rephrasing your question?'**
  String get servicesChatAgentFallbackParsing;

  /// Fallback reply shown on critical agent error
  ///
  /// In en, this message translates to:
  /// **'I\'m experiencing some technical difficulties at the moment. Please try again in a few moments.'**
  String get servicesChatAgentFallbackCritical;

  /// Fallback reply shown on network error
  ///
  /// In en, this message translates to:
  /// **'I\'m having trouble connecting to my knowledge base right now. Please check your internet connection and try again.'**
  String get servicesChatAgentFallbackNetwork;

  /// Fallback reply shown when context is too long
  ///
  /// In en, this message translates to:
  /// **'Your request contains a lot of information. Could you please break it down into smaller, more specific questions?'**
  String get servicesChatAgentFallbackContext;

  /// Generic fallback reply for unknown agent errors
  ///
  /// In en, this message translates to:
  /// **'I apologize, but I encountered an unexpected issue. Please try again.'**
  String get servicesChatAgentFallbackGeneric;

  /// Fallback reply when response generation fails
  ///
  /// In en, this message translates to:
  /// **'I apologize, but I encountered an issue generating a response. Please try again.'**
  String get servicesChatAgentFallbackGenerateResponse;

  /// Fallback reply for transient agent step failure
  ///
  /// In en, this message translates to:
  /// **'I encountered a temporary issue processing your request. Please try again.'**
  String get servicesChatAgentFallbackTemporaryIssue;

  /// Fallback reply asking user to rephrase
  ///
  /// In en, this message translates to:
  /// **'I apologize, but I\'m having trouble with that request. Could you try rephrasing it?'**
  String get servicesChatAgentFallbackRephrase;

  /// Prefix shown when the AI returns dish data without a reply text
  ///
  /// In en, this message translates to:
  /// **'Here is the dish information:'**
  String get servicesChatAgentFallbackDishInfo;

  /// Reply when the model returned JSON without response text
  ///
  /// In en, this message translates to:
  /// **'No response text found.'**
  String get servicesChatAgentFallbackNoResponse;

  /// Reply when the model response has an invalid format
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t process my response. Please try again.'**
  String get servicesChatAgentFallbackFormatting;

  /// Title of the dish image section
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get screensDishCreateImage;

  /// Placeholder for a dish without an image
  ///
  /// In en, this message translates to:
  /// **'No image selected'**
  String get screensDishCreateNoImageSelected;

  /// Button for replacing a dish image
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get screensDishCreateChangeImage;

  /// Button for choosing a dish image
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get screensDishCreateAddImage;

  /// Confirmation before leaving an edited dish
  ///
  /// In en, this message translates to:
  /// **'Discard your unsaved changes?'**
  String get screensDishCreateConfirmDiscardChanges;

  /// Compact protein label on an ingredient
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get screensDishCreateProteinAbbreviation;

  /// Compact carbohydrate label on an ingredient
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get screensDishCreateCarbsAbbreviation;

  /// Compact fat label on an ingredient
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get screensDishCreateFatAbbreviation;

  /// Label for an ingredient unit selector
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get componentsDishesDishFormIngredientFormModalUnit;

  /// Nutrition basis for ingredients counted in pieces
  ///
  /// In en, this message translates to:
  /// **'Nutrition per piece'**
  String get componentsDishesDishFormIngredientFormModalNutritionPerPiece;

  /// Nutrition basis for ingredients counted in slices
  ///
  /// In en, this message translates to:
  /// **'Nutrition per slice'**
  String get componentsDishesDishFormIngredientFormModalNutritionPerSlice;

  /// Confirmation after filling the ingredient form from a product
  ///
  /// In en, this message translates to:
  /// **'Product information loaded. Adjust quantity and save.'**
  String
  get componentsDishesDishFormIngredientFormModalProductInformationLoaded;

  /// Tooltip for dish nutrition recalculation
  ///
  /// In en, this message translates to:
  /// **'Recalculate from ingredients'**
  String
  get componentsDishesDishFormSmartNutritionCardRecalculateFromIngredients;

  /// Title for a protein-rich dish
  ///
  /// In en, this message translates to:
  /// **'High Protein'**
  String get componentsDishesDishFormSmartNutritionCardHighProtein;

  /// Title for a carbohydrate-rich dish
  ///
  /// In en, this message translates to:
  /// **'High Carb'**
  String get componentsDishesDishFormSmartNutritionCardHighCarb;

  /// Title for a fat-rich dish
  ///
  /// In en, this message translates to:
  /// **'High Fat'**
  String get componentsDishesDishFormSmartNutritionCardHighFat;

  /// Title for a balanced dish
  ///
  /// In en, this message translates to:
  /// **'Well Balanced'**
  String get componentsDishesDishFormSmartNutritionCardWellBalanced;

  /// Feedback for a protein-rich dish
  ///
  /// In en, this message translates to:
  /// **'Excellent! High protein content supports muscle building and satiety.'**
  String get componentsDishesDishFormSmartNutritionCardHighProteinFeedback;

  /// Feedback for a carbohydrate-rich dish
  ///
  /// In en, this message translates to:
  /// **'Great for energy! Perfect pre-workout or active days.'**
  String get componentsDishesDishFormSmartNutritionCardHighCarbFeedback;

  /// Feedback for a fat-rich dish
  ///
  /// In en, this message translates to:
  /// **'High in fats. Enjoy in moderation and balance with other meals.'**
  String get componentsDishesDishFormSmartNutritionCardHighFatFeedback;

  /// Feedback for a balanced dish
  ///
  /// In en, this message translates to:
  /// **'Perfect balance! This dish provides well-rounded nutrition.'**
  String get componentsDishesDishFormSmartNutritionCardBalancedFeedback;

  /// Feedback when dish nutrition needs more data
  ///
  /// In en, this message translates to:
  /// **'Enter nutrition values to see smart analysis and recommendations.'**
  String get componentsDishesDishFormSmartNutritionCardUnbalancedFeedback;

  /// No description provided for @screensSettingsProfileSettingsPhysicalStats.
  ///
  /// In en, this message translates to:
  /// **'Physical Stats'**
  String get screensSettingsProfileSettingsPhysicalStats;

  /// No description provided for @screensSettingsProfileSettingsOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get screensSettingsProfileSettingsOptional;

  /// No description provided for @screensSettingsProfileSettingsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get screensSettingsProfileSettingsNameHint;

  /// No description provided for @screensSettingsProfileSettingsCustomizeMacroRatios.
  ///
  /// In en, this message translates to:
  /// **'Customize Macro Ratios'**
  String get screensSettingsProfileSettingsCustomizeMacroRatios;

  /// No description provided for @screensSettingsProfileSettingsImperialHeightRange.
  ///
  /// In en, this message translates to:
  /// **'Height must be between 39 and 98 inches'**
  String get screensSettingsProfileSettingsImperialHeightRange;

  /// No description provided for @screensSettingsProfileSettingsImperialWeightRange.
  ///
  /// In en, this message translates to:
  /// **'Weight must be between 66 and 660 lbs'**
  String get screensSettingsProfileSettingsImperialWeightRange;

  /// No description provided for @screensSettingsProfileSettingsValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get screensSettingsProfileSettingsValidNumber;

  /// No description provided for @screensSettingsProfileSettingsBodyFatRange.
  ///
  /// In en, this message translates to:
  /// **'Body fat must be between 3% and 50%'**
  String get screensSettingsProfileSettingsBodyFatRange;

  /// No description provided for @screensSettingsProfileSettingsBaseMetabolicRate.
  ///
  /// In en, this message translates to:
  /// **'Base Metabolic Rate'**
  String get screensSettingsProfileSettingsBaseMetabolicRate;

  /// No description provided for @screensSettingsProfileSettingsTotalDailyEnergy.
  ///
  /// In en, this message translates to:
  /// **'Total Daily Energy'**
  String get screensSettingsProfileSettingsTotalDailyEnergy;

  /// No description provided for @screensSettingsProfileSettingsResettingAppData.
  ///
  /// In en, this message translates to:
  /// **'Resetting application data...'**
  String get screensSettingsProfileSettingsResettingAppData;

  /// No description provided for @screensSettingsProfileSettingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile data: {error}'**
  String screensSettingsProfileSettingsLoadFailed(String error);

  /// No description provided for @screensSettingsProfileSettingsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile: {error}'**
  String screensSettingsProfileSettingsUpdateFailed(String error);

  /// No description provided for @screensSettingsMacroCustomizationDailyCalories.
  ///
  /// In en, this message translates to:
  /// **'Daily calories: {calories} kcal'**
  String screensSettingsMacroCustomizationDailyCalories(String calories);

  /// No description provided for @screensSettingsMacroCustomizationMacroRatios.
  ///
  /// In en, this message translates to:
  /// **'Macro Ratios'**
  String get screensSettingsMacroCustomizationMacroRatios;

  /// No description provided for @screensSettingsMacroCustomizationFiberTarget.
  ///
  /// In en, this message translates to:
  /// **'Fiber Target'**
  String get screensSettingsMacroCustomizationFiberTarget;

  /// No description provided for @screensSettingsMacroCustomizationTargetPreview.
  ///
  /// In en, this message translates to:
  /// **'Target Preview'**
  String get screensSettingsMacroCustomizationTargetPreview;

  /// No description provided for @screensSettingsMacroCustomizationQuickPresets.
  ///
  /// In en, this message translates to:
  /// **'Quick Presets'**
  String get screensSettingsMacroCustomizationQuickPresets;

  /// No description provided for @screensSettingsMacroCustomizationTotalRatio.
  ///
  /// In en, this message translates to:
  /// **'Total: {value}%'**
  String screensSettingsMacroCustomizationTotalRatio(String value);

  /// No description provided for @screensSettingsMacroCustomizationPinMacro.
  ///
  /// In en, this message translates to:
  /// **'Pin {macro}'**
  String screensSettingsMacroCustomizationPinMacro(String macro);

  /// No description provided for @screensSettingsMacroCustomizationUnpinMacro.
  ///
  /// In en, this message translates to:
  /// **'Unpin {macro}'**
  String screensSettingsMacroCustomizationUnpinMacro(String macro);

  /// No description provided for @screensSettingsMacroCustomizationPinnedValue.
  ///
  /// In en, this message translates to:
  /// **'Pinned - value locked'**
  String get screensSettingsMacroCustomizationPinnedValue;

  /// No description provided for @screensSettingsMacroCustomizationTooManyPins.
  ///
  /// In en, this message translates to:
  /// **'Cannot adjust - too many pins active'**
  String get screensSettingsMacroCustomizationTooManyPins;

  /// No description provided for @screensSettingsMacroCustomizationFiberTotal.
  ///
  /// In en, this message translates to:
  /// **'{grams} g total'**
  String screensSettingsMacroCustomizationFiberTotal(String grams);

  /// No description provided for @screensSettingsMacroCustomizationFiberPer1000Calories.
  ///
  /// In en, this message translates to:
  /// **'{grams} g per 1000 calories'**
  String screensSettingsMacroCustomizationFiberPer1000Calories(String grams);

  /// No description provided for @screensSettingsMacroCustomizationFiberGuidance.
  ///
  /// In en, this message translates to:
  /// **'Recommended: 14 g per 1000 calories (FDA guideline). Range: 5-35 g per 1000 calories'**
  String get screensSettingsMacroCustomizationFiberGuidance;

  /// No description provided for @screensSettingsMacroCustomizationDailyMacroTargets.
  ///
  /// In en, this message translates to:
  /// **'Daily Macro Targets'**
  String get screensSettingsMacroCustomizationDailyMacroTargets;

  /// No description provided for @screensSettingsMacroCustomizationPresetDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose from common macro distributions'**
  String get screensSettingsMacroCustomizationPresetDescription;

  /// No description provided for @screensSettingsMacroCustomizationBalancedPreset.
  ///
  /// In en, this message translates to:
  /// **'Balanced (30P / 40C / 30F)'**
  String get screensSettingsMacroCustomizationBalancedPreset;

  /// No description provided for @screensSettingsMacroCustomizationHighProteinPreset.
  ///
  /// In en, this message translates to:
  /// **'High Protein (40P / 30C / 30F)'**
  String get screensSettingsMacroCustomizationHighProteinPreset;

  /// No description provided for @screensSettingsMacroCustomizationProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'User profile not found. Please set up your profile.'**
  String get screensSettingsMacroCustomizationProfileNotFound;

  /// No description provided for @screensSettingsMacroCustomizationLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile: {error}'**
  String screensSettingsMacroCustomizationLoadFailed(String error);

  /// No description provided for @screensSettingsMacroCustomizationSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save macro targets: {error}'**
  String screensSettingsMacroCustomizationSaveFailed(String error);

  /// Statistics missing profile error
  ///
  /// In en, this message translates to:
  /// **'User profile not found'**
  String get screensSettingsStatisticsProfileNotFound;

  /// Test data error
  ///
  /// In en, this message translates to:
  /// **'Failed to generate test data: {error}'**
  String screensSettingsStatisticsTestDataFailed(String error);

  /// Number of days in a calorie phase
  ///
  /// In en, this message translates to:
  /// **'({count, plural, =1{1 day} other{{count} days}})'**
  String screensSettingsStatisticsPhaseDays(int count);

  /// Daily calorie difference
  ///
  /// In en, this message translates to:
  /// **'{value} cal/day'**
  String screensSettingsStatisticsCalPerDay(String value);

  /// Calorie value
  ///
  /// In en, this message translates to:
  /// **'{value} cal'**
  String screensSettingsStatisticsCalValue(String value);

  /// Calorie expenditure coverage
  ///
  /// In en, this message translates to:
  /// **'Calorie expenditure data coverage: {percent}% ({healthDays}/{totalDays} {totalDays, plural, =1{day} other{days}})'**
  String screensSettingsStatisticsCoverage(
    String percent,
    int healthDays,
    int totalDays,
  );

  /// Measured calorie balance label
  ///
  /// In en, this message translates to:
  /// **'Actual Balance'**
  String get screensSettingsStatisticsActualBalance;

  /// Accessible summary of a statistics chart
  ///
  /// In en, this message translates to:
  /// **'{chart}: {count} data points, chart scale {minimum} to {maximum}'**
  String screensSettingsStatisticsChartSummary(
    String chart,
    int count,
    String minimum,
    String maximum,
  );

  /// Analysis requires a saved profile
  ///
  /// In en, this message translates to:
  /// **'User profile not found'**
  String get screensSettingsHealthSettingsAnalysisProfileNotFound;

  /// Analysis has no expenditure data
  ///
  /// In en, this message translates to:
  /// **'No calorie expenditure data available for analysis'**
  String get screensSettingsHealthSettingsAnalysisNoData;

  /// Recommendation when target is too low
  ///
  /// In en, this message translates to:
  /// **'Your calorie expenditure is significantly higher than your current target suggests. Consider increasing your calorie intake.'**
  String get screensSettingsHealthSettingsAnalysisIncreaseIntake;

  /// Recommendation when target is too high
  ///
  /// In en, this message translates to:
  /// **'Your calorie expenditure is lower than your current target suggests. Consider adjusting your calorie intake or increasing activity.'**
  String get screensSettingsHealthSettingsAnalysisDecreaseIntake;

  /// Recommendation when target matches activity
  ///
  /// In en, this message translates to:
  /// **'Your current calorie targets seem well-aligned with your activity level.'**
  String get screensSettingsHealthSettingsAnalysisOnTarget;

  /// Analysis error with details
  ///
  /// In en, this message translates to:
  /// **'Error occurred during analysis: {error}'**
  String screensSettingsHealthSettingsAnalysisError(String error);

  /// Thinking step progress
  ///
  /// In en, this message translates to:
  /// **'Analyzing your request and planning approach...'**
  String get servicesChatAgentThinking;

  /// Thinking step detail
  ///
  /// In en, this message translates to:
  /// **'Breaking down your request and determining the best approach'**
  String get servicesChatAgentThinkingDetail;

  /// Context gathering progress
  ///
  /// In en, this message translates to:
  /// **'Gathering relevant context and user data...'**
  String get servicesChatAgentContext;

  /// Context gathering detail
  ///
  /// In en, this message translates to:
  /// **'Collecting your profile, preferences, and relevant meal history'**
  String get servicesChatAgentContextDetail;

  /// Response generation progress
  ///
  /// In en, this message translates to:
  /// **'Crafting your personalized response...'**
  String get servicesChatAgentResponse;

  /// Response generation detail
  ///
  /// In en, this message translates to:
  /// **'Combining all information to create a helpful and personalized answer'**
  String get servicesChatAgentResponseDetail;

  /// Dish processing progress
  ///
  /// In en, this message translates to:
  /// **'Processing and analyzing dishes...'**
  String get servicesChatAgentDish;

  /// Dish processing detail
  ///
  /// In en, this message translates to:
  /// **'Calculating nutrition values, ingredients, and meal details'**
  String get servicesChatAgentDishDetail;

  /// Dish validation progress
  ///
  /// In en, this message translates to:
  /// **'Validating and refining dishes...'**
  String get servicesChatAgentDishValidation;

  /// Dish validation detail
  ///
  /// In en, this message translates to:
  /// **'Ensuring dishes have accurate nutrition and ingredient data'**
  String get servicesChatAgentDishValidationDetail;

  /// Error handling progress
  ///
  /// In en, this message translates to:
  /// **'Handling unexpected error...'**
  String get servicesChatAgentError;

  /// Error handling detail
  ///
  /// In en, this message translates to:
  /// **'Attempting to recover from error and provide a helpful response'**
  String get servicesChatAgentErrorDetail;

  /// Deep verification progress
  ///
  /// In en, this message translates to:
  /// **'Validating context sufficiency for optimal response...'**
  String get servicesChatAgentVerify;

  /// Deep verification detail
  ///
  /// In en, this message translates to:
  /// **'Analyzing gathered context to ensure we can provide the best possible answer'**
  String get servicesChatAgentVerifyDetail;

  /// Image processing progress
  ///
  /// In en, this message translates to:
  /// **'Analyzing your uploaded image...'**
  String get servicesChatAgentImage;

  /// Image processing detail
  ///
  /// In en, this message translates to:
  /// **'Extracting food items, ingredients, and portion sizes from your image'**
  String get servicesChatAgentImageDetail;

  /// Unknown step progress
  ///
  /// In en, this message translates to:
  /// **'Processing step: {step}...'**
  String servicesChatAgentUnknownStep(String step);

  /// Unknown step detail
  ///
  /// In en, this message translates to:
  /// **'Processing information for step: {step}'**
  String servicesChatAgentUnknownDetail(String step);

  /// Agent restart progress
  ///
  /// In en, this message translates to:
  /// **'Restarting with enhanced strategy (attempt {attempt}/3)...'**
  String servicesChatAgentRestart(int attempt);

  /// Failed step progress
  ///
  /// In en, this message translates to:
  /// **'Step \"{step}\" encountered an issue, attempting recovery...'**
  String servicesChatAgentFailedStep(String step);

  /// Failed chat message: the provider rejected the API key (401/403)
  ///
  /// In en, this message translates to:
  /// **'Your API key was rejected, or you need to sign in to PlatePal AI. Check your settings.'**
  String get componentsChatMessageBubbleErrorAuth;

  /// Failed chat message: rate limit or quota reached (429)
  ///
  /// In en, this message translates to:
  /// **'Your AI provider\'s rate limit or quota was reached. Wait a moment or check your plan and credit, then try again.'**
  String get componentsChatMessageBubbleErrorRateLimit;

  /// Failed chat message: network error or timeout
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the AI provider or the request timed out. Check your internet connection and try again.'**
  String get componentsChatMessageBubbleErrorNetwork;

  /// Failed chat message: provider server error (5xx)
  ///
  /// In en, this message translates to:
  /// **'The AI provider is currently unavailable. Please try again in a moment.'**
  String get componentsChatMessageBubbleErrorServer;

  /// Failed chat message: the stored API key could not be read
  ///
  /// In en, this message translates to:
  /// **'Your API key couldn\'t be read on this device. Enter it again in the API key settings.'**
  String get componentsChatMessageBubbleErrorKeyUnreadable;

  /// Failed chat message: unknown cause
  ///
  /// In en, this message translates to:
  /// **'The message couldn\'t be sent. Please try again.'**
  String get componentsChatMessageBubbleErrorUnknown;

  /// Button on a failed message that opens the API key settings
  ///
  /// In en, this message translates to:
  /// **'API key settings'**
  String get componentsChatMessageBubbleOpenApiKeySettings;

  /// Note under an AI answer when profile, dish or meal data failed to load
  ///
  /// In en, this message translates to:
  /// **'Some of your data couldn\'t be loaded; the answer may be less personal.'**
  String get componentsChatMessageBubbleNoteContextIncomplete;

  /// Note under an AI answer when the attached image could not be processed
  ///
  /// In en, this message translates to:
  /// **'The image couldn\'t be analyzed.'**
  String get componentsChatMessageBubbleNoteImageNotAnalyzed;

  /// Snackbar when saved chat messages could not be read
  ///
  /// In en, this message translates to:
  /// **'Some of your chat history couldn\'t be loaded.'**
  String get screensChatHistoryLoadFailed;

  /// Snackbar when chat messages could not be saved
  ///
  /// In en, this message translates to:
  /// **'Your chat history couldn\'t be saved on this device.'**
  String get screensChatHistorySaveFailed;

  /// Snackbar when agent mode settings could not be read or written
  ///
  /// In en, this message translates to:
  /// **'Chat settings couldn\'t be loaded or saved. Defaults are used for now.'**
  String get screensChatSettingsFailed;

  /// Snackbar when chat profiles could not be read
  ///
  /// In en, this message translates to:
  /// **'Chat profiles couldn\'t be loaded. Defaults are shown; your saved profiles were not changed.'**
  String get screensChatProfilesLoadFailed;

  /// Snackbar when a chat profile change could not be saved
  ///
  /// In en, this message translates to:
  /// **'Your profile changes couldn\'t be saved.'**
  String get screensChatProfileSaveFailed;

  /// Chat screen title when the stored API key could not be read
  ///
  /// In en, this message translates to:
  /// **'Your API key couldn\'t be read'**
  String get screensChatApiKeyReadFailedTitle;

  /// Chat screen explanation when the stored API key could not be read
  ///
  /// In en, this message translates to:
  /// **'The key stored on this device couldn\'t be accessed. Reload to try again, or enter it again in the API key settings.'**
  String get screensChatApiKeyReadFailedMessage;

  /// Banner when health or calorie history failed to load
  ///
  /// In en, this message translates to:
  /// **'Some health or calorie data couldn\'t be loaded, so the charts may be incomplete.'**
  String get screensSettingsStatisticsPartialLoadFailed;

  /// Snackbar when today's health data failed to load
  ///
  /// In en, this message translates to:
  /// **'Today\'s health data couldn\'t be loaded.'**
  String get screensSettingsHealthSettingsLoadDataFailed;

  /// Snackbar when Health Connect settings could not be opened
  ///
  /// In en, this message translates to:
  /// **'Health Connect settings couldn\'t be opened.'**
  String get screensSettingsHealthSettingsOpenSettingsFailed;

  /// Calendar message when the user profile failed to load
  ///
  /// In en, this message translates to:
  /// **'Your profile couldn\'t be loaded, so daily targets aren\'t shown.'**
  String get screensCalendarProfileLoadFailed;

  /// Title of the warning shown when a daily calorie target is below 1200 kcal
  ///
  /// In en, this message translates to:
  /// **'Very low calorie target'**
  String get componentsLowCalorieWarningTitle;

  /// Warning shown when a daily calorie target is below the low-calorie threshold
  ///
  /// In en, this message translates to:
  /// **'A daily calorie target of {calories} kcal is below {threshold} kcal. Something may be wrong: please check your profile values such as weight, height, age and activity level. Very low calorie intakes should only be followed under medical supervision.'**
  String componentsLowCalorieWarningMessage(String calories, String threshold);

  /// Error when the profile values give a calorie target of 0 kcal or less, so the profile is not saved
  ///
  /// In en, this message translates to:
  /// **'No calorie target can be calculated from these values. Please check your weight, height and age.'**
  String get screensSettingsProfileSettingsInvalidCalorieTarget;

  /// Menu section for feedback and problem reports
  ///
  /// In en, this message translates to:
  /// **'Help & feedback'**
  String get screensMenuSupport;

  /// Menu entry that opens an email to the developer
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get screensMenuSendFeedback;

  /// Subtitle of the send feedback entry
  ///
  /// In en, this message translates to:
  /// **'Write an email to the developer'**
  String get screensMenuSendFeedbackSubtitle;

  /// Menu entry that shares the diagnostic log
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get screensMenuReportProblem;

  /// Subtitle of the report a problem entry
  ///
  /// In en, this message translates to:
  /// **'Share the diagnostic log with an app you choose'**
  String get screensMenuReportProblemSubtitle;

  /// Menu entry that deletes the local error log
  ///
  /// In en, this message translates to:
  /// **'Clear diagnostic log'**
  String get screensMenuClearDiagnosticLog;

  /// Subtitle of the clear diagnostic log entry
  ///
  /// In en, this message translates to:
  /// **'Delete the error records stored on this device'**
  String get screensMenuClearDiagnosticLogSubtitle;

  /// One-sentence note that diagnostics are local and only shared by the user
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent automatically: errors are kept in a short local log without personal data and only leave your device when you share them.'**
  String get screensMenuDiagnosticsNote;

  /// Subject of the feedback email
  ///
  /// In en, this message translates to:
  /// **'PlatePal Tracker feedback (v{version})'**
  String screensMenuFeedbackSubject(String version);

  /// Shown when no email app can open the feedback email
  ///
  /// In en, this message translates to:
  /// **'No email app found. You can write to {email}.'**
  String screensMenuNoEmailApp(String email);

  /// Subject when sharing the diagnostic log
  ///
  /// In en, this message translates to:
  /// **'PlatePal Tracker problem report (v{version})'**
  String screensMenuReportProblemSubject(String version);

  /// Text sent along with the shared diagnostic log
  ///
  /// In en, this message translates to:
  /// **'PlatePal Tracker diagnostic log. Developer contact: {email}'**
  String screensMenuReportProblemShareText(String email);

  /// Shown when there is no diagnostic log to share
  ///
  /// In en, this message translates to:
  /// **'No problems recorded yet. The diagnostic log is empty.'**
  String get screensMenuDiagnosticLogEmpty;

  /// Sharing the diagnostic log failed
  ///
  /// In en, this message translates to:
  /// **'The diagnostic log couldn\'t be shared. Try again.'**
  String get screensMenuDiagnosticLogShareFailed;

  /// Confirmation after clearing the diagnostic log
  ///
  /// In en, this message translates to:
  /// **'Diagnostic log cleared.'**
  String get screensMenuDiagnosticLogCleared;

  /// Clearing the diagnostic log failed
  ///
  /// In en, this message translates to:
  /// **'The diagnostic log couldn\'t be cleared. Try again.'**
  String get screensMenuDiagnosticLogClearFailed;

  /// Privacy policy section title
  ///
  /// In en, this message translates to:
  /// **'Diagnostic log and feedback'**
  String get screensPrivacyDiagnosticsTitle;

  /// Privacy policy section about the local diagnostic log and feedback
  ///
  /// In en, this message translates to:
  /// **'If the app hits an unexpected error, it saves a short technical record on your device: time, app version, error type, a shortened error message and the code location. Text that may contain personal data, such as quoted values, email addresses, keys and measurements, is removed, and only the last 20 entries are kept. The log is never sent automatically. It leaves your device only if you choose Report a problem and share it with an app you pick; Clear diagnostic log in the menu deletes it. Send feedback opens your email app, and nothing is sent until you send the email yourself.'**
  String get screensPrivacyDiagnosticsBody;

  /// Import error for an unreadable backup archive
  ///
  /// In en, this message translates to:
  /// **'This ZIP file is not a PlatePal Tracker backup.'**
  String get screensSettingsImportDataInvalidArchive;

  /// Export option that bundles data and dish photos
  ///
  /// In en, this message translates to:
  /// **'Full backup (.zip)'**
  String get screensSettingsExportDataExportAsZip;

  /// Full backup format description
  ///
  /// In en, this message translates to:
  /// **'Data plus dish photos in one file, for moving to a new device'**
  String get screensSettingsExportDataZipDescription;

  /// Shown in a body metric chart with too few records
  ///
  /// In en, this message translates to:
  /// **'Record your body measurements at least {count} times to see this chart.'**
  String screensSettingsStatisticsNotEnoughMetrics(int count);

  /// Explains options after an unknown barcode
  ///
  /// In en, this message translates to:
  /// **'Barcode {barcode} isn\'t in Open Food Facts yet. Search by name or enter the food yourself.'**
  String componentsScannerBarcodeScannerNotFoundMessage(String barcode);

  /// Open product search after an unknown barcode
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get componentsScannerBarcodeScannerSearchByName;

  /// Open manual entry after an unknown barcode
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get componentsScannerBarcodeScannerEnterManually;

  /// Return to the scanner after an unknown barcode
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get componentsScannerBarcodeScannerScanAgain;

  /// Barcode attached to the ingredient
  ///
  /// In en, this message translates to:
  /// **'Barcode: {barcode}'**
  String componentsDishesDishFormIngredientFormModalBarcode(String barcode);

  /// Empty meals action that starts a dish from a barcode
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get screensMealsScanBarcode;

  /// Empty meals action that starts a dish from product search
  ///
  /// In en, this message translates to:
  /// **'Search food'**
  String get screensMealsSearchFood;

  /// Product search failed without a connection
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your connection and try again.'**
  String get componentsScannerProductSearchErrorOffline;

  /// Product search timed out
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts took too long to respond. Try again.'**
  String get componentsScannerProductSearchErrorTimeout;

  /// Product search hit a rate limit or server error
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts is busy or unavailable. Wait a moment and try again.'**
  String get componentsScannerProductSearchErrorServer;

  /// Title of the log food sheet and the main add button on the diary and meals screens
  ///
  /// In en, this message translates to:
  /// **'Log food'**
  String get componentsModalsLogFoodTitle;

  /// Subtitle of the log food sheet when it was opened from a meal section
  ///
  /// In en, this message translates to:
  /// **'For {mealType}'**
  String componentsModalsLogFoodForMealType(String mealType);

  /// Log food sheet section with favorite dishes
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get componentsModalsLogFoodFavorites;

  /// Log food sheet section with recently logged dishes
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get componentsModalsLogFoodRecent;

  /// Log food sheet section with the remaining dishes
  ///
  /// In en, this message translates to:
  /// **'All dishes'**
  String get componentsModalsLogFoodAllDishes;

  /// Logs calories and macros without creating a dish; also the default name of such an entry
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get componentsModalsLogFoodQuickAdd;

  /// Log food sheet action that searches the Open Food Facts product database
  ///
  /// In en, this message translates to:
  /// **'Search Open Food Facts'**
  String get componentsModalsLogFoodSearchOpenFoodFacts;

  /// Required calories field of the quick add form
  ///
  /// In en, this message translates to:
  /// **'Calories (kcal)'**
  String get componentsModalsQuickAddCalories;

  /// Validation error when quick add calories are empty
  ///
  /// In en, this message translates to:
  /// **'Enter the calories'**
  String get componentsModalsQuickAddCaloriesRequired;

  /// Validation error for a negative or invalid number
  ///
  /// In en, this message translates to:
  /// **'Enter a number of 0 or more'**
  String get componentsModalsQuickAddInvalidNumber;

  /// Optional name field of the quick add form
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get componentsModalsQuickAddName;

  /// Optional protein field of the quick add form
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get componentsModalsQuickAddProtein;

  /// Optional carbs field of the quick add form
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get componentsModalsQuickAddCarbs;

  /// Optional fat field of the quick add form
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get componentsModalsQuickAddFat;

  /// Optional fiber field of the quick add form
  ///
  /// In en, this message translates to:
  /// **'Fiber (g)'**
  String get componentsModalsQuickAddFiber;

  /// Shown after a quick add was saved
  ///
  /// In en, this message translates to:
  /// **'Quick add logged'**
  String get componentsModalsQuickAddSaved;

  /// Shown when saving a quick add failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the quick add. Try again.'**
  String get componentsModalsQuickAddFailed;

  /// Portion input mode: number of servings
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get componentsModalsDishLogModalServings;

  /// Portion input mode: amount in grams or millilitres
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get componentsModalsDishLogModalWeight;

  /// Label of the portion amount field
  ///
  /// In en, this message translates to:
  /// **'Amount ({unit})'**
  String componentsModalsDishLogModalAmountInUnit(String unit);

  /// Weight of one serving of the dish
  ///
  /// In en, this message translates to:
  /// **'1 serving = {amount} {unit}'**
  String componentsModalsDishLogModalServingWeight(String amount, String unit);

  /// Tooltip of the button that lowers the servings by a quarter
  ///
  /// In en, this message translates to:
  /// **'Fewer servings'**
  String get componentsModalsDishLogModalFewerServings;

  /// Tooltip of the button that raises the servings by a quarter
  ///
  /// In en, this message translates to:
  /// **'More servings'**
  String get componentsModalsDishLogModalMoreServings;

  /// Validation error for a portion outside the allowed range
  ///
  /// In en, this message translates to:
  /// **'Enter a value from {min} to {max}'**
  String componentsModalsDishLogModalAmountRange(String min, String max);

  /// Title of the log sheet when editing a diary entry
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get componentsModalsDishLogModalEditTitle;

  /// Shown after a diary entry was edited
  ///
  /// In en, this message translates to:
  /// **'Entry updated'**
  String get componentsModalsDishLogModalEntryUpdated;

  /// Shown when editing a diary entry failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the entry. Try again.'**
  String get componentsModalsDishLogModalUpdateFailed;

  /// Note in the edit sheet: edits are not synced to Health Connect
  ///
  /// In en, this message translates to:
  /// **'Health Connect keeps the original entry. Change or delete it there if needed.'**
  String get componentsModalsDishLogModalHealthEditWarning;

  /// Tooltip of the diary entry menu
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get screensCalendarEntryActions;

  /// Diary entry action that logs the same entry again today
  ///
  /// In en, this message translates to:
  /// **'Copy to today'**
  String get screensCalendarCopyToToday;

  /// Diary entry action that logs the same entry on a picked date
  ///
  /// In en, this message translates to:
  /// **'Copy to date…'**
  String get screensCalendarCopyToDate;

  /// Meal section action that copies all entries of this meal from the day before
  ///
  /// In en, this message translates to:
  /// **'Copy {mealType} from the previous day'**
  String screensCalendarCopyFromPreviousDay(String mealType);

  /// Meal section action that opens the log food sheet for this meal
  ///
  /// In en, this message translates to:
  /// **'Add to {mealType}'**
  String screensCalendarAddToMeal(String mealType);

  /// Shown after diary entries were copied
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry copied} other{{count} entries copied}}'**
  String screensCalendarEntriesCopied(int count);

  /// Shown when copying a meal from the previous day finds nothing
  ///
  /// In en, this message translates to:
  /// **'The previous day has no {mealType} entries'**
  String screensCalendarNothingToCopy(String mealType);

  /// Shown when copying diary entries failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy. Try again.'**
  String get screensCalendarCopyFailed;

  /// Label of the recipe yield field in the dish form
  ///
  /// In en, this message translates to:
  /// **'This recipe makes'**
  String get screensDishCreateRecipeMakes;

  /// Unit shown after the recipe yield number
  ///
  /// In en, this message translates to:
  /// **'servings'**
  String get screensDishCreateServingsSuffix;

  /// Helper text of the recipe yield field
  ///
  /// In en, this message translates to:
  /// **'The nutrition values below are for the whole recipe'**
  String get screensDishCreateServingsHelper;

  /// Nutrition of one serving shown under the recipe totals
  ///
  /// In en, this message translates to:
  /// **'Per serving (1 of {servings}): {calories} kcal · {protein} g protein · {carbs} g carbs · {fat} g fat'**
  String screensDishCreatePerServingSummary(
    String servings,
    String calories,
    String protein,
    String carbs,
    String fat,
  );

  /// Chat card proposing a diary entry of one serving
  ///
  /// In en, this message translates to:
  /// **'Log 1 serving of {name} as {mealType} {day} – {calories} kcal'**
  String componentsChatMealLogProposalSummaryOne(
    String name,
    String mealType,
    String day,
    String calories,
  );

  /// Chat card proposing a diary entry of several or fractional servings
  ///
  /// In en, this message translates to:
  /// **'Log {servings} servings of {name} as {mealType} {day} – {calories} kcal'**
  String componentsChatMealLogProposalSummaryOther(
    String servings,
    String name,
    String mealType,
    String day,
    String calories,
  );

  /// Day of a proposed diary entry that is today
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get componentsChatMealLogProposalToday;

  /// Day of a proposed diary entry that is yesterday
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get componentsChatMealLogProposalYesterday;

  /// Day of a proposed diary entry on another date
  ///
  /// In en, this message translates to:
  /// **'on {date}'**
  String componentsChatMealLogProposalOnDate(String date);

  /// Button that logs a meal proposed in the chat
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get componentsChatMealLogProposalConfirm;

  /// Button that opens the log sheet prefilled with a proposed meal
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get componentsChatMealLogProposalEdit;

  /// Button that ignores a meal proposed in the chat
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get componentsChatMealLogProposalDismiss;

  /// State of a chat meal proposal after it was logged
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get componentsChatMealLogProposalLogged;

  /// State of a chat meal proposal after it was dismissed
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get componentsChatMealLogProposalDismissed;

  /// Chat meal proposal whose dish was deleted or never existed
  ///
  /// In en, this message translates to:
  /// **'This dish no longer exists.'**
  String get componentsChatMealLogProposalDishMissing;

  /// Chat meal proposal with invalid values
  ///
  /// In en, this message translates to:
  /// **'The assistant\'s entry couldn\'t be read. Try asking again.'**
  String get componentsChatMealLogProposalInvalid;

  /// Title of the backup settings screen and its menu entry
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get screensBackupTitle;

  /// Subtitle of the backup menu entry
  ///
  /// In en, this message translates to:
  /// **'Automatic backups with photos'**
  String get screensMenuBackupSubtitle;

  /// Switch that turns on automatic backups
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get screensBackupAutomatic;

  /// Explains when automatic backups run
  ///
  /// In en, this message translates to:
  /// **'Saves a full backup with photos when you open the app and one is due'**
  String get screensBackupAutomaticSubtitle;

  /// Automatic backup frequency
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get screensBackupDaily;

  /// Automatic backup frequency
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get screensBackupWeekly;

  /// Title of the backup folder setting
  ///
  /// In en, this message translates to:
  /// **'Backup folder'**
  String get screensBackupFolder;

  /// Backup folder when the user has not chosen one
  ///
  /// In en, this message translates to:
  /// **'App storage (deleted when the app is uninstalled)'**
  String get screensBackupFolderDefault;

  /// Button that opens the folder picker
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get screensBackupChooseFolder;

  /// Button that resets the backup folder to the default
  ///
  /// In en, this message translates to:
  /// **'Use app storage'**
  String get screensBackupUseDefaultFolder;

  /// Shown when the folder picker fails or the chosen folder is not writable
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t use that folder. Choose another one.'**
  String get screensBackupFolderPickFailed;

  /// Explains backup rotation
  ///
  /// In en, this message translates to:
  /// **'The newest {count} automatic backups are kept; older ones are deleted.'**
  String screensBackupKeepNote(int count);

  /// Shown before the first backup
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get screensBackupNever;

  /// Date and time of the last successful backup
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String screensBackupLast(String date);

  /// Date and time of the last failed backup
  ///
  /// In en, this message translates to:
  /// **'Last attempt failed: {date}'**
  String screensBackupLastFailed(String date);

  /// Button that writes a backup immediately
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get screensBackupNow;

  /// Shown after a manual backup
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get screensBackupDone;

  /// Shown when a manual backup failed
  ///
  /// In en, this message translates to:
  /// **'Backup failed. Check the folder and free space.'**
  String get screensBackupFailed;

  /// Snackbar on app start after a failed automatic backup
  ///
  /// In en, this message translates to:
  /// **'The last automatic backup failed.'**
  String get screensBackupFailureNotice;

  /// Snackbar action that opens the backup settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get screensBackupOpenSettings;

  /// Banner on the dish form opened from a PlatePal link
  ///
  /// In en, this message translates to:
  /// **'Imported from PlatePal – check the ingredients and amounts'**
  String get screensDishCreateImportedBanner;

  /// Shown on an imported ingredient that has no amount or nutrition yet
  ///
  /// In en, this message translates to:
  /// **'Add amount and nutrition'**
  String get screensDishCreateIngredientNeedsDetails;

  /// Shown when saving an imported dish with incomplete ingredients
  ///
  /// In en, this message translates to:
  /// **'Complete or remove the ingredients marked in red before saving.'**
  String get screensDishCreateImportIncomplete;

  /// Title of the screen shown for an invalid PlatePal link
  ///
  /// In en, this message translates to:
  /// **'Import from PlatePal'**
  String get screensPlatePalImportTitle;

  /// Error for a PlatePal import link that failed validation
  ///
  /// In en, this message translates to:
  /// **'This PlatePal link is invalid or incomplete. Share the dish again from PlatePal.'**
  String get screensPlatePalImportInvalid;

  /// Error for a PlatePal import link with an unknown format version
  ///
  /// In en, this message translates to:
  /// **'This dish was shared by a newer version of PlatePal. Update PlatePal Tracker to import it.'**
  String get screensPlatePalImportUnsupported;

  /// Menu entry promoting the PlatePal sister app
  ///
  /// In en, this message translates to:
  /// **'PlatePal – share meals with others'**
  String get screensMenuPlatePalPromo;

  /// Subtitle of the PlatePal menu entry, which opens its Play Store listing
  ///
  /// In en, this message translates to:
  /// **'Get the PlatePal app on Google Play'**
  String get screensMenuPlatePalPromoSubtitle;

  /// Calorie unit shown after calorie totals in the diary
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get screensCalendarKcalUnit;

  /// Validation error when a quick add value is above the limit
  ///
  /// In en, this message translates to:
  /// **'Enter at most {max}'**
  String componentsModalsQuickAddTooLarge(String max);

  /// Try PlatePal AI — $2 free per month
  ///
  /// In en, this message translates to:
  /// **'Try PlatePal AI — \$2 free per month'**
  String get screensChatTryManagedAi;

  /// No API key needed. Included free every month.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your PlatePal account. No API key needed; \$2 included every month.'**
  String get screensChatManagedAiSubtitle;

  /// Couldn't activate PlatePal AI. Check your connection and try again.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t activate PlatePal AI. Check your connection and try again.'**
  String get screensChatManagedAiActivateFailed;

  /// PlatePal AI
  ///
  /// In en, this message translates to:
  /// **'PlatePal AI'**
  String get screensSettingsManagedAiTitle;

  /// $2 free / month
  ///
  /// In en, this message translates to:
  /// **'\$2 free / month'**
  String get screensSettingsManagedAiFreeBadge;

  /// Use AI without your own key: every device gets $2 of included usage per month. When it runs out, bring your own API key below or wait for the next month.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use AI without your own key: every PlatePal account gets \$2 of included usage per month. When it runs out, bring your own API key below or wait for the next month.'**
  String get screensSettingsManagedAiDescription;

  /// PlatePal AI is active
  ///
  /// In en, this message translates to:
  /// **'PlatePal AI is active'**
  String get screensSettingsManagedAiActive;

  /// Use PlatePal AI — $2/month free
  ///
  /// In en, this message translates to:
  /// **'Use PlatePal AI — \$2/month free'**
  String get screensSettingsManagedAiActivate;

  /// Loading usage…
  ///
  /// In en, this message translates to:
  /// **'Loading usage…'**
  String get screensSettingsManagedAiLoading;

  /// No description provided for @screensSettingsManagedAiUsage.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} left this month'**
  String screensSettingsManagedAiUsage(String remaining, String limit);

  /// No description provided for @screensSettingsManagedAiResets.
  ///
  /// In en, this message translates to:
  /// **'Resets {date}'**
  String screensSettingsManagedAiResets(String date);

  /// No description provided for @screensSettingsManagedAiModel.
  ///
  /// In en, this message translates to:
  /// **'Model: {model}'**
  String screensSettingsManagedAiModel(String model);

  /// Refresh usage
  ///
  /// In en, this message translates to:
  /// **'Refresh usage'**
  String get screensSettingsManagedAiRefresh;

  /// PlatePal AI is not available right now. You can still use your own API key below.
  ///
  /// In en, this message translates to:
  /// **'PlatePal AI is not available right now. You can still use your own API key below.'**
  String get screensSettingsManagedAiUnavailable;

  /// This month's free PlatePal AI usage is used up. Add your own API key in settings or try again next month.
  ///
  /// In en, this message translates to:
  /// **'This month\'s free PlatePal AI usage is used up. Add your own API key in settings or try again next month.'**
  String get componentsChatMessageBubbleErrorBudget;

  /// Menu entry for account and cloud
  ///
  /// In en, this message translates to:
  /// **'PlatePal account'**
  String get screensMenuAccount;

  /// Subtitle for the account menu entry
  ///
  /// In en, this message translates to:
  /// **'Sign in, AI usage and online dishes'**
  String get screensMenuAccountSubtitle;

  /// Menu entry for optional online dishes
  ///
  /// In en, this message translates to:
  /// **'Online dishes'**
  String get screensMenuCloudDishes;

  /// Subtitle for the online dishes menu entry
  ///
  /// In en, this message translates to:
  /// **'Sync all dishes online or share them by email'**
  String get screensMenuCloudDishesSubtitle;

  /// Account screen title
  ///
  /// In en, this message translates to:
  /// **'PlatePal account'**
  String get screensAccountTitle;

  /// Explanation of login and BYOK options
  ///
  /// In en, this message translates to:
  /// **'Sign in to use PlatePal AI and optional online dishes. Bring your own API key without an account — it is stored only on this device and never sent to our server.'**
  String get screensAccountDescription;

  /// Account email field
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get screensAccountEmail;

  /// Account password field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get screensAccountPassword;

  /// Login button
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get screensAccountLogin;

  /// Register button
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get screensAccountRegister;

  /// Switch to registration mode
  ///
  /// In en, this message translates to:
  /// **'New to PlatePal? Create an account'**
  String get screensAccountSwitchToRegister;

  /// Switch to login mode
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get screensAccountSwitchToLogin;

  /// Invalid email error
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get screensAccountEmailInvalid;

  /// Short password error
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get screensAccountPasswordTooShort;

  /// Login failed error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Check your email and password.'**
  String get screensAccountLoginFailed;

  /// Registration failed error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the account. The email may already be registered.'**
  String get screensAccountRegisterFailed;

  /// Signed in account email
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String screensAccountLoggedInAs(String email);

  /// Account plan label
  ///
  /// In en, this message translates to:
  /// **'Plan: {plan}'**
  String screensAccountPlan(String plan);

  /// Sign out button
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get screensAccountLogout;

  /// Sign out confirmation
  ///
  /// In en, this message translates to:
  /// **'Sign out of PlatePal on this device? Online dishes stay on the server; local data stays on this device.'**
  String get screensAccountLogoutConfirm;

  /// Refresh account status
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get screensAccountRefresh;

  /// Link to online dishes
  ///
  /// In en, this message translates to:
  /// **'Online dishes'**
  String get screensAccountCloudDishes;

  /// Online dishes explanation
  ///
  /// In en, this message translates to:
  /// **'Mirror all your dishes to your PlatePal account or share individual dishes by email.'**
  String get screensAccountCloudDishesSubtitle;

  /// screensAccountForgotPassword
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get screensAccountForgotPassword;

  /// screensAccountResetPasswordTitle
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get screensAccountResetPasswordTitle;

  /// screensAccountResetCode
  ///
  /// In en, this message translates to:
  /// **'Reset code'**
  String get screensAccountResetCode;

  /// screensAccountSendResetCode
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get screensAccountSendResetCode;

  /// screensAccountResetCodeSent
  ///
  /// In en, this message translates to:
  /// **'If this email exists, a reset code was sent.'**
  String get screensAccountResetCodeSent;

  /// screensAccountResetMailUnavailable
  ///
  /// In en, this message translates to:
  /// **'Password reset email isn\'t available right now.'**
  String get screensAccountResetMailUnavailable;

  /// screensAccountResetRequestFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t request a password reset. Check your connection and try again.'**
  String get screensAccountResetRequestFailed;

  /// screensAccountResetPasswordAction
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get screensAccountResetPasswordAction;

  /// screensAccountNewPassword
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get screensAccountNewPassword;

  /// screensAccountConfirmPassword
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get screensAccountConfirmPassword;

  /// screensAccountPasswordsDontMatch
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get screensAccountPasswordsDontMatch;

  /// screensAccountCurrentPassword
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get screensAccountCurrentPassword;

  /// screensAccountCurrentPasswordWrong
  ///
  /// In en, this message translates to:
  /// **'Current password is wrong.'**
  String get screensAccountCurrentPasswordWrong;

  /// screensAccountResetCodeInvalid
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired reset code.'**
  String get screensAccountResetCodeInvalid;

  /// screensAccountResetSuccess
  ///
  /// In en, this message translates to:
  /// **'Password reset. Sign in with your new password.'**
  String get screensAccountResetSuccess;

  /// screensAccountChangePassword
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get screensAccountChangePassword;

  /// screensAccountChangePasswordSubtitle
  ///
  /// In en, this message translates to:
  /// **'Updates your password and signs out other sessions.'**
  String get screensAccountChangePasswordSubtitle;

  /// screensAccountPasswordChanged
  ///
  /// In en, this message translates to:
  /// **'Password changed. Other sessions were signed out.'**
  String get screensAccountPasswordChanged;

  /// screensAccountDelete
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get screensAccountDelete;

  /// screensAccountDeleteSubtitle
  ///
  /// In en, this message translates to:
  /// **'Removes the account, online dishes and shares. Local data stays.'**
  String get screensAccountDeleteSubtitle;

  /// screensAccountDeleteConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get screensAccountDeleteConfirmTitle;

  /// screensAccountDeleteConfirmBody
  ///
  /// In en, this message translates to:
  /// **'This permanently removes your account, online dishes and shares from our server. Local dishes and logs on this device stay. This cannot be undone.'**
  String get screensAccountDeleteConfirmBody;

  /// screensAccountDeleteAction
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get screensAccountDeleteAction;

  /// screensAccountDeleted
  ///
  /// In en, this message translates to:
  /// **'Account deleted.'**
  String get screensAccountDeleted;

  /// screensAccountDeleteFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the account. Check your password and connection.'**
  String get screensAccountDeleteFailed;

  /// Account identity note
  ///
  /// In en, this message translates to:
  /// **'PlatePal accounts use your email across the PlatePal apps. For PlatePal Tracker, this account is stored on our simple backend for now.'**
  String get screensAccountTermsNote;

  /// Online dishes screen title
  ///
  /// In en, this message translates to:
  /// **'Online dishes'**
  String get screensCloudDishesTitle;

  /// Online dishes privacy note
  ///
  /// In en, this message translates to:
  /// **'Online sync is all-or-nothing: when on, every local dish is mirrored to your PlatePal account; when off, nothing is uploaded and your online copies are removed. Shared dishes are matched to PlatePal accounts by email.'**
  String get screensCloudDishesDescription;

  /// Local dishes section
  ///
  /// In en, this message translates to:
  /// **'Your dishes'**
  String get screensCloudDishesYourDishes;

  /// Shared dishes section
  ///
  /// In en, this message translates to:
  /// **'Shared with you'**
  String get screensCloudDishesSharedWithYou;

  /// No local dishes
  ///
  /// In en, this message translates to:
  /// **'No dishes yet.'**
  String get screensCloudDishesNoLocal;

  /// No shared dishes
  ///
  /// In en, this message translates to:
  /// **'Nothing shared with you yet.'**
  String get screensCloudDishesNoShared;

  /// Online save switch
  ///
  /// In en, this message translates to:
  /// **'Saved online'**
  String get screensCloudDishesSavedOnline;

  /// Online save failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the dish online.'**
  String get screensCloudDishesSaveFailed;

  /// Online delete failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove the online copy.'**
  String get screensCloudDishesRemoveFailed;

  /// Share dish button
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get screensCloudDishesShare;

  /// Share dialog title
  ///
  /// In en, this message translates to:
  /// **'Share with a PlatePal account'**
  String get screensCloudDishesShareTitle;

  /// Share email field hint
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get screensCloudDishesShareHint;

  /// Confirm share button
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get screensCloudDishesShareAction;

  /// List of shared emails
  ///
  /// In en, this message translates to:
  /// **'Shared with: {emails}'**
  String screensCloudDishesSharedWith(String emails);

  /// Remove share or dish
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get screensCloudDishesRemove;

  /// Share update failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update sharing.'**
  String get screensCloudDishesUnshareFailed;

  /// Owner of a shared dish
  ///
  /// In en, this message translates to:
  /// **'From {email}'**
  String screensCloudDishesSharedBy(String email);

  /// Import shared dish locally
  ///
  /// In en, this message translates to:
  /// **'Save local copy'**
  String get screensCloudDishesSaveLocalCopy;

  /// Shared dish imported
  ///
  /// In en, this message translates to:
  /// **'Saved to your dishes.'**
  String get screensCloudDishesImported;

  /// Shared dish import failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the local copy.'**
  String get screensCloudDishesImportFailed;

  /// Open account screen
  ///
  /// In en, this message translates to:
  /// **'Open account'**
  String get screensCloudDishesOpenAccount;

  /// Global online dish sync switch
  ///
  /// In en, this message translates to:
  /// **'Sync all dishes online'**
  String get screensCloudDishesSyncTitle;

  /// Explanation of all-or-nothing online sync
  ///
  /// In en, this message translates to:
  /// **'On: every local dish is saved to your account. Off: nothing is uploaded and online copies are removed.'**
  String get screensCloudDishesSyncSubtitle;

  /// Confirmation dialog title when turning off sync
  ///
  /// In en, this message translates to:
  /// **'Turn off online sync?'**
  String get screensCloudDishesSyncConfirmTitle;

  /// Confirmation dialog body when turning off sync
  ///
  /// In en, this message translates to:
  /// **'This removes all your online dishes and their shares from the server. Your local dishes stay on this device.'**
  String get screensCloudDishesSyncConfirmBody;

  /// Confirm button to turn off sync and remove online dishes
  ///
  /// In en, this message translates to:
  /// **'Turn off & remove'**
  String get screensCloudDishesSyncConfirmAction;

  /// Progress label while syncing dishes
  ///
  /// In en, this message translates to:
  /// **'Syncing your dishes…'**
  String get screensCloudDishesSyncing;

  /// Count of dishes synced online
  ///
  /// In en, this message translates to:
  /// **'Synced online: {count}'**
  String screensCloudDishesSynced(int count);

  /// Sync all dishes failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync your dishes. Check your connection and try again.'**
  String get screensCloudDishesSyncFailed;

  /// Removing online dishes failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove your online dishes. Check your connection and try again.'**
  String get screensCloudDishesClearFailed;

  /// Dish is only on this device
  ///
  /// In en, this message translates to:
  /// **'On this device only'**
  String get screensCloudDishesLocalOnly;

  /// Recipe URL consent dialog title
  ///
  /// In en, this message translates to:
  /// **'Allow URL access?'**
  String get providersChatProviderUrlConsentTitle;

  /// Recipe URL consent dialog body
  ///
  /// In en, this message translates to:
  /// **'The assistant wants to open this URL to analyze an online recipe:'**
  String get providersChatProviderUrlConsentBody;

  /// Recipe URL consent risk note
  ///
  /// In en, this message translates to:
  /// **'By tapping OK, you agree that opening this URL is your responsibility.'**
  String get providersChatProviderUrlConsentRisk;

  /// Recipe URL consent cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get providersChatProviderUrlConsentCancel;

  /// Recipe URL consent OK button
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get providersChatProviderUrlConsentOk;

  /// Recipe URL not allowed
  ///
  /// In en, this message translates to:
  /// **'That URL is not allowed for recipe import. Please provide a public http/https recipe URL.'**
  String get servicesChatRecipeImportBlockedUrl;

  /// Recipe page fetch failed
  ///
  /// In en, this message translates to:
  /// **'I could not fetch a valid recipe page from that URL. Please try another source.'**
  String get servicesChatRecipeImportFetchFailed;

  /// No recipe content detected
  ///
  /// In en, this message translates to:
  /// **'I could not detect recipe content on that page. Please share a page with ingredients and instructions.'**
  String get servicesChatRecipeImportNoRecipe;

  /// Recipe analysis failed
  ///
  /// In en, this message translates to:
  /// **'I could not safely convert that recipe into a dish format right now. Please try a different recipe URL.'**
  String get servicesChatRecipeImportAnalyzeFailed;

  /// Extracted recipe incomplete
  ///
  /// In en, this message translates to:
  /// **'I extracted the recipe, but it was incomplete for dish creation. Please try another recipe page.'**
  String get servicesChatRecipeImportIncomplete;

  /// Recipe imported reply
  ///
  /// In en, this message translates to:
  /// **'Imported recipe \"{name}\" from URL and prepared it as a new dish draft.'**
  String servicesChatRecipeImportSuccess(String name);

  /// Missing recipe URL
  ///
  /// In en, this message translates to:
  /// **'Please provide a valid recipe URL to import.'**
  String get servicesChatRecipeImportNeedUrl;

  /// screensCloudDishesOffline
  ///
  /// In en, this message translates to:
  /// **'Offline — your dishes stay on this device and sync resumes when you\'re online.'**
  String get screensCloudDishesOffline;

  /// screensCloudDishesWaitingForWifi
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi — sync over mobile data is off.'**
  String get screensCloudDishesWaitingForWifi;

  /// screensCloudDishesMobileData
  ///
  /// In en, this message translates to:
  /// **'Sync over mobile data'**
  String get screensCloudDishesMobileData;

  /// screensCloudDishesMobileDataSubtitle
  ///
  /// In en, this message translates to:
  /// **'Off: upload only on Wi-Fi. On: also upload over mobile data.'**
  String get screensCloudDishesMobileDataSubtitle;

  /// Login required for online dishes
  ///
  /// In en, this message translates to:
  /// **'Sign in to save or share dishes online.'**
  String get screensCloudDishesLoginRequired;

  /// Online dishes load failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load online dishes.'**
  String get screensCloudDishesLoadFailed;

  /// Managed AI requires login
  ///
  /// In en, this message translates to:
  /// **'Sign in to your PlatePal account to use the \$2 monthly free usage.'**
  String get screensSettingsManagedAiLoginRequired;

  /// Button to sign in for managed AI
  ///
  /// In en, this message translates to:
  /// **'Sign in to use PlatePal AI'**
  String get screensSettingsManagedAiSignIn;

  /// Signed in account label in AI settings
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String screensSettingsManagedAiSignedInAs(String email);

  /// No description provided for @screensSettingsModelCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Model check'**
  String get screensSettingsModelCheckTitle;

  /// Shown while the app asks the configured API which models it offers
  ///
  /// In en, this message translates to:
  /// **'Checking this API for newer models…'**
  String get screensSettingsModelCheckChecking;

  /// No description provided for @screensSettingsModelCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check this API for newer models.'**
  String get screensSettingsModelCheckFailed;

  /// No description provided for @screensSettingsModelCheckRetry.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get screensSettingsModelCheckRetry;

  /// The configured model is still offered and no better sibling exists
  ///
  /// In en, this message translates to:
  /// **'{model} is current.'**
  String screensSettingsModelCheckCurrent(String model);

  /// The configured model is missing from the API's model list
  ///
  /// In en, this message translates to:
  /// **'{model} is no longer offered by this API.'**
  String screensSettingsModelCheckRetired(String model);

  /// No description provided for @screensSettingsModelCheckUnknown.
  ///
  /// In en, this message translates to:
  /// **'This API does not expose enough detail to compare models.'**
  String get screensSettingsModelCheckUnknown;

  /// Same family, newer generation
  ///
  /// In en, this message translates to:
  /// **'Newer model available: {model}'**
  String screensSettingsModelCheckNewer(String model);

  /// Same generation, smaller/cheaper tier
  ///
  /// In en, this message translates to:
  /// **'Cheaper tier available: {model}'**
  String screensSettingsModelCheckCheaper(String model);

  /// Newer generation in a smaller tier
  ///
  /// In en, this message translates to:
  /// **'Newer and cheaper tier available: {model}'**
  String screensSettingsModelCheckNewerCheaper(String model);

  /// No description provided for @screensSettingsModelCheckUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get screensSettingsModelCheckUse;

  /// Persistent label on every AI answer
  ///
  /// In en, this message translates to:
  /// **'AI-generated · may be inaccurate · not medical advice'**
  String get componentsAiLabel;

  /// Tooltip of the info button next to the AI label
  ///
  /// In en, this message translates to:
  /// **'About AI answers'**
  String get componentsAiInfoTooltip;

  /// One-line notice under the chat input
  ///
  /// In en, this message translates to:
  /// **'AI can make mistakes. Not medical advice.'**
  String get componentsAiInputNotice;

  /// Title of the AI notice sheet
  ///
  /// In en, this message translates to:
  /// **'About AI answers'**
  String get componentsAiNoticeTitle;

  /// AI notice point
  ///
  /// In en, this message translates to:
  /// **'PlatePal uses AI for chat, photo estimates and tips. Answers are generated automatically and can be wrong or incomplete. Double-check important values, especially with allergies.'**
  String get componentsAiNoticeEstimates;

  /// AI notice point
  ///
  /// In en, this message translates to:
  /// **'PlatePal does not replace medical or nutrition advice.'**
  String get componentsAiNoticeNotMedical;

  /// AI notice point
  ///
  /// In en, this message translates to:
  /// **'You can report wrong or inappropriate answers right in the app.'**
  String get componentsAiNoticeReport;

  /// Closes the AI notice sheet
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get componentsAiNoticeClose;

  /// Long-press menu on an AI answer
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get componentsAiMenuCopy;

  /// Title of the locked AI explainer
  ///
  /// In en, this message translates to:
  /// **'AI is switched off'**
  String get componentsAiLockedTitle;

  /// Body of the locked AI explainer
  ///
  /// In en, this message translates to:
  /// **'PlatePal AI needs your OK before it sends anything. Tracking meals works fine without it.'**
  String get componentsAiLockedBody;

  /// Button that opens the AI consent sheet
  ///
  /// In en, this message translates to:
  /// **'Review and agree'**
  String get componentsAiLockedButton;

  /// Title of the AI consent sheet
  ///
  /// In en, this message translates to:
  /// **'Before you chat with the AI'**
  String get componentsAiConsentTitle;

  /// Consent intro for PlatePal AI
  ///
  /// In en, this message translates to:
  /// **'PlatePal AI is optional and free to try. To answer, some of your data has to leave your phone. The short version:'**
  String get componentsAiConsentIntroManaged;

  /// Consent intro for own API key
  ///
  /// In en, this message translates to:
  /// **'You are using your own API key. To answer, some of your data goes to your AI provider. The short version:'**
  String get componentsAiConsentIntroByok;

  /// Consent point title
  ///
  /// In en, this message translates to:
  /// **'What is sent'**
  String get componentsAiConsentSentTitle;

  /// Consent point body
  ///
  /// In en, this message translates to:
  /// **'Your messages, meal photos you attach, and the profile and meal context needed to answer (like your goals or recent meals).'**
  String get componentsAiConsentSentBody;

  /// Consent point title
  ///
  /// In en, this message translates to:
  /// **'Where it goes'**
  String get componentsAiConsentWhereTitle;

  /// Consent point body for PlatePal AI
  ///
  /// In en, this message translates to:
  /// **'To the PlatePal server (hosted in Germany at Hostinger), then via OpenRouter to a model provider such as Google. That provider may process it outside the EU.'**
  String get componentsAiConsentWhereManaged;

  /// Consent point body for own key
  ///
  /// In en, this message translates to:
  /// **'Straight from your phone to the AI provider you set up with your key. The PlatePal server is not involved.'**
  String get componentsAiConsentWhereByok;

  /// Consent point title
  ///
  /// In en, this message translates to:
  /// **'Not used for training'**
  String get componentsAiConsentTrainingTitle;

  /// Consent point body for PlatePal AI
  ///
  /// In en, this message translates to:
  /// **'We only use providers that do not keep your prompts or train on them (data collection: deny).'**
  String get componentsAiConsentTrainingManaged;

  /// Consent point body for own key
  ///
  /// In en, this message translates to:
  /// **'Your provider\'s own terms apply. Check whether your plan allows training on your data.'**
  String get componentsAiConsentTrainingByok;

  /// Link to the privacy policy
  ///
  /// In en, this message translates to:
  /// **'Read the privacy policy'**
  String get componentsAiConsentPrivacyLink;

  /// Required age checkbox
  ///
  /// In en, this message translates to:
  /// **'I am 16 or older, or my parents agreed.'**
  String get componentsAiConsentAgeCheckbox;

  /// Note about withdrawing consent
  ///
  /// In en, this message translates to:
  /// **'You can withdraw this anytime under Legal & privacy.'**
  String get componentsAiConsentWithdrawNote;

  /// Consent accept button
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get componentsAiConsentAccept;

  /// Consent decline button
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get componentsAiConsentLater;

  /// Tooltip of the flag button
  ///
  /// In en, this message translates to:
  /// **'Report this answer'**
  String get componentsAiReportTooltip;

  /// Title of the report sheet
  ///
  /// In en, this message translates to:
  /// **'Report this answer'**
  String get componentsAiReportTitle;

  /// Intro of the report sheet
  ///
  /// In en, this message translates to:
  /// **'Thanks for helping make PlatePal better and safer. What went wrong?'**
  String get componentsAiReportIntro;

  /// Report category
  ///
  /// In en, this message translates to:
  /// **'Wrong nutrition values'**
  String get componentsAiReportCategoryNutrition;

  /// Report category
  ///
  /// In en, this message translates to:
  /// **'Harmful or unsafe advice'**
  String get componentsAiReportCategoryHarmful;

  /// Report category
  ///
  /// In en, this message translates to:
  /// **'Offensive content'**
  String get componentsAiReportCategoryOffensive;

  /// Report category
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get componentsAiReportCategoryOther;

  /// Comment field label
  ///
  /// In en, this message translates to:
  /// **'Tell us more (optional)'**
  String get componentsAiReportCommentLabel;

  /// Switch label
  ///
  /// In en, this message translates to:
  /// **'Include this answer\'s text'**
  String get componentsAiReportIncludeText;

  /// Switch hint
  ///
  /// In en, this message translates to:
  /// **'Off by default. If on, up to 2,000 characters of the answer are sent so we can see what went wrong.'**
  String get componentsAiReportIncludeTextHint;

  /// Hint for server reports
  ///
  /// In en, this message translates to:
  /// **'Goes to the PlatePal team. No photos are included.'**
  String get componentsAiReportServerHint;

  /// Hint for email reports
  ///
  /// In en, this message translates to:
  /// **'This report goes by email. Nothing is sent until you hit send in your mail app.'**
  String get componentsAiReportEmailHint;

  /// Send button
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get componentsAiReportSend;

  /// Email button
  ///
  /// In en, this message translates to:
  /// **'Write email'**
  String get componentsAiReportWriteEmail;

  /// Fallback button
  ///
  /// In en, this message translates to:
  /// **'Send by email instead'**
  String get componentsAiReportSendByEmailInstead;

  /// Snackbar after a report was sent
  ///
  /// In en, this message translates to:
  /// **'Thanks, report sent. It really helps!'**
  String get componentsAiReportThanks;

  /// Snackbar after the email draft opened
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your email draft is ready to send.'**
  String get componentsAiReportThanksEmail;

  /// Rate limit message
  ///
  /// In en, this message translates to:
  /// **'You have sent a lot of reports today. Please try again tomorrow.'**
  String get componentsAiReportRateLimited;

  /// Report auth failure
  ///
  /// In en, this message translates to:
  /// **'Please sign in to your PlatePal account again, or send the report by email.'**
  String get componentsAiReportSignInAgain;

  /// Report failure
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Check your connection or send it by email.'**
  String get componentsAiReportFailed;

  /// No mail app available
  ///
  /// In en, this message translates to:
  /// **'No email app found. Write to {email}'**
  String componentsAiReportNoMailApp(String email);

  /// Subject of the report email
  ///
  /// In en, this message translates to:
  /// **'PlatePal AI report'**
  String get componentsAiReportEmailSubject;

  /// Label in the report email body
  ///
  /// In en, this message translates to:
  /// **'Answer text'**
  String get componentsAiReportEmailTextLabel;

  /// Failed message: email not verified
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first. Open your account to enter the code.'**
  String get componentsChatMessageBubbleErrorEmailUnverified;

  /// Failed message: consent missing
  ///
  /// In en, this message translates to:
  /// **'AI needs your OK first. Open the chat to review it.'**
  String get componentsChatMessageBubbleErrorConsentRequired;

  /// Opens the account screen from a failed message
  ///
  /// In en, this message translates to:
  /// **'Open account'**
  String get componentsChatMessageBubbleOpenAccount;

  /// Shown when the account email is verified
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get screensAccountVerified;

  /// Unverified banner title
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get screensAccountUnverifiedTitle;

  /// Unverified banner body
  ///
  /// In en, this message translates to:
  /// **'We sent you a code and a link. PlatePal AI starts working once your email is confirmed.'**
  String get screensAccountUnverifiedBody;

  /// Resend verification email
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get screensAccountVerifyResend;

  /// Opens the code dialog
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get screensAccountVerifyEnterCode;

  /// Code dialog help
  ///
  /// In en, this message translates to:
  /// **'Type the 6-digit code from the email.'**
  String get screensAccountVerifyCodeHelp;

  /// Code field label
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get screensAccountVerifyCodeLabel;

  /// Confirm code
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get screensAccountVerifyConfirm;

  /// Invalid code
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t work. Check it and try again.'**
  String get screensAccountVerifyCodeInvalid;

  /// Resent snackbar
  ///
  /// In en, this message translates to:
  /// **'Email sent. Check your inbox.'**
  String get screensAccountVerifyResent;

  /// Verification throttled
  ///
  /// In en, this message translates to:
  /// **'Too many emails for today. Please try again tomorrow.'**
  String get screensAccountVerifyThrottled;

  /// Resend failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the email. Try again in a moment.'**
  String get screensAccountVerifyResendFailed;

  /// Verification success
  ///
  /// In en, this message translates to:
  /// **'Email confirmed. You\'re all set!'**
  String get screensAccountVerifyDone;

  /// Account registration success
  ///
  /// In en, this message translates to:
  /// **'Account created. Welcome to PlatePal!'**
  String get screensAccountCreated;

  /// Registration checkbox
  ///
  /// In en, this message translates to:
  /// **'I accept the terms of use'**
  String get screensAccountTermsCheckbox;

  /// Link to terms
  ///
  /// In en, this message translates to:
  /// **'Read the terms'**
  String get screensAccountReadTerms;

  /// Registration age checkbox
  ///
  /// In en, this message translates to:
  /// **'I am 16 or older, or my parents agreed.'**
  String get screensAccountAgeCheckbox;

  /// Registration validation
  ///
  /// In en, this message translates to:
  /// **'Please tick both boxes to create an account.'**
  String get screensAccountConsentRequired;

  /// Account export tile
  ///
  /// In en, this message translates to:
  /// **'Export my account data'**
  String get screensAccountExport;

  /// Account export subtitle
  ///
  /// In en, this message translates to:
  /// **'Get everything we store about you as a JSON file'**
  String get screensAccountExportSubtitle;

  /// Share subject
  ///
  /// In en, this message translates to:
  /// **'PlatePal account data'**
  String get screensAccountExportSubject;

  /// Export failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export your account data. Try again later.'**
  String get screensAccountExportFailed;

  /// Web deletion link
  ///
  /// In en, this message translates to:
  /// **'Delete account on the web'**
  String get screensAccountDeleteWeb;

  /// Web deletion subtitle
  ///
  /// In en, this message translates to:
  /// **'Can\'t sign in? Request deletion with an email link.'**
  String get screensAccountDeleteWebSubtitle;

  /// Legal screen title and menu entry
  ///
  /// In en, this message translates to:
  /// **'Legal & privacy'**
  String get screensLegalTitle;

  /// Menu subtitle
  ///
  /// In en, this message translates to:
  /// **'Impressum, privacy, terms, AI notice'**
  String get screensLegalMenuSubtitle;

  /// Disclaimer title
  ///
  /// In en, this message translates to:
  /// **'Estimates, not medical advice'**
  String get screensLegalDisclaimerTitle;

  /// Disclaimer body
  ///
  /// In en, this message translates to:
  /// **'PlatePal gives estimates for calories and nutrients. It does not replace medical or nutrition advice. For health conditions or big diet changes, ask a professional.'**
  String get screensLegalDisclaimerBody;

  /// Opens the web policy
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get screensLegalPrivacy;

  /// Subtitle
  ///
  /// In en, this message translates to:
  /// **'The full policy on our website'**
  String get screensLegalPrivacySubtitle;

  /// Opens the in-app privacy summary
  ///
  /// In en, this message translates to:
  /// **'Privacy at a glance'**
  String get screensLegalPrivacyInApp;

  /// Opens the web terms
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get screensLegalTerms;

  /// Opens the AI notice
  ///
  /// In en, this message translates to:
  /// **'AI notice'**
  String get screensLegalAiNotice;

  /// Subtitle
  ///
  /// In en, this message translates to:
  /// **'What the AI can and cannot do'**
  String get screensLegalAiNoticeSubtitle;

  /// Opens licenses
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get screensLegalLicenses;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Impressum'**
  String get screensLegalImpressum;

  /// Impressum line
  ///
  /// In en, this message translates to:
  /// **'Provider of this app (private person):'**
  String get screensLegalImpressumProvider;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'AI data consent'**
  String get screensLegalConsentTitle;

  /// No consent state
  ///
  /// In en, this message translates to:
  /// **'You haven\'t agreed to AI data sharing. AI features stay off.'**
  String get screensLegalConsentNone;

  /// Consent state
  ///
  /// In en, this message translates to:
  /// **'{mode}: agreed on {date}'**
  String screensLegalConsentGiven(String mode, String date);

  /// Consent mode name
  ///
  /// In en, this message translates to:
  /// **'PlatePal AI'**
  String get screensLegalConsentModeManaged;

  /// Consent mode name
  ///
  /// In en, this message translates to:
  /// **'Own API key'**
  String get screensLegalConsentModeOwnKey;

  /// Withdraw button
  ///
  /// In en, this message translates to:
  /// **'Withdraw consent'**
  String get screensLegalConsentWithdraw;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Consent withdrawn. AI is switched off.'**
  String get screensLegalConsentWithdrawn;

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Recipe URL access consent'**
  String get screensSettingsChatAgentSettingsUrlConsentTitle;

  /// Card body
  ///
  /// In en, this message translates to:
  /// **'Consent is currently granted. You can reset it to be asked again.'**
  String get screensSettingsChatAgentSettingsUrlConsentGranted;

  /// Card body
  ///
  /// In en, this message translates to:
  /// **'Consent is not granted yet. You will be asked when opening a recipe URL.'**
  String get screensSettingsChatAgentSettingsUrlConsentNotGranted;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Reset URL consent'**
  String get screensSettingsChatAgentSettingsUrlConsentReset;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Reset URL access consent?'**
  String get screensSettingsChatAgentSettingsUrlConsentResetTitle;

  /// Dialog body
  ///
  /// In en, this message translates to:
  /// **'The app will ask for your approval again the next time a recipe URL is opened.'**
  String get screensSettingsChatAgentSettingsUrlConsentResetBody;

  /// Dialog confirm
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get screensSettingsChatAgentSettingsUrlConsentResetConfirm;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Recipe URL consent has been reset.'**
  String get screensSettingsChatAgentSettingsUrlConsentResetDone;

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Import from a showcase link'**
  String get screensSettingsImportShowcaseTitle;

  /// Card hint
  ///
  /// In en, this message translates to:
  /// **'Paste a link to a post from the PlatePal showcase. The post opens in the app and nothing is imported until you choose to import it there.'**
  String get screensSettingsImportShowcaseHint;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Showcase link'**
  String get screensSettingsImportShowcaseLabel;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'https://plate-pal.de/recipes/p/…'**
  String get screensSettingsImportShowcaseFieldHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Open post'**
  String get screensSettingsImportShowcaseOpen;

  /// Error under the field
  ///
  /// In en, this message translates to:
  /// **'That is not a showcase post link. Paste a link like https://plate-pal.de/recipes/p/…'**
  String get screensSettingsImportShowcaseInvalid;

  /// AI notice point about data flow
  ///
  /// In en, this message translates to:
  /// **'With PlatePal AI, your messages, photos and selected profile details go through our server to OpenRouter and a model provider. They are not used for training.'**
  String get componentsAiNoticeData;

  /// Link to the web Impressum
  ///
  /// In en, this message translates to:
  /// **'Impressum on the web'**
  String get screensLegalImpressumWeb;

  /// Link to the web AI notice
  ///
  /// In en, this message translates to:
  /// **'AI notice on the web'**
  String get screensLegalAiNoticeWeb;

  /// Disclaimer in the consent sheet
  ///
  /// In en, this message translates to:
  /// **'Estimates, not medical advice: PlatePal gives estimates and does not replace a doctor or dietitian.'**
  String get componentsAiConsentEstimates;

  /// Note in the calorie info dialog
  ///
  /// In en, this message translates to:
  /// **'Values are estimates, not medical advice.'**
  String get componentsCalendarMacroSummaryEstimatesNote;

  /// Menu item that opens PlatePal with a prefilled plate
  ///
  /// In en, this message translates to:
  /// **'Share to PlatePal'**
  String get screensMealsShareToPlatePal;

  /// Dialog title when PlatePal is missing
  ///
  /// In en, this message translates to:
  /// **'PlatePal isn\'t installed'**
  String get screensMealsPlatePalNotInstalledTitle;

  /// Dialog text when PlatePal is missing
  ///
  /// In en, this message translates to:
  /// **'Install PlatePal to share this dish as a plate. Only the name, description and ingredient names are sent, never calories or personal data.'**
  String get screensMealsPlatePalNotInstalledMessage;

  /// Button that opens the PlatePal Play Store listing
  ///
  /// In en, this message translates to:
  /// **'Get PlatePal'**
  String get screensMealsPlatePalGetApp;

  /// Snackbar when the dish has no usable name
  ///
  /// In en, this message translates to:
  /// **'This dish can\'t be shared. Give it a name first.'**
  String get screensMealsPlatePalShareFailed;

  /// Snackbar when the store listing failed to open
  ///
  /// In en, this message translates to:
  /// **'Could not open the store.'**
  String get screensMealsPlatePalOpenFailed;

  /// Title of the PlatePal connection screen
  ///
  /// In en, this message translates to:
  /// **'PlatePal'**
  String get screensPlatePalLinkTitle;

  /// Account row to connect the PlatePal account
  ///
  /// In en, this message translates to:
  /// **'Connect with PlatePal'**
  String get screensPlatePalLinkRowTitle;

  /// Subtitle of the connect row
  ///
  /// In en, this message translates to:
  /// **'Optional. Makes sharing dishes between the apps easier.'**
  String get screensPlatePalLinkRowSubtitle;

  /// Consent heading
  ///
  /// In en, this message translates to:
  /// **'Connect accounts'**
  String get screensPlatePalLinkConsentTitle;

  /// Consent lead
  ///
  /// In en, this message translates to:
  /// **'Voluntary. You can disconnect at any time.'**
  String get screensPlatePalLinkLead;

  /// Consent heading
  ///
  /// In en, this message translates to:
  /// **'What is stored'**
  String get screensPlatePalLinkStoredHead;

  /// Consent bullet
  ///
  /// In en, this message translates to:
  /// **'that your PlatePal Tracker account and your PlatePal account belong together'**
  String get screensPlatePalLinkStored1;

  /// Consent bullet
  ///
  /// In en, this message translates to:
  /// **'the date of the connection'**
  String get screensPlatePalLinkStored2;

  /// Consent bullet
  ///
  /// In en, this message translates to:
  /// **'plates you send from PlatePal to your inbox here (name, description, ingredient names, date), kept for 30 days'**
  String get screensPlatePalLinkStored3;

  /// Consent heading
  ///
  /// In en, this message translates to:
  /// **'What is not shared'**
  String get screensPlatePalLinkNotSharedHead;

  /// Consent bullet
  ///
  /// In en, this message translates to:
  /// **'your food diary, calories, weight, targets, Health Connect data'**
  String get screensPlatePalLinkNotShared1;

  /// Consent bullet
  ///
  /// In en, this message translates to:
  /// **'your AI chats'**
  String get screensPlatePalLinkNotShared2;

  /// Consent bullet
  ///
  /// In en, this message translates to:
  /// **'your PlatePal chats and ratings'**
  String get screensPlatePalLinkNotShared3;

  /// Primary button of the consent screen
  ///
  /// In en, this message translates to:
  /// **'Continue to PlatePal'**
  String get screensPlatePalLinkContinue;

  /// Link to the privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get screensPlatePalLinkPrivacy;

  /// Shown while PlatePal has to confirm
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation in PlatePal ...'**
  String get screensPlatePalLinkWaiting;

  /// Button to check whether PlatePal confirmed
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get screensPlatePalLinkCheckAgain;

  /// Connected state title
  ///
  /// In en, this message translates to:
  /// **'Connected with PlatePal'**
  String get screensPlatePalLinkConnected;

  /// Connected since a date
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String screensPlatePalLinkSince(String date);

  /// Disconnect button
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get screensPlatePalLinkDisconnect;

  /// Disconnect dialog title
  ///
  /// In en, this message translates to:
  /// **'Disconnect?'**
  String get screensPlatePalLinkDisconnectTitle;

  /// Disconnect dialog text
  ///
  /// In en, this message translates to:
  /// **'Both accounts stay as they are. The connection record is deleted in both apps and the plates in your inbox are removed. Dishes already brought over stay where they are.'**
  String get screensPlatePalLinkDisconnectBody;

  /// Snack bar after disconnecting
  ///
  /// In en, this message translates to:
  /// **'Disconnected.'**
  String get screensPlatePalLinkDisconnected;

  /// Snack bar after connecting
  ///
  /// In en, this message translates to:
  /// **'Connected. Sharing dishes between the apps is now easier.'**
  String get screensPlatePalLinkDone;

  /// Link request expired
  ///
  /// In en, this message translates to:
  /// **'The request has expired. Please start again.'**
  String get screensPlatePalLinkExpired;

  /// PlatePal account already linked
  ///
  /// In en, this message translates to:
  /// **'This PlatePal account is already connected to another Tracker account. Disconnect it there first.'**
  String get screensPlatePalLinkConflict;

  /// Backend has linking switched off
  ///
  /// In en, this message translates to:
  /// **'Connecting with PlatePal is not available right now.'**
  String get screensPlatePalLinkUnavailable;

  /// Connect screen when not signed in to the tracker account
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account in this app first. Then you can connect PlatePal.'**
  String get screensPlatePalLinkSignInFirst;

  /// Network error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check the connection. Try again.'**
  String get screensPlatePalLinkError;

  /// Inbox screen title
  ///
  /// In en, this message translates to:
  /// **'From PlatePal'**
  String get screensPlatePalInboxTitle;

  /// Inbox row subtitle
  ///
  /// In en, this message translates to:
  /// **'Plates you sent from PlatePal'**
  String get screensPlatePalInboxSubtitle;

  /// Empty inbox
  ///
  /// In en, this message translates to:
  /// **'Plates you send from PlatePal appear here for 30 days.'**
  String get screensPlatePalInboxEmpty;

  /// Inbox item role
  ///
  /// In en, this message translates to:
  /// **'You hosted this plate'**
  String get screensPlatePalInboxHosted;

  /// Inbox item role
  ///
  /// In en, this message translates to:
  /// **'You joined this plate'**
  String get screensPlatePalInboxJoined;

  /// Inbox item action
  ///
  /// In en, this message translates to:
  /// **'Add as dish'**
  String get screensPlatePalInboxLog;

  /// Inbox item action
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get screensPlatePalInboxRemove;

  /// Chip on inbox items
  ///
  /// In en, this message translates to:
  /// **'Nutrition missing'**
  String get screensPlatePalInboxNutritionMissing;

  /// Button on an imported dish that estimates nutrition
  ///
  /// In en, this message translates to:
  /// **'Fill in nutrition with AI'**
  String get screensDishCreateAiFill;

  /// Button label while estimating
  ///
  /// In en, this message translates to:
  /// **'Estimating ...'**
  String get screensDishCreateAiFillBusy;

  /// Note after the AI filled in nutrition
  ///
  /// In en, this message translates to:
  /// **'Estimated by AI from name, description and ingredients. Check and edit the values before you save.'**
  String get screensDishCreateAiFillDone;

  /// AI estimate failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t estimate nutrition. Enter the values yourself or try again.'**
  String get screensDishCreateAiFillFailed;

  /// AI is not configured
  ///
  /// In en, this message translates to:
  /// **'Set up AI in the settings to estimate nutrition.'**
  String get screensDishCreateAiFillNotConfigured;

  /// Hint in the import banner
  ///
  /// In en, this message translates to:
  /// **'PlatePal\'s photo is not transferred. You can add your own below.'**
  String get screensDishCreateImportedPhotoHint;

  /// Legal screen health state
  ///
  /// In en, this message translates to:
  /// **'Health access (Health Connect or Apple Health) is switched on.'**
  String get screensLegalHealthConnected;

  /// Withdraw button
  ///
  /// In en, this message translates to:
  /// **'Disconnect health data'**
  String get screensLegalHealthDisconnect;

  /// Snackbar
  ///
  /// In en, this message translates to:
  /// **'Health access switched off. Nothing is read or written anymore.'**
  String get screensLegalHealthDisconnected;

  /// Merge option description
  ///
  /// In en, this message translates to:
  /// **'Keep what you have, fill gaps from the file and add missing ingredients'**
  String get screensSettingsImportDataMergeDescription;

  /// Info line replacing the fixed validate/backup switches
  ///
  /// In en, this message translates to:
  /// **'Every import checks the file first and saves a backup of your current data, so you can undo the last import.'**
  String get screensSettingsImportDataChecksAlwaysDone;

  /// Offline line in the diary
  ///
  /// In en, this message translates to:
  /// **'No connection. Your entries are safe on this device.'**
  String get componentsUiOfflineBanner;

  /// Water card and screen title
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get componentsHabitsWaterTitle;

  /// Water total against the daily goal
  ///
  /// In en, this message translates to:
  /// **'{total} of {goal}'**
  String componentsHabitsWaterProgress(String total, String goal);

  /// Water card when nothing is logged for the day
  ///
  /// In en, this message translates to:
  /// **'First glass of the day?'**
  String get componentsHabitsWaterEmpty;

  /// Water card when the goal is reached
  ///
  /// In en, this message translates to:
  /// **'Water goal reached.'**
  String get componentsHabitsWaterGoalReached;

  /// Quick add of a glass of water
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get componentsHabitsWaterGlass;

  /// Quick add of a bottle of water
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get componentsHabitsWaterBottle;

  /// Button to log a custom water amount
  ///
  /// In en, this message translates to:
  /// **'Other amount'**
  String get componentsHabitsWaterCustom;

  /// Screen reader label of a quick add button
  ///
  /// In en, this message translates to:
  /// **'Add {amount}'**
  String componentsHabitsWaterAddAmount(String amount);

  /// Snack bar after logging water
  ///
  /// In en, this message translates to:
  /// **'{amount} logged.'**
  String componentsHabitsWaterLogged(String amount);

  /// Undo action in snack bars
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get componentsHabitsUndo;

  /// Opens the water screen
  ///
  /// In en, this message translates to:
  /// **'Water details'**
  String get componentsHabitsWaterOpenDetail;

  /// Error when saving water fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save water. Try again.'**
  String get componentsHabitsWaterSaveFailed;

  /// Title of the water amount dialog
  ///
  /// In en, this message translates to:
  /// **'Water amount'**
  String get componentsHabitsWaterAmountTitle;

  /// Amount field label with unit
  ///
  /// In en, this message translates to:
  /// **'Amount ({unit})'**
  String componentsHabitsWaterAmountLabel(String unit);

  /// Invalid water amount
  ///
  /// In en, this message translates to:
  /// **'Enter an amount between 1 and 5000 ml.'**
  String get componentsHabitsWaterAmountInvalid;

  /// Time of a water entry
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get componentsHabitsTime;

  /// Dialog cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get componentsHabitsCancel;

  /// Dialog save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get componentsHabitsSave;

  /// Logging streak length
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in a row} other{{count} days in a row}}'**
  String componentsHabitsStreakDays(int count);

  /// Shown instead of a zero after a streak ended
  ///
  /// In en, this message translates to:
  /// **'Fresh start, any time.'**
  String get componentsHabitsStreakFreshStart;

  /// Days with entries in the current month
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No days logged this month yet} =1{1 day logged this month} other{{count} days logged this month}}'**
  String componentsHabitsStreakMonth(int count);

  /// Streak sheet and settings section title
  ///
  /// In en, this message translates to:
  /// **'Logging streak'**
  String get componentsHabitsStreakSheetTitle;

  /// How the streak works
  ///
  /// In en, this message translates to:
  /// **'{grace, plural, =0{A day counts when it has a meal or water. Today never ends the streak, and neither do rest days. No reminders, no notifications.} =1{A day counts when it has a meal or water. Today never ends the streak, and neither do rest days or one other day off per week. No reminders, no notifications.} other{A day counts when it has a meal or water. Today never ends the streak, and neither do rest days or {grace} other days off per week. No reminders, no notifications.}}'**
  String componentsHabitsStreakExplainer(int grace);

  /// Switch that marks a day as a rest day
  ///
  /// In en, this message translates to:
  /// **'{date} is a rest day'**
  String componentsHabitsRestDayFor(String date);

  /// Rest day switch subtitle
  ///
  /// In en, this message translates to:
  /// **'Rest days never end the streak.'**
  String get componentsHabitsRestDayDescription;

  /// Quiet celebration when the day's calorie and protein targets are reached
  ///
  /// In en, this message translates to:
  /// **'Today\'s targets reached.'**
  String get componentsHabitsTargetsReached;

  /// Habits settings title
  ///
  /// In en, this message translates to:
  /// **'Water and streak'**
  String get screensHabitsTitle;

  /// Menu tile subtitle
  ///
  /// In en, this message translates to:
  /// **'Water goal, logging streak, celebrations'**
  String get screensHabitsMenuSubtitle;

  /// Water goal dialog and tile
  ///
  /// In en, this message translates to:
  /// **'Daily water goal'**
  String get screensHabitsWaterGoalTitle;

  /// Disclaimer below the water goal
  ///
  /// In en, this message translates to:
  /// **'A general guide, not medical advice. Food provides some water too, and needs vary with heat, activity and health. If you have been told to limit fluids, follow that advice.'**
  String get screensHabitsWaterGoalHint;

  /// Water goal suggested from body weight (about 33 ml per kg)
  ///
  /// In en, this message translates to:
  /// **'Suggestion from your profile: {amount}'**
  String screensHabitsWaterGoalSuggestion(String amount);

  /// Applies the suggested water goal
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get screensHabitsWaterGoalUseSuggestion;

  /// Invalid water goal
  ///
  /// In en, this message translates to:
  /// **'Enter a goal between 500 and 6000 ml.'**
  String get screensHabitsWaterGoalInvalid;

  /// Switch for the calendar water card
  ///
  /// In en, this message translates to:
  /// **'Show water on the calendar'**
  String get screensHabitsShowWaterCard;

  /// Streak switch
  ///
  /// In en, this message translates to:
  /// **'Show logging streak'**
  String get screensHabitsStreaksEnabled;

  /// Streak switch subtitle
  ///
  /// In en, this message translates to:
  /// **'Counts days with a meal or water. No reminders, no notifications.'**
  String get screensHabitsStreaksEnabledDescription;

  /// Grace days setting
  ///
  /// In en, this message translates to:
  /// **'Days off per week'**
  String get screensHabitsGraceDays;

  /// Grace days subtitle
  ///
  /// In en, this message translates to:
  /// **'Days without entries that don\'t end the streak, besides rest days.'**
  String get screensHabitsGraceDaysDescription;

  /// Celebrations section title
  ///
  /// In en, this message translates to:
  /// **'Celebrations'**
  String get screensHabitsCelebrationsTitle;

  /// Celebration switch
  ///
  /// In en, this message translates to:
  /// **'Celebrate reached targets'**
  String get screensHabitsCelebrationsEnabled;

  /// Celebration switch subtitle
  ///
  /// In en, this message translates to:
  /// **'A short note from Tilli, at most once a day, when today\'s calorie and protein targets are reached. Never about weight.'**
  String get screensHabitsCelebrationsEnabledDescription;

  /// Local-only note on the habits settings screen
  ///
  /// In en, this message translates to:
  /// **'Water, rest days and these settings are stored only on this device.'**
  String get screensHabitsPrivacyNote;

  /// Daily water goal on the water screen
  ///
  /// In en, this message translates to:
  /// **'Goal: {amount}'**
  String screensWaterGoal(String amount);

  /// Opens the water goal dialog
  ///
  /// In en, this message translates to:
  /// **'Change goal'**
  String get screensWaterEditGoal;

  /// Water entries section
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get screensWaterEntries;

  /// No water entries for the day
  ///
  /// In en, this message translates to:
  /// **'Nothing logged on this day.'**
  String get screensWaterNoEntries;

  /// Water history section
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get screensWaterLast7Days;

  /// Edit a water entry
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get screensWaterEdit;

  /// Delete a water entry
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get screensWaterDelete;

  /// Snack bar after deleting water
  ///
  /// In en, this message translates to:
  /// **'Entry deleted.'**
  String get screensWaterDeleted;

  /// Health setting: write water
  ///
  /// In en, this message translates to:
  /// **'Write water'**
  String get screensSettingsHealthSettingsWriteWater;

  /// Health setting: write water subtitle
  ///
  /// In en, this message translates to:
  /// **'Save water you log as hydration in Health Connect or Apple Health. Asks for that permission.'**
  String get screensSettingsHealthSettingsWriteWaterDescription;

  /// Hydration permission was denied
  ///
  /// In en, this message translates to:
  /// **'Permission not granted. Water stays in the app.'**
  String get screensSettingsHealthSettingsWriteWaterDenied;

  /// Export/import section: water
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get screensHabitsDataWater;

  /// Export/import section description: water
  ///
  /// In en, this message translates to:
  /// **'Water entries with amount and time'**
  String get screensHabitsDataWaterDescription;

  /// Export/import section: rest days
  ///
  /// In en, this message translates to:
  /// **'Rest days'**
  String get screensHabitsDataRestDays;

  /// Export/import section description: rest days
  ///
  /// In en, this message translates to:
  /// **'Days marked as rest days for the streak'**
  String get screensHabitsDataRestDaysDescription;

  /// Privacy section title
  ///
  /// In en, this message translates to:
  /// **'Water and streak'**
  String get screensPrivacyHabitsTitle;

  /// Privacy section body
  ///
  /// In en, this message translates to:
  /// **'Water entries, rest days, your water goal and the streak and celebration settings are stored only on this device. Water entries and rest days are part of JSON exports and backups. If you turn on \"Write water\" in the Health settings, each water entry is also written to Health Connect (hydration) or Apple Health (water) on your device, and editing or deleting it in the app updates or removes that record. The streak has no reminders or notifications.'**
  String get screensPrivacyHabitsBody;

  /// Button to the next onboarding step
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// Button to the previous onboarding step
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// Skip an optional onboarding step
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkip;

  /// Progress label for screen readers
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepLabel(int current, int total);

  /// Welcome headline, Tilli speaks
  ///
  /// In en, this message translates to:
  /// **'Hi, I\'m Tilli.'**
  String get onboardingWelcomeTitle;

  /// What the app is
  ///
  /// In en, this message translates to:
  /// **'PlatePal Tracker is your food diary. Log what you eat, see energy and macros, and plan your week.'**
  String get onboardingWelcomeBody;

  /// Fact: diary is local
  ///
  /// In en, this message translates to:
  /// **'Your diary stays on this device.'**
  String get onboardingWelcomeLocal;

  /// Fact: no account needed
  ///
  /// In en, this message translates to:
  /// **'No account needed for the diary.'**
  String get onboardingWelcomeNoAccount;

  /// Fact: AI only on tap
  ///
  /// In en, this message translates to:
  /// **'AI features only send a request when you tap them.'**
  String get onboardingWelcomeAiOnTap;

  /// Start button on the welcome step
  ///
  /// In en, this message translates to:
  /// **'Let\'s start'**
  String get onboardingStart;

  /// Language and theme step title
  ///
  /// In en, this message translates to:
  /// **'Language and look'**
  String get onboardingPrefsTitle;

  /// Language and theme step text
  ///
  /// In en, this message translates to:
  /// **'You can change both later in the menu.'**
  String get onboardingPrefsBody;

  /// Profile basics step title
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get onboardingAboutTitle;

  /// Profile basics step text
  ///
  /// In en, this message translates to:
  /// **'These basics let the app estimate your daily energy needs. They stay on this device, and you can change them any time.'**
  String get onboardingAboutBody;

  /// Age field label
  ///
  /// In en, this message translates to:
  /// **'Age (years)'**
  String get onboardingAge;

  /// Sex choice label
  ///
  /// In en, this message translates to:
  /// **'Sex for the energy formula'**
  String get onboardingSex;

  /// Why sex is asked
  ///
  /// In en, this message translates to:
  /// **'The formula uses different constants. \"Not specified\" uses the midpoint.'**
  String get onboardingSexHelp;

  /// Sex option
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get onboardingSexFemale;

  /// Sex option
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get onboardingSexMale;

  /// Sex option
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get onboardingSexUnspecified;

  /// Activity choice label
  ///
  /// In en, this message translates to:
  /// **'How active is a typical week?'**
  String get onboardingActivity;

  /// Activity option
  ///
  /// In en, this message translates to:
  /// **'Mostly sitting'**
  String get onboardingActivitySedentary;

  /// Activity option detail
  ///
  /// In en, this message translates to:
  /// **'Little or no exercise'**
  String get onboardingActivitySedentaryHint;

  /// Activity option
  ///
  /// In en, this message translates to:
  /// **'Lightly active'**
  String get onboardingActivityLight;

  /// Activity option detail
  ///
  /// In en, this message translates to:
  /// **'Exercise 1–3 days a week'**
  String get onboardingActivityLightHint;

  /// Activity option
  ///
  /// In en, this message translates to:
  /// **'Moderately active'**
  String get onboardingActivityModerate;

  /// Activity option detail
  ///
  /// In en, this message translates to:
  /// **'Exercise 3–5 days a week'**
  String get onboardingActivityModerateHint;

  /// Activity option
  ///
  /// In en, this message translates to:
  /// **'Very active'**
  String get onboardingActivityVery;

  /// Activity option detail
  ///
  /// In en, this message translates to:
  /// **'Exercise 6–7 days a week'**
  String get onboardingActivityVeryHint;

  /// Activity option
  ///
  /// In en, this message translates to:
  /// **'Extra active'**
  String get onboardingActivityExtra;

  /// Activity option detail
  ///
  /// In en, this message translates to:
  /// **'Physical job or training twice a day'**
  String get onboardingActivityExtraHint;

  /// Goal choice label
  ///
  /// In en, this message translates to:
  /// **'What\'s your goal?'**
  String get onboardingGoal;

  /// Goal option
  ///
  /// In en, this message translates to:
  /// **'Lower body weight'**
  String get onboardingGoalLose;

  /// Goal option effect
  ///
  /// In en, this message translates to:
  /// **'Target about 500 kcal under your estimated needs'**
  String get onboardingGoalLoseHint;

  /// Goal option
  ///
  /// In en, this message translates to:
  /// **'Keep my weight'**
  String get onboardingGoalMaintain;

  /// Goal option effect
  ///
  /// In en, this message translates to:
  /// **'Target matches your estimated needs'**
  String get onboardingGoalMaintainHint;

  /// Goal option
  ///
  /// In en, this message translates to:
  /// **'Higher body weight'**
  String get onboardingGoalGain;

  /// Goal option effect
  ///
  /// In en, this message translates to:
  /// **'Target about 300 kcal above your estimated needs'**
  String get onboardingGoalGainHint;

  /// Goal option
  ///
  /// In en, this message translates to:
  /// **'Build muscle'**
  String get onboardingGoalMuscle;

  /// Goal option effect
  ///
  /// In en, this message translates to:
  /// **'Target about 200 kcal above your estimated needs'**
  String get onboardingGoalMuscleHint;

  /// Height and weight step title (no mascot)
  ///
  /// In en, this message translates to:
  /// **'Height and weight'**
  String get onboardingBodyTitle;

  /// Height and weight step text
  ///
  /// In en, this message translates to:
  /// **'Used only for the energy estimate and stored on this device.'**
  String get onboardingBodyBody;

  /// Unit system option
  ///
  /// In en, this message translates to:
  /// **'Metric (cm, kg)'**
  String get onboardingUnitsMetric;

  /// Unit system option
  ///
  /// In en, this message translates to:
  /// **'Imperial (in, lb)'**
  String get onboardingUnitsImperial;

  /// Height field, metric
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get onboardingHeightCm;

  /// Height field, imperial
  ///
  /// In en, this message translates to:
  /// **'Height (in)'**
  String get onboardingHeightIn;

  /// Weight field, metric
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get onboardingWeightKg;

  /// Weight field, imperial
  ///
  /// In en, this message translates to:
  /// **'Weight (lb)'**
  String get onboardingWeightLb;

  /// Health step title
  ///
  /// In en, this message translates to:
  /// **'{service} (optional)'**
  String onboardingHealthTitle(String service);

  /// Health step intro
  ///
  /// In en, this message translates to:
  /// **'If you connect {service}, PlatePal Tracker:'**
  String onboardingHealthBody(String service);

  /// What is read from health
  ///
  /// In en, this message translates to:
  /// **'reads the energy you burn (total and active calories) to show it next to what you ate'**
  String get onboardingHealthReads;

  /// What is written to health
  ///
  /// In en, this message translates to:
  /// **'writes the nutrition of meals you log (energy and nutrients)'**
  String get onboardingHealthWrites;

  /// Health scope and how to disconnect
  ///
  /// In en, this message translates to:
  /// **'Nothing else is read. You can disconnect any time in the menu under Health & Fitness.'**
  String get onboardingHealthNothingElse;

  /// Connect health button
  ///
  /// In en, this message translates to:
  /// **'Connect {service}'**
  String onboardingHealthConnect(String service);

  /// Health connected
  ///
  /// In en, this message translates to:
  /// **'{service} is connected.'**
  String onboardingHealthConnected(String service);

  /// Health connection failed or denied
  ///
  /// In en, this message translates to:
  /// **'Not connected. You can try again later in the menu.'**
  String get onboardingHealthFailed;

  /// AI intro step title
  ///
  /// In en, this message translates to:
  /// **'AI help, if you want it'**
  String get onboardingAiTitle;

  /// AI intro step text
  ///
  /// In en, this message translates to:
  /// **'The diary works without AI. For help such as estimating a meal from a photo or planning a week, there are two ways:'**
  String get onboardingAiBody;

  /// AI option: own key
  ///
  /// In en, this message translates to:
  /// **'Your own API key'**
  String get onboardingAiOwnKey;

  /// AI option: own key detail
  ///
  /// In en, this message translates to:
  /// **'Requests go from this device straight to the provider you choose.'**
  String get onboardingAiOwnKeyHint;

  /// AI option: PlatePal account
  ///
  /// In en, this message translates to:
  /// **'Optional free PlatePal account'**
  String get onboardingAiAccount;

  /// AI option: account detail
  ///
  /// In en, this message translates to:
  /// **'Sign in and use AI with included monthly usage, without an API key.'**
  String get onboardingAiAccountHint;

  /// AI consent is asked later
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent until you tap an AI feature. The first time, the app asks for your consent.'**
  String get onboardingAiConsent;

  /// Where AI is set up
  ///
  /// In en, this message translates to:
  /// **'Set it up whenever you like in the menu under AI & Features.'**
  String get onboardingAiLater;

  /// PlatePal teaser title
  ///
  /// In en, this message translates to:
  /// **'Cooking with others?'**
  String get onboardingPlatePalTitle;

  /// PlatePal teaser text
  ///
  /// In en, this message translates to:
  /// **'PlatePal is our app for sharing meals with others. You can bring dishes over from PlatePal and connect both apps later in the menu. This is optional.'**
  String get onboardingPlatePalBody;

  /// Finish title with targets
  ///
  /// In en, this message translates to:
  /// **'Your targets are set.'**
  String get onboardingFinishTitle;

  /// Finish text with targets
  ///
  /// In en, this message translates to:
  /// **'Estimated from your basics. You can change them any time.'**
  String get onboardingFinishBody;

  /// Finish title without profile
  ///
  /// In en, this message translates to:
  /// **'You\'re all set.'**
  String get onboardingFinishSkippedTitle;

  /// Finish text without profile
  ///
  /// In en, this message translates to:
  /// **'Without profile basics the app uses standard targets. Add your basics in the menu under Profile whenever you like.'**
  String get onboardingFinishSkippedBody;

  /// Label above daily targets
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get onboardingFinishPerDay;

  /// Daily energy target
  ///
  /// In en, this message translates to:
  /// **'{value} kcal'**
  String onboardingFinishKcal(String value);

  /// Macro target in grams
  ///
  /// In en, this message translates to:
  /// **'{value} g'**
  String onboardingFinishGrams(String value);

  /// Finish: log first meal
  ///
  /// In en, this message translates to:
  /// **'Log your first meal'**
  String get onboardingFinishLogFirst;

  /// Finish: open the app
  ///
  /// In en, this message translates to:
  /// **'Go to the app'**
  String get onboardingFinishGoToApp;

  /// Finish in replay mode
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get onboardingFinishDone;

  /// Profile could not be saved
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Please try again.'**
  String get onboardingSaveFailed;

  /// Menu entry to replay onboarding
  ///
  /// In en, this message translates to:
  /// **'Show the intro again'**
  String get screensMenuReplayOnboarding;

  /// Menu entry subtitle
  ///
  /// In en, this message translates to:
  /// **'Language, profile basics and what the app does'**
  String get screensMenuReplayOnboardingSubtitle;

  /// Meal plan screen title
  ///
  /// In en, this message translates to:
  /// **'Meal plan'**
  String get screensMealPlanTitle;

  /// Button that opens the meal plan
  ///
  /// In en, this message translates to:
  /// **'Weekly meal plan'**
  String get screensMealPlanOpen;

  /// Week shown, e.g. 14 – 20 Dec
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String screensMealPlanWeekRange(String start, String end);

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get screensMealPlanPreviousWeek;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get screensMealPlanNextWeek;

  /// Jump to the current week
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get screensMealPlanThisWeek;

  /// Action
  ///
  /// In en, this message translates to:
  /// **'Copy last week'**
  String get screensMealPlanCopyLastWeek;

  /// After copying last week
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Last week has nothing planned.} =1{Copied 1 item from last week.} other{Copied {count} items from last week.}}'**
  String screensMealPlanCopied(int count);

  /// Action
  ///
  /// In en, this message translates to:
  /// **'Clear week'**
  String get screensMealPlanClearWeek;

  /// Confirm dialog title
  ///
  /// In en, this message translates to:
  /// **'Clear this week?'**
  String get screensMealPlanClearWeekTitle;

  /// Confirm dialog text
  ///
  /// In en, this message translates to:
  /// **'This removes everything planned for {range}. Your diary entries stay as they are.'**
  String screensMealPlanClearWeekBody(String range);

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get screensMealPlanClearWeekConfirm;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get screensMealPlanCancel;

  /// Empty week title
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet.'**
  String get screensMealPlanEmptyTitle;

  /// Empty week text
  ///
  /// In en, this message translates to:
  /// **'Add dishes or notes to any day, or ask the chat for a weekly plan.'**
  String get screensMealPlanEmptyBody;

  /// Empty week: open chat
  ///
  /// In en, this message translates to:
  /// **'Ask the chat'**
  String get screensMealPlanAskChat;

  /// Add button tooltip for a day
  ///
  /// In en, this message translates to:
  /// **'Add to {day}'**
  String screensMealPlanAddTo(String day);

  /// Day without items
  ///
  /// In en, this message translates to:
  /// **'Nothing planned.'**
  String get screensMealPlanNothingThisDay;

  /// Planned nutrition of a day
  ///
  /// In en, this message translates to:
  /// **'Planned: {kcal} kcal · P {protein} g · C {carbs} g · F {fat} g'**
  String screensMealPlanPlanned(
    String kcal,
    String protein,
    String carbs,
    String fat,
  );

  /// Screen reader text for planned nutrition
  ///
  /// In en, this message translates to:
  /// **'Planned {kcal} kilocalories, {protein} grams protein, {carbs} grams carbs, {fat} grams fat'**
  String screensMealPlanPlannedSemantics(
    String kcal,
    String protein,
    String carbs,
    String fat,
  );

  /// Planned below the target, a fact
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal under your target of {target} kcal'**
  String screensMealPlanUnderTarget(String kcal, String target);

  /// Planned above the target, a fact
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal over your target of {target} kcal'**
  String screensMealPlanOverTarget(String kcal, String target);

  /// Planned matches the target
  ///
  /// In en, this message translates to:
  /// **'Matches your target of {target} kcal'**
  String screensMealPlanOnTarget(String target);

  /// Items left out of the totals
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item has no nutrition values.} other{{count} items have no nutrition values.}}'**
  String screensMealPlanWithoutValues(int count);

  /// Servings of an item
  ///
  /// In en, this message translates to:
  /// **'{servings} servings'**
  String screensMealPlanServings(String servings);

  /// Energy of an item
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String screensMealPlanItemKcal(String kcal);

  /// Item without nutrition
  ///
  /// In en, this message translates to:
  /// **'No values'**
  String get screensMealPlanNoValues;

  /// Planned dish was deleted
  ///
  /// In en, this message translates to:
  /// **'Dish deleted, saved values are used'**
  String get screensMealPlanDishDeleted;

  /// Label of an AI-generated item
  ///
  /// In en, this message translates to:
  /// **'AI suggestion'**
  String get screensMealPlanAiBadge;

  /// Label of an item that was logged
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get screensMealPlanLoggedBadge;

  /// Tooltip of an item's menu
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String screensMealPlanItemActions(String name);

  /// Item action
  ///
  /// In en, this message translates to:
  /// **'Log this'**
  String get screensMealPlanLogThis;

  /// Item action for a logged item
  ///
  /// In en, this message translates to:
  /// **'Log again'**
  String get screensMealPlanLogAgain;

  /// After logging an item
  ///
  /// In en, this message translates to:
  /// **'Logged for {day}.'**
  String screensMealPlanLoggedFor(String day);

  /// Item action
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get screensMealPlanMove;

  /// Item action
  ///
  /// In en, this message translates to:
  /// **'Change servings'**
  String get screensMealPlanChangeServings;

  /// Item action
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get screensMealPlanRemove;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get screensMealPlanSave;

  /// Add sheet title
  ///
  /// In en, this message translates to:
  /// **'Add to plan'**
  String get screensMealPlanAddTitle;

  /// Move sheet title
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get screensMealPlanMoveTitle;

  /// Day picker label
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get screensMealPlanDay;

  /// Meal picker label
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get screensMealPlanMeal;

  /// Add sheet tab
  ///
  /// In en, this message translates to:
  /// **'My dishes'**
  String get screensMealPlanFromDishes;

  /// Add sheet tab
  ///
  /// In en, this message translates to:
  /// **'Free text'**
  String get screensMealPlanFreeText;

  /// Dish search hint
  ///
  /// In en, this message translates to:
  /// **'Search your dishes'**
  String get screensMealPlanSearchDishes;

  /// No dishes to pick
  ///
  /// In en, this message translates to:
  /// **'No dishes found. Add a free text entry instead.'**
  String get screensMealPlanNoDishes;

  /// Free text name field
  ///
  /// In en, this message translates to:
  /// **'What do you plan to eat?'**
  String get screensMealPlanFreeTextName;

  /// Nutrition fields heading
  ///
  /// In en, this message translates to:
  /// **'Per serving (optional)'**
  String get screensMealPlanPerServingOptional;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Energy (kcal)'**
  String get screensMealPlanKcalField;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get screensMealPlanProteinField;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get screensMealPlanCarbsField;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get screensMealPlanFatField;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get screensMealPlanServingsField;

  /// Add button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get screensMealPlanAdd;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get screensMealPlanNameRequired;

  /// Validation
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} to {max}.'**
  String screensMealPlanNumberRange(String min, String max);

  /// Dialog when logging an item without values
  ///
  /// In en, this message translates to:
  /// **'Add values to log it'**
  String get screensMealPlanNeedsValuesTitle;

  /// Dialog text
  ///
  /// In en, this message translates to:
  /// **'{name} has no nutrition values yet. Enter them per serving.'**
  String screensMealPlanNeedsValuesBody(String name);

  /// Generic error
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Please try again.'**
  String get screensMealPlanError;

  /// Too many items in one meal
  ///
  /// In en, this message translates to:
  /// **'This meal already has {max} items.'**
  String screensMealPlanSlotFull(int max);

  /// Privacy note on the plan screen
  ///
  /// In en, this message translates to:
  /// **'Your plan is stored only on this device.'**
  String get screensMealPlanLocalNote;

  /// Export section
  ///
  /// In en, this message translates to:
  /// **'Meal plans'**
  String get screensMealPlanExportTitle;

  /// Export section detail
  ///
  /// In en, this message translates to:
  /// **'Your weekly plans'**
  String get screensMealPlanExportDescription;

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Weekly plan proposal'**
  String get componentsChatMealPlanProposalTitle;

  /// AI disclosure on the card
  ///
  /// In en, this message translates to:
  /// **'Generated by AI. Nutrition values are estimates and can be wrong. Nothing is saved until you add it.'**
  String get componentsChatMealPlanProposalAiNote;

  /// Week picker label
  ///
  /// In en, this message translates to:
  /// **'Add to'**
  String get componentsChatMealPlanProposalWeek;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 item to the plan} other{Add {count} items to the plan}}'**
  String componentsChatMealPlanProposalSave(int count);

  /// Dismiss button
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get componentsChatMealPlanProposalDismiss;

  /// Status after saving
  ///
  /// In en, this message translates to:
  /// **'Added to your meal plan'**
  String get componentsChatMealPlanProposalSaved;

  /// Status after dismissing
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get componentsChatMealPlanProposalDismissed;

  /// Open the plan
  ///
  /// In en, this message translates to:
  /// **'Open plan'**
  String get componentsChatMealPlanProposalOpenPlan;

  /// Remove one proposed item
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String componentsChatMealPlanProposalRemove(String name);

  /// Proposal could not be read
  ///
  /// In en, this message translates to:
  /// **'This plan proposal could not be read.'**
  String get componentsChatMealPlanProposalInvalid;

  /// Total of a proposed day
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String componentsChatMealPlanProposalDayTotal(String kcal);

  /// Checkbox next to the servings field: scale ingredient amounts when servings change
  ///
  /// In en, this message translates to:
  /// **'Scale amounts with servings'**
  String get dishFormScaleAmounts;

  /// Warning when an imported dish has ingredients without nutrition values
  ///
  /// In en, this message translates to:
  /// **'Some ingredients have no values. The total may be too low.'**
  String get dishFormSomeValuesMissing;

  /// Note under the totals of an imported dish that still shows the author's figures
  ///
  /// In en, this message translates to:
  /// **'These values are as the author stated them and have not been checked.'**
  String get dishFormValuesNotChecked;

  /// Note under the totals of an imported dish after the servings scaled the author's figures
  ///
  /// In en, this message translates to:
  /// **'Scaled from the author\'s values and not checked.'**
  String get dishFormValuesScaledNotChecked;

  /// Menu row that opens the community
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityMenuTitle;

  /// Subtitle of the community menu row
  ///
  /// In en, this message translates to:
  /// **'Browse meals other people shared'**
  String get communityMenuSubtitle;

  /// Bottom tab label of the community
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityTabLabel;

  /// Title of the community screen
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityTitle;

  /// Community intro, first line
  ///
  /// In en, this message translates to:
  /// **'Browse shared meals without an account.'**
  String get communityIntroLine1;

  /// Community intro, second line
  ///
  /// In en, this message translates to:
  /// **'Join later to add friends and share your own.'**
  String get communityIntroLine2;

  /// Community intro, third line
  ///
  /// In en, this message translates to:
  /// **'Everything here is optional.'**
  String get communityIntroLine3;

  /// Intro button that turns the community on
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get communityIntroBrowse;

  /// Intro button that leaves the community off
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get communityIntroNotNow;

  /// Link to the community rules
  ///
  /// In en, this message translates to:
  /// **'Community rules'**
  String get communityIntroRules;

  /// Link to the privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get communityIntroPrivacy;

  /// Name of the public feed
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get communityDiscover;

  /// Empty community feed title
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get communityEmptyTitle;

  /// Empty community feed text
  ///
  /// In en, this message translates to:
  /// **'No one has shared a meal yet. Check back soon.'**
  String get communityEmptyText;

  /// Shown above cached posts when the device is offline
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing the last saved posts.'**
  String get communityOfflineBanner;

  /// Feed could not be loaded
  ///
  /// In en, this message translates to:
  /// **'Posts could not be loaded.'**
  String get communityLoadFailed;

  /// Retry button of the feed
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get communityRetry;

  /// Button that loads the next page of the feed
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get communityLoadMore;

  /// Origin badge of a post made in PlatePal Tracker
  ///
  /// In en, this message translates to:
  /// **'from Tracker'**
  String get communityFromTracker;

  /// Origin badge of a post made in PlatePal
  ///
  /// In en, this message translates to:
  /// **'from PlatePal'**
  String get communityFromPlatePal;

  /// Shown on a card when the author shared no nutrition values
  ///
  /// In en, this message translates to:
  /// **'No amounts yet'**
  String get communityNoAmounts;

  /// Nutrition line of a card, per serving
  ///
  /// In en, this message translates to:
  /// **'{calories} kcal · P {protein} · C {carbs} · F {fat} per serving'**
  String communityCardNutrition(
    String calories,
    String protein,
    String carbs,
    String fat,
  );

  /// Button on a card that adds the post to the own dishes
  ///
  /// In en, this message translates to:
  /// **'Add to my dishes'**
  String get communityAddToDishes;

  /// Tooltip of the card menu button
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get communityPostMenuTooltip;

  /// Card menu entry that opens the post in PlatePal
  ///
  /// In en, this message translates to:
  /// **'Eat together in PlatePal'**
  String get communityMenuEatTogether;

  /// Card menu entry that shares the link of the post
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get communityMenuShareLink;

  /// Card menu entry that reports the post
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get communityMenuReport;

  /// Card menu entry that blocks the author
  ///
  /// In en, this message translates to:
  /// **'Block @{name}'**
  String communityMenuBlock(String name);

  /// Snack bar after blocking an author
  ///
  /// In en, this message translates to:
  /// **'Blocked @{name}. Their posts are hidden.'**
  String communityBlocked(String name);

  /// Snack bar action that undoes a block
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get communityUnblock;

  /// Age of a post under a minute
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get communityAgoNow;

  /// Age of a post in minutes
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String communityAgoMinutes(int count);

  /// Age of a post in hours
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String communityAgoHours(int count);

  /// Age of a post in days
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String communityAgoDays(int count);

  /// Tester card title
  ///
  /// In en, this message translates to:
  /// **'Help us launch: become a tester'**
  String get communityTesterTitle;

  /// Tester card text, for someone who already uses the Tracker
  ///
  /// In en, this message translates to:
  /// **'PlatePal is not public on Google Play yet. It needs 12 testers for 14 days. It is free and takes a few short steps on Android.'**
  String get communityTesterText;

  /// Tester card button that opens the PlatePal steps page
  ///
  /// In en, this message translates to:
  /// **'Test PlatePal'**
  String get communityTesterTestPlatePal;

  /// Tester card button that shares the Tracker steps page
  ///
  /// In en, this message translates to:
  /// **'Invite someone to test the Tracker'**
  String get communityTesterInvite;

  /// Text shared with the Tracker steps page link
  ///
  /// In en, this message translates to:
  /// **'Help PlatePal Tracker launch: become a tester. {url}'**
  String communityTesterInviteText(String url);

  /// Tooltip of the close button of the tester card
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get communityTesterDismiss;

  /// Shown when a post was removed
  ///
  /// In en, this message translates to:
  /// **'This post is no longer public.'**
  String get communityPostGone;

  /// Shown when a post does not exist
  ///
  /// In en, this message translates to:
  /// **'This post was not found.'**
  String get communityPostNotFound;

  /// Heading of the ingredient list of a post
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get communityIngredients;

  /// Per-serving nutrition line of the post page
  ///
  /// In en, this message translates to:
  /// **'Per serving: {calories} kcal · P {protein} g · C {carbs} g · F {fat} g'**
  String communityPerServing(
    String calories,
    String protein,
    String carbs,
    String fat,
  );

  /// Whole-recipe nutrition line of the post page
  ///
  /// In en, this message translates to:
  /// **'Whole recipe ({servings} servings): {calories} kcal · P {protein} g · C {carbs} g · F {fat} g'**
  String communityWholeRecipe(
    String servings,
    String calories,
    String protein,
    String carbs,
    String fat,
  );

  /// Shown on the post page when the post has no nutrition values
  ///
  /// In en, this message translates to:
  /// **'The author shared no nutrition values'**
  String get communityNoNutritionShared;

  /// Note under the nutrition values of a post
  ///
  /// In en, this message translates to:
  /// **'Values come from the author and are not checked.'**
  String get communityValuesNotChecked;

  /// Post page button that adds the dish and opens the log sheet
  ///
  /// In en, this message translates to:
  /// **'Log now'**
  String get communityLogNow;

  /// Line added to the description of an imported dish
  ///
  /// In en, this message translates to:
  /// **'From @{name} on plate-pal.de/recipes'**
  String communityImportAttribution(String name);

  /// Title of the question when a post is imported a second time
  ///
  /// In en, this message translates to:
  /// **'You already added this'**
  String get communityImportAgainTitle;

  /// Question when a post is imported a second time
  ///
  /// In en, this message translates to:
  /// **'Update your copy or add it as a new dish?'**
  String get communityImportAgainText;

  /// Answer that updates the earlier copy
  ///
  /// In en, this message translates to:
  /// **'Update my copy'**
  String get communityImportUpdateCopy;

  /// Answer that adds a second copy
  ///
  /// In en, this message translates to:
  /// **'Add as new'**
  String get communityImportAddAsNew;

  /// Snack bar when neither the app nor the web page opened
  ///
  /// In en, this message translates to:
  /// **'PlatePal could not be opened.'**
  String get communityEatTogetherFailed;

  /// Title of the question when a post link is opened with the community off
  ///
  /// In en, this message translates to:
  /// **'Load this post?'**
  String get communityLinkPromptTitle;

  /// Text of the question when a post link is opened with the community off
  ///
  /// In en, this message translates to:
  /// **'You opened a link to a post. Loading it contacts the PlatePal server. The community stays off.'**
  String get communityLinkPromptText;

  /// Button that loads the linked post
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get communityLinkLoad;

  /// Button that closes the linked post without loading it
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get communityLinkCancel;

  /// Title of the report sheet
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get communityReportTitle;

  /// Label above the report reasons
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this?'**
  String get communityReportReasonLabel;

  /// Label of the report explanation field
  ///
  /// In en, this message translates to:
  /// **'Explanation (optional)'**
  String get communityReportExplanation;

  /// Label of the legal reason field, shown for illegal content
  ///
  /// In en, this message translates to:
  /// **'Which law does it break? (optional)'**
  String get communityReportLegalReason;

  /// Checkbox that must be ticked before a report is sent
  ///
  /// In en, this message translates to:
  /// **'I confirm that my report is accurate and made in good faith.'**
  String get communityReportGoodFaith;

  /// Label of the reporter name field, shown when signed out
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get communityReportName;

  /// Label of the reporter e-mail field, shown when signed out
  ///
  /// In en, this message translates to:
  /// **'Your e-mail'**
  String get communityReportEmail;

  /// Button that sends the report
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get communityReportSubmit;

  /// Snack bar after a report was sent
  ///
  /// In en, this message translates to:
  /// **'Thank you. We will review your report.'**
  String get communityReportSent;

  /// Snack bar when a report failed
  ///
  /// In en, this message translates to:
  /// **'The report could not be sent.'**
  String get communityReportFailed;

  /// Snack bar when the report limit is reached
  ///
  /// In en, this message translates to:
  /// **'Too many reports today. Try again tomorrow.'**
  String get communityReportRateLimit;

  /// Error under the reporter e-mail field
  ///
  /// In en, this message translates to:
  /// **'Enter a valid e-mail address.'**
  String get communityReportInvalidEmail;

  /// Report reason prank_or_nonsense
  ///
  /// In en, this message translates to:
  /// **'Prank or nonsense'**
  String get communityReasonPrankOrNonsense;

  /// Report reason not_food
  ///
  /// In en, this message translates to:
  /// **'Not food'**
  String get communityReasonNotFood;

  /// Report reason spam_or_ads
  ///
  /// In en, this message translates to:
  /// **'Spam or ads'**
  String get communityReasonSpamOrAds;

  /// Report reason people_in_photo
  ///
  /// In en, this message translates to:
  /// **'People in the photo'**
  String get communityReasonPeopleInPhoto;

  /// Report reason not_own_photo
  ///
  /// In en, this message translates to:
  /// **'Not the author\'s own photo'**
  String get communityReasonNotOwnPhoto;

  /// Report reason misleading_nutrition
  ///
  /// In en, this message translates to:
  /// **'Misleading nutrition values'**
  String get communityReasonMisleadingNutrition;

  /// Report reason dangerous_advice
  ///
  /// In en, this message translates to:
  /// **'Dangerous advice'**
  String get communityReasonDangerousAdvice;

  /// Report reason hate_or_harassment
  ///
  /// In en, this message translates to:
  /// **'Hate or harassment'**
  String get communityReasonHateOrHarassment;

  /// Report reason sexual_content
  ///
  /// In en, this message translates to:
  /// **'Sexual content'**
  String get communityReasonSexualContent;

  /// Report reason illegal_content
  ///
  /// In en, this message translates to:
  /// **'Illegal content'**
  String get communityReasonIllegalContent;

  /// Report reason personal_data
  ///
  /// In en, this message translates to:
  /// **'Personal data'**
  String get communityReasonPersonalData;

  /// Report reason duplicate
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get communityReasonDuplicate;

  /// Report reason other
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get communityReasonOther;

  /// Status of a post that waits for approval
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get communityStatusInReview;

  /// Status of a public post
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get communityStatusPublished;

  /// Status of a post that was declined
  ///
  /// In en, this message translates to:
  /// **'Not published'**
  String get communityStatusRejected;

  /// Status of a post that was taken down
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get communityStatusRemoved;

  /// Dish menu entry that shares the dish to the public showcase
  ///
  /// In en, this message translates to:
  /// **'Share to showcase'**
  String get shareMenuEntry;

  /// Title of the share sheet
  ///
  /// In en, this message translates to:
  /// **'Share to the showcase'**
  String get shareTitle;

  /// The only audience choice
  ///
  /// In en, this message translates to:
  /// **'Everyone · reviewed before it appears on plate-pal.de/recipes'**
  String get shareAudienceEveryone;

  /// Explains the review before publishing
  ///
  /// In en, this message translates to:
  /// **'An admin checks every post before it appears. Until then it shows as \"In review\" in My posts and only you can see it.'**
  String get shareReviewNote;

  /// Tells the user that posts show on the public profile
  ///
  /// In en, this message translates to:
  /// **'Public posts also appear on your public profile page.'**
  String get shareProfileLine;

  /// Label above the preview card
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get sharePreview;

  /// Shown instead of the preview when the dish cannot be posted
  ///
  /// In en, this message translates to:
  /// **'No preview: this dish cannot be posted yet.'**
  String get sharePreviewUnavailable;

  /// Button that picks the photo of the post
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get shareAddPhoto;

  /// Button that picks another photo
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get shareChangePhoto;

  /// Photo source
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get sharePhotoCamera;

  /// Photo source
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get sharePhotoGallery;

  /// Hint under the photo button
  ///
  /// In en, this message translates to:
  /// **'A photo of your meal is required.'**
  String get sharePhotoRequired;

  /// Error when the picked photo cannot be read
  ///
  /// In en, this message translates to:
  /// **'This photo could not be read. Pick a different one.'**
  String get sharePhotoUnreadable;

  /// Caption field
  ///
  /// In en, this message translates to:
  /// **'Caption (optional)'**
  String get shareCaptionLabel;

  /// Switch label
  ///
  /// In en, this message translates to:
  /// **'Share nutrition values'**
  String get shareIncludeNutrition;

  /// Switch hint
  ///
  /// In en, this message translates to:
  /// **'Calories and macros are shown on the post. Turn off to hide them.'**
  String get shareIncludeNutritionHint;

  /// Checkbox: photo rights and people in the photo
  ///
  /// In en, this message translates to:
  /// **'This is my own photo. Nobody can be recognised in it, or they agreed that it is shown publicly.'**
  String get shareRights;

  /// Button that sends the post
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareSubmit;

  /// Button label while sending
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get shareSending;

  /// Title after the post was sent
  ///
  /// In en, this message translates to:
  /// **'Sent for review'**
  String get shareSentTitle;

  /// Explains what happens after sending
  ///
  /// In en, this message translates to:
  /// **'An admin checks every post before it appears on plate-pal.de/recipes. Nothing is public yet. You can follow the status in My posts.'**
  String get shareSentText;

  /// Button to My posts
  ///
  /// In en, this message translates to:
  /// **'Open My posts'**
  String get shareOpenMyPosts;

  /// Button that closes the sheet
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get shareDone;

  /// Shown when only mobile data is available
  ///
  /// In en, this message translates to:
  /// **'You are on mobile data. The photo and recipe are uploaded only if you allow it.'**
  String get shareMobileData;

  /// Button that allows one upload on mobile data
  ///
  /// In en, this message translates to:
  /// **'Use mobile data once'**
  String get shareUseMobileOnce;

  /// Shown when there is no connection
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again when you are online.'**
  String get shareOffline;

  /// Title of the paused dialog
  ///
  /// In en, this message translates to:
  /// **'Sharing is paused'**
  String get sharePausedTitle;

  /// Dialog when the account cannot submit
  ///
  /// In en, this message translates to:
  /// **'Sharing to the showcase is not open for your account right now.'**
  String get sharePausedText;

  /// Close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get shareClose;

  /// Dish cannot be posted: no name
  ///
  /// In en, this message translates to:
  /// **'Give the dish a name first.'**
  String get payloadErrEmptyTitle;

  /// Dish cannot be posted: name too long
  ///
  /// In en, this message translates to:
  /// **'The dish name is too long (80 characters at most).'**
  String get payloadErrTitleTooLong;

  /// Caption too long
  ///
  /// In en, this message translates to:
  /// **'The caption is too long (600 characters at most).'**
  String get payloadErrCaptionTooLong;

  /// No ingredients
  ///
  /// In en, this message translates to:
  /// **'Add at least one ingredient to the dish first.'**
  String get payloadErrNoIngredients;

  /// Too many ingredients
  ///
  /// In en, this message translates to:
  /// **'The dish has too many ingredients (50 at most).'**
  String get payloadErrTooManyIngredients;

  /// Link, e-mail or phone number in text
  ///
  /// In en, this message translates to:
  /// **'Names and captions cannot contain a link, e-mail address or phone number.'**
  String get payloadErrContainsLink;

  /// Payload too large
  ///
  /// In en, this message translates to:
  /// **'This dish is too large to share.'**
  String get payloadErrTooLarge;

  /// Invisible characters in text
  ///
  /// In en, this message translates to:
  /// **'The name or caption has characters that cannot be shown. Remove them and try again.'**
  String get payloadErrInvalidText;

  /// Ingredient problem
  ///
  /// In en, this message translates to:
  /// **'An ingredient has an empty or too long name or unit, or characters that cannot be shown.'**
  String get payloadErrInvalidIngredient;

  /// A number is too large
  ///
  /// In en, this message translates to:
  /// **'An amount or nutrition value is too large to share. Check the numbers of the dish.'**
  String get payloadErrValueTooLarge;

  /// Generic failure
  ///
  /// In en, this message translates to:
  /// **'Sharing did not work. Try again later.'**
  String get showcaseErrGeneric;

  /// No connection or timeout
  ///
  /// In en, this message translates to:
  /// **'The server could not be reached. Check your connection and try again.'**
  String get showcaseErrNetwork;

  /// Photo too large
  ///
  /// In en, this message translates to:
  /// **'The photo is too large. Pick a smaller one.'**
  String get showcaseErrImageTooLarge;

  /// Photo refused
  ///
  /// In en, this message translates to:
  /// **'This photo cannot be used. Pick a JPEG or PNG photo of your meal.'**
  String get showcaseErrBadImage;

  /// Too many requests
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again in a little while.'**
  String get showcaseErrRateLimit;

  /// Post limit reached
  ///
  /// In en, this message translates to:
  /// **'You have reached the limit of posts for now. Try again later.'**
  String get showcaseErrPostLimit;

  /// Submissions paused
  ///
  /// In en, this message translates to:
  /// **'Sharing to the showcase is not open for your account right now.'**
  String get showcaseErrPaused;

  /// No community profile yet
  ///
  /// In en, this message translates to:
  /// **'Create your community profile first.'**
  String get showcaseErrProfileRequired;

  /// Duplicate post of the same dish
  ///
  /// In en, this message translates to:
  /// **'This dish is already waiting for review or is public. Withdraw that post in My posts first.'**
  String get showcaseErrPostExists;

  /// Handle taken
  ///
  /// In en, this message translates to:
  /// **'That handle is taken. Pick another one.'**
  String get showcaseErrHandleTaken;

  /// Profile refused
  ///
  /// In en, this message translates to:
  /// **'Your profile details were not accepted. Check the handle and name.'**
  String get showcaseErrBadProfile;

  /// Rules not accepted or outdated app
  ///
  /// In en, this message translates to:
  /// **'The rules could not be accepted. Update the app and try again.'**
  String get showcaseErrRulesRequired;

  /// E-mail not verified
  ///
  /// In en, this message translates to:
  /// **'Confirm your e-mail address in your PlatePal account first.'**
  String get showcaseErrEmailUnverified;

  /// Not signed in
  ///
  /// In en, this message translates to:
  /// **'Sign in to your PlatePal account first.'**
  String get showcaseErrLoginRequired;

  /// Review queue full
  ///
  /// In en, this message translates to:
  /// **'The review queue is full right now. Try again later.'**
  String get showcaseErrQueueFull;

  /// Post refused by the server
  ///
  /// In en, this message translates to:
  /// **'This post was not accepted. Check the name, caption and ingredients for links, contact details or odd characters.'**
  String get showcaseErrBadPost;

  /// Showcase switched off on the server
  ///
  /// In en, this message translates to:
  /// **'The showcase is switched off at the moment.'**
  String get showcaseErrOff;

  /// Title of the join sheet
  ///
  /// In en, this message translates to:
  /// **'Join the community'**
  String get joinTitle;

  /// Intro of the join sheet
  ///
  /// In en, this message translates to:
  /// **'Pick the name that is shown on your posts. Nothing is public until an admin approves a post.'**
  String get joinIntro;

  /// Handle field
  ///
  /// In en, this message translates to:
  /// **'Handle'**
  String get joinHandle;

  /// Handle help
  ///
  /// In en, this message translates to:
  /// **'3 to 20 characters: a to z, 0 to 9 and _, starting with a letter'**
  String get joinHandleHelp;

  /// Handle invalid
  ///
  /// In en, this message translates to:
  /// **'Use 3 to 20 characters: a to z, 0 to 9 and _, starting with a letter.'**
  String get joinHandleInvalid;

  /// Display name field
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get joinDisplayName;

  /// Display name invalid
  ///
  /// In en, this message translates to:
  /// **'Use 1 to 30 visible characters.'**
  String get joinDisplayNameInvalid;

  /// Avatar choice label
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get joinAvatar;

  /// Checkbox: community rules and privacy
  ///
  /// In en, this message translates to:
  /// **'I accept the community rules and have read the privacy policy.'**
  String get joinRules;

  /// Rule line about people in photos
  ///
  /// In en, this message translates to:
  /// **'Post only photos of your own meals. Do not show people without their consent.'**
  String get joinNoPeople;

  /// Age question
  ///
  /// In en, this message translates to:
  /// **'Are you 16 or older?'**
  String get joinAgeTitle;

  /// Age: yes
  ///
  /// In en, this message translates to:
  /// **'Yes, I am 16 or older'**
  String get joinAgeYes;

  /// Age: no
  ///
  /// In en, this message translates to:
  /// **'No, I am younger'**
  String get joinAgeNo;

  /// Message for under 16
  ///
  /// In en, this message translates to:
  /// **'You need to be 16 or older to post. You can still browse the community.'**
  String get joinUnderAge;

  /// Join button
  ///
  /// In en, this message translates to:
  /// **'Join and continue'**
  String get joinSubmit;

  /// Link to the rules
  ///
  /// In en, this message translates to:
  /// **'Read the rules'**
  String get joinRulesLink;

  /// Link to privacy
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get joinPrivacyLink;

  /// My posts title
  ///
  /// In en, this message translates to:
  /// **'My posts'**
  String get myPostsTitle;

  /// Entry that opens My posts
  ///
  /// In en, this message translates to:
  /// **'My posts'**
  String get myPostsOpen;

  /// Empty list
  ///
  /// In en, this message translates to:
  /// **'You have not shared a meal yet.'**
  String get myPostsEmpty;

  /// List failed
  ///
  /// In en, this message translates to:
  /// **'Your posts could not be loaded.'**
  String get myPostsLoadFailed;

  /// Status of a public post
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get myPostsStatusPublic;

  /// Hint for a post in review
  ///
  /// In en, this message translates to:
  /// **'Waiting for an admin. Only you can see it.'**
  String get myPostsInReviewHint;

  /// Delete action
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get myPostsDelete;

  /// Delete dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get myPostsDeleteTitle;

  /// Delete dialog text
  ///
  /// In en, this message translates to:
  /// **'The post and its photo are removed from the showcase. Your dish stays in the app.'**
  String get myPostsDeleteText;

  /// Delete confirm button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get myPostsDeleteConfirm;

  /// Delete failed
  ///
  /// In en, this message translates to:
  /// **'The post could not be deleted.'**
  String get myPostsDeleteFailed;

  /// Statement of reasons heading
  ///
  /// In en, this message translates to:
  /// **'Why this post is not public'**
  String get myPostsReasonsTitle;

  /// Statement field: restriction
  ///
  /// In en, this message translates to:
  /// **'What happened: {value}'**
  String myPostsRestriction(String value);

  /// Statement field: ground
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get myPostsGround;

  /// Statement field: rule
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get myPostsClause;

  /// Statement field: facts
  ///
  /// In en, this message translates to:
  /// **'Facts'**
  String get myPostsFacts;

  /// Statement: appeal deadline
  ///
  /// In en, this message translates to:
  /// **'You can object until {date}.'**
  String myPostsRedress(String date);

  /// Restriction value
  ///
  /// In en, this message translates to:
  /// **'Not published'**
  String get myPostsRestrictionNotPublished;

  /// Restriction value
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get myPostsRestrictionRemoved;

  /// Restriction value
  ///
  /// In en, this message translates to:
  /// **'Removed everywhere'**
  String get myPostsRestrictionRemovedEverywhere;

  /// Overflow menu tooltip
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get myPostsMenu;

  /// Menu entry that turns the community off
  ///
  /// In en, this message translates to:
  /// **'Turn community off'**
  String get myPostsTurnOff;

  /// Turn off dialog title
  ///
  /// In en, this message translates to:
  /// **'Turn the community off?'**
  String get myPostsTurnOffTitle;

  /// Turn off dialog text
  ///
  /// In en, this message translates to:
  /// **'This only hides the community on this phone and stops all contact with it. Your profile and posts stay on the server and public posts stay public. To remove them, use \"Leave community\" instead.'**
  String get myPostsTurnOffText;

  /// Turn off confirm
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get myPostsTurnOffConfirm;

  /// Cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get myPostsCancel;

  /// Retry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get myPostsRetry;

  /// Menu entry that leaves the community
  ///
  /// In en, this message translates to:
  /// **'Leave community and delete my posts'**
  String get myPostsLeave;

  /// Leave dialog title
  ///
  /// In en, this message translates to:
  /// **'Leave the community?'**
  String get myPostsLeaveTitle;

  /// Leave dialog text
  ///
  /// In en, this message translates to:
  /// **'Your community profile and all your posts and photos are deleted from the server. Your PlatePal account and your own dishes in the app stay. This cannot be undone.'**
  String get myPostsLeaveText;

  /// Leave confirm button
  ///
  /// In en, this message translates to:
  /// **'Delete and leave'**
  String get myPostsLeaveConfirm;

  /// Leave failed
  ///
  /// In en, this message translates to:
  /// **'Leaving did not work. Nothing was changed. Try again later.'**
  String get myPostsLeaveFailed;

  /// Statement: automated detection yes
  ///
  /// In en, this message translates to:
  /// **'Automated detection: yes'**
  String get myPostsAutomatedYes;

  /// Statement: automated detection no
  ///
  /// In en, this message translates to:
  /// **'Automated detection: no'**
  String get myPostsAutomatedNo;

  /// Statement: decided by a person
  ///
  /// In en, this message translates to:
  /// **'Decided by a person'**
  String get myPostsDecidedByPerson;

  /// Statement: decided automatically
  ///
  /// In en, this message translates to:
  /// **'Decided automatically'**
  String get myPostsDecidedAutomatically;

  /// Statement: how to object
  ///
  /// In en, this message translates to:
  /// **'How you can object'**
  String get myPostsRedressTitle;

  /// Statement: internal complaint
  ///
  /// In en, this message translates to:
  /// **'1. Complaint to us, within 6 months: write to info@plate-pal.de and name the post. A person decides on it.'**
  String get myPostsRedressComplaint;

  /// Statement: out-of-court settlement
  ///
  /// In en, this message translates to:
  /// **'2. Out-of-court dispute settlement: you can turn to a certified body of your choice (Art. 21 DSA).'**
  String get myPostsRedressOutOfCourt;

  /// Statement: court
  ///
  /// In en, this message translates to:
  /// **'3. Court: you can always go to court.'**
  String get myPostsRedressCourt;

  /// Settings: title of the launcher icon picker
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get screensAppIconTitle;

  /// Settings: subtitle of the launcher icon picker row
  ///
  /// In en, this message translates to:
  /// **'Choose the icon on your home screen'**
  String get screensAppIconSubtitle;

  /// Launcher icon picker: when the change shows and what may be needed
  ///
  /// In en, this message translates to:
  /// **'Your new icon appears once you leave the app. On some phones you have to put it back on the home screen yourself.'**
  String get screensAppIconHint;

  /// Launcher icon picker: error message
  ///
  /// In en, this message translates to:
  /// **'The icon couldn\'t be changed. Please try again.'**
  String get screensAppIconChangeFailed;

  /// Launcher icon picker: name of an icon
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get screensAppIconClassic;

  /// Launcher icon picker: name of an icon
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get screensAppIconNeon;

  /// Launcher icon picker: name of an icon
  ///
  /// In en, this message translates to:
  /// **'Beast mode'**
  String get screensAppIconBeast;

  /// Launcher icon picker: name of an icon
  ///
  /// In en, this message translates to:
  /// **'Ninja'**
  String get screensAppIconNinja;

  /// Launcher icon picker: name of an icon
  ///
  /// In en, this message translates to:
  /// **'Heavy lifter'**
  String get screensAppIconLift;

  /// Launcher icon picker: name of an icon
  ///
  /// In en, this message translates to:
  /// **'8-bit'**
  String get screensAppIconPixel;

  /// Community tab headline while the showcase is not open to this account yet
  ///
  /// In en, this message translates to:
  /// **'Community opens soon'**
  String get communitySoonTitle;

  /// Community tab text while the showcase is not open to this account yet
  ///
  /// In en, this message translates to:
  /// **'The community feed is not open yet. We are still getting it ready, so check back in a little while.'**
  String get communitySoonText;

  /// Switch in the chat agent settings for the food photo model trial (only for accounts that may use it)
  ///
  /// In en, this message translates to:
  /// **'New food photo analysis (test)'**
  String get screensSettingsChatAgentSettingsFoodPhotoTitle;

  /// One-line explanation under the food photo switch
  ///
  /// In en, this message translates to:
  /// **'A specialised model estimates ingredients and weights from your meal photos. Switch it off to return to the previous analysis, so you can compare both.'**
  String get screensSettingsChatAgentSettingsFoodPhotoSubtitle;

  /// Small source label on a dish card made by the food photo model
  ///
  /// In en, this message translates to:
  /// **'Food photo model (test)'**
  String get componentsChatDishSuggestionCardFoodPhotoSource;

  /// Reply used when the written answer stated calories or weights that differ from the dish card
  ///
  /// In en, this message translates to:
  /// **'I analysed your photo. The ingredients, weight and calories are on the dish card below. Check the weight there if it does not look right.'**
  String get servicesChatAgentFoodPhotoNeutralReply;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
