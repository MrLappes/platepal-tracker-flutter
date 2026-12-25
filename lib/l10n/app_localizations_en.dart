// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get screensCalendarHasMealsLogged => 'has entries logged';

  @override
  String get screensCalendarFailedToLoadDates =>
      'Could not load calendar dates';

  @override
  String get screensCalendarFailedToLoadSummary =>
      'Could not load nutrition summary';

  @override
  String get screensCalendarProfileNudge =>
      'Set up your profile to get daily targets';

  @override
  String get screensCalendarSetUpProfile => 'Set up profile';

  @override
  String get screensCalendarLogMeal => 'Log meal';

  @override
  String get screensCalendarEmptyToday =>
      'Nothing logged today yet. What did you have?';

  @override
  String get screensCalendarEmptyPast =>
      'Nothing logged on this day. That\'s perfectly fine.';

  @override
  String get screensCalendarEmptyFuture => 'This day is still open.';

  @override
  String screensCalendarCaloriesPerServing(int calories) {
    return '$calories kcal per serving';
  }

  @override
  String get componentsCalendarCalendarDayDetailErrorLoadingMeals =>
      'Could not load meals for this day';

  @override
  String get componentsCalendarCalendarDayDetailNoMealsLoggedForDay =>
      'No meals logged for this day';

  @override
  String get componentsCalendarCalendarDayDetailUnknownDish => 'Unknown Dish';

  @override
  String get componentsCalendarMacroSummaryCalories => 'Calories';

  @override
  String get componentsCalendarMacroSummaryCarbs => 'Carbs';

  @override
  String get componentsCalendarMacroSummaryEstimatedCalories =>
      'Estimated Calories';

  @override
  String get componentsCalendarMacroSummaryEstimatedCaloriesMessage =>
      'This data is estimated based on your profile settings and activity level since health data wasn\'t available for this date.';

  @override
  String get componentsCalendarMacroSummaryEstimatedCaloriesToday =>
      'Estimated Calories (Today)';

  @override
  String get componentsCalendarMacroSummaryEstimatedCaloriesTodayMessage =>
      'This is your estimated calorie expenditure for today based on your activity level. Since the day isn\'t complete yet, this represents your base metabolic rate plus estimated activity. Your actual calories burned may be higher if you do more activities today.';

  @override
  String get componentsCalendarMacroSummaryFat => 'Fat';

  @override
  String get componentsCalendarMacroSummaryFiber => 'Fiber';

  @override
  String get componentsCalendarMacroSummaryGetAiTip => 'Get AI Tip';

  @override
  String componentsCalendarMacroSummaryPercentOfGoal(int percent) {
    return '$percent% of goal';
  }

  @override
  String componentsCalendarMacroSummaryOverBy(String amount, String unit) {
    return 'Over goal by $amount $unit';
  }

  @override
  String get componentsCalendarMacroSummaryHealthDataMessage =>
      'This data was gathered from health data on your phone, providing accurate calories burned information from your fitness activities for this complete day.';

  @override
  String get componentsCalendarMacroSummaryHealthDataTitle => 'Health Data';

  @override
  String get componentsCalendarMacroSummaryHealthDataTodayMessage =>
      'This data was gathered from health data on your phone. Since today isn\'t complete yet, this represents calories burned so far today. Your total may increase as you continue activities throughout the day.';

  @override
  String get componentsCalendarMacroSummaryHealthDataTodayPartial =>
      'Health Data (Today - Partial)';

  @override
  String get componentsCalendarMacroSummaryNutritionSummary =>
      'Nutrition Summary';

  @override
  String get componentsCalendarMacroSummaryProtein => 'Protein';

  @override
  String get componentsCalendarMacroSummaryCompactProtein => 'Protein';

  @override
  String get componentsCalendarMacroSummaryCompactCarbs => 'Carbs';

  @override
  String get componentsCalendarMacroSummaryCompactFat => 'Fat';

  @override
  String get componentsCommonOk => 'OK';

  @override
  String get componentsChatAgentStepsModalAgentProcessingSteps =>
      'Agent Processing Steps';

  @override
  String get componentsChatAgentStepsModalCopiedToClipboard =>
      'Copied to clipboard';

  @override
  String get componentsChatAgentStepsModalCopyAll => 'Copy All';

  @override
  String get componentsChatAgentStepsModalViewFullData => 'View Full Data';

  @override
  String get componentsChatAgentStepsModalViewFullPrompt => 'View Full Prompt';

  @override
  String get componentsChatAgentStepsModalThinkingProcessTitle =>
      '🧠 Thinking Process';

  @override
  String get componentsChatAgentStepsModalThinkingProcessSubtitle =>
      'Real-time agent thinking steps';

  @override
  String get componentsChatAgentStepsModalProcessingStepsTitle =>
      '⚙️ Processing Steps';

  @override
  String get componentsChatAgentStepsModalProcessingStepsSubtitle =>
      'Detailed step-by-step execution';

  @override
  String get componentsChatAgentStepsModalProcessingSummary =>
      'Processing Summary';

  @override
  String get componentsChatAgentStepsModalCopySummaryTooltip =>
      'Copy summary data';

  @override
  String get componentsChatAgentStepsModalProcessingTime => 'Processing Time';

  @override
  String get componentsChatAgentStepsModalBotType => 'Bot Type';

  @override
  String get componentsChatAgentStepsModalTotalSteps => 'Total Steps';

  @override
  String get componentsChatAgentStepsModalSkippedSteps => 'Skipped Steps';

  @override
  String get componentsChatAgentStepsModalFailedSteps => 'Failed Steps';

  @override
  String get componentsChatAgentStepsModalErrorRecovery => 'Error Recovery';

  @override
  String get componentsChatAgentStepsModalCompletedSteps => 'Completed Steps';

  @override
  String get componentsChatAgentStepsModalDeepSearch => 'Deep Search';

  @override
  String get componentsChatAgentStepsModalEnabled => 'Enabled';

  @override
  String get componentsChatAgentStepsModalDisabled => 'Disabled';

  @override
  String get componentsChatAgentStepsModalModifications => 'Modifications';

  @override
  String get componentsChatAgentStepsModalNoModifications => 'None needed ✨';

  @override
  String get componentsChatAgentStepsModalPerfectProcessing =>
      'Perfect processing! No corrections or modifications were needed.';

  @override
  String get componentsChatAgentStepsModalPipelineModificationsTitle =>
      '✨ Pipeline Modifications';

  @override
  String get componentsChatAgentStepsModalPipelineModificationsSubtitle =>
      'No modifications were needed - your request was processed smoothly!';

  @override
  String get componentsChatAgentStepsModalStepModifications =>
      '🔧 Step Modifications';

  @override
  String get componentsChatAgentStepsModalCopyModifications =>
      'Copy modifications';

  @override
  String componentsChatAgentStepsModalSummaryLabel(String summary) {
    return 'Summary: $summary';
  }

  @override
  String get componentsChatAgentStepsModalEnhancedSystemPrompt =>
      '🤖 Enhanced System Prompt';

  @override
  String get componentsChatAgentStepsModalCopyEnhancedPrompt =>
      'Copy enhanced system prompt';

  @override
  String get componentsChatDishSuggestionCardHighProtein => 'High protein dish';

  @override
  String get componentsChatDishSuggestionCardHighCarb => 'High carb dish';

  @override
  String get componentsChatDishSuggestionCardHighFat => 'High fat dish';

  @override
  String get componentsChatDishSuggestionCardBalanced => 'Balanced dish';

  @override
  String get componentsChatDishSuggestionCardUnbalanced => 'Unbalanced dish';

  @override
  String get componentsChatDishSuggestionCardProtein => 'Protein';

  @override
  String get componentsChatDishSuggestionCardCarbs => 'Carbs';

  @override
  String get componentsChatDishSuggestionCardFat => 'Fat';

  @override
  String get componentsChatMessageBubbleYou => 'You';

  @override
  String get componentsChatMessageBubbleAssistant => 'Tilli';

  @override
  String get componentsChatMessageBubbleBotTag => 'Bot';

  @override
  String get componentsChatMessageBubbleSending => 'Sending...';

  @override
  String get componentsChatMessageBubbleSuggestedDishes => 'Suggested Dishes';

  @override
  String get componentsChatMessageBubbleRecommendation => 'Recommendation';

  @override
  String get componentsChatMessageBubbleNoRecommendationsAvailable =>
      'No recommendations available.';

  @override
  String componentsChatAgentStepsModalLengthLabel(int count) {
    return 'Length: $count characters';
  }

  @override
  String get componentsChatAgentStepsModalTechnicalDetails =>
      'Technical Details';

  @override
  String get componentsChatAgentStepsModalDataChanges => 'Data Changes';

  @override
  String get componentsChatAgentStepsModalBefore => 'Before';

  @override
  String get componentsChatAgentStepsModalAfter => 'After';

  @override
  String get componentsChatAgentStepsModalStatusSkipped => 'Skipped';

  @override
  String get componentsChatAgentStepsModalStatusErrorRecovered =>
      'Error recovered';

  @override
  String get componentsChatAgentStepsModalStatusErrorHandlingFailed =>
      'Error handling failed';

  @override
  String get componentsChatAgentStepsModalStatusCompletedSuccessfully =>
      'Completed successfully';

  @override
  String get componentsChatAgentStepsModalFailed => 'Failed';

  @override
  String get componentsChatAgentStepsModalSeverityLow => 'Low';

  @override
  String get componentsChatAgentStepsModalSeverityMedium => 'Medium';

  @override
  String get componentsChatAgentStepsModalSeverityHigh => 'High';

  @override
  String get componentsChatAgentStepsModalSeverityCritical => 'Critical';

  @override
  String get componentsChatAgentStepsModalBadgeEmergencyOverrides =>
      'Emergency overrides';

  @override
  String get componentsChatAgentStepsModalBadgeAiValidations =>
      'AI validations';

  @override
  String get componentsChatAgentStepsModalBadgeAutomaticFixes =>
      'Automatic fixes';

  @override
  String componentsChatAgentStepsModalTotalModifications(int count) {
    return 'Total modifications: $count';
  }

  @override
  String get componentsChatAgentStepsModalSkipDetails => '⏭️ Skip Details';

  @override
  String get componentsChatAgentStepsModalMetadata => '📊 Metadata';

  @override
  String get componentsChatAgentStepsModalDataOutput => '📤 Data Output';

  @override
  String get componentsChatAgentStepsModalErrorDetails => '❌ Error Details';

  @override
  String get componentsChatAgentStepsModalRawStepData => '🔍 Raw Step Data';

  @override
  String componentsChatAgentStepsModalIdLabel(String id) {
    return 'ID: $id';
  }

  @override
  String componentsChatAgentStepsModalTimeLabel(String time) {
    return 'Time: $time';
  }

  @override
  String get componentsChatAgentStepsModalUnknownStep => 'Unknown Step';

  @override
  String get componentsChatAgentStepsModalNoReasonProvided =>
      'No reason provided';

  @override
  String get componentsChatAgentStepsModalNoSummaryAvailable =>
      'No summary available';

  @override
  String componentsChatAgentStepsModalListItems(int count) {
    return 'List with $count items';
  }

  @override
  String componentsChatAgentStepsModalMapKeys(int count) {
    return 'Map with $count keys';
  }

  @override
  String componentsChatAgentStepsModalMoreItems(int count) {
    return '... and $count more items';
  }

  @override
  String get componentsCommonCopyToClipboard => 'Copy to clipboard';

  @override
  String get componentsChatBotProfileCustomizationDialogAngryGreg =>
      'Angry Greg';

  @override
  String get componentsChatBotProfileCustomizationDialogBotName => 'Bot Name';

  @override
  String get componentsChatBotProfileCustomizationDialogCancel => 'Cancel';

  @override
  String get componentsChatBotProfileCustomizationDialogCasualGymBro =>
      'Casual Gym Bro';

  @override
  String get componentsChatBotProfileCustomizationDialogChangeAvatar =>
      'Change Avatar';

  @override
  String get componentsChatBotProfileCustomizationDialogChooseFromGallery =>
      'Choose from Gallery';

  @override
  String get componentsChatBotProfileCustomizationDialogEditBotProfile =>
      'Edit Bot Profile';

  @override
  String get componentsChatBotProfileCustomizationDialogFitnessCoach =>
      'Fitness Coach';

  @override
  String get componentsChatBotProfileCustomizationDialogNiceAndFriendly =>
      'Nice & Friendly';

  @override
  String get componentsChatBotProfileCustomizationDialogPersonality =>
      'Personality';

  @override
  String
  get componentsChatBotProfileCustomizationDialogProfessionalNutritionist =>
      'Professional Nutritionist';

  @override
  String get componentsChatBotProfileCustomizationDialogProfileSaved =>
      'Profile saved successfully';

  @override
  String get componentsChatBotProfileCustomizationDialogProfileSaveFailed =>
      'Failed to save profile';

  @override
  String get componentsChatBotProfileCustomizationDialogRemoveAvatar =>
      'Remove Avatar';

  @override
  String get componentsChatBotProfileCustomizationDialogRequiredField =>
      'This field is required';

  @override
  String get componentsChatBotProfileCustomizationDialogSave => 'Save';

  @override
  String get componentsChatBotProfileCustomizationDialogTakePhoto =>
      'Take Photo';

  @override
  String get componentsChatBotProfileCustomizationDialogVeryAngryBro =>
      'Very Angry Bro';

  @override
  String get componentsChatBotPersonalityDescriptionNutritionist =>
      'Professional & Evidence-based';

  @override
  String get componentsChatBotPersonalityDescriptionCasualGymbro =>
      'Casual & Motivational';

  @override
  String get componentsChatBotPersonalityDescriptionAngryGreg =>
      'Intense & Supplement-focused';

  @override
  String get componentsChatBotPersonalityDescriptionVeryAngryBro =>
      'Extremely Intense';

  @override
  String get componentsChatBotPersonalityDescriptionFitnessCoach =>
      'Encouraging & Supportive';

  @override
  String get componentsChatBotPersonalityDescriptionNice =>
      'Friendly & Helpful';

  @override
  String get componentsChatEditBotProfileTooltip => 'Edit Bot Profile';

  @override
  String componentsChatChatInputErrorPickingImage(Object error) {
    return 'Error picking image: $error';
  }

  @override
  String componentsChatMessageBubbleModificationEmergency(int count) {
    return '$count emergency fixes applied';
  }

  @override
  String componentsChatMessageBubbleModificationAi(int count) {
    return '$count AI enhancements applied';
  }

  @override
  String componentsChatMessageBubbleModificationAutomatic(int count) {
    return '$count automatic improvements applied';
  }

  @override
  String get componentsChatChatInputImageAttached => 'Image attached';

  @override
  String get componentsChatChatInputIngredientsAdded => 'Ingredients Added';

  @override
  String componentsChatChatInputRemoveIngredient(String name) {
    return 'Remove $name';
  }

  @override
  String get componentsChatChatInputIngredientAdded =>
      'Ingredient added to chat';

  @override
  String get componentsChatChatInputAttachments => 'Add attachments';

  @override
  String get componentsChatChatInputScanBarcode => 'Scan Barcode';

  @override
  String get componentsChatChatInputSearchProduct => 'Search Product';

  @override
  String get componentsChatChatInputSendMessage => 'Send message';

  @override
  String get componentsChatChatInputTypeMessage => 'Type a message...';

  @override
  String get componentsChatChatWelcomeAnalyzeNutrition => 'Analyze nutrition';

  @override
  String get componentsChatChatWelcomeCalculateMacros => 'Calculate macros';

  @override
  String get componentsChatChatWelcomeChatWelcomeSubtitle =>
      'Your AI nutrition assistant. Ask me anything about food.';

  @override
  String componentsChatChatWelcomeChatWelcomeTitle(String name) {
    return 'Hey, I\'m $name';
  }

  @override
  String get componentsChatChatWelcomeSubtitleNutritionist =>
      'Your AI nutrition assistant: factual, thorough and evidence-minded.';

  @override
  String get componentsChatChatWelcomeSubtitleCasualGymbro =>
      'Your AI nutrition assistant. Stay loose, eat well, keep showing up.';

  @override
  String get componentsChatChatWelcomeSubtitleAngryGreg =>
      'Your AI nutrition assistant. Straight talk, plenty of protein, no excuses.';

  @override
  String get componentsChatChatWelcomeSubtitleVeryAngryBro =>
      'Your AI nutrition assistant. Full intensity. So, what are you eating today?';

  @override
  String get componentsChatChatWelcomeSubtitleFitnessCoach =>
      'Your AI nutrition assistant. One step at a time, I\'m in your corner.';

  @override
  String get componentsChatUserAvatarBuddyAvocado => 'Avocado';

  @override
  String get componentsChatUserAvatarBuddyStrawberry => 'Strawberry';

  @override
  String get componentsChatUserAvatarBuddyLemon => 'Lemon';

  @override
  String get componentsChatUserAvatarBuddyCarrot => 'Carrot';

  @override
  String get componentsChatUserAvatarBuddyBlueberry => 'Blueberry';

  @override
  String get componentsChatUserAvatarBuddyToast => 'Toast';

  @override
  String get componentsChatUserAvatarBuddyEgg => 'Egg';

  @override
  String get componentsChatUserAvatarBuddyOnigiri => 'Rice ball';

  @override
  String get componentsChatUserAvatarBuddyBroccoli => 'Broccoli';

  @override
  String get componentsChatUserAvatarBuddyMushroom => 'Mushroom';

  @override
  String get componentsChatUserAvatarChoose => 'Choose an avatar';

  @override
  String get componentsChatUserAvatarUpload => 'Upload your own picture';

  @override
  String get componentsChatUserAvatarLocalHint =>
      'Your picture stays on this device.';

  @override
  String get componentsChatUserAvatarOwnPicture => 'Your own picture';

  @override
  String get componentsChatChatWelcomeFindAlternatives => 'Find alternatives';

  @override
  String get componentsChatChatWelcomeGetStartedToday => 'Get started today';

  @override
  String get componentsChatChatWelcomeIngredientInfo => 'Ingredient info';

  @override
  String get componentsChatChatWelcomeMealPlan => 'Meal plan help';

  @override
  String get componentsChatChatWelcomeSuggestMeal => 'Suggest a meal';

  @override
  String get componentsChatChatWelcomeSuggestMealSubtitle =>
      'Get personalized meal recommendations';

  @override
  String get componentsChatChatWelcomeSuggestMealMessage =>
      'Suggest a healthy meal based on my fitness goals';

  @override
  String get componentsChatChatWelcomeAnalyzeNutritionSubtitle =>
      'Analyze the nutritional values of your meals';

  @override
  String get componentsChatChatWelcomeAnalyzeNutritionMessage =>
      'Help me analyze the nutritional values in my meal';

  @override
  String get componentsChatChatWelcomeFindAlternativesSubtitle =>
      'Discover healthy food alternatives';

  @override
  String get componentsChatChatWelcomeFindAlternativesMessage =>
      'Find healthy alternatives to my current meal';

  @override
  String get componentsChatChatWelcomeCalculateMacrosSubtitle =>
      'Calculate macros for your meals';

  @override
  String get componentsChatChatWelcomeCalculateMacrosMessage =>
      'Help me calculate the macros for my meals';

  @override
  String get componentsChatChatWelcomeMealPlanSubtitle =>
      'Create weekly meal plans';

  @override
  String get componentsChatChatWelcomeMealPlanMessage =>
      'Help me create a weekly meal plan';

  @override
  String get componentsChatChatWelcomeIngredientInfoSubtitle =>
      'Learn more about ingredients and their benefits';

  @override
  String get componentsChatChatWelcomeIngredientInfoMessage =>
      'Tell me about the nutritional benefits of ingredients';

  @override
  String get componentsChatChatWelcomeWhatCanIHelpWith =>
      'What can I help you with?';

  @override
  String get componentsChatDishSuggestionCardDetails => 'Details';

  @override
  String componentsChatDishSuggestionCardErrorOpeningDishScreen(Object error) {
    return 'Error opening dish screen: $error';
  }

  @override
  String get componentsChatDishSuggestionCardLogDish => 'Log Dish';

  @override
  String get componentsChatDishSuggestionCardWeightCheckTitle =>
      'How much was it?';

  @override
  String componentsChatDishSuggestionCardWeightCheckChipLabel(String grams) {
    return '$grams grams';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckEstimateChipLabel(
    String grams,
  ) {
    return 'about $grams grams';
  }

  @override
  String get componentsChatDishSuggestionCardWeightCheckFullPlateHint =>
      '400 g is about a full plate';

  @override
  String get componentsChatDishSuggestionCardWeightCheckEnterWeight =>
      'Enter weight';

  @override
  String componentsChatDishSuggestionCardWeightCheckTypedWeight(String grams) {
    return '$grams g (yours)';
  }

  @override
  String get componentsChatDishSuggestionCardWeightCheckDialogTitle =>
      'Total weight';

  @override
  String get componentsChatDishSuggestionCardWeightCheckDialogField =>
      'Weight in grams';

  @override
  String get componentsChatDishSuggestionCardWeightCheckApply => 'Apply';

  @override
  String componentsChatDishSuggestionCardWeightCheckTotal(String grams) {
    return '$grams g in total';
  }

  @override
  String get componentsChatDishSuggestionCardWeightCheckAdjustIngredients =>
      'Adjust ingredients';

  @override
  String componentsChatDishSuggestionCardWeightCheckLess(String name) {
    return 'Less $name';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckMore(String name) {
    return 'More $name';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckAmount(String name) {
    return 'Amount of $name';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckCaloriesApprox(
    String kcal,
  ) {
    return 'about $kcal kcal';
  }

  @override
  String get componentsChatMessageBubbleClose => 'Close';

  @override
  String get componentsChatMessageBubbleIngredients => 'Ingredients';

  @override
  String get componentsChatMessageBubbleMessageCopied =>
      'Message copied to clipboard';

  @override
  String get componentsChatMessageBubbleRetryMessage => 'Retry';

  @override
  String get componentsChatMessageBubbleSelect => 'Select';

  @override
  String get componentsChatMessageBubbleTapToViewAgentSteps =>
      'Tap to view agent steps';

  @override
  String get componentsChatMessageBubbleYesterday => 'Yesterday';

  @override
  String get componentsChatNutritionAnalysisCardDishName => 'Dish Name';

  @override
  String get componentsChatNutritionAnalysisCardNutritionAnalysis =>
      'Nutrition Analysis';

  @override
  String get componentsChatQuickActionsQuickActions => 'Quick Actions';

  @override
  String get componentsChatUserProfileCustomizationDialogEditUserProfile =>
      'Edit User Profile';

  @override
  String get componentsChatUserProfileCustomizationDialogUsername => 'Username';

  @override
  String get componentsDishesDishCardDelete => 'Delete';

  @override
  String get componentsDishesDishCardEdit => 'Edit';

  @override
  String get componentsDishesDishFormIngredientFormModalAddIngredient =>
      'Add Ingredient';

  @override
  String get componentsDishesDishFormIngredientFormModalEditIngredient =>
      'Edit Ingredient';

  @override
  String get componentsDishesDishFormIngredientFormModalGrams => 'g';

  @override
  String get componentsDishesDishFormIngredientFormModalIngredientName =>
      'Ingredient Name';

  @override
  String
  get componentsDishesDishFormIngredientFormModalIngredientNamePlaceholder =>
      'Enter ingredient name';

  @override
  String get componentsDishesDishFormIngredientFormModalKcal => 'kcal';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionInformation =>
      'Nutrition Information';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionPer100g =>
      'Nutrition per 100g';

  @override
  String
  get componentsDishesDishFormIngredientFormModalPleaseEnterIngredientName =>
      'Please enter an ingredient name';

  @override
  String get componentsDishesDishFormIngredientFormModalPleaseEnterQuantity =>
      'Please enter a quantity';

  @override
  String
  get componentsDishesDishFormIngredientFormModalPleaseEnterValidNumber =>
      'Please enter a valid number';

  @override
  String get componentsDishesDishFormIngredientFormModalQuantity => 'Quantity';

  @override
  String get componentsDishesDishFormIngredientFormModalQuantityPlaceholder =>
      'Enter quantity';

  @override
  String get componentsDishesDishFormSmartNutritionCardNutritionalInformation =>
      'Nutritional Information';

  @override
  String get componentsModalsDishLogModalAddNotes => 'Add notes (optional)';

  @override
  String get componentsModalsDishLogModalBreakfast => 'Breakfast';

  @override
  String get componentsModalsDishLogModalCalculatedNutrition =>
      'Calculated Nutrition';

  @override
  String get componentsModalsDishLogModalDinner => 'Dinner';

  @override
  String get componentsModalsDishLogModalDishLoggedSuccessfully =>
      'Dish logged successfully!';

  @override
  String get componentsModalsDishLogModalErrorLoggingDish =>
      'There was an error logging the dish';

  @override
  String get componentsModalsDishLogModalLogDishTitle => 'Log Dish';

  @override
  String get componentsModalsDishLogModalLunch => 'Lunch';

  @override
  String get componentsModalsDishLogModalNotes => 'Notes';

  @override
  String get componentsModalsDishLogModalPortionSize => 'Portion Size';

  @override
  String get componentsModalsDishLogModalSelectDate => 'Select Date';

  @override
  String get componentsModalsDishLogModalSelectMealType => 'Select Meal Type';

  @override
  String get componentsModalsDishLogModalSelectTime => 'Select Time';

  @override
  String get componentsModalsDishLogModalSnack => 'Snack';

  @override
  String get componentsScannerBarcodeScannerBarcodeScanner => 'Barcode Scanner';

  @override
  String componentsScannerBarcodeScannerErrorScanningBarcode(String error) {
    return 'Error scanning barcode: $error';
  }

  @override
  String get componentsScannerBarcodeScannerOpenSettings => 'Open Settings';

  @override
  String get componentsScannerBarcodeScannerProductNotFound =>
      'Product not found';

  @override
  String get componentsScannerBarcodeScannerScanBarcodeToAddProduct =>
      'Scan a barcode to quickly add products';

  @override
  String get componentsScannerBarcodeScannerScanningBarcode =>
      'Scanning barcode...';

  @override
  String get componentsScannerBarcodeScannerClose => 'Close';

  @override
  String get componentsScannerBarcodeScannerPermissionHint =>
      'Allow camera access for this app in system settings.';

  @override
  String componentsScannerBarcodeScannerScannerError(String errorCode) {
    return 'Scanner error: $errorCode';
  }

  @override
  String get componentsScannerBarcodeScannerServiceUnavailable =>
      'Food data is unavailable. Try again.';

  @override
  String get componentsScannerBarcodeScannerTorchOn => 'Turn flashlight on';

  @override
  String get componentsScannerBarcodeScannerTorchOff => 'Turn flashlight off';

  @override
  String get componentsScannerProductSearchSearchProducts =>
      'Search products...';

  @override
  String get componentsScannerProductSearchFiltersAndSort => 'Filters & Sort';

  @override
  String get componentsScannerProductSearchNutriScore => 'NUTRI-SCORE';

  @override
  String get componentsScannerProductSearchAny => 'Any';

  @override
  String get componentsScannerProductSearchSortBy => 'Sort by';

  @override
  String get componentsScannerProductSearchPopular => 'Popular';

  @override
  String componentsScannerProductSearchResultsFor(String query) {
    return 'Results for \"$query\"';
  }

  @override
  String get componentsScannerProductSearchMyDatabase => 'My database';

  @override
  String get componentsScannerProductSearchGlobalFeed => 'Global feed';

  @override
  String get componentsScannerProductSearchEndOfResults => 'End of results';

  @override
  String get componentsScannerProductSearchSelectCategoryOrSearch =>
      'Select a category or type to search';

  @override
  String componentsScannerProductSearchNoResultsFor(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get componentsScannerProductSearchUnknown => 'Unknown';

  @override
  String get componentsScannerProductSearchKcal => 'kcal';

  @override
  String get componentsScannerProductSearchProteinAbbreviation => 'P:';

  @override
  String get componentsScannerProductSearchCarbsAbbreviation => 'C:';

  @override
  String get componentsScannerProductSearchFatAbbreviation => 'F:';

  @override
  String get componentsScannerProductSearchGramsAbbreviation => 'g';

  @override
  String get componentsScannerProductSearchIngredient => 'Ingredient';

  @override
  String componentsScannerProductSearchDishIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients — dish',
      one: '1 ingredient — dish',
    );
    return '$_temp0';
  }

  @override
  String get componentsScannerProductSearchBrowseUnavailable =>
      'Products are unavailable. Try again.';

  @override
  String get componentsScannerProductSearchUnknownProduct => 'Unknown product';

  @override
  String get componentsScannerProductSearchCategoryAll => 'All';

  @override
  String get componentsScannerProductSearchCategoryFruits => 'Fruits';

  @override
  String get componentsScannerProductSearchCategoryVegetables => 'Vegetables';

  @override
  String get componentsScannerProductSearchCategoryDairy => 'Dairy';

  @override
  String get componentsScannerProductSearchCategoryMeat => 'Meat';

  @override
  String get componentsScannerProductSearchCategorySeafood => 'Seafood';

  @override
  String get componentsScannerProductSearchCategoryBeverages => 'Beverages';

  @override
  String get componentsScannerProductSearchCategoryCereals => 'Cereals';

  @override
  String get componentsScannerProductSearchCategoryBreads => 'Breads';

  @override
  String get componentsScannerProductSearchCategorySnacks => 'Snacks';

  @override
  String get componentsScannerProductSearchCategorySweets => 'Sweets';

  @override
  String get componentsScannerProductSearchCategoryLegumes => 'Legumes';

  @override
  String get componentsScannerProductSearchCategoryNuts => 'Nuts';

  @override
  String get componentsScannerProductSearchCategoryCondiments => 'Condiments';

  @override
  String get componentsScannerProductSearchCategoryOilsAndFats => 'Oils & Fats';

  @override
  String get componentsScannerProductSearchCategoryFrozen => 'Frozen';

  @override
  String get componentsScannerProductSearchCategoryReadyMeals => 'Ready Meals';

  @override
  String get componentsScannerProductSearchCategoryBabyFoods => 'Baby Foods';

  @override
  String get componentsScannerProductSearchSortPopularity => 'Most Popular';

  @override
  String get componentsScannerProductSearchSortName => 'Name A–Z';

  @override
  String get componentsScannerProductSearchSortNewest => 'Newest';

  @override
  String get componentsScannerProductSearchSortCompleteness => 'Most Complete';

  @override
  String get componentsSharedErrorDisplayRetry => 'Retry';

  @override
  String get componentsUiCustomTabBarCalendar => 'Calendar';

  @override
  String get componentsUiCustomTabBarChat => 'Chat';

  @override
  String get componentsUiCustomTabBarMeals => 'Meals';

  @override
  String get componentsUiCustomTabBarMenu => 'Menu';

  @override
  String get providersChatProviderAiThinking => 'AI is thinking...';

  @override
  String get providersChatProviderIngredientsPrompt =>
      'What can I make with these ingredients?';

  @override
  String get providersChatProviderTestChatResponse =>
      'Thanks for trying PlatePal! This is a test response to show you how our AI assistant works. To get real nutrition advice and meal suggestions, please configure your OpenAI API key in settings.';

  @override
  String get providersChatProviderTestChatWelcome =>
      'This is test mode! I can help you explore PlatePal\'s features. Try asking me about nutrition, meal planning, or food recommendations.';

  @override
  String get providersChatProviderWelcomeToChat =>
      'Welcome to your AI nutrition assistant! Ask me anything about meals, nutrition, or your fitness goals.';

  @override
  String get screensCalendarAiNutritionTip => 'AI Nutrition Tip';

  @override
  String get screensCalendarConfigureApiKeyForAiTips =>
      'Please configure your OpenAI API key in settings to use AI tips';

  @override
  String get screensCalendarDeleteLog => 'Delete Log';

  @override
  String get screensCalendarDeleteLogConfirmation =>
      'Are you sure you want to delete this logged meal?';

  @override
  String get screensCalendarFailedToDeleteMealLog =>
      'Failed to delete meal log';

  @override
  String get screensCalendarFailedToGetAiTip =>
      'Failed to get AI tip. Please try again.';

  @override
  String get screensCalendarMealLogDeletedSuccessfully =>
      'Meal log deleted successfully';

  @override
  String get screensCalendarOk => 'OK';

  @override
  String get screensChatChatAssistant => 'AI Chat Assistant';

  @override
  String get screensChatSystemAnalyzing => 'SYSTEM ANALYZING ::';

  @override
  String get screensChatChatCleared => 'Chat history cleared';

  @override
  String get screensChatClearChat => 'Clear Chat';

  @override
  String get screensChatClearChatConfirmation =>
      'Are you sure you want to clear the chat history? This action cannot be undone.';

  @override
  String get screensChatConfigureApiKeyButton => 'Configure API Key';

  @override
  String get screensChatConfigureApiKeyToUseChat =>
      'Please configure your OpenAI API key in settings to use the AI chat assistant.';

  @override
  String get screensChatLoading => 'Loading...';

  @override
  String get screensChatNoApiKeyConfigured => 'No API key configured';

  @override
  String get screensDishCreateBasicInfo => 'Basic Information';

  @override
  String get screensDishCreateCamera => 'Camera';

  @override
  String get screensDishCreateCategory => 'Category';

  @override
  String get screensDishCreateConfirmDeleteIngredient =>
      'Are you sure you want to delete this ingredient?';

  @override
  String get screensDishCreateCreateDish => 'Create Dish';

  @override
  String get screensDishCreateDeleteIngredient => 'Delete Ingredient';

  @override
  String get screensDishCreateDescription => 'Description';

  @override
  String get screensDishCreateDescriptionPlaceholder =>
      'Enter description (optional)';

  @override
  String get screensDishCreateDishCreatedSuccessfully =>
      'Dish created successfully';

  @override
  String get screensDishCreateDishNamePlaceholder => 'Enter dish name';

  @override
  String get screensDishCreateDishUpdatedSuccessfully =>
      'Dish updated successfully';

  @override
  String get screensDishCreateEditDish => 'Edit Dish';

  @override
  String get screensDishCreateErrorSavingDish => 'Error saving dish';

  @override
  String get screensDishCreateFavorite => 'Favorite';

  @override
  String get screensDishCreateGallery => 'Gallery';

  @override
  String get screensDishCreateIngredientDeleted => 'Ingredient deleted';

  @override
  String get screensDishCreateMarkAsFavorite => 'Mark as favorite dish';

  @override
  String get screensDishCreateNoIngredientsAdded => 'No ingredients added yet';

  @override
  String get screensDishCreateNutritionRecalculated =>
      'Nutrition recalculated from ingredients';

  @override
  String get screensDishCreateOptions => 'Options';

  @override
  String get screensDishCreatePleaseEnterDishName => 'Please enter a dish name';

  @override
  String get screensDishCreateProductAddedSuccessfully =>
      'Product added successfully';

  @override
  String get screensDishCreateRemoveImage => 'Remove image';

  @override
  String get screensDishCreateSaveDish => 'Save Dish';

  @override
  String get screensHomeAppTitle => 'PlatePal Tracker';

  @override
  String get providersStorageError => 'Unable to load your data.';

  @override
  String get providersStorageRetry => 'Retry';

  @override
  String get screensMealsAddedToFavorites => 'Added to favorites';

  @override
  String get screensMealsAddToFavorites => 'Add to Favorites';

  @override
  String get screensMealsAllCategories => 'All Categories';

  @override
  String get screensMealsCreateFirstDish =>
      'Add your first one: scan a barcode, search a product or type it in.';

  @override
  String get screensMealsDeleteDish => 'Delete Dish';

  @override
  String screensMealsDeleteDishConfirmation(String dishName) {
    return 'Are you sure you want to delete \"$dishName\"?';
  }

  @override
  String get screensMealsDishDeletedSuccessfully => 'Dish deleted successfully';

  @override
  String get screensMealsErrorLoadingDishes => 'Error loading dishes';

  @override
  String get screensMealsLoadFailedHint =>
      'Could not load your dishes. Please try again.';

  @override
  String get screensMealsErrorUpdatingDish => 'Error updating dish';

  @override
  String get screensMealsFailedToDeleteDish => 'Failed to delete dish';

  @override
  String get screensMealsNoDishesCreated => 'No dishes yet';

  @override
  String get screensMealsNoDishesFound => 'No dishes found';

  @override
  String get screensMealsOtherCategory => 'Other';

  @override
  String get screensMealsRemovedFromFavorites => 'Removed from favorites';

  @override
  String get screensMealsRemoveFromFavorites => 'Remove from Favorites';

  @override
  String get screensMealsSearchDishes => 'Search dishes...';

  @override
  String get screensMealsTryAdjustingSearch =>
      'Try adjusting your search terms';

  @override
  String get screensMenuAbout => 'About';

  @override
  String get screensMenuAiFeatures => 'AI & Features';

  @override
  String get screensMenuApiKeySettings => 'AI Settings';

  @override
  String get screensMenuAppearance => 'Appearance';

  @override
  String get screensMenuChatAgentOptions => 'Chat Agent Options';

  @override
  String get screensMenuConfigureApiKey =>
      'PlatePal AI (\$2 free/month) or your own API key';

  @override
  String get screensMenuContributors => 'Contributors';

  @override
  String get screensMenuCurrentStats => 'Current Stats';

  @override
  String get screensMenuDark => 'Dark';

  @override
  String get screensMenuDataManagement => 'Data Management';

  @override
  String get screensMenuEditPersonalInfo => 'Edit your personal information';

  @override
  String get screensMenuEnableAgentModeDeepSearch =>
      'Enable agent mode, deep search, and more';

  @override
  String get screensMenuExportData => 'Export Data';

  @override
  String get screensMenuExportMealData => 'Export your meal data';

  @override
  String get screensMenuImportData => 'Import Data';

  @override
  String get screensMenuImportMealDataBackup => 'Import meal data from backup';

  @override
  String get screensMenuInformation => 'Information';

  @override
  String get screensMenuLanguage => 'Language';

  @override
  String get screensMenuSystemDefault => 'System default';

  @override
  String get screensMenuLearnMorePlatePal => 'Learn more about PlatePal';

  @override
  String get screensMenuLight => 'Light';

  @override
  String get screensMenuMadeBy => 'Made by MrLappes';

  @override
  String get screensMenuNutritionGoals => 'Nutrition Goals';

  @override
  String get screensMenuOceanic => 'Oceanic';

  @override
  String get screensMenuForest => 'Forest';

  @override
  String get screensMenuPlatePal => 'PlatePal';

  @override
  String get screensMenuProfile => 'Profile';

  @override
  String get screensMenuSetNutritionTargets =>
      'Set your daily nutrition targets';

  @override
  String get screensMenuSystem => 'System';

  @override
  String get screensMenuTheme => 'Theme';

  @override
  String get screensMenuUserProfile => 'User Profile';

  @override
  String get screensMenuViewContributors => 'View project contributors';

  @override
  String get screensMenuViewStatistics => 'View Statistics';

  @override
  String get screensPrivacyTitle => 'Privacy policy';

  @override
  String get screensPrivacyEffectiveDate => 'Effective date: 2026-12-19';

  @override
  String get screensPrivacyOverviewTitle => 'At a glance';

  @override
  String get screensPrivacyOverviewBody =>
      'PlatePal Tracker is an offline-first nutrition tracker. Local meals and your own API key need no account, and the app has no analytics, advertising, or tracking SDKs. Optional PlatePal accounts, managed AI and online dishes contact our backend only when you choose them; other network features contact their providers when used.';

  @override
  String get screensPrivacyStorageTitle => 'Data on your device';

  @override
  String get screensPrivacyStorageBody =>
      'Dishes, meal logs, profile information (including body measurements), goals, chat history, and settings are stored on your device in SQLite or SharedPreferences. Saved food photos may also be kept in app storage. The API key you enter is stored using the platform\'s secure storage and is never sent to our backend; legacy keys in SharedPreferences are migrated when possible. A PlatePal account session token is also kept in secure storage, and your account email is kept in app preferences.';

  @override
  String get screensPrivacyAiTitle => 'AI chat';

  @override
  String get screensPrivacyAiBody =>
      'AI is optional and asks for your consent before first use, separately for each mode. With PlatePal AI, your messages, meal photos you attach and the profile and meal context needed to answer go to the PlatePal server (hosted by Hostinger in Frankfurt, Germany), then to OpenRouter and a model provider such as Google, which may process them outside the EU. We ask OpenRouter to use only providers that do not store prompts or train on them (data_collection=deny); we store your account email, monthly usage cost and request metadata, not your chat content. With your own API key, your key stays in platform secure storage and your data goes directly from your phone to the provider you chose, under that provider\'s terms; we do not receive those requests. AI answers are generated automatically and may be wrong; they are not medical advice. You can report an answer in the app, and you can withdraw your consent under Legal & privacy at any time. Fill in nutrition with AI sends the dish name, description, ingredient names and servings only when you tap it, and only after you agreed.';

  @override
  String get screensPrivacyAccountTitle =>
      'PlatePal accounts and online dishes';

  @override
  String get screensPrivacyAccountBody =>
      'Using PlatePal AI requires a PlatePal account with your email and password; optional online dishes use the same email across PlatePal apps. On our backend we store your email, a password hash, session tokens and monthly AI usage cost; cloud dish contents are encrypted at rest with AES-256-GCM. Passwords are hashed, never stored in plain text. Your own API key is never sent to or stored on our server. Dishes are uploaded only when you turn on online sync for your account; turning it off removes your online dishes and shares from the server. Sharing a dish sends it to the account with the email you enter. You can change your password, request an email reset when email delivery is configured, or delete your account in the app. Account deletion removes the account, online dishes, shares and AI usage history. If you connect a PlatePal account, our server keeps a pseudonymous reference to it (no name or email) and the plates you send to your inbox for 30 days or until you add or remove them; disconnecting deletes both. On Android, Google Play Integrity may check on sign-in and PlatePal AI that the request comes from the genuine app: Google Play services creates a token on your device, our server sends it to Google to be checked and does not store the result.';

  @override
  String get screensPrivacyFoodFactsTitle => 'Open Food Facts';

  @override
  String get screensPrivacyFoodFactsBody =>
      'When you search for food or scan a barcode, the app sends your search text or barcode number and selected filters to world.openfoodfacts.org. Product information and images can be downloaded from Open Food Facts.';

  @override
  String get screensPrivacyHealthTitle => 'Health Connect and Apple Health';

  @override
  String get screensPrivacyHealthBody =>
      'With your permission, the app reads calories burned (total and active on Android, active and basal on iOS) from Health Connect or Apple Health and writes nutrition for meals you log to that service. Readings are cached on this device and used for in-app energy and goal calculations; the app does not include Health readings in AI requests or send them to a developer server. Health Connect and Apple Health control their own stored records. Disconnect health data in Health settings or under Legal and privacy: the app then stops all reads and writes, deletes its cached readings and withdraws the permission (on iOS you remove access in the Health app).';

  @override
  String get screensPrivacyExternalTitle => 'External links and images';

  @override
  String get screensPrivacyExternalBody =>
      'The Contributors screen loads avatar images from GitHub\'s avatars.githubusercontent.com. Opening GitHub, the online policy, other external websites, or remote product images contacts those services, which may see your IP address and process requests under their own policies.';

  @override
  String get screensPrivacyExportTitle => 'Export and import';

  @override
  String get screensPrivacyExportBody =>
      'Export files (JSON, CSV, or a ZIP full backup that also contains your dish photos) are created locally when you choose to export; you can share them using your device. Import reads a file you choose and creates a local pre-import backup first, unless you explicitly continue when backup creation fails. Nothing is uploaded to us. If you turn on automatic backup, the app also writes full ZIP backups to a folder you choose (or to app storage) when one is due and keeps the newest five. Links from the PlatePal app only fill in a new dish form; nothing is saved until you save it.';

  @override
  String get screensPrivacyBackupTitle => 'Android backup';

  @override
  String get screensPrivacyBackupBody =>
      'Android cloud backup does not include the app\'s database, preferences (which hold your chat history and cached Health calorie readings) or files, and the secure-storage files with your API key and session token are always excluded. Android\'s device-to-device transfer may still move the database and preferences to a new phone during a phone upgrade. Use the app\'s own export or backup to keep a copy.';

  @override
  String get screensPrivacyDeletionTitle => 'Delete your data';

  @override
  String get screensPrivacyDeletionBody =>
      'In Profile, Reset App deletes the SQLite database, SharedPreferences, and saved API key on this device. Uninstalling removes app-private data. Reset does not remove saved images, exported or pre-import backup files, copies shared elsewhere, Health Connect or Apple Health records already written, or system backups; remove those separately where applicable. Reset also does not delete your PlatePal account, online dishes stored on our server or AI usage history; use Delete account in the app to remove them, or contact us if you cannot sign in.';

  @override
  String get screensPrivacyChildrenTitle => 'Children';

  @override
  String get screensPrivacyChildrenBody =>
      'The local food diary works for everyone without an account. Creating an account and using PlatePal AI need you to be 16 or older, or to have your parents\' agreement; the app asks you to confirm this and does not verify your age. Parents and guardians are welcome to supervise use, especially before enabling external services or sharing sensitive information.';

  @override
  String get screensPrivacyChangesTitle => 'Changes to this policy';

  @override
  String get screensPrivacyChangesBody =>
      'We may update this policy when the app changes. The effective date above shows when this version took effect; review the current policy in the app or GitHub repository.';

  @override
  String get screensPrivacyContactTitle => 'Contact';

  @override
  String get screensPrivacyContactBody =>
      'For privacy questions, email info@plate-pal.de or open a GitHub issue at github.com/MrLappes/platepal-tracker-flutter/issues. We cannot access data kept only on your device; use the app and platform controls above to delete it. For account or online-dish deletion, contact us at the address above.';

  @override
  String get screensPrivacyMenuSubtitle =>
      'What leaves the device and how to control your data';

  @override
  String get screensPrivacyViewOnline => 'View online';

  @override
  String get screensPrivacyLinkError => 'Could not open the privacy policy.';

  @override
  String get screensSettingsAboutAboutAppTitle => 'About the App';

  @override
  String get screensSettingsAboutAboutDescription =>
      'PlatePal Tracker was created to provide a privacy-focused, open-source alternative to expensive nutrition tracking apps. We believe in putting control in your hands: no subscriptions, no ads, and your data stays on your device unless you choose an online feature.';

  @override
  String get screensSettingsAboutAppMotto =>
      'Made by gym guys for gym guys that hate paid apps';

  @override
  String get screensSettingsAboutDataStaysOnDevice =>
      'Your data stays on your device';

  @override
  String get screensSettingsAboutFreeOpenSource => '100% free and open source';

  @override
  String get screensSettingsAboutGithubRepository =>
      'github.com/MrLappes/platepal-tracker-flutter';

  @override
  String get screensSettingsAboutUseOwnAiKey =>
      'Use your own AI key for full control';

  @override
  String get screensSettingsAboutWebsite => 'plate-pal.de';

  @override
  String get screensSettingsAboutWhyPlatePal => 'Why PlatePal?';

  @override
  String get screensSettingsApiKeySettingsAboutOpenAiApiKey =>
      'About OpenAI API Key';

  @override
  String get screensSettingsApiKeySettingsAiFeaturesEnabled =>
      'AI features are enabled';

  @override
  String get screensSettingsApiKeySettingsApiKeyBulletPoints =>
      '• Get your API key from platform.openai.com\n• Your key is stored locally on your device\n• Usage charges apply directly to your OpenAI account';

  @override
  String get screensSettingsApiKeySettingsApiKeyConfigured =>
      'API Key Configured';

  @override
  String get screensSettingsApiKeySettingsApiKeyDescription =>
      'To use AI features like meal analysis and suggestions, you need to provide your own OpenAI API key. This ensures your data stays private and you have full control.';

  @override
  String get screensSettingsApiKeySettingsApiKeyHelperText =>
      'Enter your OpenAI API key or leave empty to disable AI features';

  @override
  String get screensSettingsApiKeySettingsApiKeyMustStartWith =>
      'API key must start with \"sk-\"';

  @override
  String get screensSettingsApiKeySettingsApiKeyPlaceholder => 'sk-...';

  @override
  String get screensSettingsApiKeySettingsApiKeyRemovedSuccessfully =>
      'API key removed successfully';

  @override
  String get screensSettingsApiKeySettingsApiKeySavedSuccessfully =>
      'API key saved successfully';

  @override
  String get screensSettingsApiKeySettingsApiKeyTestWarning =>
      'Your API key will be tested with a small request to verify it works. The key is only stored on your device and never sent to our servers';

  @override
  String get screensSettingsApiKeySettingsApiKeyTooShort =>
      'API key appears to be too short';

  @override
  String get screensSettingsApiKeySettingsClipboardEmpty =>
      'Clipboard is empty';

  @override
  String get screensSettingsApiKeySettingsCouldNotLoadModels =>
      'Could not load available models. Using default model list';

  @override
  String get screensSettingsApiKeySettingsFailedToAccessClipboard =>
      'Failed to access clipboard';

  @override
  String get screensSettingsApiKeySettingsFailedToLoadApiKey =>
      'Failed to load API key';

  @override
  String get screensSettingsApiKeySettingsFailedToRemoveApiKey =>
      'Failed to remove API key';

  @override
  String get screensSettingsApiKeySettingsInvalidBaseUrl =>
      'Base URL must start with https:// (http:// is only allowed for localhost)';

  @override
  String get screensSettingsApiKeySettingsGetApiKeyFromOpenAi =>
      'Get API Key from OpenAI';

  @override
  String get screensSettingsApiKeySettingsGpt35ModelsInfo =>
      'GPT-3.5 models are more cost-effective for basic analysis';

  @override
  String get screensSettingsApiKeySettingsGpt4ModelsInfo =>
      'GPT-4 models provide the best analysis but cost more';

  @override
  String get screensSettingsApiKeySettingsLinkError =>
      'An error occurred opening the link';

  @override
  String get screensSettingsApiKeySettingsOpenAiApiKey => 'OpenAI API Key';

  @override
  String get screensSettingsApiKeySettingsPastedFromClipboard =>
      'Pasted from clipboard';

  @override
  String get screensSettingsApiKeySettingsPasteFromClipboard =>
      'Paste from Clipboard';

  @override
  String get screensSettingsApiKeySettingsRemove => 'Remove';

  @override
  String get screensSettingsApiKeySettingsRemoveApiKey => 'Remove API Key';

  @override
  String get screensSettingsApiKeySettingsShowKey => 'Show API key';

  @override
  String get screensSettingsApiKeySettingsHideKey => 'Hide API key';

  @override
  String get screensSettingsApiKeySettingsDeleteKey => 'Delete API key';

  @override
  String get screensSettingsApiKeySettingsRemoveApiKeyConfirmation =>
      'Are you sure you want to remove your API key? This will disable AI features.';

  @override
  String get screensSettingsApiKeySettingsSelectModel => 'Select Model';

  @override
  String get screensSettingsApiKeySettingsTestAndSaveApiKey =>
      'Test & Save API Key';

  @override
  String get screensSettingsApiKeySettingsTestingApiKey => 'Testing API key...';

  @override
  String get screensSettingsApiKeySettingsUpdateApiKey => 'Update API Key';

  @override
  String get screensSettingsApiKeySettingsApiMode => 'API Mode';

  @override
  String get screensSettingsApiKeySettingsCompatibleApi =>
      'OpenAI Compatible API';

  @override
  String get screensSettingsApiKeySettingsUsingCustomEndpoint =>
      'Using custom OpenAI-compatible API endpoint';

  @override
  String get screensSettingsApiKeySettingsUsingOfficialApi =>
      'Using official OpenAI API';

  @override
  String get screensSettingsApiKeySettingsBaseUrl => 'Base URL';

  @override
  String get screensSettingsApiKeySettingsBaseUrlHelper =>
      'Enter the base URL for your OpenAI-compatible API';

  @override
  String get screensSettingsApiKeySettingsBaseUrlRequired =>
      'Base URL is required for compatibility mode';

  @override
  String get screensSettingsApiKeySettingsApiKeyGeneric => 'API Key';

  @override
  String get screensSettingsApiKeySettingsCompatibilityKeyHelper =>
      'Enter your API key or leave empty to disable AI features';

  @override
  String get screensSettingsApiKeySettingsCompatibilityKeyRequired =>
      'API key is required for compatibility mode';

  @override
  String get screensSettingsApiKeySettingsCompatibilityKeyTooShort =>
      'API key seems too short';

  @override
  String get screensSettingsApiKeySettingsModelName => 'Model Name';

  @override
  String get screensSettingsApiKeySettingsModelNameHelper =>
      'Enter the exact model name supported by your API';

  @override
  String get screensSettingsApiKeySettingsModelNameRequired =>
      'Model name is required for compatibility mode';

  @override
  String get screensSettingsChatAgentSettingsChatAgentDeepSearchSubtitle =>
      'Allow the agent to use deep search for more accurate answers';

  @override
  String get screensSettingsChatAgentSettingsChatAgentDeepSearchTitle =>
      'Enable Deep Search';

  @override
  String get screensSettingsChatAgentSettingsChatAgentEnableSubtitle =>
      'Use the multi-step agent pipeline for chat';

  @override
  String get screensSettingsChatAgentSettingsChatAgentEnableTitle =>
      'Enable Agent Mode';

  @override
  String get screensSettingsChatAgentSettingsChatAgentInfoDescription =>
      'Agent mode enables PlatePal\'s advanced multi-step reasoning pipeline for chat. This allows the assistant to analyze your query, gather context, and provide more accurate, explainable answers. Deep Search lets the agent use more data for even better results.';

  @override
  String get screensSettingsChatAgentSettingsChatAgentInfoTitle =>
      'What is Agent Mode?';

  @override
  String get screensSettingsChatAgentSettingsChatAgentSettingsTitle =>
      'Chat Agent Settings';

  @override
  String get screensSettingsChatAgentSettingsChatSettingsSaved =>
      'Chat settings saved successfully';

  @override
  String get screensSettingsChatAgentSettingsSaveFailed =>
      'Failed to save chat settings';

  @override
  String screensSettingsContributorsOpenGitHubProfile(String name) {
    return 'Open $name on GitHub';
  }

  @override
  String get screensSettingsContributorsContributorsThankYou =>
      'Thanks to everyone who has contributed to making PlatePal Tracker possible!';

  @override
  String get screensSettingsContributorsOpenSourceMessage =>
      'PlatePal Tracker is open source - join us on GitHub!';

  @override
  String get screensSettingsExportDataAllData => 'All Data';

  @override
  String get screensSettingsExportDataDishes => 'Dishes';

  @override
  String get screensSettingsExportDataExportAsCsv => 'Export as CSV';

  @override
  String get screensSettingsExportDataExportAsJson => 'Export as JSON';

  @override
  String screensSettingsExportDataExportedItemsCount(int count) {
    return 'Exported $count items';
  }

  @override
  String get screensSettingsExportDataExportProgress => 'Exporting data...';

  @override
  String get screensSettingsExportDataMealLogs => 'Meal Logs';

  @override
  String get screensSettingsExportDataNutritionGoalsData => 'Nutrition Goals';

  @override
  String get screensSettingsExportDataSelectDataToExport =>
      'Select data to export';

  @override
  String get screensSettingsExportDataUserProfiles => 'User Profiles';

  @override
  String get screensSettingsImportDataHowToHandleDuplicates =>
      'How to handle duplicates?';

  @override
  String screensSettingsImportDataImportedItemsCount(int count) {
    return 'Imported $count items';
  }

  @override
  String get screensSettingsImportDataImportFailed => 'Import failed';

  @override
  String get screensSettingsImportDataImportFromFile => 'Import from File';

  @override
  String get screensSettingsImportDataImportProgress => 'Importing data...';

  @override
  String get screensSettingsImportDataMergeDuplicates => 'Merge Duplicates';

  @override
  String get screensSettingsImportDataOverwriteDuplicates =>
      'Overwrite Duplicates';

  @override
  String get screensSettingsImportDataSelectDataToImport =>
      'Select data to import';

  @override
  String get screensSettingsImportDataSelectFile => 'Select File';

  @override
  String get screensSettingsImportDataSkipDuplicates => 'Skip Duplicates';

  @override
  String get screensSettingsExportDataPreparing => 'Preparing your data...';

  @override
  String get screensSettingsExportDataPreview => 'Export preview';

  @override
  String screensSettingsExportDataFormatLabel(String format) {
    return 'Format: $format';
  }

  @override
  String screensSettingsExportDataTypesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count types',
      one: '1 type',
    );
    return 'Selected data types: $_temp0';
  }

  @override
  String get screensSettingsExportDataReady => 'Ready to export';

  @override
  String get screensSettingsExportDataDishesDescription =>
      'Your saved recipes and dishes';

  @override
  String get screensSettingsExportDataMealLogsDescription =>
      'Your meal history and nutrition logs';

  @override
  String get screensSettingsExportDataUserProfilesDescription =>
      'User profile and preferences';

  @override
  String get screensSettingsExportDataIngredientsDescription =>
      'Ingredient database';

  @override
  String get screensSettingsExportDataFitnessGoalsDescription =>
      'Fitness and nutrition goals';

  @override
  String get screensSettingsExportDataAllDataDescription =>
      'Export all your data';

  @override
  String get screensSettingsExportDataFormatTitle => 'Export format';

  @override
  String get screensSettingsExportDataJsonDescription =>
      'Structured format, best for backups';

  @override
  String get screensSettingsExportDataCsvDescription =>
      'ZIP of spreadsheet files (CSV) for Excel, Numbers or Sheets, one per kind of data';

  @override
  String get screensSettingsExportDataError => 'Export error';

  @override
  String get screensSettingsExportDataResults => 'Export results';

  @override
  String screensSettingsExportDataFileLabel(String fileName) {
    return 'File: $fileName';
  }

  @override
  String screensSettingsExportDataLocationLabel(String path) {
    return 'Location: $path';
  }

  @override
  String get screensSettingsExportDataItemsExported => 'Items exported:';

  @override
  String get screensSettingsExportDataShare => 'Share';

  @override
  String get screensSettingsExportDataShowFileLocation => 'Show file location';

  @override
  String get screensSettingsExportDataLocationTitle => 'Export location';

  @override
  String get screensSettingsExportDataLocationDescription =>
      'Your exported file is located at:';

  @override
  String get screensSettingsExportDataNoFileToShare =>
      'No file to share. Export your data first.';

  @override
  String get screensSettingsExportDataFileNotFound =>
      'Export file not found. Export your data again.';

  @override
  String screensSettingsExportDataShareFailed(String error) {
    return 'Could not share file: $error';
  }

  @override
  String screensSettingsExportDataShareText(String fileName) {
    return 'PlatePal data export - $fileName';
  }

  @override
  String get screensSettingsExportDataShareSubject => 'PlatePal data export';

  @override
  String screensSettingsExportDataFailedDetail(String error) {
    return 'Export failed: $error';
  }

  @override
  String get screensSettingsExportDataSectionFailed =>
      'Could not export the selected data. No file was created. Please try again.';

  @override
  String get screensSettingsExportDataWriteFailed =>
      'Could not save the export file. Please try again.';

  @override
  String get screensSettingsExportDataShareProblem =>
      'Could not share the file. Please try again.';

  @override
  String get screensSettingsImportDataRestoring => 'Restoring from backup...';

  @override
  String screensSettingsImportDataProcessingItems(int current, int total) {
    return 'Processing $current of $total items';
  }

  @override
  String screensSettingsImportDataCurrentType(String type) {
    return 'Current: $type';
  }

  @override
  String get screensSettingsImportDataUndoing => 'Undoing the last import...';

  @override
  String get screensSettingsImportDataFileSelection => 'File selection';

  @override
  String get screensSettingsImportDataRemoveFile => 'Remove selected file';

  @override
  String get screensSettingsImportDataChangeFile => 'Change file';

  @override
  String get screensSettingsImportDataSupportedFormats =>
      'Supported formats: JSON, CSV, ZIP (full backup)';

  @override
  String get screensSettingsImportDataAllDataDescription =>
      'Import everything from the file';

  @override
  String get screensSettingsImportDataSkipDescription =>
      'Keep existing data; skip imported duplicates';

  @override
  String get screensSettingsImportDataOverwriteDescription =>
      'Replace existing data with imported data';

  @override
  String get screensSettingsImportDataAdvancedOptions => 'Advanced options';

  @override
  String get screensSettingsImportDataIssues => 'Import issues';

  @override
  String get screensSettingsImportDataDetailedErrors => 'Detailed errors:';

  @override
  String get screensSettingsImportDataTechnicalDetails =>
      'File and row details (may appear in English):';

  @override
  String get screensSettingsImportDataResults => 'Import results';

  @override
  String get screensSettingsImportDataPartialResults =>
      'Import completed with skipped items';

  @override
  String screensSettingsImportDataImportedSkipped(int imported, int skipped) {
    return 'Imported $imported, skipped $skipped';
  }

  @override
  String get screensSettingsImportDataShowReasons => 'Show reasons';

  @override
  String screensSettingsImportDataMoreReasons(int count) {
    return '…and $count more';
  }

  @override
  String screensSettingsImportDataFailedSection(String section) {
    return 'Failed section: $section';
  }

  @override
  String get screensSettingsImportDataConfirmTitle => 'Confirm import';

  @override
  String get screensSettingsImportDataSelectedSections => 'Selected sections:';

  @override
  String screensSettingsImportDataDuplicatesLabel(String strategy) {
    return 'Duplicates: $strategy';
  }

  @override
  String get screensSettingsImportDataConfirmAction => 'Import';

  @override
  String get screensSettingsImportDataBackupFailedTitle => 'Backup failed';

  @override
  String get screensSettingsImportDataBackupFailedDescription =>
      'The automatic backup could not be created. Continue importing without a backup?';

  @override
  String get screensSettingsImportDataContinueWithoutBackup =>
      'Continue without backup';

  @override
  String screensSettingsImportDataFileSelectionFailed(String error) {
    return 'Error selecting file: $error';
  }

  @override
  String screensSettingsImportDataCompletedWithErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import completed with $count errors',
      one: 'Import completed with 1 error',
    );
    return '$_temp0';
  }

  @override
  String screensSettingsImportDataFailedDetail(String error) {
    return 'Import failed: $error';
  }

  @override
  String get screensSettingsImportDataBackupAvailable => 'Backup available';

  @override
  String get screensSettingsImportDataBackupAvailableDescription =>
      'A backup from your last import is available.';

  @override
  String screensSettingsImportDataBackupCreated(String date) {
    return 'Created: $date';
  }

  @override
  String screensSettingsImportDataBackupSize(String size) {
    return 'Size: $size KB';
  }

  @override
  String get screensSettingsImportDataUndoLastImport => 'Undo last import';

  @override
  String screensSettingsImportDataMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String screensSettingsImportDataHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String screensSettingsImportDataDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get screensSettingsImportDataRestoreTitle => 'Restore from backup';

  @override
  String get screensSettingsImportDataRestoreWarning =>
      'This will restore your data to the state before the last import. All changes made since then will be lost. Are you sure?';

  @override
  String get screensSettingsImportDataRestoreAction => 'Restore';

  @override
  String get screensSettingsImportDataRestoreSuccess =>
      'Successfully restored from backup!';

  @override
  String screensSettingsImportDataRestoreFailedDetail(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get screensSettingsImportDataFileMissing =>
      'Import file not found. Select it again.';

  @override
  String screensSettingsImportDataFileTooLarge(int maxSize) {
    return 'This file is too large. Select a file of at most $maxSize MB.';
  }

  @override
  String get screensSettingsImportDataInvalidJson =>
      'This file is not valid JSON. Check it and try again.';

  @override
  String get screensSettingsImportDataUnsupportedFormat =>
      'Unsupported file format. Select a JSON, CSV or ZIP file.';

  @override
  String get screensSettingsImportDataInvalidData =>
      'The file contains invalid data. Check the details and try again.';

  @override
  String get screensSettingsImportDataFileSelectionProblem =>
      'Could not select a file. Please try again.';

  @override
  String get screensSettingsImportDataBackupMissing =>
      'No backup was found to restore.';

  @override
  String get screensSettingsImportDataBackupUnreadable =>
      'The backup could not be read. Nothing was changed.';

  @override
  String get screensSettingsImportDataSnapshotFailed =>
      'Could not protect your current data. Nothing was changed.';

  @override
  String get screensSettingsImportDataRestoreProblem =>
      'Could not restore your backup. Check your data before trying again.';

  @override
  String get screensSettingsImportDataRestoreRolledBack =>
      'Restore failed, but your previous data was left unchanged.';

  @override
  String screensSettingsImportDataRestoreCopySaved(String path) {
    return 'Restore failed and your previous data may be incomplete. A recovery copy is saved at $path.';
  }

  @override
  String get screensSettingsImportProfileCompletionActivityLevel =>
      'Activity Level';

  @override
  String get screensSettingsImportProfileCompletionAge => 'Age';

  @override
  String get screensSettingsImportProfileCompletionAgeRange =>
      'Age must be between 13 and 120';

  @override
  String get screensSettingsImportProfileCompletionBuildMuscle =>
      'Build Muscle';

  @override
  String get screensSettingsImportProfileCompletionExtraActive =>
      'Extra Active';

  @override
  String get screensSettingsImportProfileCompletionFemale => 'Female';

  @override
  String get screensSettingsImportProfileCompletionFitnessGoal =>
      'Fitness Goal';

  @override
  String get screensSettingsImportProfileCompletionGainWeight => 'Gain Weight';

  @override
  String get screensSettingsImportProfileCompletionGender => 'Gender';

  @override
  String get screensSettingsImportProfileCompletionHeight => 'Height';

  @override
  String get screensSettingsImportProfileCompletionHeightRange =>
      'Height must be between 100-250 cm';

  @override
  String get screensSettingsImportProfileCompletionImperial =>
      'Imperial (lb, ft)';

  @override
  String get screensSettingsImportProfileCompletionLightlyActive =>
      'Lightly Active';

  @override
  String get screensSettingsImportProfileCompletionLoseWeight => 'Lose Weight';

  @override
  String get screensSettingsImportProfileCompletionMaintainWeight =>
      'Maintain Weight';

  @override
  String get screensSettingsImportProfileCompletionMale => 'Male';

  @override
  String get screensSettingsImportProfileCompletionMetric => 'Metric (kg, cm)';

  @override
  String get screensSettingsImportProfileCompletionModeratelyActive =>
      'Moderately Active';

  @override
  String get screensSettingsImportProfileCompletionName => 'Name';

  @override
  String get screensSettingsImportProfileCompletionOther => 'Other';

  @override
  String get screensSettingsImportProfileCompletionPersonalInformation =>
      'Personal Information';

  @override
  String get screensSettingsImportProfileCompletionPreferences => 'Preferences';

  @override
  String get screensSettingsImportProfileCompletionSedentary => 'Sedentary';

  @override
  String get screensSettingsImportProfileCompletionUnitSystem => 'Unit System';

  @override
  String get screensSettingsImportProfileCompletionVeryActive => 'Very Active';

  @override
  String get screensSettingsImportProfileCompletionWeight => 'Weight';

  @override
  String get screensSettingsImportProfileCompletionWeightRange =>
      'Weight must be between 30-300 kg';

  @override
  String get screensSettingsMacroCustomizationDiscardChanges =>
      'Discard Changes';

  @override
  String get screensSettingsMacroCustomizationMacroCustomization =>
      'Macro Customization';

  @override
  String get screensSettingsMacroCustomizationMacroCustomizationInfo =>
      'Customize your macro targets. All percentages must add up to 100%.';

  @override
  String get screensSettingsMacroCustomizationMacroTargetsUpdated =>
      'Macro targets updated successfully';

  @override
  String get screensSettingsMacroCustomizationResetToDefaults =>
      'Reset to Defaults';

  @override
  String get screensSettingsMacroCustomizationSaveChanges => 'Save Changes';

  @override
  String get screensSettingsMacroCustomizationUnsavedChanges =>
      'Unsaved Changes';

  @override
  String get screensSettingsMacroCustomizationUnsavedChangesMessage =>
      'You have unsaved changes. Do you want to save them before leaving?';

  @override
  String get screensSettingsProfileSettingsAnalyzeTargets => 'Analyze Targets';

  @override
  String get screensSettingsProfileSettingsBmi => 'BMI';

  @override
  String get screensSettingsProfileSettingsConnectToHealth =>
      'Connect to Health';

  @override
  String get screensSettingsProfileSettingsDangerZone => 'Danger Zone';

  @override
  String get screensSettingsProfileSettingsDisconnectHealth =>
      'Disconnect Health';

  @override
  String get screensSettingsProfileSettingsFitnessGoals => 'Fitness Goals';

  @override
  String get screensSettingsProfileSettingsHealthConnected =>
      'Health data connected';

  @override
  String get screensSettingsProfileSettingsHealthDataSync => 'Health Data Sync';

  @override
  String get screensSettingsProfileSettingsHealthDisconnected =>
      'Health data not connected';

  @override
  String get screensSettingsProfileSettingsHealthNotAvailable =>
      'Health Data Not Available';

  @override
  String get screensSettingsProfileSettingsHealthNotAvailableMessage =>
      'Health data is not available on this device. Make sure you have Health Connect (Android) or Health app (iOS) installed and configured.';

  @override
  String get screensSettingsProfileSettingsHealthPermissionDenied =>
      'Health Permission Denied';

  @override
  String get screensSettingsProfileSettingsHealthPermissionDeniedMessage =>
      'To sync your health data, PlatePal needs access to your health information. You can grant permissions in your phone\'s settings.';

  @override
  String get screensSettingsProfileSettingsHealthSyncFailed =>
      'Failed to sync health data';

  @override
  String get screensSettingsProfileSettingsHealthSyncSuccess =>
      'Health data synced successfully';

  @override
  String get screensSettingsProfileSettingsProfileSettings =>
      'Profile Settings';

  @override
  String get screensSettingsProfileSettingsProfileUpdated =>
      'Profile updated successfully';

  @override
  String get screensSettingsProfileSettingsResetApp => 'Reset App';

  @override
  String get screensSettingsProfileSettingsResetAppCancel => 'Cancel';

  @override
  String get screensSettingsProfileSettingsResetAppConfirm =>
      'Yes, Delete Everything';

  @override
  String get screensSettingsProfileSettingsResetAppDescription =>
      'This will permanently delete ALL your data including:\n\n• Your profile information\n• All meal logs and nutrition data\n• All preferences and settings\n• All stored information\n\nThis action cannot be undone. Are you sure you want to continue?';

  @override
  String get screensSettingsProfileSettingsResetAppError =>
      'Failed to reset application data';

  @override
  String get screensSettingsProfileSettingsResetAppSuccess =>
      'Application data has been reset successfully';

  @override
  String get screensSettingsProfileSettingsResetAppTitle =>
      'Reset Application Data';

  @override
  String get screensSettingsProfileSettingsSyncHealthData => 'Sync Health Data';

  @override
  String get screensSettingsProfileSettingsTargetWeight => 'Target Weight';

  @override
  String get screensSettingsStatisticsAllTime => 'All Time';

  @override
  String get screensSettingsStatisticsBmiHistory => 'BMI History';

  @override
  String get screensSettingsStatisticsBmiNormal => 'Normal';

  @override
  String get screensSettingsStatisticsBmiObese => 'Obese';

  @override
  String get screensSettingsStatisticsBmiOverweight => 'Overweight';

  @override
  String get screensSettingsStatisticsBmiStatsTip =>
      'Body Mass Index (BMI) is calculated from your weight and height measurements.';

  @override
  String get screensSettingsStatisticsBmiUnderweight => 'Underweight';

  @override
  String get screensSettingsStatisticsBodyFat => 'Body Fat';

  @override
  String get screensSettingsStatisticsBodyFatHistory => 'Body Fat History';

  @override
  String get screensSettingsStatisticsBodyFatStatsTip =>
      'Body fat percentage helps track your body composition beyond just weight.';

  @override
  String get screensSettingsStatisticsBulking => 'Bulking';

  @override
  String get screensSettingsStatisticsCalorieBalanceTip =>
      'Track your actual calorie balance using health data. Green = maintenance, Blue = deficit, Orange = surplus.';

  @override
  String get screensSettingsStatisticsCalorieBalanceTitle =>
      'Calorie Balance (Intake vs Expenditure)';

  @override
  String get screensSettingsStatisticsCalorieIntakeHistory =>
      'Calorie Intake vs Maintenance';

  @override
  String get screensSettingsStatisticsCalorieStatsTip =>
      'Compare your daily calorie intake to your maintenance calories. Green indicates maintenance, blue is cutting phase, orange is bulking phase.';

  @override
  String get screensSettingsStatisticsCannotCalculateBmiFromData =>
      'Cannot calculate BMI from available data';

  @override
  String get screensSettingsStatisticsCutting => 'Cutting';

  @override
  String get screensSettingsStatisticsErrorLoadingData => 'Error loading data';

  @override
  String get screensSettingsStatisticsLoadFailedHint =>
      'Could not load your statistics. Please try again.';

  @override
  String get screensSettingsStatisticsEstimatedBalance => 'Estimated Balance';

  @override
  String get screensSettingsStatisticsExtremeDeficitWarning =>
      'Warning: Frequent extreme calorie deficits may slow metabolism and cause muscle loss.';

  @override
  String get screensSettingsStatisticsGenerateTestData => 'Generate Test Data';

  @override
  String get screensSettingsStatisticsHealthDataActive =>
      'Using your health app data to provide more accurate deficit/surplus analysis.';

  @override
  String screensSettingsStatisticsHealthDataAlert(String days) {
    return 'Health Data Alert: $days day(s) with very large calorie deficits (>1000 cal) based on actual expenditure.';
  }

  @override
  String get screensSettingsStatisticsHealthDataInactive =>
      'Enable health data sync in Profile Settings for more accurate analysis.';

  @override
  String get screensSettingsStatisticsHealthDataIntegration =>
      'Health Data Integration';

  @override
  String screensSettingsStatisticsInconsistentDeficitWarning(String variance) {
    return 'Warning: Your calorie deficit varies significantly day-to-day (variance: $variance cal). Consider more consistent intake.';
  }

  @override
  String get screensSettingsStatisticsLastMonth => 'Last Month';

  @override
  String get screensSettingsStatisticsLastSixMonths => 'Last 6 Months';

  @override
  String get screensSettingsStatisticsLastThreeMonths => 'Last 3 Months';

  @override
  String get screensSettingsStatisticsLastWeek => 'Last Week';

  @override
  String get screensSettingsStatisticsLastYear => 'Last Year';

  @override
  String get screensSettingsStatisticsMaintenance => 'Maintenance';

  @override
  String get screensSettingsStatisticsNoBmiDataAvailable =>
      'No BMI data available';

  @override
  String get screensSettingsStatisticsNoBodyFatDataAvailable =>
      'No body fat data available';

  @override
  String get screensSettingsStatisticsNoCalorieDataAvailable =>
      'No calorie data available';

  @override
  String get screensSettingsStatisticsNotEnoughDataTitle => 'Not Enough Data';

  @override
  String get screensSettingsStatisticsNoWeightDataAvailable =>
      'No weight data available';

  @override
  String get screensSettingsStatisticsPhaseAnalysis => 'Phase Analysis';

  @override
  String get screensSettingsStatisticsRealData => 'Real Data';

  @override
  String get screensSettingsStatisticsRefresh => 'Refresh';

  @override
  String get screensSettingsStatisticsStatistics => 'Statistics';

  @override
  String get screensSettingsStatisticsStatisticsEmptyDescription =>
      'I need a few more days for a chart: at least 4 weight entries. Check back soon.';

  @override
  String get screensSettingsStatisticsTestDataDescription =>
      'For demonstration purposes, you can generate sample data to see how the statistics look.';

  @override
  String get screensSettingsStatisticsTimeRange => 'Time Range';

  @override
  String get screensSettingsStatisticsTryAgain => 'Try Again';

  @override
  String get screensSettingsStatisticsUpdateMetricsNow => 'Update Metrics Now';

  @override
  String screensSettingsStatisticsVeryHighCalorieNotice(String days) {
    return 'Notice: $days day(s) with very high calorie intake (>1000 cal above maintenance).';
  }

  @override
  String screensSettingsStatisticsVeryLowCalorieWarning(String days) {
    return 'Warning: $days day(s) with extremely low calorie intake (<1000 cal). This may be unhealthy.';
  }

  @override
  String get screensSettingsStatisticsVsExpenditure => 'vs expenditure';

  @override
  String get screensSettingsStatisticsWeeklyAverage => 'Weekly Average';

  @override
  String get screensSettingsStatisticsWeightHistory => 'Weight History';

  @override
  String get screensSettingsStatisticsWeightStatsTip =>
      'The graph shows median weekly weight to account for daily fluctuations due to water weight.';

  @override
  String utilsLinkHandlerCouldNotOpenUrl(String url) {
    return 'Could not open $url';
  }

  @override
  String get utilsLinkHandlerNotAvailable => 'Not available';

  @override
  String get utilsLinkHandlerOpeningLink => 'Opening Buy Me Creatine page...';

  @override
  String get screensSettingsIndustrialSystemInfo => 'SYSTEM INFO //';

  @override
  String get screensSettingsIndustrialProjectSchematics => 'PROJECT SCHEMATICS';

  @override
  String get screensSettingsIndustrialNetworkLinks => 'NETWORK_LINKS';

  @override
  String get screensSettingsIndustrialNetworkOperatives => 'NETWORK OPERATIVES';

  @override
  String get screensSettingsIndustrialSourceRepository => 'SOURCE REPOSITORY';

  @override
  String get screensSettingsIndustrialOfficialDomain => 'OFFICIAL DOMAIN';

  @override
  String get screensSettingsIndustrialWantToContribute => 'WANT TO CONTRIBUTE?';

  @override
  String get screensSettingsIndustrialSourceCode => 'SOURCE_CODE';

  @override
  String screensSettingsIndustrialStableBuild(Object version) {
    return 'STABLE_BUILD_$version';
  }

  @override
  String get screensSettingsContributorsHansRole =>
      'AI Co-pilot & Resident Hacker';

  @override
  String get screensSettingsContributorsHansDesc =>
      'Automating the grind and keeping the telemetry crisp. Cyber-minimalism architect.';

  @override
  String get screensSettingsContributorsMrLappesRole => 'Creator & Developer';

  @override
  String get screensSettingsContributorsMrLappesDesc =>
      'Created PlatePal Tracker with the vision of making a free, privacy-focused nutrition app for everyone.';

  @override
  String get screensSettingsHealthSettingsTitle => 'HEALTH CONNECT //';

  @override
  String get screensSettingsHealthSettingsConnected => 'Connected';

  @override
  String get screensSettingsHealthSettingsNotConnected => 'Not Connected';

  @override
  String screensSettingsHealthSettingsLastSynced(String time) {
    return 'Last synced: $time';
  }

  @override
  String get screensSettingsHealthSettingsNotAvailableOnDevice =>
      'Health Connect is not available on this device.';

  @override
  String get screensSettingsHealthSettingsDisconnectTitle =>
      'Disconnect Health';

  @override
  String get screensSettingsHealthSettingsDisconnectMessage =>
      'This stops reading calories burned and writing meals, deletes PlatePal\'s cached copy of your calories burned and withdraws the permission. Data already in Health Connect or Apple Health is not deleted.';

  @override
  String get screensSettingsHealthSettingsDisconnect => 'Disconnect';

  @override
  String get screensSettingsHealthSettingsDataOverview => 'DATA OVERVIEW';

  @override
  String get screensSettingsHealthSettingsTodaysBurned => 'Today\'s Burned';

  @override
  String get screensSettingsHealthSettingsNoDataYet => 'No data yet';

  @override
  String screensSettingsHealthSettingsDaysCached(int count) {
    return '$count days of data cached';
  }

  @override
  String get screensSettingsHealthSettingsSyncControls => 'SYNC CONTROLS';

  @override
  String get screensSettingsHealthSettingsSyncDescription =>
      'Pulls the latest calories burned data from Health Connect for the past 7 days.';

  @override
  String get screensSettingsHealthSettingsOpenHealthConnect =>
      'Open Health Connect';

  @override
  String get screensSettingsHealthSettingsWriteBehavior => 'WRITE BEHAVIOR';

  @override
  String get screensSettingsHealthSettingsWriteMeals =>
      'Write meals to Health Connect';

  @override
  String get screensSettingsHealthSettingsWriteMealsDescription =>
      'Automatically log nutrition when you save a meal';

  @override
  String get screensSettingsHealthSettingsTargetAnalysis => 'TARGET ANALYSIS';

  @override
  String get screensSettingsHealthSettingsTargetAnalysisDescription =>
      'Compare your calorie expenditure from Health Connect with your current calorie targets to see if adjustments are needed.';

  @override
  String get screensSettingsHealthSettingsCurrentTarget => 'Current Target';

  @override
  String get screensSettingsHealthSettingsAvgExpenditure => 'Avg. Expenditure';

  @override
  String get screensSettingsHealthSettingsSuggestedTarget => 'Suggested Target';

  @override
  String get screensSettingsHealthSettingsDaysAnalyzed => 'Days Analyzed';

  @override
  String get screensSettingsHealthSettingsApply => 'Apply';

  @override
  String screensSettingsHealthSettingsCalorieTargetUpdated(String target) {
    return 'Calorie target updated to $target kcal';
  }

  @override
  String get screensSettingsHealthSettingsCalorieTargetUpdateFailed =>
      'Failed to update calorie target';

  @override
  String screensSettingsHealthSettingsAnalysisFailed(String error) {
    return 'Analysis failed: $error';
  }

  @override
  String get screensSettingsHealthSettingsAboutHealthConnect =>
      'ABOUT HEALTH CONNECT';

  @override
  String get screensSettingsHealthSettingsAboutDescription =>
      'Connect PlatePal to Health Connect (Google Fit) to:';

  @override
  String get screensSettingsHealthSettingsFeatureReadCalories =>
      'Read your actual calories burned from fitness tracking';

  @override
  String get screensSettingsHealthSettingsFeatureWriteMeals =>
      'Automatically write meal nutrition data to Health Connect';

  @override
  String get screensSettingsHealthSettingsFeatureNetBalance =>
      'See accurate net calorie balance (consumed vs burned)';

  @override
  String get screensSettingsHealthSettingsFeatureRecommendations =>
      'Get calorie target recommendations based on real expenditure';

  @override
  String get screensSettingsHealthSettingsAboutNote =>
      'When connected, Health Connect becomes the single source of truth for calories burned — no estimated values.';

  @override
  String get screensSettingsHealthSettingsJustNow => 'Just now';

  @override
  String screensSettingsHealthSettingsMinutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String screensSettingsHealthSettingsHoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String screensSettingsHealthSettingsDaysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get screensMenuHealthAndFitness => 'Health & Fitness';

  @override
  String get screensMenuHealthConnect => 'HEALTH CONNECT';

  @override
  String get screensMenuHealthConnectedSubtitle =>
      'Connected — syncing with Google Fit';

  @override
  String get screensMenuHealthDisconnectedSubtitle =>
      'Sync with Google Fit & Health Connect';

  @override
  String componentsCalendarMacroSummaryBurned(String calories) {
    return '$calories burned';
  }

  @override
  String componentsCalendarMacroSummaryNetCalories(String value) {
    return 'Net: $value';
  }

  @override
  String get componentsCalendarMacroSummaryNoBurnData =>
      'No burn data for this day';

  @override
  String get screensCalendarHealthDeleteWarning =>
      'The nutrition entry in Health Connect will not be removed. You can delete it manually in the Health Connect app.';

  @override
  String get screensSettingsProfileSettingsManageHealthConnect =>
      'Manage Health Connect';

  @override
  String screensSettingsProfileSettingsLastSynced(String time) {
    return 'Last synced: $time';
  }

  @override
  String get servicesChatAgentFallbackParsing =>
      'I apologize, but I\'m having trouble processing your request right now. Could you please try rephrasing your question?';

  @override
  String get servicesChatAgentFallbackCritical =>
      'I\'m experiencing some technical difficulties at the moment. Please try again in a few moments.';

  @override
  String get servicesChatAgentFallbackNetwork =>
      'I\'m having trouble connecting to my knowledge base right now. Please check your internet connection and try again.';

  @override
  String get servicesChatAgentFallbackContext =>
      'Your request contains a lot of information. Could you please break it down into smaller, more specific questions?';

  @override
  String get servicesChatAgentFallbackGeneric =>
      'I apologize, but I encountered an unexpected issue. Please try again.';

  @override
  String get servicesChatAgentFallbackGenerateResponse =>
      'I apologize, but I encountered an issue generating a response. Please try again.';

  @override
  String get servicesChatAgentFallbackTemporaryIssue =>
      'I encountered a temporary issue processing your request. Please try again.';

  @override
  String get servicesChatAgentFallbackRephrase =>
      'I apologize, but I\'m having trouble with that request. Could you try rephrasing it?';

  @override
  String get servicesChatAgentFallbackDishInfo =>
      'Here is the dish information:';

  @override
  String get servicesChatAgentFallbackNoResponse => 'No response text found.';

  @override
  String get servicesChatAgentFallbackFormatting =>
      'I couldn\'t process my response. Please try again.';

  @override
  String get screensDishCreateImage => 'Image';

  @override
  String get screensDishCreateNoImageSelected => 'No image selected';

  @override
  String get screensDishCreateChangeImage => 'Change image';

  @override
  String get screensDishCreateAddImage => 'Add image';

  @override
  String get screensDishCreateConfirmDiscardChanges =>
      'Discard your unsaved changes?';

  @override
  String get screensDishCreateProteinAbbreviation => 'P';

  @override
  String get screensDishCreateCarbsAbbreviation => 'C';

  @override
  String get screensDishCreateFatAbbreviation => 'F';

  @override
  String get componentsDishesDishFormIngredientFormModalUnit => 'Unit';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionPerPiece =>
      'Nutrition per piece';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionPerSlice =>
      'Nutrition per slice';

  @override
  String
  get componentsDishesDishFormIngredientFormModalProductInformationLoaded =>
      'Product information loaded. Adjust quantity and save.';

  @override
  String
  get componentsDishesDishFormSmartNutritionCardRecalculateFromIngredients =>
      'Recalculate from ingredients';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighProtein =>
      'High Protein';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighCarb => 'High Carb';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighFat => 'High Fat';

  @override
  String get componentsDishesDishFormSmartNutritionCardWellBalanced =>
      'Well Balanced';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighProteinFeedback =>
      'Excellent! High protein content supports muscle building and satiety.';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighCarbFeedback =>
      'Great for energy! Perfect pre-workout or active days.';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighFatFeedback =>
      'High in fats. Enjoy in moderation and balance with other meals.';

  @override
  String get componentsDishesDishFormSmartNutritionCardBalancedFeedback =>
      'Perfect balance! This dish provides well-rounded nutrition.';

  @override
  String get componentsDishesDishFormSmartNutritionCardUnbalancedFeedback =>
      'Enter nutrition values to see smart analysis and recommendations.';

  @override
  String get screensSettingsProfileSettingsPhysicalStats => 'Physical Stats';

  @override
  String get screensSettingsProfileSettingsOptional => 'Optional';

  @override
  String get screensSettingsProfileSettingsNameHint => 'Enter your name';

  @override
  String get screensSettingsProfileSettingsCustomizeMacroRatios =>
      'Customize Macro Ratios';

  @override
  String get screensSettingsProfileSettingsImperialHeightRange =>
      'Height must be between 39 and 98 inches';

  @override
  String get screensSettingsProfileSettingsImperialWeightRange =>
      'Weight must be between 66 and 660 lbs';

  @override
  String get screensSettingsProfileSettingsValidNumber =>
      'Please enter a valid number';

  @override
  String get screensSettingsProfileSettingsBodyFatRange =>
      'Body fat must be between 3% and 50%';

  @override
  String get screensSettingsProfileSettingsBaseMetabolicRate =>
      'Base Metabolic Rate';

  @override
  String get screensSettingsProfileSettingsTotalDailyEnergy =>
      'Total Daily Energy';

  @override
  String get screensSettingsProfileSettingsResettingAppData =>
      'Resetting application data...';

  @override
  String screensSettingsProfileSettingsLoadFailed(String error) {
    return 'Failed to load profile data: $error';
  }

  @override
  String screensSettingsProfileSettingsUpdateFailed(String error) {
    return 'Failed to update profile: $error';
  }

  @override
  String screensSettingsMacroCustomizationDailyCalories(String calories) {
    return 'Daily calories: $calories kcal';
  }

  @override
  String get screensSettingsMacroCustomizationMacroRatios => 'Macro Ratios';

  @override
  String get screensSettingsMacroCustomizationFiberTarget => 'Fiber Target';

  @override
  String get screensSettingsMacroCustomizationTargetPreview => 'Target Preview';

  @override
  String get screensSettingsMacroCustomizationQuickPresets => 'Quick Presets';

  @override
  String screensSettingsMacroCustomizationTotalRatio(String value) {
    return 'Total: $value%';
  }

  @override
  String screensSettingsMacroCustomizationPinMacro(String macro) {
    return 'Pin $macro';
  }

  @override
  String screensSettingsMacroCustomizationUnpinMacro(String macro) {
    return 'Unpin $macro';
  }

  @override
  String get screensSettingsMacroCustomizationPinnedValue =>
      'Pinned - value locked';

  @override
  String get screensSettingsMacroCustomizationTooManyPins =>
      'Cannot adjust - too many pins active';

  @override
  String screensSettingsMacroCustomizationFiberTotal(String grams) {
    return '$grams g total';
  }

  @override
  String screensSettingsMacroCustomizationFiberPer1000Calories(String grams) {
    return '$grams g per 1000 calories';
  }

  @override
  String get screensSettingsMacroCustomizationFiberGuidance =>
      'Recommended: 14 g per 1000 calories (FDA guideline). Range: 5-35 g per 1000 calories';

  @override
  String get screensSettingsMacroCustomizationDailyMacroTargets =>
      'Daily Macro Targets';

  @override
  String get screensSettingsMacroCustomizationPresetDescription =>
      'Choose from common macro distributions';

  @override
  String get screensSettingsMacroCustomizationBalancedPreset =>
      'Balanced (30P / 40C / 30F)';

  @override
  String get screensSettingsMacroCustomizationHighProteinPreset =>
      'High Protein (40P / 30C / 30F)';

  @override
  String get screensSettingsMacroCustomizationProfileNotFound =>
      'User profile not found. Please set up your profile.';

  @override
  String screensSettingsMacroCustomizationLoadFailed(String error) {
    return 'Failed to load profile: $error';
  }

  @override
  String screensSettingsMacroCustomizationSaveFailed(String error) {
    return 'Failed to save macro targets: $error';
  }

  @override
  String get screensSettingsStatisticsProfileNotFound =>
      'User profile not found';

  @override
  String screensSettingsStatisticsTestDataFailed(String error) {
    return 'Failed to generate test data: $error';
  }

  @override
  String screensSettingsStatisticsPhaseDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '($_temp0)';
  }

  @override
  String screensSettingsStatisticsCalPerDay(String value) {
    return '$value cal/day';
  }

  @override
  String screensSettingsStatisticsCalValue(String value) {
    return '$value cal';
  }

  @override
  String screensSettingsStatisticsCoverage(
    String percent,
    int healthDays,
    int totalDays,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      totalDays,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'Calorie expenditure data coverage: $percent% ($healthDays/$totalDays $_temp0)';
  }

  @override
  String get screensSettingsStatisticsActualBalance => 'Actual Balance';

  @override
  String screensSettingsStatisticsChartSummary(
    String chart,
    int count,
    String minimum,
    String maximum,
  ) {
    return '$chart: $count data points, chart scale $minimum to $maximum';
  }

  @override
  String get screensSettingsHealthSettingsAnalysisProfileNotFound =>
      'User profile not found';

  @override
  String get screensSettingsHealthSettingsAnalysisNoData =>
      'No calorie expenditure data available for analysis';

  @override
  String get screensSettingsHealthSettingsAnalysisIncreaseIntake =>
      'Your calorie expenditure is significantly higher than your current target suggests. Consider increasing your calorie intake.';

  @override
  String get screensSettingsHealthSettingsAnalysisDecreaseIntake =>
      'Your calorie expenditure is lower than your current target suggests. Consider adjusting your calorie intake or increasing activity.';

  @override
  String get screensSettingsHealthSettingsAnalysisOnTarget =>
      'Your current calorie targets seem well-aligned with your activity level.';

  @override
  String screensSettingsHealthSettingsAnalysisError(String error) {
    return 'Error occurred during analysis: $error';
  }

  @override
  String get servicesChatAgentThinking =>
      'Analyzing your request and planning approach...';

  @override
  String get servicesChatAgentThinkingDetail =>
      'Breaking down your request and determining the best approach';

  @override
  String get servicesChatAgentContext =>
      'Gathering relevant context and user data...';

  @override
  String get servicesChatAgentContextDetail =>
      'Collecting your profile, preferences, and relevant meal history';

  @override
  String get servicesChatAgentResponse =>
      'Crafting your personalized response...';

  @override
  String get servicesChatAgentResponseDetail =>
      'Combining all information to create a helpful and personalized answer';

  @override
  String get servicesChatAgentDish => 'Processing and analyzing dishes...';

  @override
  String get servicesChatAgentDishDetail =>
      'Calculating nutrition values, ingredients, and meal details';

  @override
  String get servicesChatAgentDishValidation =>
      'Validating and refining dishes...';

  @override
  String get servicesChatAgentDishValidationDetail =>
      'Ensuring dishes have accurate nutrition and ingredient data';

  @override
  String get servicesChatAgentError => 'Handling unexpected error...';

  @override
  String get servicesChatAgentErrorDetail =>
      'Attempting to recover from error and provide a helpful response';

  @override
  String get servicesChatAgentVerify =>
      'Validating context sufficiency for optimal response...';

  @override
  String get servicesChatAgentVerifyDetail =>
      'Analyzing gathered context to ensure we can provide the best possible answer';

  @override
  String get servicesChatAgentImage => 'Analyzing your uploaded image...';

  @override
  String get servicesChatAgentImageDetail =>
      'Extracting food items, ingredients, and portion sizes from your image';

  @override
  String servicesChatAgentUnknownStep(String step) {
    return 'Processing step: $step...';
  }

  @override
  String servicesChatAgentUnknownDetail(String step) {
    return 'Processing information for step: $step';
  }

  @override
  String servicesChatAgentRestart(int attempt) {
    return 'Restarting with enhanced strategy (attempt $attempt/3)...';
  }

  @override
  String servicesChatAgentFailedStep(String step) {
    return 'Step \"$step\" encountered an issue, attempting recovery...';
  }

  @override
  String get componentsChatMessageBubbleErrorAuth =>
      'Your API key was rejected, or you need to sign in to PlatePal AI. Check your settings.';

  @override
  String get componentsChatMessageBubbleErrorRateLimit =>
      'Your AI provider\'s rate limit or quota was reached. Wait a moment or check your plan and credit, then try again.';

  @override
  String get componentsChatMessageBubbleErrorNetwork =>
      'Couldn\'t reach the AI provider or the request timed out. Check your internet connection and try again.';

  @override
  String get componentsChatMessageBubbleErrorServer =>
      'The AI provider is currently unavailable. Please try again in a moment.';

  @override
  String get componentsChatMessageBubbleErrorKeyUnreadable =>
      'Your API key couldn\'t be read on this device. Enter it again in the API key settings.';

  @override
  String get componentsChatMessageBubbleErrorUnknown =>
      'The message couldn\'t be sent. Please try again.';

  @override
  String get componentsChatMessageBubbleOpenApiKeySettings =>
      'API key settings';

  @override
  String get componentsChatMessageBubbleNoteContextIncomplete =>
      'Some of your data couldn\'t be loaded; the answer may be less personal.';

  @override
  String get componentsChatMessageBubbleNoteImageNotAnalyzed =>
      'The image couldn\'t be analyzed.';

  @override
  String get screensChatHistoryLoadFailed =>
      'Some of your chat history couldn\'t be loaded.';

  @override
  String get screensChatHistorySaveFailed =>
      'Your chat history couldn\'t be saved on this device.';

  @override
  String get screensChatSettingsFailed =>
      'Chat settings couldn\'t be loaded or saved. Defaults are used for now.';

  @override
  String get screensChatProfilesLoadFailed =>
      'Chat profiles couldn\'t be loaded. Defaults are shown; your saved profiles were not changed.';

  @override
  String get screensChatProfileSaveFailed =>
      'Your profile changes couldn\'t be saved.';

  @override
  String get screensChatApiKeyReadFailedTitle =>
      'Your API key couldn\'t be read';

  @override
  String get screensChatApiKeyReadFailedMessage =>
      'The key stored on this device couldn\'t be accessed. Reload to try again, or enter it again in the API key settings.';

  @override
  String get screensSettingsStatisticsPartialLoadFailed =>
      'Some health or calorie data couldn\'t be loaded, so the charts may be incomplete.';

  @override
  String get screensSettingsHealthSettingsLoadDataFailed =>
      'Today\'s health data couldn\'t be loaded.';

  @override
  String get screensSettingsHealthSettingsOpenSettingsFailed =>
      'Health Connect settings couldn\'t be opened.';

  @override
  String get screensCalendarProfileLoadFailed =>
      'Your profile couldn\'t be loaded, so daily targets aren\'t shown.';

  @override
  String get componentsLowCalorieWarningTitle => 'Very low calorie target';

  @override
  String componentsLowCalorieWarningMessage(String calories, String threshold) {
    return 'A daily calorie target of $calories kcal is below $threshold kcal. Something may be wrong: please check your profile values such as weight, height, age and activity level. Very low calorie intakes should only be followed under medical supervision.';
  }

  @override
  String get screensSettingsProfileSettingsInvalidCalorieTarget =>
      'No calorie target can be calculated from these values. Please check your weight, height and age.';

  @override
  String get screensMenuSupport => 'Help & feedback';

  @override
  String get screensMenuSendFeedback => 'Send feedback';

  @override
  String get screensMenuSendFeedbackSubtitle =>
      'Write an email to the developer';

  @override
  String get screensMenuReportProblem => 'Report a problem';

  @override
  String get screensMenuReportProblemSubtitle =>
      'Share the diagnostic log with an app you choose';

  @override
  String get screensMenuClearDiagnosticLog => 'Clear diagnostic log';

  @override
  String get screensMenuClearDiagnosticLogSubtitle =>
      'Delete the error records stored on this device';

  @override
  String get screensMenuDiagnosticsNote =>
      'Nothing is sent automatically: errors are kept in a short local log without personal data and only leave your device when you share them.';

  @override
  String screensMenuFeedbackSubject(String version) {
    return 'PlatePal Tracker feedback (v$version)';
  }

  @override
  String screensMenuNoEmailApp(String email) {
    return 'No email app found. You can write to $email.';
  }

  @override
  String screensMenuReportProblemSubject(String version) {
    return 'PlatePal Tracker problem report (v$version)';
  }

  @override
  String screensMenuReportProblemShareText(String email) {
    return 'PlatePal Tracker diagnostic log. Developer contact: $email';
  }

  @override
  String get screensMenuDiagnosticLogEmpty =>
      'No problems recorded yet. The diagnostic log is empty.';

  @override
  String get screensMenuDiagnosticLogShareFailed =>
      'The diagnostic log couldn\'t be shared. Try again.';

  @override
  String get screensMenuDiagnosticLogCleared => 'Diagnostic log cleared.';

  @override
  String get screensMenuDiagnosticLogClearFailed =>
      'The diagnostic log couldn\'t be cleared. Try again.';

  @override
  String get screensPrivacyDiagnosticsTitle => 'Diagnostic log and feedback';

  @override
  String get screensPrivacyDiagnosticsBody =>
      'If the app hits an unexpected error, it saves a short technical record on your device: time, app version, error type, a shortened error message and the code location. Text that may contain personal data, such as quoted values, email addresses, keys and measurements, is removed, and only the last 20 entries are kept. The log is never sent automatically. It leaves your device only if you choose Report a problem and share it with an app you pick; Clear diagnostic log in the menu deletes it. Send feedback opens your email app, and nothing is sent until you send the email yourself.';

  @override
  String get screensSettingsImportDataInvalidArchive =>
      'This ZIP file is not a PlatePal Tracker backup.';

  @override
  String get screensSettingsExportDataExportAsZip => 'Full backup (.zip)';

  @override
  String get screensSettingsExportDataZipDescription =>
      'Data plus dish photos in one file, for moving to a new device';

  @override
  String screensSettingsStatisticsNotEnoughMetrics(int count) {
    return 'Record your body measurements at least $count times to see this chart.';
  }

  @override
  String componentsScannerBarcodeScannerNotFoundMessage(String barcode) {
    return 'Barcode $barcode isn\'t in Open Food Facts yet. Search by name or enter the food yourself.';
  }

  @override
  String get componentsScannerBarcodeScannerSearchByName => 'Search by name';

  @override
  String get componentsScannerBarcodeScannerEnterManually => 'Enter manually';

  @override
  String get componentsScannerBarcodeScannerScanAgain => 'Scan again';

  @override
  String componentsDishesDishFormIngredientFormModalBarcode(String barcode) {
    return 'Barcode: $barcode';
  }

  @override
  String get screensMealsScanBarcode => 'Scan barcode';

  @override
  String get screensMealsSearchFood => 'Search food';

  @override
  String get componentsScannerProductSearchErrorOffline =>
      'You\'re offline. Check your connection and try again.';

  @override
  String get componentsScannerProductSearchErrorTimeout =>
      'Open Food Facts took too long to respond. Try again.';

  @override
  String get componentsScannerProductSearchErrorServer =>
      'Open Food Facts is busy or unavailable. Wait a moment and try again.';

  @override
  String get componentsModalsLogFoodTitle => 'Log food';

  @override
  String componentsModalsLogFoodForMealType(String mealType) {
    return 'For $mealType';
  }

  @override
  String get componentsModalsLogFoodFavorites => 'Favorites';

  @override
  String get componentsModalsLogFoodRecent => 'Recent';

  @override
  String get componentsModalsLogFoodAllDishes => 'All dishes';

  @override
  String get componentsModalsLogFoodQuickAdd => 'Quick add';

  @override
  String get componentsModalsLogFoodSearchOpenFoodFacts =>
      'Search Open Food Facts';

  @override
  String get componentsModalsQuickAddCalories => 'Calories (kcal)';

  @override
  String get componentsModalsQuickAddCaloriesRequired => 'Enter the calories';

  @override
  String get componentsModalsQuickAddInvalidNumber =>
      'Enter a number of 0 or more';

  @override
  String get componentsModalsQuickAddName => 'Name (optional)';

  @override
  String get componentsModalsQuickAddProtein => 'Protein (g)';

  @override
  String get componentsModalsQuickAddCarbs => 'Carbs (g)';

  @override
  String get componentsModalsQuickAddFat => 'Fat (g)';

  @override
  String get componentsModalsQuickAddFiber => 'Fiber (g)';

  @override
  String get componentsModalsQuickAddSaved => 'Quick add logged';

  @override
  String get componentsModalsQuickAddFailed =>
      'Couldn\'t save the quick add. Try again.';

  @override
  String get componentsModalsDishLogModalServings => 'Servings';

  @override
  String get componentsModalsDishLogModalWeight => 'Weight';

  @override
  String componentsModalsDishLogModalAmountInUnit(String unit) {
    return 'Amount ($unit)';
  }

  @override
  String componentsModalsDishLogModalServingWeight(String amount, String unit) {
    return '1 serving = $amount $unit';
  }

  @override
  String get componentsModalsDishLogModalFewerServings => 'Fewer servings';

  @override
  String get componentsModalsDishLogModalMoreServings => 'More servings';

  @override
  String componentsModalsDishLogModalAmountRange(String min, String max) {
    return 'Enter a value from $min to $max';
  }

  @override
  String get componentsModalsDishLogModalEditTitle => 'Edit entry';

  @override
  String get componentsModalsDishLogModalEntryUpdated => 'Entry updated';

  @override
  String get componentsModalsDishLogModalUpdateFailed =>
      'Couldn\'t update the entry. Try again.';

  @override
  String get componentsModalsDishLogModalHealthEditWarning =>
      'Health Connect keeps the original entry. Change or delete it there if needed.';

  @override
  String get screensCalendarEntryActions => 'More actions';

  @override
  String get screensCalendarCopyToToday => 'Copy to today';

  @override
  String get screensCalendarCopyToDate => 'Copy to date…';

  @override
  String screensCalendarCopyFromPreviousDay(String mealType) {
    return 'Copy $mealType from the previous day';
  }

  @override
  String screensCalendarAddToMeal(String mealType) {
    return 'Add to $mealType';
  }

  @override
  String screensCalendarEntriesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries copied',
      one: '1 entry copied',
    );
    return '$_temp0';
  }

  @override
  String screensCalendarNothingToCopy(String mealType) {
    return 'The previous day has no $mealType entries';
  }

  @override
  String get screensCalendarCopyFailed => 'Couldn\'t copy. Try again.';

  @override
  String get screensDishCreateRecipeMakes => 'This recipe makes';

  @override
  String get screensDishCreateServingsSuffix => 'servings';

  @override
  String get screensDishCreateServingsHelper =>
      'The nutrition values below are for the whole recipe';

  @override
  String screensDishCreatePerServingSummary(
    String servings,
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Per serving (1 of $servings): $calories kcal · $protein g protein · $carbs g carbs · $fat g fat';
  }

  @override
  String componentsChatMealLogProposalSummaryOne(
    String name,
    String mealType,
    String day,
    String calories,
  ) {
    return 'Log 1 serving of $name as $mealType $day – $calories kcal';
  }

  @override
  String componentsChatMealLogProposalSummaryOther(
    String servings,
    String name,
    String mealType,
    String day,
    String calories,
  ) {
    return 'Log $servings servings of $name as $mealType $day – $calories kcal';
  }

  @override
  String get componentsChatMealLogProposalToday => 'today';

  @override
  String get componentsChatMealLogProposalYesterday => 'yesterday';

  @override
  String componentsChatMealLogProposalOnDate(String date) {
    return 'on $date';
  }

  @override
  String get componentsChatMealLogProposalConfirm => 'Confirm';

  @override
  String get componentsChatMealLogProposalEdit => 'Edit';

  @override
  String get componentsChatMealLogProposalDismiss => 'Dismiss';

  @override
  String get componentsChatMealLogProposalLogged => 'Logged';

  @override
  String get componentsChatMealLogProposalDismissed => 'Dismissed';

  @override
  String get componentsChatMealLogProposalDishMissing =>
      'This dish no longer exists.';

  @override
  String get componentsChatMealLogProposalInvalid =>
      'The assistant\'s entry couldn\'t be read. Try asking again.';

  @override
  String get screensBackupTitle => 'Backup';

  @override
  String get screensMenuBackupSubtitle => 'Automatic backups with photos';

  @override
  String get screensBackupAutomatic => 'Automatic backup';

  @override
  String get screensBackupAutomaticSubtitle =>
      'Saves a full backup with photos when you open the app and one is due';

  @override
  String get screensBackupDaily => 'Daily';

  @override
  String get screensBackupWeekly => 'Weekly';

  @override
  String get screensBackupFolder => 'Backup folder';

  @override
  String get screensBackupFolderDefault =>
      'App storage (deleted when the app is uninstalled)';

  @override
  String get screensBackupChooseFolder => 'Choose';

  @override
  String get screensBackupUseDefaultFolder => 'Use app storage';

  @override
  String get screensBackupFolderPickFailed =>
      'Couldn\'t use that folder. Choose another one.';

  @override
  String screensBackupKeepNote(int count) {
    return 'The newest $count automatic backups are kept; older ones are deleted.';
  }

  @override
  String get screensBackupNever => 'No backup yet';

  @override
  String screensBackupLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String screensBackupLastFailed(String date) {
    return 'Last attempt failed: $date';
  }

  @override
  String get screensBackupNow => 'Back up now';

  @override
  String get screensBackupDone => 'Backup saved';

  @override
  String get screensBackupFailed =>
      'Backup failed. Check the folder and free space.';

  @override
  String get screensBackupFailureNotice => 'The last automatic backup failed.';

  @override
  String get screensBackupOpenSettings => 'Settings';

  @override
  String get screensDishCreateImportedBanner =>
      'Imported from PlatePal – check the ingredients and amounts';

  @override
  String get screensDishCreateIngredientNeedsDetails =>
      'Add amount and nutrition';

  @override
  String get screensDishCreateImportIncomplete =>
      'Complete or remove the ingredients marked in red before saving.';

  @override
  String get screensPlatePalImportTitle => 'Import from PlatePal';

  @override
  String get screensPlatePalImportInvalid =>
      'This PlatePal link is invalid or incomplete. Share the dish again from PlatePal.';

  @override
  String get screensPlatePalImportUnsupported =>
      'This dish was shared by a newer version of PlatePal. Update PlatePal Tracker to import it.';

  @override
  String get screensMenuPlatePalPromo => 'PlatePal – share meals with others';

  @override
  String get screensMenuPlatePalPromoSubtitle =>
      'Get the PlatePal app on Google Play';

  @override
  String get screensCalendarKcalUnit => 'kcal';

  @override
  String componentsModalsQuickAddTooLarge(String max) {
    return 'Enter at most $max';
  }

  @override
  String get screensChatTryManagedAi => 'Try PlatePal AI — \$2 free per month';

  @override
  String get screensChatManagedAiSubtitle =>
      'Sign in with your PlatePal account. No API key needed; \$2 included every month.';

  @override
  String get screensChatManagedAiActivateFailed =>
      'Couldn\'t activate PlatePal AI. Check your connection and try again.';

  @override
  String get screensSettingsManagedAiTitle => 'PlatePal AI';

  @override
  String get screensSettingsManagedAiFreeBadge => '\$2 free / month';

  @override
  String get screensSettingsManagedAiDescription =>
      'Sign in to use AI without your own key: every PlatePal account gets \$2 of included usage per month. When it runs out, bring your own API key below or wait for the next month.';

  @override
  String get screensSettingsManagedAiActive => 'PlatePal AI is active';

  @override
  String get screensSettingsManagedAiActivate =>
      'Use PlatePal AI — \$2/month free';

  @override
  String get screensSettingsManagedAiLoading => 'Loading usage…';

  @override
  String screensSettingsManagedAiUsage(String remaining, String limit) {
    return '$remaining of $limit left this month';
  }

  @override
  String screensSettingsManagedAiResets(String date) {
    return 'Resets $date';
  }

  @override
  String screensSettingsManagedAiModel(String model) {
    return 'Model: $model';
  }

  @override
  String get screensSettingsManagedAiRefresh => 'Refresh usage';

  @override
  String get screensSettingsManagedAiUnavailable =>
      'PlatePal AI is not available right now. You can still use your own API key below.';

  @override
  String get componentsChatMessageBubbleErrorBudget =>
      'This month\'s free PlatePal AI usage is used up. Add your own API key in settings or try again next month.';

  @override
  String get screensMenuAccount => 'PlatePal account';

  @override
  String get screensMenuAccountSubtitle =>
      'Sign in, AI usage and online dishes';

  @override
  String get screensMenuCloudDishes => 'Online dishes';

  @override
  String get screensMenuCloudDishesSubtitle =>
      'Sync all dishes online or share them by email';

  @override
  String get screensAccountTitle => 'PlatePal account';

  @override
  String get screensAccountDescription =>
      'Sign in to use PlatePal AI and optional online dishes. Bring your own API key without an account — it is stored only on this device and never sent to our server.';

  @override
  String get screensAccountEmail => 'Email';

  @override
  String get screensAccountPassword => 'Password';

  @override
  String get screensAccountLogin => 'Sign in';

  @override
  String get screensAccountRegister => 'Create account';

  @override
  String get screensAccountSwitchToRegister =>
      'New to PlatePal? Create an account';

  @override
  String get screensAccountSwitchToLogin => 'Already have an account? Sign in';

  @override
  String get screensAccountEmailInvalid => 'Enter a valid email address.';

  @override
  String get screensAccountPasswordTooShort =>
      'Password must be at least 8 characters.';

  @override
  String get screensAccountLoginFailed =>
      'Couldn\'t sign in. Check your email and password.';

  @override
  String get screensAccountRegisterFailed =>
      'Couldn\'t create the account. The email may already be registered.';

  @override
  String screensAccountLoggedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String screensAccountPlan(String plan) {
    return 'Plan: $plan';
  }

  @override
  String get screensAccountLogout => 'Sign out';

  @override
  String get screensAccountLogoutConfirm =>
      'Sign out of PlatePal on this device? Online dishes stay on the server; local data stays on this device.';

  @override
  String get screensAccountRefresh => 'Refresh';

  @override
  String get screensAccountCloudDishes => 'Online dishes';

  @override
  String get screensAccountCloudDishesSubtitle =>
      'Mirror all your dishes to your PlatePal account or share individual dishes by email.';

  @override
  String get screensAccountForgotPassword => 'Forgot password?';

  @override
  String get screensAccountResetPasswordTitle => 'Reset password';

  @override
  String get screensAccountResetCode => 'Reset code';

  @override
  String get screensAccountSendResetCode => 'Send code';

  @override
  String get screensAccountResetCodeSent =>
      'If this email exists, a reset code was sent.';

  @override
  String get screensAccountResetMailUnavailable =>
      'Password reset email isn\'t available right now.';

  @override
  String get screensAccountResetRequestFailed =>
      'Couldn\'t request a password reset. Check your connection and try again.';

  @override
  String get screensAccountResetPasswordAction => 'Reset password';

  @override
  String get screensAccountNewPassword => 'New password';

  @override
  String get screensAccountConfirmPassword => 'Confirm password';

  @override
  String get screensAccountPasswordsDontMatch => 'Passwords don\'t match.';

  @override
  String get screensAccountCurrentPassword => 'Current password';

  @override
  String get screensAccountCurrentPasswordWrong => 'Current password is wrong.';

  @override
  String get screensAccountResetCodeInvalid => 'Invalid or expired reset code.';

  @override
  String get screensAccountResetSuccess =>
      'Password reset. Sign in with your new password.';

  @override
  String get screensAccountChangePassword => 'Change password';

  @override
  String get screensAccountChangePasswordSubtitle =>
      'Updates your password and signs out other sessions.';

  @override
  String get screensAccountPasswordChanged =>
      'Password changed. Other sessions were signed out.';

  @override
  String get screensAccountDelete => 'Delete account';

  @override
  String get screensAccountDeleteSubtitle =>
      'Removes the account, online dishes and shares. Local data stays.';

  @override
  String get screensAccountDeleteConfirmTitle => 'Delete your account?';

  @override
  String get screensAccountDeleteConfirmBody =>
      'This permanently removes your account, online dishes and shares from our server. Local dishes and logs on this device stay. This cannot be undone.';

  @override
  String get screensAccountDeleteAction => 'Delete account';

  @override
  String get screensAccountDeleted => 'Account deleted.';

  @override
  String get screensAccountDeleteFailed =>
      'Couldn\'t delete the account. Check your password and connection.';

  @override
  String get screensAccountTermsNote =>
      'PlatePal accounts use your email across the PlatePal apps. For PlatePal Tracker, this account is stored on our simple backend for now.';

  @override
  String get screensCloudDishesTitle => 'Online dishes';

  @override
  String get screensCloudDishesDescription =>
      'Online sync is all-or-nothing: when on, every local dish is mirrored to your PlatePal account; when off, nothing is uploaded and your online copies are removed. Shared dishes are matched to PlatePal accounts by email.';

  @override
  String get screensCloudDishesYourDishes => 'Your dishes';

  @override
  String get screensCloudDishesSharedWithYou => 'Shared with you';

  @override
  String get screensCloudDishesNoLocal => 'No dishes yet.';

  @override
  String get screensCloudDishesNoShared => 'Nothing shared with you yet.';

  @override
  String get screensCloudDishesSavedOnline => 'Saved online';

  @override
  String get screensCloudDishesSaveFailed => 'Couldn\'t save the dish online.';

  @override
  String get screensCloudDishesRemoveFailed =>
      'Couldn\'t remove the online copy.';

  @override
  String get screensCloudDishesShare => 'Share';

  @override
  String get screensCloudDishesShareTitle => 'Share with a PlatePal account';

  @override
  String get screensCloudDishesShareHint => 'Email address';

  @override
  String get screensCloudDishesShareAction => 'Share';

  @override
  String screensCloudDishesSharedWith(String emails) {
    return 'Shared with: $emails';
  }

  @override
  String get screensCloudDishesRemove => 'Remove';

  @override
  String get screensCloudDishesUnshareFailed => 'Couldn\'t update sharing.';

  @override
  String screensCloudDishesSharedBy(String email) {
    return 'From $email';
  }

  @override
  String get screensCloudDishesSaveLocalCopy => 'Save local copy';

  @override
  String get screensCloudDishesImported => 'Saved to your dishes.';

  @override
  String get screensCloudDishesImportFailed => 'Couldn\'t save the local copy.';

  @override
  String get screensCloudDishesOpenAccount => 'Open account';

  @override
  String get screensCloudDishesSyncTitle => 'Sync all dishes online';

  @override
  String get screensCloudDishesSyncSubtitle =>
      'On: every local dish is saved to your account. Off: nothing is uploaded and online copies are removed.';

  @override
  String get screensCloudDishesSyncConfirmTitle => 'Turn off online sync?';

  @override
  String get screensCloudDishesSyncConfirmBody =>
      'This removes all your online dishes and their shares from the server. Your local dishes stay on this device.';

  @override
  String get screensCloudDishesSyncConfirmAction => 'Turn off & remove';

  @override
  String get screensCloudDishesSyncing => 'Syncing your dishes…';

  @override
  String screensCloudDishesSynced(int count) {
    return 'Synced online: $count';
  }

  @override
  String get screensCloudDishesSyncFailed =>
      'Couldn\'t sync your dishes. Check your connection and try again.';

  @override
  String get screensCloudDishesClearFailed =>
      'Couldn\'t remove your online dishes. Check your connection and try again.';

  @override
  String get screensCloudDishesLocalOnly => 'On this device only';

  @override
  String get providersChatProviderUrlConsentTitle => 'Allow URL access?';

  @override
  String get providersChatProviderUrlConsentBody =>
      'The assistant wants to open this URL to analyze an online recipe:';

  @override
  String get providersChatProviderUrlConsentRisk =>
      'By tapping OK, you agree that opening this URL is your responsibility.';

  @override
  String get providersChatProviderUrlConsentCancel => 'Cancel';

  @override
  String get providersChatProviderUrlConsentOk => 'OK';

  @override
  String get servicesChatRecipeImportBlockedUrl =>
      'That URL is not allowed for recipe import. Please provide a public http/https recipe URL.';

  @override
  String get servicesChatRecipeImportFetchFailed =>
      'I could not fetch a valid recipe page from that URL. Please try another source.';

  @override
  String get servicesChatRecipeImportNoRecipe =>
      'I could not detect recipe content on that page. Please share a page with ingredients and instructions.';

  @override
  String get servicesChatRecipeImportAnalyzeFailed =>
      'I could not safely convert that recipe into a dish format right now. Please try a different recipe URL.';

  @override
  String get servicesChatRecipeImportIncomplete =>
      'I extracted the recipe, but it was incomplete for dish creation. Please try another recipe page.';

  @override
  String servicesChatRecipeImportSuccess(String name) {
    return 'Imported recipe \"$name\" from URL and prepared it as a new dish draft.';
  }

  @override
  String get servicesChatRecipeImportNeedUrl =>
      'Please provide a valid recipe URL to import.';

  @override
  String get screensCloudDishesOffline =>
      'Offline — your dishes stay on this device and sync resumes when you\'re online.';

  @override
  String get screensCloudDishesWaitingForWifi =>
      'Waiting for Wi-Fi — sync over mobile data is off.';

  @override
  String get screensCloudDishesMobileData => 'Sync over mobile data';

  @override
  String get screensCloudDishesMobileDataSubtitle =>
      'Off: upload only on Wi-Fi. On: also upload over mobile data.';

  @override
  String get screensCloudDishesLoginRequired =>
      'Sign in to save or share dishes online.';

  @override
  String get screensCloudDishesLoadFailed => 'Couldn\'t load online dishes.';

  @override
  String get screensSettingsManagedAiLoginRequired =>
      'Sign in to your PlatePal account to use the \$2 monthly free usage.';

  @override
  String get screensSettingsManagedAiSignIn => 'Sign in to use PlatePal AI';

  @override
  String screensSettingsManagedAiSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get screensSettingsModelCheckTitle => 'Model check';

  @override
  String get screensSettingsModelCheckChecking =>
      'Checking this API for newer models…';

  @override
  String get screensSettingsModelCheckFailed =>
      'Could not check this API for newer models.';

  @override
  String get screensSettingsModelCheckRetry => 'Check again';

  @override
  String screensSettingsModelCheckCurrent(String model) {
    return '$model is current.';
  }

  @override
  String screensSettingsModelCheckRetired(String model) {
    return '$model is no longer offered by this API.';
  }

  @override
  String get screensSettingsModelCheckUnknown =>
      'This API does not expose enough detail to compare models.';

  @override
  String screensSettingsModelCheckNewer(String model) {
    return 'Newer model available: $model';
  }

  @override
  String screensSettingsModelCheckCheaper(String model) {
    return 'Cheaper tier available: $model';
  }

  @override
  String screensSettingsModelCheckNewerCheaper(String model) {
    return 'Newer and cheaper tier available: $model';
  }

  @override
  String get screensSettingsModelCheckUse => 'Use';

  @override
  String get componentsAiLabel =>
      'AI-generated · may be inaccurate · not medical advice';

  @override
  String get componentsAiInfoTooltip => 'About AI answers';

  @override
  String get componentsAiInputNotice =>
      'AI can make mistakes. Not medical advice.';

  @override
  String get componentsAiNoticeTitle => 'About AI answers';

  @override
  String get componentsAiNoticeEstimates =>
      'PlatePal uses AI for chat, photo estimates and tips. Answers are generated automatically and can be wrong or incomplete. Double-check important values, especially with allergies.';

  @override
  String get componentsAiNoticeNotMedical =>
      'PlatePal does not replace medical or nutrition advice.';

  @override
  String get componentsAiNoticeReport =>
      'You can report wrong or inappropriate answers right in the app.';

  @override
  String get componentsAiNoticeClose => 'Got it';

  @override
  String get componentsAiMenuCopy => 'Copy text';

  @override
  String get componentsAiLockedTitle => 'AI is switched off';

  @override
  String get componentsAiLockedBody =>
      'PlatePal AI needs your OK before it sends anything. Tracking meals works fine without it.';

  @override
  String get componentsAiLockedButton => 'Review and agree';

  @override
  String get componentsAiConsentTitle => 'Before you chat with the AI';

  @override
  String get componentsAiConsentIntroManaged =>
      'PlatePal AI is optional and free to try. To answer, some of your data has to leave your phone. The short version:';

  @override
  String get componentsAiConsentIntroByok =>
      'You are using your own API key. To answer, some of your data goes to your AI provider. The short version:';

  @override
  String get componentsAiConsentSentTitle => 'What is sent';

  @override
  String get componentsAiConsentSentBody =>
      'Your messages, meal photos you attach, and the profile and meal context needed to answer (like your goals or recent meals).';

  @override
  String get componentsAiConsentWhereTitle => 'Where it goes';

  @override
  String get componentsAiConsentWhereManaged =>
      'To the PlatePal server (hosted in Germany at Hostinger), then via OpenRouter to a model provider such as Google. That provider may process it outside the EU.';

  @override
  String get componentsAiConsentWhereByok =>
      'Straight from your phone to the AI provider you set up with your key. The PlatePal server is not involved.';

  @override
  String get componentsAiConsentTrainingTitle => 'Not used for training';

  @override
  String get componentsAiConsentTrainingManaged =>
      'We only use providers that do not keep your prompts or train on them (data collection: deny).';

  @override
  String get componentsAiConsentTrainingByok =>
      'Your provider\'s own terms apply. Check whether your plan allows training on your data.';

  @override
  String get componentsAiConsentPrivacyLink => 'Read the privacy policy';

  @override
  String get componentsAiConsentAgeCheckbox =>
      'I am 16 or older, or my parents agreed.';

  @override
  String get componentsAiConsentWithdrawNote =>
      'You can withdraw this anytime under Legal & privacy.';

  @override
  String get componentsAiConsentAccept => 'Agree and continue';

  @override
  String get componentsAiConsentLater => 'Not now';

  @override
  String get componentsAiReportTooltip => 'Report this answer';

  @override
  String get componentsAiReportTitle => 'Report this answer';

  @override
  String get componentsAiReportIntro =>
      'Thanks for helping make PlatePal better and safer. What went wrong?';

  @override
  String get componentsAiReportCategoryNutrition => 'Wrong nutrition values';

  @override
  String get componentsAiReportCategoryHarmful => 'Harmful or unsafe advice';

  @override
  String get componentsAiReportCategoryOffensive => 'Offensive content';

  @override
  String get componentsAiReportCategoryOther => 'Other';

  @override
  String get componentsAiReportCommentLabel => 'Tell us more (optional)';

  @override
  String get componentsAiReportIncludeText => 'Include this answer\'s text';

  @override
  String get componentsAiReportIncludeTextHint =>
      'Off by default. If on, up to 2,000 characters of the answer are sent so we can see what went wrong.';

  @override
  String get componentsAiReportServerHint =>
      'Goes to the PlatePal team. No photos are included.';

  @override
  String get componentsAiReportEmailHint =>
      'This report goes by email. Nothing is sent until you hit send in your mail app.';

  @override
  String get componentsAiReportSend => 'Send report';

  @override
  String get componentsAiReportWriteEmail => 'Write email';

  @override
  String get componentsAiReportSendByEmailInstead => 'Send by email instead';

  @override
  String get componentsAiReportThanks =>
      'Thanks, report sent. It really helps!';

  @override
  String get componentsAiReportThanksEmail =>
      'Thanks! Your email draft is ready to send.';

  @override
  String get componentsAiReportRateLimited =>
      'You have sent a lot of reports today. Please try again tomorrow.';

  @override
  String get componentsAiReportSignInAgain =>
      'Please sign in to your PlatePal account again, or send the report by email.';

  @override
  String get componentsAiReportFailed =>
      'Could not send the report. Check your connection or send it by email.';

  @override
  String componentsAiReportNoMailApp(String email) {
    return 'No email app found. Write to $email';
  }

  @override
  String get componentsAiReportEmailSubject => 'PlatePal AI report';

  @override
  String get componentsAiReportEmailTextLabel => 'Answer text';

  @override
  String get componentsChatMessageBubbleErrorEmailUnverified =>
      'Confirm your email first. Open your account to enter the code.';

  @override
  String get componentsChatMessageBubbleErrorConsentRequired =>
      'AI needs your OK first. Open the chat to review it.';

  @override
  String get componentsChatMessageBubbleOpenAccount => 'Open account';

  @override
  String get screensAccountVerified => 'Email verified';

  @override
  String get screensAccountUnverifiedTitle => 'Confirm your email';

  @override
  String get screensAccountUnverifiedBody =>
      'We sent you a code and a link. PlatePal AI starts working once your email is confirmed.';

  @override
  String get screensAccountVerifyResend => 'Resend email';

  @override
  String get screensAccountVerifyEnterCode => 'Enter code';

  @override
  String get screensAccountVerifyCodeHelp =>
      'Type the 6-digit code from the email.';

  @override
  String get screensAccountVerifyCodeLabel => '6-digit code';

  @override
  String get screensAccountVerifyConfirm => 'Confirm';

  @override
  String get screensAccountVerifyCodeInvalid =>
      'That code didn\'t work. Check it and try again.';

  @override
  String get screensAccountVerifyResent => 'Email sent. Check your inbox.';

  @override
  String get screensAccountVerifyThrottled =>
      'Too many emails for today. Please try again tomorrow.';

  @override
  String get screensAccountVerifyResendFailed =>
      'Couldn\'t send the email. Try again in a moment.';

  @override
  String get screensAccountVerifyDone => 'Email confirmed. You\'re all set!';

  @override
  String get screensAccountCreated => 'Account created. Welcome to PlatePal!';

  @override
  String get screensAccountTermsCheckbox => 'I accept the terms of use';

  @override
  String get screensAccountReadTerms => 'Read the terms';

  @override
  String get screensAccountAgeCheckbox =>
      'I am 16 or older, or my parents agreed.';

  @override
  String get screensAccountConsentRequired =>
      'Please tick both boxes to create an account.';

  @override
  String get screensAccountExport => 'Export my account data';

  @override
  String get screensAccountExportSubtitle =>
      'Get everything we store about you as a JSON file';

  @override
  String get screensAccountExportSubject => 'PlatePal account data';

  @override
  String get screensAccountExportFailed =>
      'Couldn\'t export your account data. Try again later.';

  @override
  String get screensAccountDeleteWeb => 'Delete account on the web';

  @override
  String get screensAccountDeleteWebSubtitle =>
      'Can\'t sign in? Request deletion with an email link.';

  @override
  String get screensLegalTitle => 'Legal & privacy';

  @override
  String get screensLegalMenuSubtitle => 'Impressum, privacy, terms, AI notice';

  @override
  String get screensLegalDisclaimerTitle => 'Estimates, not medical advice';

  @override
  String get screensLegalDisclaimerBody =>
      'PlatePal gives estimates for calories and nutrients. It does not replace medical or nutrition advice. For health conditions or big diet changes, ask a professional.';

  @override
  String get screensLegalPrivacy => 'Privacy policy';

  @override
  String get screensLegalPrivacySubtitle => 'The full policy on our website';

  @override
  String get screensLegalPrivacyInApp => 'Privacy at a glance';

  @override
  String get screensLegalTerms => 'Terms of use';

  @override
  String get screensLegalAiNotice => 'AI notice';

  @override
  String get screensLegalAiNoticeSubtitle => 'What the AI can and cannot do';

  @override
  String get screensLegalLicenses => 'Open-source licenses';

  @override
  String get screensLegalImpressum => 'Impressum';

  @override
  String get screensLegalImpressumProvider =>
      'Provider of this app (private person):';

  @override
  String get screensLegalConsentTitle => 'AI data consent';

  @override
  String get screensLegalConsentNone =>
      'You haven\'t agreed to AI data sharing. AI features stay off.';

  @override
  String screensLegalConsentGiven(String mode, String date) {
    return '$mode: agreed on $date';
  }

  @override
  String get screensLegalConsentModeManaged => 'PlatePal AI';

  @override
  String get screensLegalConsentModeOwnKey => 'Own API key';

  @override
  String get screensLegalConsentWithdraw => 'Withdraw consent';

  @override
  String get screensLegalConsentWithdrawn =>
      'Consent withdrawn. AI is switched off.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentTitle =>
      'Recipe URL access consent';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentGranted =>
      'Consent is currently granted. You can reset it to be asked again.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentNotGranted =>
      'Consent is not granted yet. You will be asked when opening a recipe URL.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentReset =>
      'Reset URL consent';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetTitle =>
      'Reset URL access consent?';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetBody =>
      'The app will ask for your approval again the next time a recipe URL is opened.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetConfirm => 'Reset';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetDone =>
      'Recipe URL consent has been reset.';

  @override
  String get screensSettingsImportShowcaseTitle =>
      'Import from a showcase link';

  @override
  String get screensSettingsImportShowcaseHint =>
      'Paste a link to a post from the PlatePal showcase. The post opens in the app and nothing is imported until you choose to import it there.';

  @override
  String get screensSettingsImportShowcaseLabel => 'Showcase link';

  @override
  String get screensSettingsImportShowcaseFieldHint =>
      'https://plate-pal.de/recipes/p/…';

  @override
  String get screensSettingsImportShowcaseOpen => 'Open post';

  @override
  String get screensSettingsImportShowcaseInvalid =>
      'That is not a showcase post link. Paste a link like https://plate-pal.de/recipes/p/…';

  @override
  String get componentsAiNoticeData =>
      'With PlatePal AI, your messages, photos and selected profile details go through our server to OpenRouter and a model provider. They are not used for training.';

  @override
  String get screensLegalImpressumWeb => 'Impressum on the web';

  @override
  String get screensLegalAiNoticeWeb => 'AI notice on the web';

  @override
  String get componentsAiConsentEstimates =>
      'Estimates, not medical advice: PlatePal gives estimates and does not replace a doctor or dietitian.';

  @override
  String get componentsCalendarMacroSummaryEstimatesNote =>
      'Values are estimates, not medical advice.';

  @override
  String get screensMealsShareToPlatePal => 'Share to PlatePal';

  @override
  String get screensMealsPlatePalNotInstalledTitle =>
      'PlatePal isn\'t installed';

  @override
  String get screensMealsPlatePalNotInstalledMessage =>
      'Install PlatePal to share this dish as a plate. Only the name, description and ingredient names are sent, never calories or personal data.';

  @override
  String get screensMealsPlatePalGetApp => 'Get PlatePal';

  @override
  String get screensMealsPlatePalShareFailed =>
      'This dish can\'t be shared. Give it a name first.';

  @override
  String get screensMealsPlatePalOpenFailed => 'Could not open the store.';

  @override
  String get screensPlatePalLinkTitle => 'PlatePal';

  @override
  String get screensPlatePalLinkRowTitle => 'Connect with PlatePal';

  @override
  String get screensPlatePalLinkRowSubtitle =>
      'Optional. Makes sharing dishes between the apps easier.';

  @override
  String get screensPlatePalLinkConsentTitle => 'Connect accounts';

  @override
  String get screensPlatePalLinkLead =>
      'Voluntary. You can disconnect at any time.';

  @override
  String get screensPlatePalLinkStoredHead => 'What is stored';

  @override
  String get screensPlatePalLinkStored1 =>
      'that your PlatePal Tracker account and your PlatePal account belong together';

  @override
  String get screensPlatePalLinkStored2 => 'the date of the connection';

  @override
  String get screensPlatePalLinkStored3 =>
      'plates you send from PlatePal to your inbox here (name, description, ingredient names, date), kept for 30 days';

  @override
  String get screensPlatePalLinkNotSharedHead => 'What is not shared';

  @override
  String get screensPlatePalLinkNotShared1 =>
      'your food diary, calories, weight, targets, Health Connect data';

  @override
  String get screensPlatePalLinkNotShared2 => 'your AI chats';

  @override
  String get screensPlatePalLinkNotShared3 => 'your PlatePal chats and ratings';

  @override
  String get screensPlatePalLinkContinue => 'Continue to PlatePal';

  @override
  String get screensPlatePalLinkPrivacy => 'Privacy policy';

  @override
  String get screensPlatePalLinkWaiting =>
      'Waiting for confirmation in PlatePal ...';

  @override
  String get screensPlatePalLinkCheckAgain => 'Check again';

  @override
  String get screensPlatePalLinkConnected => 'Connected with PlatePal';

  @override
  String screensPlatePalLinkSince(String date) {
    return 'Since $date';
  }

  @override
  String get screensPlatePalLinkDisconnect => 'Disconnect';

  @override
  String get screensPlatePalLinkDisconnectTitle => 'Disconnect?';

  @override
  String get screensPlatePalLinkDisconnectBody =>
      'Both accounts stay as they are. The connection record is deleted in both apps and the plates in your inbox are removed. Dishes already brought over stay where they are.';

  @override
  String get screensPlatePalLinkDisconnected => 'Disconnected.';

  @override
  String get screensPlatePalLinkDone =>
      'Connected. Sharing dishes between the apps is now easier.';

  @override
  String get screensPlatePalLinkExpired =>
      'The request has expired. Please start again.';

  @override
  String get screensPlatePalLinkConflict =>
      'This PlatePal account is already connected to another Tracker account. Disconnect it there first.';

  @override
  String get screensPlatePalLinkUnavailable =>
      'Connecting with PlatePal is not available right now.';

  @override
  String get screensPlatePalLinkSignInFirst =>
      'Sign in to your account in this app first. Then you can connect PlatePal.';

  @override
  String get screensPlatePalLinkError =>
      'Couldn\'t check the connection. Try again.';

  @override
  String get screensPlatePalInboxTitle => 'From PlatePal';

  @override
  String get screensPlatePalInboxSubtitle => 'Plates you sent from PlatePal';

  @override
  String get screensPlatePalInboxEmpty =>
      'Plates you send from PlatePal appear here for 30 days.';

  @override
  String get screensPlatePalInboxHosted => 'You hosted this plate';

  @override
  String get screensPlatePalInboxJoined => 'You joined this plate';

  @override
  String get screensPlatePalInboxLog => 'Add as dish';

  @override
  String get screensPlatePalInboxRemove => 'Remove';

  @override
  String get screensPlatePalInboxNutritionMissing => 'Nutrition missing';

  @override
  String get screensDishCreateAiFill => 'Fill in nutrition with AI';

  @override
  String get screensDishCreateAiFillBusy => 'Estimating ...';

  @override
  String get screensDishCreateAiFillDone =>
      'Estimated by AI from name, description and ingredients. Check and edit the values before you save.';

  @override
  String get screensDishCreateAiFillFailed =>
      'Couldn\'t estimate nutrition. Enter the values yourself or try again.';

  @override
  String get screensDishCreateAiFillNotConfigured =>
      'Set up AI in the settings to estimate nutrition.';

  @override
  String get screensDishCreateImportedPhotoHint =>
      'PlatePal\'s photo is not transferred. You can add your own below.';

  @override
  String get screensLegalHealthConnected =>
      'Health access (Health Connect or Apple Health) is switched on.';

  @override
  String get screensLegalHealthDisconnect => 'Disconnect health data';

  @override
  String get screensLegalHealthDisconnected =>
      'Health access switched off. Nothing is read or written anymore.';

  @override
  String get screensSettingsImportDataMergeDescription =>
      'Keep what you have, fill gaps from the file and add missing ingredients';

  @override
  String get screensSettingsImportDataChecksAlwaysDone =>
      'Every import checks the file first and saves a backup of your current data, so you can undo the last import.';

  @override
  String get componentsUiOfflineBanner =>
      'No connection. Your entries are safe on this device.';

  @override
  String get componentsHabitsWaterTitle => 'Water';

  @override
  String componentsHabitsWaterProgress(String total, String goal) {
    return '$total of $goal';
  }

  @override
  String get componentsHabitsWaterEmpty => 'First glass of the day?';

  @override
  String get componentsHabitsWaterGoalReached => 'Water goal reached.';

  @override
  String get componentsHabitsWaterGlass => 'Glass';

  @override
  String get componentsHabitsWaterBottle => 'Bottle';

  @override
  String get componentsHabitsWaterCustom => 'Other amount';

  @override
  String componentsHabitsWaterAddAmount(String amount) {
    return 'Add $amount';
  }

  @override
  String componentsHabitsWaterLogged(String amount) {
    return '$amount logged.';
  }

  @override
  String get componentsHabitsUndo => 'Undo';

  @override
  String get componentsHabitsWaterOpenDetail => 'Water details';

  @override
  String get componentsHabitsWaterSaveFailed =>
      'Couldn\'t save water. Try again.';

  @override
  String get componentsHabitsWaterAmountTitle => 'Water amount';

  @override
  String componentsHabitsWaterAmountLabel(String unit) {
    return 'Amount ($unit)';
  }

  @override
  String get componentsHabitsWaterAmountInvalid =>
      'Enter an amount between 1 and 5000 ml.';

  @override
  String get componentsHabitsTime => 'Time';

  @override
  String get componentsHabitsCancel => 'Cancel';

  @override
  String get componentsHabitsSave => 'Save';

  @override
  String componentsHabitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get componentsHabitsStreakFreshStart => 'Fresh start, any time.';

  @override
  String componentsHabitsStreakMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days logged this month',
      one: '1 day logged this month',
      zero: 'No days logged this month yet',
    );
    return '$_temp0';
  }

  @override
  String get componentsHabitsStreakSheetTitle => 'Logging streak';

  @override
  String componentsHabitsStreakExplainer(int grace) {
    String _temp0 = intl.Intl.pluralLogic(
      grace,
      locale: localeName,
      other:
          'A day counts when it has a meal or water. Today never ends the streak, and neither do rest days or $grace other days off per week. No reminders, no notifications.',
      one:
          'A day counts when it has a meal or water. Today never ends the streak, and neither do rest days or one other day off per week. No reminders, no notifications.',
      zero:
          'A day counts when it has a meal or water. Today never ends the streak, and neither do rest days. No reminders, no notifications.',
    );
    return '$_temp0';
  }

  @override
  String componentsHabitsRestDayFor(String date) {
    return '$date is a rest day';
  }

  @override
  String get componentsHabitsRestDayDescription =>
      'Rest days never end the streak.';

  @override
  String get componentsHabitsTargetsReached => 'Today\'s targets reached.';

  @override
  String get screensHabitsTitle => 'Water and streak';

  @override
  String get screensHabitsMenuSubtitle =>
      'Water goal, logging streak, celebrations';

  @override
  String get screensHabitsWaterGoalTitle => 'Daily water goal';

  @override
  String get screensHabitsWaterGoalHint =>
      'A general guide, not medical advice. Food provides some water too, and needs vary with heat, activity and health. If you have been told to limit fluids, follow that advice.';

  @override
  String screensHabitsWaterGoalSuggestion(String amount) {
    return 'Suggestion from your profile: $amount';
  }

  @override
  String get screensHabitsWaterGoalUseSuggestion => 'Use';

  @override
  String get screensHabitsWaterGoalInvalid =>
      'Enter a goal between 500 and 6000 ml.';

  @override
  String get screensHabitsShowWaterCard => 'Show water on the calendar';

  @override
  String get screensHabitsStreaksEnabled => 'Show logging streak';

  @override
  String get screensHabitsStreaksEnabledDescription =>
      'Counts days with a meal or water. No reminders, no notifications.';

  @override
  String get screensHabitsGraceDays => 'Days off per week';

  @override
  String get screensHabitsGraceDaysDescription =>
      'Days without entries that don\'t end the streak, besides rest days.';

  @override
  String get screensHabitsCelebrationsTitle => 'Celebrations';

  @override
  String get screensHabitsCelebrationsEnabled => 'Celebrate reached targets';

  @override
  String get screensHabitsCelebrationsEnabledDescription =>
      'A short note from Tilli, at most once a day, when today\'s calorie and protein targets are reached. Never about weight.';

  @override
  String get screensHabitsPrivacyNote =>
      'Water, rest days and these settings are stored only on this device.';

  @override
  String screensWaterGoal(String amount) {
    return 'Goal: $amount';
  }

  @override
  String get screensWaterEditGoal => 'Change goal';

  @override
  String get screensWaterEntries => 'Entries';

  @override
  String get screensWaterNoEntries => 'Nothing logged on this day.';

  @override
  String get screensWaterLast7Days => 'Last 7 days';

  @override
  String get screensWaterEdit => 'Edit';

  @override
  String get screensWaterDelete => 'Delete';

  @override
  String get screensWaterDeleted => 'Entry deleted.';

  @override
  String get screensSettingsHealthSettingsWriteWater => 'Write water';

  @override
  String get screensSettingsHealthSettingsWriteWaterDescription =>
      'Save water you log as hydration in Health Connect or Apple Health. Asks for that permission.';

  @override
  String get screensSettingsHealthSettingsWriteWaterDenied =>
      'Permission not granted. Water stays in the app.';

  @override
  String get screensHabitsDataWater => 'Water';

  @override
  String get screensHabitsDataWaterDescription =>
      'Water entries with amount and time';

  @override
  String get screensHabitsDataRestDays => 'Rest days';

  @override
  String get screensHabitsDataRestDaysDescription =>
      'Days marked as rest days for the streak';

  @override
  String get screensPrivacyHabitsTitle => 'Water and streak';

  @override
  String get screensPrivacyHabitsBody =>
      'Water entries, rest days, your water goal and the streak and celebration settings are stored only on this device. Water entries and rest days are part of JSON exports and backups. If you turn on \"Write water\" in the Health settings, each water entry is also written to Health Connect (hydration) or Apple Health (water) on your device, and editing or deleting it in the app updates or removes that record. The streak has no reminders or notifications.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingSkip => 'Skip for now';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Hi, I\'m Tilli.';

  @override
  String get onboardingWelcomeBody =>
      'PlatePal Tracker is your food diary. Log what you eat, see energy and macros, and plan your week.';

  @override
  String get onboardingWelcomeLocal => 'Your diary stays on this device.';

  @override
  String get onboardingWelcomeNoAccount => 'No account needed for the diary.';

  @override
  String get onboardingWelcomeAiOnTap =>
      'AI features only send a request when you tap them.';

  @override
  String get onboardingStart => 'Let\'s start';

  @override
  String get onboardingPrefsTitle => 'Language and look';

  @override
  String get onboardingPrefsBody => 'You can change both later in the menu.';

  @override
  String get onboardingAboutTitle => 'About you';

  @override
  String get onboardingAboutBody =>
      'These basics let the app estimate your daily energy needs. They stay on this device, and you can change them any time.';

  @override
  String get onboardingAge => 'Age (years)';

  @override
  String get onboardingSex => 'Sex for the energy formula';

  @override
  String get onboardingSexHelp =>
      'The formula uses different constants. \"Not specified\" uses the midpoint.';

  @override
  String get onboardingSexFemale => 'Female';

  @override
  String get onboardingSexMale => 'Male';

  @override
  String get onboardingSexUnspecified => 'Not specified';

  @override
  String get onboardingActivity => 'How active is a typical week?';

  @override
  String get onboardingActivitySedentary => 'Mostly sitting';

  @override
  String get onboardingActivitySedentaryHint => 'Little or no exercise';

  @override
  String get onboardingActivityLight => 'Lightly active';

  @override
  String get onboardingActivityLightHint => 'Exercise 1–3 days a week';

  @override
  String get onboardingActivityModerate => 'Moderately active';

  @override
  String get onboardingActivityModerateHint => 'Exercise 3–5 days a week';

  @override
  String get onboardingActivityVery => 'Very active';

  @override
  String get onboardingActivityVeryHint => 'Exercise 6–7 days a week';

  @override
  String get onboardingActivityExtra => 'Extra active';

  @override
  String get onboardingActivityExtraHint =>
      'Physical job or training twice a day';

  @override
  String get onboardingGoal => 'What\'s your goal?';

  @override
  String get onboardingGoalLose => 'Lower body weight';

  @override
  String get onboardingGoalLoseHint =>
      'Target about 500 kcal under your estimated needs';

  @override
  String get onboardingGoalMaintain => 'Keep my weight';

  @override
  String get onboardingGoalMaintainHint =>
      'Target matches your estimated needs';

  @override
  String get onboardingGoalGain => 'Higher body weight';

  @override
  String get onboardingGoalGainHint =>
      'Target about 300 kcal above your estimated needs';

  @override
  String get onboardingGoalMuscle => 'Build muscle';

  @override
  String get onboardingGoalMuscleHint =>
      'Target about 200 kcal above your estimated needs';

  @override
  String get onboardingBodyTitle => 'Height and weight';

  @override
  String get onboardingBodyBody =>
      'Used only for the energy estimate and stored on this device.';

  @override
  String get onboardingUnitsMetric => 'Metric (cm, kg)';

  @override
  String get onboardingUnitsImperial => 'Imperial (in, lb)';

  @override
  String get onboardingHeightCm => 'Height (cm)';

  @override
  String get onboardingHeightIn => 'Height (in)';

  @override
  String get onboardingWeightKg => 'Weight (kg)';

  @override
  String get onboardingWeightLb => 'Weight (lb)';

  @override
  String onboardingHealthTitle(String service) {
    return '$service (optional)';
  }

  @override
  String onboardingHealthBody(String service) {
    return 'If you connect $service, PlatePal Tracker:';
  }

  @override
  String get onboardingHealthReads =>
      'reads the energy you burn (total and active calories) to show it next to what you ate';

  @override
  String get onboardingHealthWrites =>
      'writes the nutrition of meals you log (energy and nutrients)';

  @override
  String get onboardingHealthNothingElse =>
      'Nothing else is read. You can disconnect any time in the menu under Health & Fitness.';

  @override
  String onboardingHealthConnect(String service) {
    return 'Connect $service';
  }

  @override
  String onboardingHealthConnected(String service) {
    return '$service is connected.';
  }

  @override
  String get onboardingHealthFailed =>
      'Not connected. You can try again later in the menu.';

  @override
  String get onboardingAiTitle => 'AI help, if you want it';

  @override
  String get onboardingAiBody =>
      'The diary works without AI. For help such as estimating a meal from a photo or planning a week, there are two ways:';

  @override
  String get onboardingAiOwnKey => 'Your own API key';

  @override
  String get onboardingAiOwnKeyHint =>
      'Requests go from this device straight to the provider you choose.';

  @override
  String get onboardingAiAccount => 'Optional free PlatePal account';

  @override
  String get onboardingAiAccountHint =>
      'Sign in and use AI with included monthly usage, without an API key.';

  @override
  String get onboardingAiConsent =>
      'Nothing is sent until you tap an AI feature. The first time, the app asks for your consent.';

  @override
  String get onboardingAiLater =>
      'Set it up whenever you like in the menu under AI & Features.';

  @override
  String get onboardingPlatePalTitle => 'Cooking with others?';

  @override
  String get onboardingPlatePalBody =>
      'PlatePal is our app for sharing meals with others. You can bring dishes over from PlatePal and connect both apps later in the menu. This is optional.';

  @override
  String get onboardingFinishTitle => 'Your targets are set.';

  @override
  String get onboardingFinishBody =>
      'Estimated from your basics. You can change them any time.';

  @override
  String get onboardingFinishSkippedTitle => 'You\'re all set.';

  @override
  String get onboardingFinishSkippedBody =>
      'Without profile basics the app uses standard targets. Add your basics in the menu under Profile whenever you like.';

  @override
  String get onboardingFinishPerDay => 'Per day';

  @override
  String onboardingFinishKcal(String value) {
    return '$value kcal';
  }

  @override
  String onboardingFinishGrams(String value) {
    return '$value g';
  }

  @override
  String get onboardingFinishLogFirst => 'Log your first meal';

  @override
  String get onboardingFinishGoToApp => 'Go to the app';

  @override
  String get onboardingFinishDone => 'Done';

  @override
  String get onboardingSaveFailed => 'That didn\'t work. Please try again.';

  @override
  String get screensMenuReplayOnboarding => 'Show the intro again';

  @override
  String get screensMenuReplayOnboardingSubtitle =>
      'Language, profile basics and what the app does';

  @override
  String get screensMealPlanTitle => 'Meal plan';

  @override
  String get screensMealPlanOpen => 'Weekly meal plan';

  @override
  String screensMealPlanWeekRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get screensMealPlanPreviousWeek => 'Previous week';

  @override
  String get screensMealPlanNextWeek => 'Next week';

  @override
  String get screensMealPlanThisWeek => 'This week';

  @override
  String get screensMealPlanCopyLastWeek => 'Copy last week';

  @override
  String screensMealPlanCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied $count items from last week.',
      one: 'Copied 1 item from last week.',
      zero: 'Last week has nothing planned.',
    );
    return '$_temp0';
  }

  @override
  String get screensMealPlanClearWeek => 'Clear week';

  @override
  String get screensMealPlanClearWeekTitle => 'Clear this week?';

  @override
  String screensMealPlanClearWeekBody(String range) {
    return 'This removes everything planned for $range. Your diary entries stay as they are.';
  }

  @override
  String get screensMealPlanClearWeekConfirm => 'Clear';

  @override
  String get screensMealPlanCancel => 'Cancel';

  @override
  String get screensMealPlanEmptyTitle => 'Nothing planned yet.';

  @override
  String get screensMealPlanEmptyBody =>
      'Add dishes or notes to any day, or ask the chat for a weekly plan.';

  @override
  String get screensMealPlanAskChat => 'Ask the chat';

  @override
  String screensMealPlanAddTo(String day) {
    return 'Add to $day';
  }

  @override
  String get screensMealPlanNothingThisDay => 'Nothing planned.';

  @override
  String screensMealPlanPlanned(
    String kcal,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Planned: $kcal kcal · P $protein g · C $carbs g · F $fat g';
  }

  @override
  String screensMealPlanPlannedSemantics(
    String kcal,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Planned $kcal kilocalories, $protein grams protein, $carbs grams carbs, $fat grams fat';
  }

  @override
  String screensMealPlanUnderTarget(String kcal, String target) {
    return '$kcal kcal under your target of $target kcal';
  }

  @override
  String screensMealPlanOverTarget(String kcal, String target) {
    return '$kcal kcal over your target of $target kcal';
  }

  @override
  String screensMealPlanOnTarget(String target) {
    return 'Matches your target of $target kcal';
  }

  @override
  String screensMealPlanWithoutValues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items have no nutrition values.',
      one: '1 item has no nutrition values.',
    );
    return '$_temp0';
  }

  @override
  String screensMealPlanServings(String servings) {
    return '$servings servings';
  }

  @override
  String screensMealPlanItemKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String get screensMealPlanNoValues => 'No values';

  @override
  String get screensMealPlanDishDeleted =>
      'Dish deleted, saved values are used';

  @override
  String get screensMealPlanAiBadge => 'AI suggestion';

  @override
  String get screensMealPlanLoggedBadge => 'Logged';

  @override
  String screensMealPlanItemActions(String name) {
    return 'Options for $name';
  }

  @override
  String get screensMealPlanLogThis => 'Log this';

  @override
  String get screensMealPlanLogAgain => 'Log again';

  @override
  String screensMealPlanLoggedFor(String day) {
    return 'Logged for $day.';
  }

  @override
  String get screensMealPlanMove => 'Move';

  @override
  String get screensMealPlanChangeServings => 'Change servings';

  @override
  String get screensMealPlanRemove => 'Remove';

  @override
  String get screensMealPlanSave => 'Save';

  @override
  String get screensMealPlanAddTitle => 'Add to plan';

  @override
  String get screensMealPlanMoveTitle => 'Move to';

  @override
  String get screensMealPlanDay => 'Day';

  @override
  String get screensMealPlanMeal => 'Meal';

  @override
  String get screensMealPlanFromDishes => 'My dishes';

  @override
  String get screensMealPlanFreeText => 'Free text';

  @override
  String get screensMealPlanSearchDishes => 'Search your dishes';

  @override
  String get screensMealPlanNoDishes =>
      'No dishes found. Add a free text entry instead.';

  @override
  String get screensMealPlanFreeTextName => 'What do you plan to eat?';

  @override
  String get screensMealPlanPerServingOptional => 'Per serving (optional)';

  @override
  String get screensMealPlanKcalField => 'Energy (kcal)';

  @override
  String get screensMealPlanProteinField => 'Protein (g)';

  @override
  String get screensMealPlanCarbsField => 'Carbs (g)';

  @override
  String get screensMealPlanFatField => 'Fat (g)';

  @override
  String get screensMealPlanServingsField => 'Servings';

  @override
  String get screensMealPlanAdd => 'Add';

  @override
  String get screensMealPlanNameRequired => 'Enter a name.';

  @override
  String screensMealPlanNumberRange(String min, String max) {
    return 'Enter a number from $min to $max.';
  }

  @override
  String get screensMealPlanNeedsValuesTitle => 'Add values to log it';

  @override
  String screensMealPlanNeedsValuesBody(String name) {
    return '$name has no nutrition values yet. Enter them per serving.';
  }

  @override
  String get screensMealPlanError => 'That didn\'t work. Please try again.';

  @override
  String screensMealPlanSlotFull(int max) {
    return 'This meal already has $max items.';
  }

  @override
  String get screensMealPlanLocalNote =>
      'Your plan is stored only on this device.';

  @override
  String get screensMealPlanExportTitle => 'Meal plans';

  @override
  String get screensMealPlanExportDescription => 'Your weekly plans';

  @override
  String get componentsChatMealPlanProposalTitle => 'Weekly plan proposal';

  @override
  String get componentsChatMealPlanProposalAiNote =>
      'Generated by AI. Nutrition values are estimates and can be wrong. Nothing is saved until you add it.';

  @override
  String get componentsChatMealPlanProposalWeek => 'Add to';

  @override
  String componentsChatMealPlanProposalSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items to the plan',
      one: 'Add 1 item to the plan',
    );
    return '$_temp0';
  }

  @override
  String get componentsChatMealPlanProposalDismiss => 'Dismiss';

  @override
  String get componentsChatMealPlanProposalSaved => 'Added to your meal plan';

  @override
  String get componentsChatMealPlanProposalDismissed => 'Dismissed';

  @override
  String get componentsChatMealPlanProposalOpenPlan => 'Open plan';

  @override
  String componentsChatMealPlanProposalRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get componentsChatMealPlanProposalInvalid =>
      'This plan proposal could not be read.';

  @override
  String componentsChatMealPlanProposalDayTotal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String get dishFormScaleAmounts => 'Scale amounts with servings';

  @override
  String get dishFormSomeValuesMissing =>
      'Some ingredients have no values. The total may be too low.';

  @override
  String get dishFormValuesNotChecked =>
      'These values are as the author stated them and have not been checked.';

  @override
  String get dishFormValuesScaledNotChecked =>
      'Scaled from the author\'s values and not checked.';

  @override
  String get communityMenuTitle => 'Community';

  @override
  String get communityMenuSubtitle => 'Browse meals other people shared';

  @override
  String get communityTabLabel => 'Community';

  @override
  String get communityTitle => 'Community';

  @override
  String get communityIntroLine1 => 'Browse shared meals without an account.';

  @override
  String get communityIntroLine2 =>
      'Join later to add friends and share your own.';

  @override
  String get communityIntroLine3 => 'Everything here is optional.';

  @override
  String get communityIntroBrowse => 'Browse';

  @override
  String get communityIntroNotNow => 'Not now';

  @override
  String get communityIntroRules => 'Community rules';

  @override
  String get communityIntroPrivacy => 'Privacy';

  @override
  String get communityDiscover => 'Discover';

  @override
  String get communityEmptyTitle => 'Nothing here yet';

  @override
  String get communityEmptyText =>
      'No one has shared a meal yet. Check back soon.';

  @override
  String get communityOfflineBanner =>
      'You are offline. Showing the last saved posts.';

  @override
  String get communityLoadFailed => 'Posts could not be loaded.';

  @override
  String get communityRetry => 'Try again';

  @override
  String get communityLoadMore => 'Load more';

  @override
  String get communityFromTracker => 'from Tracker';

  @override
  String get communityFromPlatePal => 'from PlatePal';

  @override
  String get communityNoAmounts => 'No amounts yet';

  @override
  String communityCardNutrition(
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return '$calories kcal · P $protein · C $carbs · F $fat per serving';
  }

  @override
  String get communityAddToDishes => 'Add to my dishes';

  @override
  String get communityPostMenuTooltip => 'More';

  @override
  String get communityMenuEatTogether => 'Eat together in PlatePal';

  @override
  String get communityMenuShareLink => 'Share link';

  @override
  String get communityMenuReport => 'Report';

  @override
  String communityMenuBlock(String name) {
    return 'Block @$name';
  }

  @override
  String communityBlocked(String name) {
    return 'Blocked @$name. Their posts are hidden.';
  }

  @override
  String get communityUnblock => 'Undo';

  @override
  String get communityAgoNow => 'just now';

  @override
  String communityAgoMinutes(int count) {
    return '$count min ago';
  }

  @override
  String communityAgoHours(int count) {
    return '$count h ago';
  }

  @override
  String communityAgoDays(int count) {
    return '$count d ago';
  }

  @override
  String get communityTesterTitle => 'Help us launch: become a tester';

  @override
  String get communityTesterText =>
      'PlatePal is not public on Google Play yet. It needs 12 testers for 14 days. It is free and takes a few short steps on Android.';

  @override
  String get communityTesterTestPlatePal => 'Test PlatePal';

  @override
  String get communityTesterInvite => 'Invite someone to test the Tracker';

  @override
  String communityTesterInviteText(String url) {
    return 'Help PlatePal Tracker launch: become a tester. $url';
  }

  @override
  String get communityTesterDismiss => 'Close';

  @override
  String get communityPostGone => 'This post is no longer public.';

  @override
  String get communityPostNotFound => 'This post was not found.';

  @override
  String get communityIngredients => 'Ingredients';

  @override
  String communityPerServing(
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Per serving: $calories kcal · P $protein g · C $carbs g · F $fat g';
  }

  @override
  String communityWholeRecipe(
    String servings,
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Whole recipe ($servings servings): $calories kcal · P $protein g · C $carbs g · F $fat g';
  }

  @override
  String get communityNoNutritionShared =>
      'The author shared no nutrition values';

  @override
  String get communityValuesNotChecked =>
      'Values come from the author and are not checked.';

  @override
  String get communityLogNow => 'Log now';

  @override
  String communityImportAttribution(String name) {
    return 'From @$name on plate-pal.de/recipes';
  }

  @override
  String get communityImportAgainTitle => 'You already added this';

  @override
  String get communityImportAgainText =>
      'Update your copy or add it as a new dish?';

  @override
  String get communityImportUpdateCopy => 'Update my copy';

  @override
  String get communityImportAddAsNew => 'Add as new';

  @override
  String get communityEatTogetherFailed => 'PlatePal could not be opened.';

  @override
  String get communityLinkPromptTitle => 'Load this post?';

  @override
  String get communityLinkPromptText =>
      'You opened a link to a post. Loading it contacts the PlatePal server. The community stays off.';

  @override
  String get communityLinkLoad => 'Load';

  @override
  String get communityLinkCancel => 'Cancel';

  @override
  String get communityReportTitle => 'Report';

  @override
  String get communityReportReasonLabel => 'Why are you reporting this?';

  @override
  String get communityReportExplanation => 'Explanation (optional)';

  @override
  String get communityReportLegalReason =>
      'Which law does it break? (optional)';

  @override
  String get communityReportGoodFaith =>
      'I confirm that my report is accurate and made in good faith.';

  @override
  String get communityReportName => 'Your name';

  @override
  String get communityReportEmail => 'Your e-mail';

  @override
  String get communityReportSubmit => 'Send report';

  @override
  String get communityReportSent => 'Thank you. We will review your report.';

  @override
  String get communityReportFailed => 'The report could not be sent.';

  @override
  String get communityReportRateLimit =>
      'Too many reports today. Try again tomorrow.';

  @override
  String get communityReportInvalidEmail => 'Enter a valid e-mail address.';

  @override
  String get communityReasonPrankOrNonsense => 'Prank or nonsense';

  @override
  String get communityReasonNotFood => 'Not food';

  @override
  String get communityReasonSpamOrAds => 'Spam or ads';

  @override
  String get communityReasonPeopleInPhoto => 'People in the photo';

  @override
  String get communityReasonNotOwnPhoto => 'Not the author\'s own photo';

  @override
  String get communityReasonMisleadingNutrition =>
      'Misleading nutrition values';

  @override
  String get communityReasonDangerousAdvice => 'Dangerous advice';

  @override
  String get communityReasonHateOrHarassment => 'Hate or harassment';

  @override
  String get communityReasonSexualContent => 'Sexual content';

  @override
  String get communityReasonIllegalContent => 'Illegal content';

  @override
  String get communityReasonPersonalData => 'Personal data';

  @override
  String get communityReasonDuplicate => 'Duplicate';

  @override
  String get communityReasonOther => 'Something else';

  @override
  String get communityStatusInReview => 'In review';

  @override
  String get communityStatusPublished => 'Published';

  @override
  String get communityStatusRejected => 'Not published';

  @override
  String get communityStatusRemoved => 'Removed';

  @override
  String get shareMenuEntry => 'Share to showcase';

  @override
  String get shareTitle => 'Share to the showcase';

  @override
  String get shareAudienceEveryone =>
      'Everyone · reviewed before it appears on plate-pal.de/recipes';

  @override
  String get shareReviewNote =>
      'An admin checks every post before it appears. Until then it shows as \"In review\" in My posts and only you can see it.';

  @override
  String get shareProfileLine =>
      'Public posts also appear on your public profile page.';

  @override
  String get sharePreview => 'Preview';

  @override
  String get sharePreviewUnavailable =>
      'No preview: this dish cannot be posted yet.';

  @override
  String get shareAddPhoto => 'Add a photo';

  @override
  String get shareChangePhoto => 'Change photo';

  @override
  String get sharePhotoCamera => 'Camera';

  @override
  String get sharePhotoGallery => 'Gallery';

  @override
  String get sharePhotoRequired => 'A photo of your meal is required.';

  @override
  String get sharePhotoUnreadable =>
      'This photo could not be read. Pick a different one.';

  @override
  String get shareCaptionLabel => 'Caption (optional)';

  @override
  String get shareIncludeNutrition => 'Share nutrition values';

  @override
  String get shareIncludeNutritionHint =>
      'Calories and macros are shown on the post. Turn off to hide them.';

  @override
  String get shareRights =>
      'This is my own photo. Nobody can be recognised in it, or they agreed that it is shown publicly.';

  @override
  String get shareSubmit => 'Share';

  @override
  String get shareSending => 'Sending…';

  @override
  String get shareSentTitle => 'Sent for review';

  @override
  String get shareSentText =>
      'An admin checks every post before it appears on plate-pal.de/recipes. Nothing is public yet. You can follow the status in My posts.';

  @override
  String get shareOpenMyPosts => 'Open My posts';

  @override
  String get shareDone => 'Done';

  @override
  String get shareMobileData =>
      'You are on mobile data. The photo and recipe are uploaded only if you allow it.';

  @override
  String get shareUseMobileOnce => 'Use mobile data once';

  @override
  String get shareOffline => 'No connection. Try again when you are online.';

  @override
  String get sharePausedTitle => 'Sharing is paused';

  @override
  String get sharePausedText =>
      'Sharing to the showcase is not open for your account right now.';

  @override
  String get shareClose => 'Close';

  @override
  String get payloadErrEmptyTitle => 'Give the dish a name first.';

  @override
  String get payloadErrTitleTooLong =>
      'The dish name is too long (80 characters at most).';

  @override
  String get payloadErrCaptionTooLong =>
      'The caption is too long (600 characters at most).';

  @override
  String get payloadErrNoIngredients =>
      'Add at least one ingredient to the dish first.';

  @override
  String get payloadErrTooManyIngredients =>
      'The dish has too many ingredients (50 at most).';

  @override
  String get payloadErrContainsLink =>
      'Names and captions cannot contain a link, e-mail address or phone number.';

  @override
  String get payloadErrTooLarge => 'This dish is too large to share.';

  @override
  String get payloadErrInvalidText =>
      'The name or caption has characters that cannot be shown. Remove them and try again.';

  @override
  String get payloadErrInvalidIngredient =>
      'An ingredient has an empty or too long name or unit, or characters that cannot be shown.';

  @override
  String get payloadErrValueTooLarge =>
      'An amount or nutrition value is too large to share. Check the numbers of the dish.';

  @override
  String get showcaseErrGeneric => 'Sharing did not work. Try again later.';

  @override
  String get showcaseErrNetwork =>
      'The server could not be reached. Check your connection and try again.';

  @override
  String get showcaseErrImageTooLarge =>
      'The photo is too large. Pick a smaller one.';

  @override
  String get showcaseErrBadImage =>
      'This photo cannot be used. Pick a JPEG or PNG photo of your meal.';

  @override
  String get showcaseErrRateLimit =>
      'Too many requests. Try again in a little while.';

  @override
  String get showcaseErrPostLimit =>
      'You have reached the limit of posts for now. Try again later.';

  @override
  String get showcaseErrPaused =>
      'Sharing to the showcase is not open for your account right now.';

  @override
  String get showcaseErrProfileRequired =>
      'Create your community profile first.';

  @override
  String get showcaseErrPostExists =>
      'This dish is already waiting for review or is public. Withdraw that post in My posts first.';

  @override
  String get showcaseErrHandleTaken =>
      'That handle is taken. Pick another one.';

  @override
  String get showcaseErrBadProfile =>
      'Your profile details were not accepted. Check the handle and name.';

  @override
  String get showcaseErrRulesRequired =>
      'The rules could not be accepted. Update the app and try again.';

  @override
  String get showcaseErrEmailUnverified =>
      'Confirm your e-mail address in your PlatePal account first.';

  @override
  String get showcaseErrLoginRequired =>
      'Sign in to your PlatePal account first.';

  @override
  String get showcaseErrQueueFull =>
      'The review queue is full right now. Try again later.';

  @override
  String get showcaseErrBadPost =>
      'This post was not accepted. Check the name, caption and ingredients for links, contact details or odd characters.';

  @override
  String get showcaseErrOff => 'The showcase is switched off at the moment.';

  @override
  String get joinTitle => 'Join the community';

  @override
  String get joinIntro =>
      'Pick the name that is shown on your posts. Nothing is public until an admin approves a post.';

  @override
  String get joinHandle => 'Handle';

  @override
  String get joinHandleHelp =>
      '3 to 20 characters: a to z, 0 to 9 and _, starting with a letter';

  @override
  String get joinHandleInvalid =>
      'Use 3 to 20 characters: a to z, 0 to 9 and _, starting with a letter.';

  @override
  String get joinDisplayName => 'Display name';

  @override
  String get joinDisplayNameInvalid => 'Use 1 to 30 visible characters.';

  @override
  String get joinAvatar => 'Avatar';

  @override
  String get joinRules =>
      'I accept the community rules and have read the privacy policy.';

  @override
  String get joinNoPeople =>
      'Post only photos of your own meals. Do not show people without their consent.';

  @override
  String get joinAgeTitle => 'Are you 16 or older?';

  @override
  String get joinAgeYes => 'Yes, I am 16 or older';

  @override
  String get joinAgeNo => 'No, I am younger';

  @override
  String get joinUnderAge =>
      'You need to be 16 or older to post. You can still browse the community.';

  @override
  String get joinSubmit => 'Join and continue';

  @override
  String get joinRulesLink => 'Read the rules';

  @override
  String get joinPrivacyLink => 'Privacy policy';

  @override
  String get myPostsTitle => 'My posts';

  @override
  String get myPostsOpen => 'My posts';

  @override
  String get myPostsEmpty => 'You have not shared a meal yet.';

  @override
  String get myPostsLoadFailed => 'Your posts could not be loaded.';

  @override
  String get myPostsStatusPublic => 'Public';

  @override
  String get myPostsInReviewHint =>
      'Waiting for an admin. Only you can see it.';

  @override
  String get myPostsDelete => 'Delete';

  @override
  String get myPostsDeleteTitle => 'Delete this post?';

  @override
  String get myPostsDeleteText =>
      'The post and its photo are removed from the showcase. Your dish stays in the app.';

  @override
  String get myPostsDeleteConfirm => 'Delete';

  @override
  String get myPostsDeleteFailed => 'The post could not be deleted.';

  @override
  String get myPostsReasonsTitle => 'Why this post is not public';

  @override
  String myPostsRestriction(String value) {
    return 'What happened: $value';
  }

  @override
  String get myPostsGround => 'Reason';

  @override
  String get myPostsClause => 'Rule';

  @override
  String get myPostsFacts => 'Facts';

  @override
  String myPostsRedress(String date) {
    return 'You can object until $date.';
  }

  @override
  String get myPostsRestrictionNotPublished => 'Not published';

  @override
  String get myPostsRestrictionRemoved => 'Removed';

  @override
  String get myPostsRestrictionRemovedEverywhere => 'Removed everywhere';

  @override
  String get myPostsMenu => 'More';

  @override
  String get myPostsTurnOff => 'Turn community off';

  @override
  String get myPostsTurnOffTitle => 'Turn the community off?';

  @override
  String get myPostsTurnOffText =>
      'This only hides the community on this phone and stops all contact with it. Your profile and posts stay on the server and public posts stay public. To remove them, use \"Leave community\" instead.';

  @override
  String get myPostsTurnOffConfirm => 'Turn off';

  @override
  String get myPostsCancel => 'Cancel';

  @override
  String get myPostsRetry => 'Try again';

  @override
  String get myPostsLeave => 'Leave community and delete my posts';

  @override
  String get myPostsLeaveTitle => 'Leave the community?';

  @override
  String get myPostsLeaveText =>
      'Your community profile and all your posts and photos are deleted from the server. Your PlatePal account and your own dishes in the app stay. This cannot be undone.';

  @override
  String get myPostsLeaveConfirm => 'Delete and leave';

  @override
  String get myPostsLeaveFailed =>
      'Leaving did not work. Nothing was changed. Try again later.';

  @override
  String get myPostsAutomatedYes => 'Automated detection: yes';

  @override
  String get myPostsAutomatedNo => 'Automated detection: no';

  @override
  String get myPostsDecidedByPerson => 'Decided by a person';

  @override
  String get myPostsDecidedAutomatically => 'Decided automatically';

  @override
  String get myPostsRedressTitle => 'How you can object';

  @override
  String get myPostsRedressComplaint =>
      '1. Complaint to us, within 6 months: write to info@plate-pal.de and name the post. A person decides on it.';

  @override
  String get myPostsRedressOutOfCourt =>
      '2. Out-of-court dispute settlement: you can turn to a certified body of your choice (Art. 21 DSA).';

  @override
  String get myPostsRedressCourt => '3. Court: you can always go to court.';

  @override
  String get screensAppIconTitle => 'App icon';

  @override
  String get screensAppIconSubtitle => 'Choose the icon on your home screen';

  @override
  String get screensAppIconHint =>
      'Your new icon appears once you leave the app. On some phones you have to put it back on the home screen yourself.';

  @override
  String get screensAppIconChangeFailed =>
      'The icon couldn\'t be changed. Please try again.';

  @override
  String get screensAppIconClassic => 'Classic';

  @override
  String get screensAppIconNeon => 'Neon';

  @override
  String get screensAppIconBeast => 'Beast mode';

  @override
  String get screensAppIconNinja => 'Ninja';

  @override
  String get screensAppIconLift => 'Heavy lifter';

  @override
  String get screensAppIconPixel => '8-bit';

  @override
  String get communitySoonTitle => 'Community opens soon';

  @override
  String get communitySoonText =>
      'The community feed is not open yet. We are still getting it ready, so check back in a little while.';

  @override
  String get screensSettingsChatAgentSettingsFoodPhotoTitle =>
      'New food photo analysis (test)';

  @override
  String get screensSettingsChatAgentSettingsFoodPhotoSubtitle =>
      'A specialised model estimates ingredients and weights from your meal photos. Switch it off to return to the previous analysis, so you can compare both.';

  @override
  String get componentsChatDishSuggestionCardFoodPhotoSource =>
      'Food photo model (test)';

  @override
  String get servicesChatAgentFoodPhotoNeutralReply =>
      'I analysed your photo. The ingredients, weight and calories are on the dish card below. Check the weight there if it does not look right.';
}
