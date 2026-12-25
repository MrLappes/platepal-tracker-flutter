// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get screensCalendarHasMealsLogged => 'Einträge vorhanden';

  @override
  String get screensCalendarFailedToLoadDates =>
      'Kalenderdaten konnten nicht geladen werden';

  @override
  String get screensCalendarFailedToLoadSummary =>
      'Ernährungsübersicht konnte nicht geladen werden';

  @override
  String get screensCalendarProfileNudge =>
      'Profil einrichten, um Tagesziele zu erhalten';

  @override
  String get screensCalendarSetUpProfile => 'Profil einrichten';

  @override
  String get screensCalendarLogMeal => 'Mahlzeit eintragen';

  @override
  String get screensCalendarEmptyToday =>
      'Heute ist noch nichts eingetragen. Was gab\'s?';

  @override
  String get screensCalendarEmptyPast =>
      'An diesem Tag ist nichts eingetragen. Das ist völlig in Ordnung.';

  @override
  String get screensCalendarEmptyFuture => 'Dieser Tag ist noch frei.';

  @override
  String screensCalendarCaloriesPerServing(int calories) {
    return '$calories kcal pro Portion';
  }

  @override
  String get componentsCalendarCalendarDayDetailErrorLoadingMeals =>
      'Mahlzeiten konnten nicht geladen werden';

  @override
  String get componentsCalendarCalendarDayDetailNoMealsLoggedForDay =>
      'Keine Mahlzeiten für diesen Tag protokolliert';

  @override
  String get componentsCalendarCalendarDayDetailUnknownDish =>
      'Unbekanntes Gericht';

  @override
  String get componentsCalendarMacroSummaryCalories => 'Kalorien';

  @override
  String get componentsCalendarMacroSummaryCarbs => 'Kohlenhydrate';

  @override
  String get componentsCalendarMacroSummaryEstimatedCalories =>
      'Geschätzte Kalorien';

  @override
  String get componentsCalendarMacroSummaryEstimatedCaloriesMessage =>
      'Diese Daten sind basierend auf deinen Profileinstellungen und deinem Aktivitätslevel geschätzt, da für dieses Datum keine Gesundheitsdaten verfügbar waren.';

  @override
  String get componentsCalendarMacroSummaryEstimatedCaloriesToday =>
      'Geschätzte Kalorien (Heute)';

  @override
  String get componentsCalendarMacroSummaryEstimatedCaloriesTodayMessage =>
      'Das ist dein geschätzter Kalorienverbrauch für heute basierend auf deinem Aktivitätslevel. Da der Tag noch nicht abgeschlossen ist, entspricht er deinem Grundumsatz plus geschätzter Aktivität. Deine tatsächlich verbrannten Kalorien können höher sein, wenn du heute mehr Aktivitäten durchführst.';

  @override
  String get componentsCalendarMacroSummaryFat => 'Fett';

  @override
  String get componentsCalendarMacroSummaryFiber => 'Ballaststoffe';

  @override
  String get componentsCalendarMacroSummaryGetAiTip => 'KI-Tipp';

  @override
  String componentsCalendarMacroSummaryPercentOfGoal(int percent) {
    return '$percent % des Ziels';
  }

  @override
  String componentsCalendarMacroSummaryOverBy(String amount, String unit) {
    return '$amount $unit über dem Ziel';
  }

  @override
  String get componentsCalendarMacroSummaryHealthDataMessage =>
      'Diese Daten wurden von den Gesundheitsdaten auf deinem Telefon gesammelt und liefern genaue Informationen über verbrannte Kalorien aus deinen Fitnessaktivitäten für diesen vollständigen Tag.';

  @override
  String get componentsCalendarMacroSummaryHealthDataTitle =>
      'Gesundheitsdaten';

  @override
  String get componentsCalendarMacroSummaryHealthDataTodayMessage =>
      'Diese Daten wurden von den Gesundheitsdaten auf deinem Telefon gesammelt. Da der heutige Tag noch nicht abgeschlossen ist, zeigt dies die bisher heute verbrannten Kalorien an. Deine Gesamtsumme kann sich erhöhen, wenn du im Lauf des Tages weitere Aktivitäten durchführst.';

  @override
  String get componentsCalendarMacroSummaryHealthDataTodayPartial =>
      'Gesundheitsdaten (Heute - Teilweise)';

  @override
  String get componentsCalendarMacroSummaryNutritionSummary => 'Nährwerte';

  @override
  String get componentsCalendarMacroSummaryProtein => 'Protein';

  @override
  String get componentsCalendarMacroSummaryCompactProtein => 'Protein';

  @override
  String get componentsCalendarMacroSummaryCompactCarbs => 'Kohlenh.';

  @override
  String get componentsCalendarMacroSummaryCompactFat => 'Fett';

  @override
  String get componentsCommonOk => 'OK';

  @override
  String get componentsChatAgentStepsModalAgentProcessingSteps =>
      'Agenten-Prozessschritte';

  @override
  String get componentsChatAgentStepsModalCopiedToClipboard =>
      'In die Zwischenablage kopiert';

  @override
  String get componentsChatAgentStepsModalCopyAll => 'Alles kopieren';

  @override
  String get componentsChatAgentStepsModalViewFullData =>
      'Gesamte Daten anzeigen';

  @override
  String get componentsChatAgentStepsModalViewFullPrompt =>
      'Gesamtes Prompt anzeigen';

  @override
  String get componentsChatAgentStepsModalThinkingProcessTitle =>
      '🧠 Denkprozess';

  @override
  String get componentsChatAgentStepsModalThinkingProcessSubtitle =>
      'Echtzeit-Denkschritte des Agenten';

  @override
  String get componentsChatAgentStepsModalProcessingStepsTitle =>
      '⚙️ Verarbeitungs-Schritte';

  @override
  String get componentsChatAgentStepsModalProcessingStepsSubtitle =>
      'Detaillierte Schritt-für-Schritt-Ausführung';

  @override
  String get componentsChatAgentStepsModalProcessingSummary =>
      'Verarbeitungszusammenfassung';

  @override
  String get componentsChatAgentStepsModalCopySummaryTooltip =>
      'Zusammenfassungsdaten kopieren';

  @override
  String get componentsChatAgentStepsModalProcessingTime => 'Verarbeitungszeit';

  @override
  String get componentsChatAgentStepsModalBotType => 'Bot-Typ';

  @override
  String get componentsChatAgentStepsModalTotalSteps => 'Gesamtschritte';

  @override
  String get componentsChatAgentStepsModalSkippedSteps =>
      'Übersprungene Schritte';

  @override
  String get componentsChatAgentStepsModalFailedSteps =>
      'Fehlgeschlagene Schritte';

  @override
  String get componentsChatAgentStepsModalErrorRecovery => 'Fehlerbehebung';

  @override
  String get componentsChatAgentStepsModalCompletedSteps =>
      'Abgeschlossene Schritte';

  @override
  String get componentsChatAgentStepsModalDeepSearch => 'Tiefensuche';

  @override
  String get componentsChatAgentStepsModalEnabled => 'Aktiviert';

  @override
  String get componentsChatAgentStepsModalDisabled => 'Deaktiviert';

  @override
  String get componentsChatAgentStepsModalModifications => 'Änderungen';

  @override
  String get componentsChatAgentStepsModalNoModifications => 'Keine nötig ✨';

  @override
  String get componentsChatAgentStepsModalPerfectProcessing =>
      'Perfekte Verarbeitung! Keine Korrekturen oder Modifikationen erforderlich.';

  @override
  String get componentsChatAgentStepsModalPipelineModificationsTitle =>
      '✨ Pipeline-Änderungen';

  @override
  String get componentsChatAgentStepsModalPipelineModificationsSubtitle =>
      'Keine Änderungen erforderlich - deine Anfrage wurde problemlos verarbeitet!';

  @override
  String get componentsChatAgentStepsModalStepModifications =>
      '🔧 Schritt-Änderungen';

  @override
  String get componentsChatAgentStepsModalCopyModifications =>
      'Änderungen kopieren';

  @override
  String componentsChatAgentStepsModalSummaryLabel(String summary) {
    return 'Zusammenfassung: $summary';
  }

  @override
  String get componentsChatAgentStepsModalEnhancedSystemPrompt =>
      '🤖 Verbesserter System-Prompt';

  @override
  String get componentsChatAgentStepsModalCopyEnhancedPrompt =>
      'Verbesserten System-Prompt kopieren';

  @override
  String get componentsChatDishSuggestionCardHighProtein =>
      'Proteinreiches Gericht';

  @override
  String get componentsChatDishSuggestionCardHighCarb =>
      'Kohlenhydratreiches Gericht';

  @override
  String get componentsChatDishSuggestionCardHighFat => 'Fettreiches Gericht';

  @override
  String get componentsChatDishSuggestionCardBalanced => 'Ausgewogenes Gericht';

  @override
  String get componentsChatDishSuggestionCardUnbalanced =>
      'Unausgewogenes Gericht';

  @override
  String get componentsChatDishSuggestionCardProtein => 'Protein';

  @override
  String get componentsChatDishSuggestionCardCarbs => 'Kohlenhydrate';

  @override
  String get componentsChatDishSuggestionCardFat => 'Fett';

  @override
  String get componentsChatMessageBubbleYou => 'Du';

  @override
  String get componentsChatMessageBubbleAssistant => 'Tilli';

  @override
  String get componentsChatMessageBubbleBotTag => 'Bot';

  @override
  String get componentsChatMessageBubbleSending => 'Wird gesendet...';

  @override
  String get componentsChatMessageBubbleSuggestedDishes =>
      'Vorgeschlagene Gerichte';

  @override
  String get componentsChatMessageBubbleRecommendation => 'Empfehlung';

  @override
  String get componentsChatMessageBubbleNoRecommendationsAvailable =>
      'Keine Empfehlungen verfügbar.';

  @override
  String componentsChatAgentStepsModalLengthLabel(int count) {
    return 'Länge: $count Zeichen';
  }

  @override
  String get componentsChatAgentStepsModalTechnicalDetails =>
      'Technische Details';

  @override
  String get componentsChatAgentStepsModalDataChanges => 'Datenänderungen';

  @override
  String get componentsChatAgentStepsModalBefore => 'Vorher';

  @override
  String get componentsChatAgentStepsModalAfter => 'Nachher';

  @override
  String get componentsChatAgentStepsModalStatusSkipped => 'Übersprungen';

  @override
  String get componentsChatAgentStepsModalStatusErrorRecovered =>
      'Fehler behoben';

  @override
  String get componentsChatAgentStepsModalStatusErrorHandlingFailed =>
      'Fehlerbehandlung fehlgeschlagen';

  @override
  String get componentsChatAgentStepsModalStatusCompletedSuccessfully =>
      'Erfolgreich abgeschlossen';

  @override
  String get componentsChatAgentStepsModalFailed => 'Fehlgeschlagen';

  @override
  String get componentsChatAgentStepsModalSeverityLow => 'Niedrig';

  @override
  String get componentsChatAgentStepsModalSeverityMedium => 'Mittel';

  @override
  String get componentsChatAgentStepsModalSeverityHigh => 'Hoch';

  @override
  String get componentsChatAgentStepsModalSeverityCritical => 'Kritisch';

  @override
  String get componentsChatAgentStepsModalBadgeEmergencyOverrides =>
      'Notfall-Überschreibungen';

  @override
  String get componentsChatAgentStepsModalBadgeAiValidations =>
      'KI-Validierungen';

  @override
  String get componentsChatAgentStepsModalBadgeAutomaticFixes =>
      'Automatische Korrekturen';

  @override
  String componentsChatAgentStepsModalTotalModifications(int count) {
    return 'Gesamtänderungen: $count';
  }

  @override
  String get componentsChatAgentStepsModalSkipDetails =>
      '⏭️ Details überspringen';

  @override
  String get componentsChatAgentStepsModalMetadata => '📊 Metadaten';

  @override
  String get componentsChatAgentStepsModalDataOutput => '📤 Datenausgabe';

  @override
  String get componentsChatAgentStepsModalErrorDetails => '❌ Fehlerdetails';

  @override
  String get componentsChatAgentStepsModalRawStepData =>
      '🔍 Rohdaten der Schritte';

  @override
  String componentsChatAgentStepsModalIdLabel(String id) {
    return 'ID: $id';
  }

  @override
  String componentsChatAgentStepsModalTimeLabel(String time) {
    return 'Zeit: $time';
  }

  @override
  String get componentsChatAgentStepsModalUnknownStep => 'Unbekannter Schritt';

  @override
  String get componentsChatAgentStepsModalNoReasonProvided =>
      'Kein Grund angegeben';

  @override
  String get componentsChatAgentStepsModalNoSummaryAvailable =>
      'Keine Zusammenfassung verfügbar';

  @override
  String componentsChatAgentStepsModalListItems(int count) {
    return 'Listeneinträge: $count';
  }

  @override
  String componentsChatAgentStepsModalMapKeys(int count) {
    return 'Zuordnungseinträge: $count';
  }

  @override
  String componentsChatAgentStepsModalMoreItems(int count) {
    return 'Weitere Einträge: $count';
  }

  @override
  String get componentsCommonCopyToClipboard =>
      'In die Zwischenablage kopieren';

  @override
  String get componentsChatBotProfileCustomizationDialogAngryGreg =>
      'Wütender Greg';

  @override
  String get componentsChatBotProfileCustomizationDialogBotName => 'Bot-Name';

  @override
  String get componentsChatBotProfileCustomizationDialogCancel => 'Abbrechen';

  @override
  String get componentsChatBotProfileCustomizationDialogCasualGymBro =>
      'Entspannter Gym-Bro';

  @override
  String get componentsChatBotProfileCustomizationDialogChangeAvatar =>
      'Avatar ändern';

  @override
  String get componentsChatBotProfileCustomizationDialogChooseFromGallery =>
      'Aus Galerie wählen';

  @override
  String get componentsChatBotProfileCustomizationDialogEditBotProfile =>
      'Bot-Profil bearbeiten';

  @override
  String get componentsChatBotProfileCustomizationDialogFitnessCoach =>
      'Fitness-Trainer';

  @override
  String get componentsChatBotProfileCustomizationDialogNiceAndFriendly =>
      'Nett & freundlich';

  @override
  String get componentsChatBotProfileCustomizationDialogPersonality =>
      'Persönlichkeit';

  @override
  String
  get componentsChatBotProfileCustomizationDialogProfessionalNutritionist =>
      'Professioneller Ernährungsberater';

  @override
  String get componentsChatBotProfileCustomizationDialogProfileSaved =>
      'Profil erfolgreich gespeichert';

  @override
  String get componentsChatBotProfileCustomizationDialogProfileSaveFailed =>
      'Profil speichern fehlgeschlagen';

  @override
  String get componentsChatBotProfileCustomizationDialogRemoveAvatar =>
      'Avatar entfernen';

  @override
  String get componentsChatBotProfileCustomizationDialogRequiredField =>
      'Dieses Feld ist erforderlich';

  @override
  String get componentsChatBotProfileCustomizationDialogSave => 'Speichern';

  @override
  String get componentsChatBotProfileCustomizationDialogTakePhoto =>
      'Foto aufnehmen';

  @override
  String get componentsChatBotProfileCustomizationDialogVeryAngryBro =>
      'Sehr wütender Bro';

  @override
  String get componentsChatBotPersonalityDescriptionNutritionist =>
      'Professionell & Evidenzbasiert';

  @override
  String get componentsChatBotPersonalityDescriptionCasualGymbro =>
      'Lässig & Motivierend';

  @override
  String get componentsChatBotPersonalityDescriptionAngryGreg =>
      'Intensiv & Supplement-fokussiert';

  @override
  String get componentsChatBotPersonalityDescriptionVeryAngryBro =>
      'Extrem Intensiv';

  @override
  String get componentsChatBotPersonalityDescriptionFitnessCoach =>
      'Ermutigend & Unterstützend';

  @override
  String get componentsChatBotPersonalityDescriptionNice =>
      'Freundlich & Hilfsbereit';

  @override
  String get componentsChatEditBotProfileTooltip => 'Bot-Profil bearbeiten';

  @override
  String componentsChatChatInputErrorPickingImage(Object error) {
    return 'Fehler beim Auswählen des Bildes: $error';
  }

  @override
  String componentsChatMessageBubbleModificationEmergency(int count) {
    return '$count Notfallkorrekturen angewendet';
  }

  @override
  String componentsChatMessageBubbleModificationAi(int count) {
    return '$count KI-Verbesserungen angewendet';
  }

  @override
  String componentsChatMessageBubbleModificationAutomatic(int count) {
    return '$count automatische Verbesserungen angewendet';
  }

  @override
  String get componentsChatChatInputImageAttached => 'Bild angehängt';

  @override
  String get componentsChatChatInputIngredientsAdded => 'Zutaten hinzugefügt';

  @override
  String componentsChatChatInputRemoveIngredient(String name) {
    return '$name entfernen';
  }

  @override
  String get componentsChatChatInputIngredientAdded =>
      'Zutat zum Chat hinzugefügt';

  @override
  String get componentsChatChatInputAttachments => 'Anhänge hinzufügen';

  @override
  String get componentsChatChatInputScanBarcode => 'Barcode scannen';

  @override
  String get componentsChatChatInputSearchProduct => 'Produkt suchen';

  @override
  String get componentsChatChatInputSendMessage => 'Nachricht senden';

  @override
  String get componentsChatChatInputTypeMessage => 'Nachricht eingeben...';

  @override
  String get componentsChatChatWelcomeAnalyzeNutrition =>
      'Ernährung analysieren';

  @override
  String get componentsChatChatWelcomeCalculateMacros => 'Makros berechnen';

  @override
  String get componentsChatChatWelcomeChatWelcomeSubtitle =>
      'Dein KI-Ernährungsassistent. Frag mich alles rund ums Essen.';

  @override
  String componentsChatChatWelcomeChatWelcomeTitle(String name) {
    return 'Hey, ich bin $name';
  }

  @override
  String get componentsChatChatWelcomeSubtitleNutritionist =>
      'Dein KI-Ernährungsassistent: sachlich, gründlich und mit Blick auf die Evidenz.';

  @override
  String get componentsChatChatWelcomeSubtitleCasualGymbro =>
      'Dein KI-Ernährungsassistent. Locker bleiben, gut essen, dranbleiben.';

  @override
  String get componentsChatChatWelcomeSubtitleAngryGreg =>
      'Dein KI-Ernährungsassistent. Klare Ansagen, viel Protein, keine Ausreden.';

  @override
  String get componentsChatChatWelcomeSubtitleVeryAngryBro =>
      'Dein KI-Ernährungsassistent. Volle Intensität. Also los, was isst du heute?';

  @override
  String get componentsChatChatWelcomeSubtitleFitnessCoach =>
      'Dein KI-Ernährungsassistent. Schritt für Schritt, ich bin an deiner Seite.';

  @override
  String get componentsChatUserAvatarBuddyAvocado => 'Avocado';

  @override
  String get componentsChatUserAvatarBuddyStrawberry => 'Erdbeere';

  @override
  String get componentsChatUserAvatarBuddyLemon => 'Zitrone';

  @override
  String get componentsChatUserAvatarBuddyCarrot => 'Karotte';

  @override
  String get componentsChatUserAvatarBuddyBlueberry => 'Blaubeere';

  @override
  String get componentsChatUserAvatarBuddyToast => 'Toast';

  @override
  String get componentsChatUserAvatarBuddyEgg => 'Ei';

  @override
  String get componentsChatUserAvatarBuddyOnigiri => 'Onigiri';

  @override
  String get componentsChatUserAvatarBuddyBroccoli => 'Brokkoli';

  @override
  String get componentsChatUserAvatarBuddyMushroom => 'Pilz';

  @override
  String get componentsChatUserAvatarChoose => 'Avatar wählen';

  @override
  String get componentsChatUserAvatarUpload => 'Eigenes Bild hochladen';

  @override
  String get componentsChatUserAvatarLocalHint =>
      'Dein Bild bleibt auf diesem Gerät.';

  @override
  String get componentsChatUserAvatarOwnPicture => 'Dein eigenes Bild';

  @override
  String get componentsChatChatWelcomeFindAlternatives => 'Alternativen finden';

  @override
  String get componentsChatChatWelcomeGetStartedToday => 'Heute beginnen';

  @override
  String get componentsChatChatWelcomeIngredientInfo => 'Zutatensinfo';

  @override
  String get componentsChatChatWelcomeMealPlan => 'Ernährungsplan-Hilfe';

  @override
  String get componentsChatChatWelcomeSuggestMeal => 'Mahlzeit vorschlagen';

  @override
  String get componentsChatChatWelcomeSuggestMealSubtitle =>
      'Erhalte personalisierte Mahlzeitenempfehlungen';

  @override
  String get componentsChatChatWelcomeSuggestMealMessage =>
      'Schlag mir eine gesunde Mahlzeit vor, basierend auf meinen Fitnesszielen';

  @override
  String get componentsChatChatWelcomeAnalyzeNutritionSubtitle =>
      'Analysiere die Nährwerte deiner Mahlzeiten';

  @override
  String get componentsChatChatWelcomeAnalyzeNutritionMessage =>
      'Hilf mir, die Nährwerte in meiner Mahlzeit zu analysieren';

  @override
  String get componentsChatChatWelcomeFindAlternativesSubtitle =>
      'Entdecke gesunde Lebensmittelalternativen';

  @override
  String get componentsChatChatWelcomeFindAlternativesMessage =>
      'Finde gesunde Alternativen zu meiner aktuellen Mahlzeit';

  @override
  String get componentsChatChatWelcomeCalculateMacrosSubtitle =>
      'Berechne Makros für deine Mahlzeiten';

  @override
  String get componentsChatChatWelcomeCalculateMacrosMessage =>
      'Hilf mir, die Makros für meine Mahlzeiten zu berechnen';

  @override
  String get componentsChatChatWelcomeMealPlanSubtitle =>
      'Erstelle wöchentliche Essenspläne';

  @override
  String get componentsChatChatWelcomeMealPlanMessage =>
      'Hilf mir, einen wöchentlichen Ernährungsplan zu erstellen';

  @override
  String get componentsChatChatWelcomeIngredientInfoSubtitle =>
      'Erfahre mehr über Zutaten und deren Vorteile';

  @override
  String get componentsChatChatWelcomeIngredientInfoMessage =>
      'Erzähl mir von den ernährungsphysiologischen Vorteilen von Zutaten';

  @override
  String get componentsChatChatWelcomeWhatCanIHelpWith =>
      'Wobei kann ich dir helfen?';

  @override
  String get componentsChatDishSuggestionCardDetails => 'Details';

  @override
  String componentsChatDishSuggestionCardErrorOpeningDishScreen(Object error) {
    return 'Fehler beim Öffnen des Gerichtsbildschirms: $error';
  }

  @override
  String get componentsChatDishSuggestionCardLogDish => 'Gericht eintragen';

  @override
  String get componentsChatDishSuggestionCardWeightCheckTitle =>
      'Wie viel war es?';

  @override
  String componentsChatDishSuggestionCardWeightCheckChipLabel(String grams) {
    return '$grams Gramm';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckEstimateChipLabel(
    String grams,
  ) {
    return 'etwa $grams Gramm';
  }

  @override
  String get componentsChatDishSuggestionCardWeightCheckFullPlateHint =>
      '400 g sind etwa ein voller Teller';

  @override
  String get componentsChatDishSuggestionCardWeightCheckEnterWeight =>
      'Gewicht eingeben';

  @override
  String componentsChatDishSuggestionCardWeightCheckTypedWeight(String grams) {
    return '$grams g (deins)';
  }

  @override
  String get componentsChatDishSuggestionCardWeightCheckDialogTitle =>
      'Gesamtgewicht';

  @override
  String get componentsChatDishSuggestionCardWeightCheckDialogField =>
      'Gewicht in Gramm';

  @override
  String get componentsChatDishSuggestionCardWeightCheckApply => 'Übernehmen';

  @override
  String componentsChatDishSuggestionCardWeightCheckTotal(String grams) {
    return '$grams g insgesamt';
  }

  @override
  String get componentsChatDishSuggestionCardWeightCheckAdjustIngredients =>
      'Zutaten anpassen';

  @override
  String componentsChatDishSuggestionCardWeightCheckLess(String name) {
    return 'Weniger $name';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckMore(String name) {
    return 'Mehr $name';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckAmount(String name) {
    return 'Menge $name';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckCaloriesApprox(
    String kcal,
  ) {
    return 'etwa $kcal kcal';
  }

  @override
  String get componentsChatMessageBubbleClose => 'Schließen';

  @override
  String get componentsChatMessageBubbleIngredients => 'Zutaten';

  @override
  String get componentsChatMessageBubbleMessageCopied =>
      'Nachricht in Zwischenablage kopiert';

  @override
  String get componentsChatMessageBubbleRetryMessage => 'Wiederholen';

  @override
  String get componentsChatMessageBubbleSelect => 'Auswählen';

  @override
  String get componentsChatMessageBubbleTapToViewAgentSteps =>
      'Agent-Details anzeigen';

  @override
  String get componentsChatMessageBubbleYesterday => 'Gestern';

  @override
  String get componentsChatNutritionAnalysisCardDishName => 'Gerichtname';

  @override
  String get componentsChatNutritionAnalysisCardNutritionAnalysis =>
      'Nährwertanalyse';

  @override
  String get componentsChatQuickActionsQuickActions => 'Schnellaktionen';

  @override
  String get componentsChatUserProfileCustomizationDialogEditUserProfile =>
      'Benutzerprofil bearbeiten';

  @override
  String get componentsChatUserProfileCustomizationDialogUsername =>
      'Benutzername';

  @override
  String get componentsDishesDishCardDelete => 'Löschen';

  @override
  String get componentsDishesDishCardEdit => 'Bearbeiten';

  @override
  String get componentsDishesDishFormIngredientFormModalAddIngredient =>
      'Zutat hinzufügen';

  @override
  String get componentsDishesDishFormIngredientFormModalEditIngredient =>
      'Zutat bearbeiten';

  @override
  String get componentsDishesDishFormIngredientFormModalGrams => 'g';

  @override
  String get componentsDishesDishFormIngredientFormModalIngredientName =>
      'Zutatenname';

  @override
  String
  get componentsDishesDishFormIngredientFormModalIngredientNamePlaceholder =>
      'Zutatennamen eingeben';

  @override
  String get componentsDishesDishFormIngredientFormModalKcal => 'kcal';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionInformation =>
      'Nährwertinformationen';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionPer100g =>
      'Nährwerte pro 100g';

  @override
  String
  get componentsDishesDishFormIngredientFormModalPleaseEnterIngredientName =>
      'Bitte gib einen Zutatennamen ein';

  @override
  String get componentsDishesDishFormIngredientFormModalPleaseEnterQuantity =>
      'Bitte gib eine Menge ein';

  @override
  String
  get componentsDishesDishFormIngredientFormModalPleaseEnterValidNumber =>
      'Bitte gib eine gültige Zahl ein';

  @override
  String get componentsDishesDishFormIngredientFormModalQuantity => 'Menge';

  @override
  String get componentsDishesDishFormIngredientFormModalQuantityPlaceholder =>
      '0';

  @override
  String get componentsDishesDishFormSmartNutritionCardNutritionalInformation =>
      'Nährwertinformationen';

  @override
  String get componentsModalsDishLogModalAddNotes =>
      'Notizen hinzufügen (optional)';

  @override
  String get componentsModalsDishLogModalBreakfast => 'Frühstück';

  @override
  String get componentsModalsDishLogModalCalculatedNutrition =>
      'Berechnete Nährwerte';

  @override
  String get componentsModalsDishLogModalDinner => 'Abendessen';

  @override
  String get componentsModalsDishLogModalDishLoggedSuccessfully =>
      'Gericht erfolgreich protokolliert!';

  @override
  String get componentsModalsDishLogModalErrorLoggingDish =>
      'Fehler beim eintragen des Gerichtes';

  @override
  String get componentsModalsDishLogModalLogDishTitle => 'Gericht eintragen';

  @override
  String get componentsModalsDishLogModalLunch => 'Mittagessen';

  @override
  String get componentsModalsDishLogModalNotes => 'Notizen';

  @override
  String get componentsModalsDishLogModalPortionSize => 'Portionsgröße';

  @override
  String get componentsModalsDishLogModalSelectDate => 'Datum auswählen';

  @override
  String get componentsModalsDishLogModalSelectMealType =>
      'Mahlzeitentyp auswählen';

  @override
  String get componentsModalsDishLogModalSelectTime => 'Uhrzeit auswählen';

  @override
  String get componentsModalsDishLogModalSnack => 'Snack';

  @override
  String get componentsScannerBarcodeScannerBarcodeScanner => 'Barcode-Scanner';

  @override
  String componentsScannerBarcodeScannerErrorScanningBarcode(String error) {
    return 'Fehler beim Scannen des Barcodes';
  }

  @override
  String get componentsScannerBarcodeScannerOpenSettings =>
      'Einstellungen Öffnen';

  @override
  String get componentsScannerBarcodeScannerProductNotFound =>
      'Produkt nicht gefunden';

  @override
  String get componentsScannerBarcodeScannerScanBarcodeToAddProduct =>
      'Barcode scannen, um Produkt hinzuzufügen';

  @override
  String get componentsScannerBarcodeScannerScanningBarcode =>
      'Barcode wird gescannt...';

  @override
  String get componentsScannerBarcodeScannerClose => 'Schließen';

  @override
  String get componentsScannerBarcodeScannerPermissionHint =>
      'Erlaube dieser App den Kamerazugriff in den Systemeinstellungen.';

  @override
  String componentsScannerBarcodeScannerScannerError(String errorCode) {
    return 'Scannerfehler: $errorCode';
  }

  @override
  String get componentsScannerBarcodeScannerServiceUnavailable =>
      'Der Lebensmitteldienst ist nicht erreichbar. Bitte versuche es erneut.';

  @override
  String get componentsScannerBarcodeScannerTorchOn =>
      'Taschenlampe einschalten';

  @override
  String get componentsScannerBarcodeScannerTorchOff =>
      'Taschenlampe ausschalten';

  @override
  String get componentsScannerProductSearchSearchProducts => 'Produkte suchen';

  @override
  String get componentsScannerProductSearchFiltersAndSort =>
      'Filter und Sortierung';

  @override
  String get componentsScannerProductSearchNutriScore => 'NUTRI-SCORE';

  @override
  String get componentsScannerProductSearchAny => 'Alle';

  @override
  String get componentsScannerProductSearchSortBy => 'Sortieren nach';

  @override
  String get componentsScannerProductSearchPopular => 'Beliebt';

  @override
  String componentsScannerProductSearchResultsFor(String query) {
    return 'Ergebnisse für \"$query\"';
  }

  @override
  String get componentsScannerProductSearchMyDatabase => 'Meine Datenbank';

  @override
  String get componentsScannerProductSearchGlobalFeed => 'Weltweiter Katalog';

  @override
  String get componentsScannerProductSearchEndOfResults =>
      'Ende der Ergebnisse';

  @override
  String get componentsScannerProductSearchSelectCategoryOrSearch =>
      'Kategorie wählen oder Produkt suchen';

  @override
  String componentsScannerProductSearchNoResultsFor(String query) {
    return 'Keine Ergebnisse für \"$query\"';
  }

  @override
  String get componentsScannerProductSearchUnknown => 'Unbekannt';

  @override
  String get componentsScannerProductSearchKcal => 'kcal';

  @override
  String get componentsScannerProductSearchProteinAbbreviation => 'E:';

  @override
  String get componentsScannerProductSearchCarbsAbbreviation => 'KH:';

  @override
  String get componentsScannerProductSearchFatAbbreviation => 'F:';

  @override
  String get componentsScannerProductSearchGramsAbbreviation => 'g';

  @override
  String get componentsScannerProductSearchIngredient => 'Zutat';

  @override
  String componentsScannerProductSearchDishIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zutaten — Gericht',
      one: '1 Zutat — Gericht',
    );
    return '$_temp0';
  }

  @override
  String get componentsScannerProductSearchBrowseUnavailable =>
      'Produkte können nicht geladen werden. Bitte erneut versuchen.';

  @override
  String get componentsScannerProductSearchUnknownProduct =>
      'Unbekanntes Produkt';

  @override
  String get componentsScannerProductSearchCategoryAll => 'Alle';

  @override
  String get componentsScannerProductSearchCategoryFruits => 'Obst';

  @override
  String get componentsScannerProductSearchCategoryVegetables => 'Gemüse';

  @override
  String get componentsScannerProductSearchCategoryDairy => 'Milchprodukte';

  @override
  String get componentsScannerProductSearchCategoryMeat => 'Fleisch';

  @override
  String get componentsScannerProductSearchCategorySeafood =>
      'Fisch und Meeresfrüchte';

  @override
  String get componentsScannerProductSearchCategoryBeverages => 'Getränke';

  @override
  String get componentsScannerProductSearchCategoryCereals => 'Getreide';

  @override
  String get componentsScannerProductSearchCategoryBreads => 'Brot';

  @override
  String get componentsScannerProductSearchCategorySnacks => 'Knabbereien';

  @override
  String get componentsScannerProductSearchCategorySweets => 'Süßwaren';

  @override
  String get componentsScannerProductSearchCategoryLegumes => 'Hülsenfrüchte';

  @override
  String get componentsScannerProductSearchCategoryNuts => 'Nüsse';

  @override
  String get componentsScannerProductSearchCategoryCondiments => 'Würzmittel';

  @override
  String get componentsScannerProductSearchCategoryOilsAndFats =>
      'Öle und Fette';

  @override
  String get componentsScannerProductSearchCategoryFrozen => 'Tiefkühlkost';

  @override
  String get componentsScannerProductSearchCategoryReadyMeals =>
      'Fertiggerichte';

  @override
  String get componentsScannerProductSearchCategoryBabyFoods => 'Babynahrung';

  @override
  String get componentsScannerProductSearchSortPopularity => 'Am beliebtesten';

  @override
  String get componentsScannerProductSearchSortName => 'Name A–Z';

  @override
  String get componentsScannerProductSearchSortNewest => 'Neueste';

  @override
  String get componentsScannerProductSearchSortCompleteness =>
      'Am vollständigsten';

  @override
  String get componentsSharedErrorDisplayRetry => 'Wiederholen';

  @override
  String get componentsUiCustomTabBarCalendar => 'Kalender';

  @override
  String get componentsUiCustomTabBarChat => 'Chat';

  @override
  String get componentsUiCustomTabBarMeals => 'Mahlzeiten';

  @override
  String get componentsUiCustomTabBarMenu => 'Menü';

  @override
  String get providersChatProviderAiThinking => 'KI denkt nach...';

  @override
  String get providersChatProviderIngredientsPrompt =>
      'Was kann ich mit diesen Zutaten zubereiten?';

  @override
  String get providersChatProviderTestChatResponse =>
      'Danke, dass du PlatePal ausprobierst! Dies ist eine Testantwort, um dir zu zeigen, wie unser KI-Assistent funktioniert. Um echte Ernährungsberatung und Mahlzeitenvorschläge zu erhalten, konfiguriere bitte deinen OpenAI API-Schlüssel in den Einstellungen.';

  @override
  String get providersChatProviderTestChatWelcome =>
      'Dies ist der Testmodus! Ich kann dir helfen, die Funktionen von PlatePal zu erkunden. Versuch, mich nach Ernährung, Essensplanung oder Lebensmittelempfehlungen zu fragen.';

  @override
  String get providersChatProviderWelcomeToChat =>
      'Willkommen bei deinem KI-Ernährungsassistenten! Frag mich alles über Mahlzeiten, Ernährung oder deine Fitnessziele.';

  @override
  String get screensCalendarAiNutritionTip => 'KI Ernährungstipp';

  @override
  String get screensCalendarConfigureApiKeyForAiTips =>
      'Bitte OpenAI-API-Schlüssel in den Einstellungen konfigurieren, um KI-Tipps zu nutzen';

  @override
  String get screensCalendarDeleteLog => 'Protokoll löschen';

  @override
  String get screensCalendarDeleteLogConfirmation =>
      'Bist du sicher, dass du diese protokollierte Mahlzeit löschen möchtest?';

  @override
  String get screensCalendarFailedToDeleteMealLog =>
      'Löschen des Mahlzeit-Protokolls fehlgeschlagen';

  @override
  String get screensCalendarFailedToGetAiTip =>
      'Fehler beim Abrufen des KI-Tipps. Bitte erneut versuchen.';

  @override
  String get screensCalendarMealLogDeletedSuccessfully =>
      'Mahlzeit-Protokoll erfolgreich gelöscht';

  @override
  String get screensCalendarOk => 'OK';

  @override
  String get screensChatChatAssistant => 'KI-Chat-Assistent';

  @override
  String get screensChatSystemAnalyzing => 'SYSTEM ANALYSIERT ::';

  @override
  String get screensChatChatCleared => 'Chat-Verlauf gelöscht';

  @override
  String get screensChatClearChat => 'Chat löschen';

  @override
  String get screensChatClearChatConfirmation =>
      'Bist du sicher, dass du den Chat-Verlauf löschen möchtest? Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get screensChatConfigureApiKeyButton => 'API-Schlüssel konfigurieren';

  @override
  String get screensChatConfigureApiKeyToUseChat =>
      'Bitte konfiguriere deinen OpenAI API-Schlüssel in den Einstellungen, um den KI-Chat-Assistenten zu verwenden.';

  @override
  String get screensChatLoading => 'Wird geladen...';

  @override
  String get screensChatNoApiKeyConfigured => 'Kein API-Schlüssel konfiguriert';

  @override
  String get screensDishCreateBasicInfo => 'Grundinformationen';

  @override
  String get screensDishCreateCamera => 'Kamera';

  @override
  String get screensDishCreateCategory => 'Kategorie';

  @override
  String get screensDishCreateConfirmDeleteIngredient =>
      'Bist du sicher, dass du diese Zutat löschen möchtest?';

  @override
  String get screensDishCreateCreateDish => 'Gericht erstellen';

  @override
  String get screensDishCreateDeleteIngredient => 'Zutat löschen';

  @override
  String get screensDishCreateDescription => 'Beschreibung';

  @override
  String get screensDishCreateDescriptionPlaceholder => 'Beschreibung eingeben';

  @override
  String get screensDishCreateDishCreatedSuccessfully =>
      'Gericht erfolgreich erstellt';

  @override
  String get screensDishCreateDishNamePlaceholder => 'Gerichtnamen eingeben';

  @override
  String get screensDishCreateDishUpdatedSuccessfully =>
      'Gericht erfolgreich aktualisiert';

  @override
  String get screensDishCreateEditDish => 'Gericht bearbeiten';

  @override
  String get screensDishCreateErrorSavingDish =>
      'Fehler beim Speichern des Gerichts';

  @override
  String get screensDishCreateFavorite => 'Favorit';

  @override
  String get screensDishCreateGallery => 'Galerie';

  @override
  String get screensDishCreateIngredientDeleted => 'Zutat gelöscht';

  @override
  String get screensDishCreateMarkAsFavorite => 'Als Favorit markieren';

  @override
  String get screensDishCreateNoIngredientsAdded => 'Keine Zutaten hinzugefügt';

  @override
  String get screensDishCreateNutritionRecalculated =>
      'Nährwerte neu berechnet';

  @override
  String get screensDishCreateOptions => 'Optionen';

  @override
  String get screensDishCreatePleaseEnterDishName =>
      'Bitte gib einen Gerichtnamen ein';

  @override
  String get screensDishCreateProductAddedSuccessfully =>
      'Produkt erfolgreich hinzugefügt';

  @override
  String get screensDishCreateRemoveImage => 'Bild entfernen';

  @override
  String get screensDishCreateSaveDish => 'Gericht speichern';

  @override
  String get screensHomeAppTitle => 'PlatePal Tracker';

  @override
  String get providersStorageError =>
      'Deine Daten konnten nicht geladen werden.';

  @override
  String get providersStorageRetry => 'Erneut versuchen';

  @override
  String get screensMealsAddedToFavorites => 'Zu Favoriten hinzugefügt';

  @override
  String get screensMealsAddToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String get screensMealsAllCategories => 'Alle Kategorien';

  @override
  String get screensMealsCreateFirstDish =>
      'Leg dein erstes an: Barcode scannen, Produkt suchen oder selbst eintippen.';

  @override
  String get screensMealsDeleteDish => 'Gericht löschen';

  @override
  String screensMealsDeleteDishConfirmation(String dishName) {
    return 'Bist du sicher, dass du \"$dishName\" löschen möchtest?';
  }

  @override
  String get screensMealsDishDeletedSuccessfully =>
      'Gericht erfolgreich gelöscht';

  @override
  String get screensMealsErrorLoadingDishes => 'Fehler beim Laden der Gerichte';

  @override
  String get screensMealsLoadFailedHint =>
      'Deine Gerichte konnten nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get screensMealsErrorUpdatingDish =>
      'Fehler beim Aktualisieren des Gerichts';

  @override
  String get screensMealsFailedToDeleteDish =>
      'Gericht konnte nicht gelöscht werden';

  @override
  String get screensMealsNoDishesCreated => 'Noch keine Gerichte';

  @override
  String get screensMealsNoDishesFound => 'Keine Gerichte gefunden';

  @override
  String get screensMealsOtherCategory => 'Sonstiges';

  @override
  String get screensMealsRemovedFromFavorites => 'Aus Favoriten entfernt';

  @override
  String get screensMealsRemoveFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get screensMealsSearchDishes => 'Gerichte suchen';

  @override
  String get screensMealsTryAdjustingSearch =>
      'Versuch, deine Suche anzupassen';

  @override
  String get screensMenuAbout => 'Über uns';

  @override
  String get screensMenuAiFeatures => 'KI & Funktionen';

  @override
  String get screensMenuApiKeySettings => 'KI-Einstellungen';

  @override
  String get screensMenuAppearance => 'Erscheinungsbild';

  @override
  String get screensMenuChatAgentOptions => 'Chat-Agent Optionen';

  @override
  String get screensMenuConfigureApiKey =>
      'PlatePal AI (2 \$ gratis/Monat) oder eigener API-Schlüssel';

  @override
  String get screensMenuContributors => 'Mitwirkende';

  @override
  String get screensMenuCurrentStats => 'Aktuelle Statistiken';

  @override
  String get screensMenuDark => 'Dunkel';

  @override
  String get screensMenuDataManagement => 'Datenverwaltung';

  @override
  String get screensMenuEditPersonalInfo =>
      'Bearbeite deine persönlichen Informationen';

  @override
  String get screensMenuEnableAgentModeDeepSearch =>
      'Agent-Modus, Deep Search und mehr aktivieren';

  @override
  String get screensMenuExportData => 'Daten exportieren';

  @override
  String get screensMenuExportMealData => 'Exportiere deine Mahlzeitdaten';

  @override
  String get screensMenuImportData => 'Daten importieren';

  @override
  String get screensMenuImportMealDataBackup =>
      'Importiere Mahlzeitdaten aus der Sicherung';

  @override
  String get screensMenuInformation => 'Informationen';

  @override
  String get screensMenuLanguage => 'Sprache';

  @override
  String get screensMenuSystemDefault => 'Systemstandard';

  @override
  String get screensMenuLearnMorePlatePal => 'Erfahre mehr über PlatePal';

  @override
  String get screensMenuLight => 'Hell';

  @override
  String get screensMenuMadeBy => 'Erstellt von MrLappes';

  @override
  String get screensMenuNutritionGoals => 'Ernährungsziele';

  @override
  String get screensMenuOceanic => 'Ozeanisch';

  @override
  String get screensMenuForest => 'Wald';

  @override
  String get screensMenuPlatePal => 'PlatePal';

  @override
  String get screensMenuProfile => 'Profil';

  @override
  String get screensMenuSetNutritionTargets =>
      'Lege deine täglichen Ernährungsziele fest';

  @override
  String get screensMenuSystem => 'System';

  @override
  String get screensMenuTheme => 'Design';

  @override
  String get screensMenuUserProfile => 'Benutzerprofil';

  @override
  String get screensMenuViewContributors => 'Projektmitwirkende anzeigen';

  @override
  String get screensMenuViewStatistics => 'Statistiken anzeigen';

  @override
  String get screensPrivacyTitle => 'Datenschutzerklärung';

  @override
  String get screensPrivacyEffectiveDate => 'Gültig seit: 2026-12-19';

  @override
  String get screensPrivacyOverviewTitle => 'Auf einen Blick';

  @override
  String get screensPrivacyOverviewBody =>
      'PlatePal Tracker ist ein Ernährungstracker, der überwiegend offline funktioniert. Lokale Mahlzeiten und dein eigener API-Schlüssel brauchen kein Konto; die App enthält weder Analyse- noch Werbe- oder Tracking-SDKs. Optionale PlatePal-Konten, verwaltete KI und Online-Gerichte kontaktieren unser Backend nur, wenn du sie nutzt; andere Netzwerkfunktionen kontaktieren bei Nutzung ihre jeweiligen Anbieter.';

  @override
  String get screensPrivacyStorageTitle => 'Daten auf deinem Gerät';

  @override
  String get screensPrivacyStorageBody =>
      'Gerichte, Mahlzeitenprotokolle, Profildaten (einschließlich Körpermaßen), Ziele, Chatverlauf und Einstellungen werden in SQLite oder SharedPreferences auf deinem Gerät gespeichert. Gespeicherte Lebensmittelfotos können ebenfalls im App-Speicher liegen. Deinen API-Schlüssel speichert die App im sicheren Plattformspeicher; er wird nie an unser Backend gesendet. Ältere Schlüssel aus SharedPreferences werden nach Möglichkeit dorthin übertragen. Ein PlatePal-Konto-Sitzungstoken liegt ebenfalls im sicheren Speicher, deine Konto-E-Mail in den App-Einstellungen.';

  @override
  String get screensPrivacyAiTitle => 'KI-Chat';

  @override
  String get screensPrivacyAiBody =>
      'KI ist optional und fragt vor der ersten Nutzung getrennt für jeden Modus nach deiner Einwilligung. Bei PlatePal AI gehen deine Nachrichten, angehängte Mahlzeitenfotos sowie Profil- und Mahlzeitenkontext, den die Antwort braucht, an den PlatePal-Server (bei Hostinger in Frankfurt, Deutschland gehostet) und von dort an OpenRouter und einen Modellanbieter wie Google, der sie auch außerhalb der EU verarbeiten kann. Wir bitten OpenRouter, nur Anbieter zu nutzen, die Eingaben nicht speichern und nicht zum Training verwenden (data_collection=deny); wir speichern deine Konto-E-Mail, monatliche Nutzungskosten und Anfrage-Metadaten, aber keine Chat-Inhalte. Mit eigenem API-Schlüssel bleibt der Schlüssel im sicheren Plattformspeicher und deine Daten gehen direkt von deinem Handy an den gewählten Anbieter, es gelten dessen Bedingungen; wir erhalten diese Anfragen nicht. KI-Antworten werden automatisch erzeugt und können falsch sein; sie sind keine medizinische Beratung. Du kannst eine Antwort in der App melden und deine Einwilligung jederzeit unter Rechtliches & Datenschutz widerrufen. „Nährwerte mit KI ergänzen“ sendet Name, Beschreibung, Zutatennamen und Portionen des Gerichts nur, wenn du darauf tippst und zugestimmt hast.';

  @override
  String get screensPrivacyAccountTitle =>
      'PlatePal-Konten und Online-Gerichte';

  @override
  String get screensPrivacyAccountBody =>
      'Für PlatePal AI brauchst du ein PlatePal-Konto mit E-Mail und Passwort; optionale Online-Gerichte nutzen dieselbe E-Mail in den PlatePal-Apps. Auf unserem Backend speichern wir E-Mail, Passwort-Hash, Sitzungstoken und monatliche KI-Nutzungskosten; Online-Gerichte werden im Ruhezustand mit AES-256-GCM verschlüsselt. Passwörter werden gehasht und nie im Klartext gespeichert. Dein eigener API-Schlüssel wird nie an unseren Server gesendet oder dort gespeichert. Gerichte werden nur hochgeladen, wenn du die Online-Synchronisierung für dein Konto einschaltest; beim Ausschalten werden deine Online-Gerichte und Freigaben vom Server entfernt. Beim Teilen geht das Gericht an das Konto mit der eingegebenen E-Mail. Du kannst dein Passwort ändern, per E-Mail zurücksetzen (wenn E-Mail-Versand konfiguriert ist) oder dein Konto in der App löschen. Das Löschen entfernt Konto, Online-Gerichte, Freigaben und KI-Nutzungshistorie. Wenn du ein PlatePal-Konto verbindest, speichert unser Server einen pseudonymen Verweis darauf (ohne Name und E-Mail) sowie die Teller, die du in deinen Eingang schickst, 30 Tage oder bis du sie hinzufügst oder entfernst; beim Trennen wird beides gelöscht. Unter Android kann Google Play Integrity bei Anmeldung und PlatePal-KI prüfen, ob die Anfrage von der echten App kommt: Google Play Services erzeugt auf deinem Gerät ein Token, unser Server schickt es zur Prüfung an Google und speichert das Ergebnis nicht.';

  @override
  String get screensPrivacyFoodFactsTitle => 'Open Food Facts';

  @override
  String get screensPrivacyFoodFactsBody =>
      'Wenn du nach Lebensmitteln suchst oder einen Barcode scannst, sendet die App den Suchbegriff oder die Barcodenummer und gewählte Filter an world.openfoodfacts.org. Produktinformationen und Bilder können von Open Food Facts heruntergeladen werden.';

  @override
  String get screensPrivacyHealthTitle => 'Health Connect und Apple Health';

  @override
  String get screensPrivacyHealthBody =>
      'Mit deiner Erlaubnis liest die App verbrannte Kalorien (Gesamt- und Aktivkalorien unter Android, Aktiv- und Grundumsatzkalorien unter iOS) aus Health Connect oder Apple Health und schreibt die Nährwerte deiner protokollierten Mahlzeiten dorthin. Die gelesenen Werte werden auf diesem Gerät zwischengespeichert und für Berechnungen zu Energieverbrauch und Zielen in der App genutzt; sie werden weder in KI-Anfragen eingefügt noch an einen Entwickler-Server gesendet. Health Connect und Apple Health verwalten ihre gespeicherten Einträge selbst. Du kannst Gesundheitsdaten in den Gesundheitseinstellungen oder unter Rechtliches und Datenschutz trennen: Die App liest und schreibt dann nichts mehr, löscht ihre zwischengespeicherten Werte und zieht die Berechtigung zurück (unter iOS entziehst du den Zugriff in der Health-App).';

  @override
  String get screensPrivacyExternalTitle => 'Externe Links und Bilder';

  @override
  String get screensPrivacyExternalBody =>
      'Die Mitwirkendenseite lädt Profilbilder von GitHubs avatars.githubusercontent.com. Wenn du GitHub, die Online-Datenschutzerklärung, andere externe Webseiten oder Produktbilder aus dem Netz öffnest, werden diese Dienste kontaktiert. Sie können dabei deine IP-Adresse sehen und Anfragen nach ihren eigenen Richtlinien verarbeiten.';

  @override
  String get screensPrivacyExportTitle => 'Export und Import';

  @override
  String get screensPrivacyExportBody =>
      'Exportdateien (JSON, CSV oder ein vollständiges ZIP-Backup, das auch deine Gerichtsfotos enthält) werden lokal erstellt, wenn du einen Export auswählst; du kannst sie über dein Gerät teilen. Beim Import liest die App eine von dir ausgewählte Datei und erstellt zuvor eine lokale Sicherung, es sei denn, du entscheidest dich bei fehlgeschlagener Sicherung ausdrücklich für das Fortfahren. Wir laden diese Daten auf keinen eigenen Server hoch. Wenn du die automatische Sicherung einschaltest, schreibt die App bei Fälligkeit zusätzlich vollständige ZIP-Sicherungen in einen von dir gewählten Ordner (oder in den App-Speicher) und behält die neuesten fünf. Links aus der PlatePal-App füllen nur ein neues Gerichtsformular aus; gespeichert wird erst, wenn du speicherst.';

  @override
  String get screensPrivacyBackupTitle => 'Android-Sicherung';

  @override
  String get screensPrivacyBackupBody =>
      'Das Android-Cloud-Backup enthält weder die Datenbank der App noch die Einstellungen (dort liegen dein Chatverlauf und zwischengespeicherte Health-Kalorienwerte) oder Dateien; die Secure-Storage-Dateien mit API-Schlüssel und Sitzungstoken sind immer ausgeschlossen. Bei einem Handywechsel kann die Android-Geräteübertragung Datenbank und Einstellungen trotzdem auf das neue Gerät übertragen. Nutze den Export oder das Backup der App, um eine Kopie zu behalten.';

  @override
  String get screensPrivacyDeletionTitle => 'Daten löschen';

  @override
  String get screensPrivacyDeletionBody =>
      'Unter Profil löscht App zurücksetzen die SQLite-Datenbank, SharedPreferences und den gespeicherten API-Schlüssel auf diesem Gerät. Beim Deinstallieren werden private App-Daten entfernt. Das Zurücksetzen entfernt keine gespeicherten Bilder, Exportdateien oder Sicherungen vor Importen, anderweitig geteilte Kopien, bereits in Health Connect oder Apple Health geschriebene Einträge oder Systemsicherungen; lösche sie bei Bedarf separat. Es löscht auch nicht dein PlatePal-Konto, Online-Gerichte auf unserem Server oder die KI-Nutzungshistorie; nutze Konto löschen in der App, um sie zu entfernen, oder kontaktiere uns, wenn du dich nicht anmelden kannst.';

  @override
  String get screensPrivacyChildrenTitle => 'Kinder';

  @override
  String get screensPrivacyChildrenBody =>
      'Das lokale Ernährungstagebuch funktioniert für alle ohne Konto. Für ein Konto und PlatePal AI musst du 16 oder älter sein oder die Zustimmung deiner Eltern haben; die App fragt diese Bestätigung ab und prüft dein Alter nicht. Eltern und Erziehungsberechtigte können die Nutzung gern begleiten, besonders bevor externe Dienste aktiviert oder sensible Angaben geteilt werden.';

  @override
  String get screensPrivacyChangesTitle => 'Änderungen dieser Richtlinie';

  @override
  String get screensPrivacyChangesBody =>
      'Wir können diese Richtlinie aktualisieren, wenn sich die App ändert. Das oben genannte Gültigkeitsdatum zeigt, wann diese Fassung in Kraft trat; die aktuelle Erklärung findest du in der App oder im GitHub-Repository.';

  @override
  String get screensPrivacyContactTitle => 'Kontakt';

  @override
  String get screensPrivacyContactBody =>
      'Bei Fragen zum Datenschutz schreibe an info@plate-pal.de oder erstelle ein GitHub-Issue unter github.com/MrLappes/platepal-tracker-flutter/issues. Auf Daten, die nur auf deinem Gerät gespeichert sind, haben wir keinen Zugriff; nutze zum Löschen die oben genannten App- und Systemeinstellungen. Für die Löschung von Konto oder Online-Gerichten kontaktiere uns unter der genannten Adresse.';

  @override
  String get screensPrivacyMenuSubtitle =>
      'Welche Daten das Gerät verlassen und wie du sie verwaltest';

  @override
  String get screensPrivacyViewOnline => 'Online ansehen';

  @override
  String get screensPrivacyLinkError =>
      'Datenschutzerklärung konnte nicht geöffnet werden.';

  @override
  String get screensSettingsAboutAboutAppTitle => 'Über uns';

  @override
  String get screensSettingsAboutAboutDescription =>
      'PlatePal Tracker wurde entwickelt, um eine datenschutzorientierte, quelloffene Alternative zu teuren Ernährungs-Tracking-Apps zu bieten. Wir glauben daran, die Kontrolle in deine Hände zu legen: keine Abonnements, keine Werbung, und deine Daten bleiben auf deinem Gerät, solange du keine Online-Funktion nutzt.';

  @override
  String get screensSettingsAboutAppMotto =>
      'Von Sportlern für Sportler gemacht, die kostenpflichtige Apps hassen';

  @override
  String get screensSettingsAboutDataStaysOnDevice =>
      'Deine Daten bleiben auf deinem Gerät';

  @override
  String get screensSettingsAboutFreeOpenSource =>
      '100% kostenlos und quelloffen';

  @override
  String get screensSettingsAboutGithubRepository =>
      'github.com/MrLappes/platepal-tracker-flutter';

  @override
  String get screensSettingsAboutUseOwnAiKey =>
      'Verwende deinen eigenen KI-Schlüssel für volle Kontrolle';

  @override
  String get screensSettingsAboutWebsite => 'plate-pal.de';

  @override
  String get screensSettingsAboutWhyPlatePal => 'Warum PlatePal?';

  @override
  String get screensSettingsApiKeySettingsAboutOpenAiApiKey =>
      'Über OpenAI API-Schlüssel';

  @override
  String get screensSettingsApiKeySettingsAiFeaturesEnabled =>
      'KI-Funktionen sind aktiviert';

  @override
  String get screensSettingsApiKeySettingsApiKeyBulletPoints =>
      '• Hol dir deinen API-Schlüssel von platform.openai.com\n• Dein Schlüssel wird lokal auf deinem Gerät gespeichert\n• Nutzungsgebühren werden direkt deinem OpenAI-Konto belastet';

  @override
  String get screensSettingsApiKeySettingsApiKeyConfigured =>
      'API-Schlüssel konfiguriert';

  @override
  String get screensSettingsApiKeySettingsApiKeyDescription =>
      'Um KI-Funktionen wie Mahlzeitanalyse und Vorschläge zu nutzen, musst du deinen eigenen OpenAI API-Schlüssel bereitstellen. Dies stellt sicher, dass deine Daten privat bleiben und du die volle Kontrolle hast.';

  @override
  String get screensSettingsApiKeySettingsApiKeyHelperText =>
      'Gib deinen OpenAI API-Schlüssel ein oder lass das Feld leer, um KI-Funktionen zu deaktivieren';

  @override
  String get screensSettingsApiKeySettingsApiKeyMustStartWith =>
      'API-Schlüssel muss mit \"sk-\" beginnen';

  @override
  String get screensSettingsApiKeySettingsApiKeyPlaceholder => 'sk-...';

  @override
  String get screensSettingsApiKeySettingsApiKeyRemovedSuccessfully =>
      'API-Schlüssel erfolgreich entfernt';

  @override
  String get screensSettingsApiKeySettingsApiKeySavedSuccessfully =>
      'API-Schlüssel erfolgreich gespeichert';

  @override
  String get screensSettingsApiKeySettingsApiKeyTestWarning =>
      'Dein API-Schlüssel wird mit einer kleinen Anfrage getestet, um zu überprüfen, ob er funktioniert. Der Schlüssel wird nur auf deinem Gerät gespeichert und niemals an unsere Server gesendet';

  @override
  String get screensSettingsApiKeySettingsApiKeyTooShort =>
      'API-Schlüssel scheint zu kurz zu sein';

  @override
  String get screensSettingsApiKeySettingsClipboardEmpty =>
      'Zwischenablage ist leer';

  @override
  String get screensSettingsApiKeySettingsCouldNotLoadModels =>
      'Verfügbare Modelle konnten nicht geladen werden. Verwende Standard-Modellliste';

  @override
  String get screensSettingsApiKeySettingsFailedToAccessClipboard =>
      'Zugriff auf Zwischenablage fehlgeschlagen';

  @override
  String get screensSettingsApiKeySettingsFailedToLoadApiKey =>
      'API-Schlüssel konnte nicht geladen werden';

  @override
  String get screensSettingsApiKeySettingsFailedToRemoveApiKey =>
      'API-Schlüssel konnte nicht entfernt werden';

  @override
  String get screensSettingsApiKeySettingsInvalidBaseUrl =>
      'Die Basis-URL muss mit https:// beginnen (http:// ist nur für localhost erlaubt)';

  @override
  String get screensSettingsApiKeySettingsGetApiKeyFromOpenAi =>
      'API-Schlüssel von OpenAI holen';

  @override
  String get screensSettingsApiKeySettingsGpt35ModelsInfo =>
      'GPT-3.5 Modelle sind kostengünstiger für einfache Analysen';

  @override
  String get screensSettingsApiKeySettingsGpt4ModelsInfo =>
      'GPT-4 Modelle bieten die beste Analyse, kosten aber mehr';

  @override
  String get screensSettingsApiKeySettingsLinkError =>
      'Beim Öffnen des Links ist ein Fehler aufgetreten';

  @override
  String get screensSettingsApiKeySettingsOpenAiApiKey =>
      'OpenAI API-Schlüssel';

  @override
  String get screensSettingsApiKeySettingsPastedFromClipboard =>
      'Aus Zwischenablage eingefügt';

  @override
  String get screensSettingsApiKeySettingsPasteFromClipboard =>
      'Aus Zwischenablage einfügen';

  @override
  String get screensSettingsApiKeySettingsRemove => 'Entfernen';

  @override
  String get screensSettingsApiKeySettingsRemoveApiKey =>
      'API-Schlüssel entfernen';

  @override
  String get screensSettingsApiKeySettingsShowKey => 'API-Schlüssel anzeigen';

  @override
  String get screensSettingsApiKeySettingsHideKey => 'API-Schlüssel verbergen';

  @override
  String get screensSettingsApiKeySettingsDeleteKey => 'API-Schlüssel löschen';

  @override
  String get screensSettingsApiKeySettingsRemoveApiKeyConfirmation =>
      'Bist du sicher, dass du deinen API-Schlüssel entfernen möchtest? Dies deaktiviert KI-Funktionen.';

  @override
  String get screensSettingsApiKeySettingsSelectModel => 'Modell auswählen';

  @override
  String get screensSettingsApiKeySettingsTestAndSaveApiKey =>
      'API-Schlüssel testen & speichern';

  @override
  String get screensSettingsApiKeySettingsTestingApiKey =>
      'API-Schlüssel wird getestet...';

  @override
  String get screensSettingsApiKeySettingsUpdateApiKey =>
      'API-Schlüssel aktualisieren';

  @override
  String get screensSettingsApiKeySettingsApiMode => 'API-Modus';

  @override
  String get screensSettingsApiKeySettingsCompatibleApi =>
      'OpenAI-kompatible API';

  @override
  String get screensSettingsApiKeySettingsUsingCustomEndpoint =>
      'Benutzerdefinierter OpenAI-kompatibler API-Endpunkt wird verwendet';

  @override
  String get screensSettingsApiKeySettingsUsingOfficialApi =>
      'Offizielle OpenAI-API wird verwendet';

  @override
  String get screensSettingsApiKeySettingsBaseUrl => 'Basis-URL';

  @override
  String get screensSettingsApiKeySettingsBaseUrlHelper =>
      'Gib die Basis-URL deiner OpenAI-kompatiblen API ein';

  @override
  String get screensSettingsApiKeySettingsBaseUrlRequired =>
      'Die Basis-URL ist im Kompatibilitätsmodus erforderlich';

  @override
  String get screensSettingsApiKeySettingsApiKeyGeneric => 'API-Schlüssel';

  @override
  String get screensSettingsApiKeySettingsCompatibilityKeyHelper =>
      'Gib deinen API-Schlüssel ein oder lass das Feld leer, um KI-Funktionen zu deaktivieren';

  @override
  String get screensSettingsApiKeySettingsCompatibilityKeyRequired =>
      'Im Kompatibilitätsmodus ist ein API-Schlüssel erforderlich';

  @override
  String get screensSettingsApiKeySettingsCompatibilityKeyTooShort =>
      'Der API-Schlüssel scheint zu kurz zu sein';

  @override
  String get screensSettingsApiKeySettingsModelName => 'Modellname';

  @override
  String get screensSettingsApiKeySettingsModelNameHelper =>
      'Gib den genauen Modellnamen ein, den deine API unterstützt';

  @override
  String get screensSettingsApiKeySettingsModelNameRequired =>
      'Im Kompatibilitätsmodus ist ein Modellname erforderlich';

  @override
  String get screensSettingsChatAgentSettingsChatAgentDeepSearchSubtitle =>
      'Erlaube dem Agenten, Deep Search für genauere Antworten zu verwenden';

  @override
  String get screensSettingsChatAgentSettingsChatAgentDeepSearchTitle =>
      'Deep Search aktivieren';

  @override
  String get screensSettingsChatAgentSettingsChatAgentEnableSubtitle =>
      'Verwende die mehrstufige Agenten-Pipeline für den Chat';

  @override
  String get screensSettingsChatAgentSettingsChatAgentEnableTitle =>
      'Agent-Modus aktivieren';

  @override
  String get screensSettingsChatAgentSettingsChatAgentInfoDescription =>
      'Der Agent-Modus aktiviert PlatePals fortschrittliche mehrstufige Denk-Pipeline für den Chat. So kann der Assistent deine Anfrage analysieren, Kontext sammeln und genauere, erklärbare Antworten liefern. Deep Search ermöglicht dem Agenten, noch mehr Daten für bessere Ergebnisse zu nutzen.';

  @override
  String get screensSettingsChatAgentSettingsChatAgentInfoTitle =>
      'Was ist der Agent-Modus?';

  @override
  String get screensSettingsChatAgentSettingsChatAgentSettingsTitle =>
      'Chat-Agent Einstellungen';

  @override
  String get screensSettingsChatAgentSettingsChatSettingsSaved =>
      'Chat-Einstellungen erfolgreich gespeichert';

  @override
  String get screensSettingsChatAgentSettingsSaveFailed =>
      'Chat-Einstellungen konnten nicht gespeichert werden';

  @override
  String screensSettingsContributorsOpenGitHubProfile(String name) {
    return 'GitHub-Profil von $name öffnen';
  }

  @override
  String get screensSettingsContributorsContributorsThankYou =>
      'Danke an alle, die dazu beigetragen haben, PlatePal Tracker möglich zu machen!';

  @override
  String get screensSettingsContributorsOpenSourceMessage =>
      'PlatePal Tracker ist Open Source - tritt uns auf GitHub bei!';

  @override
  String get screensSettingsExportDataAllData => 'Alle Daten';

  @override
  String get screensSettingsExportDataDishes => 'Gerichte';

  @override
  String get screensSettingsExportDataExportAsCsv => 'Als CSV exportieren';

  @override
  String get screensSettingsExportDataExportAsJson => 'Als JSON exportieren';

  @override
  String screensSettingsExportDataExportedItemsCount(int count) {
    return '$count Elemente exportiert';
  }

  @override
  String get screensSettingsExportDataExportProgress =>
      'Daten werden exportiert...';

  @override
  String get screensSettingsExportDataMealLogs => 'Mahlzeiten-Protokolle';

  @override
  String get screensSettingsExportDataNutritionGoalsData => 'Ernährungsziele';

  @override
  String get screensSettingsExportDataSelectDataToExport =>
      'Zu exportierende Daten auswählen';

  @override
  String get screensSettingsExportDataUserProfiles => 'Benutzerprofile';

  @override
  String get screensSettingsImportDataHowToHandleDuplicates =>
      'Wie sollen Duplikate behandelt werden?';

  @override
  String screensSettingsImportDataImportedItemsCount(int count) {
    return '$count Elemente importiert';
  }

  @override
  String get screensSettingsImportDataImportFailed => 'Import fehlgeschlagen';

  @override
  String get screensSettingsImportDataImportFromFile => 'Aus Datei importieren';

  @override
  String get screensSettingsImportDataImportProgress =>
      'Daten werden importiert...';

  @override
  String get screensSettingsImportDataMergeDuplicates =>
      'Duplikate zusammenführen';

  @override
  String get screensSettingsImportDataOverwriteDuplicates =>
      'Duplikate überschreiben';

  @override
  String get screensSettingsImportDataSelectDataToImport =>
      'Zu importierende Daten auswählen';

  @override
  String get screensSettingsImportDataSelectFile => 'Datei auswählen';

  @override
  String get screensSettingsImportDataSkipDuplicates =>
      'Duplikate überspringen';

  @override
  String get screensSettingsExportDataPreparing =>
      'Deine Daten werden vorbereitet...';

  @override
  String get screensSettingsExportDataPreview => 'Exportvorschau';

  @override
  String screensSettingsExportDataFormatLabel(String format) {
    return 'Format: $format';
  }

  @override
  String screensSettingsExportDataTypesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bereiche',
      one: '1 Bereich',
    );
    return 'Ausgewählte Datenbereiche: $_temp0';
  }

  @override
  String get screensSettingsExportDataReady => 'Bereit zum Exportieren';

  @override
  String get screensSettingsExportDataDishesDescription =>
      'Deine gespeicherten Rezepte und Gerichte';

  @override
  String get screensSettingsExportDataMealLogsDescription =>
      'Deine Mahlzeitenhistorie und Ernährungsprotokolle';

  @override
  String get screensSettingsExportDataUserProfilesDescription =>
      'Benutzerprofil und Einstellungen';

  @override
  String get screensSettingsExportDataIngredientsDescription =>
      'Zutatendatenbank';

  @override
  String get screensSettingsExportDataFitnessGoalsDescription =>
      'Fitness- und Ernährungsziele';

  @override
  String get screensSettingsExportDataAllDataDescription =>
      'Alle deine Daten exportieren';

  @override
  String get screensSettingsExportDataFormatTitle => 'Exportformat';

  @override
  String get screensSettingsExportDataJsonDescription =>
      'Strukturiertes Format, ideal für Sicherungen';

  @override
  String get screensSettingsExportDataCsvDescription =>
      'ZIP mit Tabellendateien (CSV) für Excel, Numbers oder Sheets, eine pro Datenart';

  @override
  String get screensSettingsExportDataError => 'Exportfehler';

  @override
  String get screensSettingsExportDataResults => 'Exportergebnis';

  @override
  String screensSettingsExportDataFileLabel(String fileName) {
    return 'Datei: $fileName';
  }

  @override
  String screensSettingsExportDataLocationLabel(String path) {
    return 'Speicherort: $path';
  }

  @override
  String get screensSettingsExportDataItemsExported => 'Exportierte Einträge:';

  @override
  String get screensSettingsExportDataShare => 'Teilen';

  @override
  String get screensSettingsExportDataShowFileLocation =>
      'Dateispeicherort anzeigen';

  @override
  String get screensSettingsExportDataLocationTitle =>
      'Speicherort des Exports';

  @override
  String get screensSettingsExportDataLocationDescription =>
      'Deine exportierte Datei liegt hier:';

  @override
  String get screensSettingsExportDataNoFileToShare =>
      'Keine Datei zum Teilen vorhanden. Exportiere zuerst deine Daten.';

  @override
  String get screensSettingsExportDataFileNotFound =>
      'Exportdatei nicht gefunden. Exportiere deine Daten erneut.';

  @override
  String screensSettingsExportDataShareFailed(String error) {
    return 'Datei konnte nicht geteilt werden: $error';
  }

  @override
  String screensSettingsExportDataShareText(String fileName) {
    return 'PlatePal-Datenexport - $fileName';
  }

  @override
  String get screensSettingsExportDataShareSubject => 'PlatePal-Datenexport';

  @override
  String screensSettingsExportDataFailedDetail(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get screensSettingsExportDataSectionFailed =>
      'Die ausgewählten Daten konnten nicht exportiert werden. Es wurde keine Datei erstellt. Bitte versuche es erneut.';

  @override
  String get screensSettingsExportDataWriteFailed =>
      'Die Exportdatei konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get screensSettingsExportDataShareProblem =>
      'Die Datei konnte nicht geteilt werden. Bitte versuche es erneut.';

  @override
  String get screensSettingsImportDataRestoring =>
      'Sicherung wird wiederhergestellt...';

  @override
  String screensSettingsImportDataProcessingItems(int current, int total) {
    return '$current von $total Einträgen werden verarbeitet';
  }

  @override
  String screensSettingsImportDataCurrentType(String type) {
    return 'Aktuell: $type';
  }

  @override
  String get screensSettingsImportDataUndoing =>
      'Letzter Import wird rückgängig gemacht...';

  @override
  String get screensSettingsImportDataFileSelection => 'Dateiauswahl';

  @override
  String get screensSettingsImportDataRemoveFile =>
      'Ausgewählte Datei entfernen';

  @override
  String get screensSettingsImportDataChangeFile => 'Datei wechseln';

  @override
  String get screensSettingsImportDataSupportedFormats =>
      'Unterstützte Formate: JSON, CSV, ZIP (vollständiges Backup)';

  @override
  String get screensSettingsImportDataAllDataDescription =>
      'Alles aus der Datei importieren';

  @override
  String get screensSettingsImportDataSkipDescription =>
      'Vorhandene Daten behalten; importierte Duplikate überspringen';

  @override
  String get screensSettingsImportDataOverwriteDescription =>
      'Vorhandene Daten durch importierte Daten ersetzen';

  @override
  String get screensSettingsImportDataAdvancedOptions => 'Erweiterte Optionen';

  @override
  String get screensSettingsImportDataIssues => 'Importprobleme';

  @override
  String get screensSettingsImportDataDetailedErrors => 'Fehler im Detail:';

  @override
  String get screensSettingsImportDataTechnicalDetails =>
      'Datei- und Zeilendetails (möglicherweise auf Englisch):';

  @override
  String get screensSettingsImportDataResults => 'Importergebnis';

  @override
  String get screensSettingsImportDataPartialResults =>
      'Import mit übersprungenen Einträgen abgeschlossen';

  @override
  String screensSettingsImportDataImportedSkipped(int imported, int skipped) {
    return 'Importiert: $imported, übersprungen: $skipped';
  }

  @override
  String get screensSettingsImportDataShowReasons => 'Gründe anzeigen';

  @override
  String screensSettingsImportDataMoreReasons(int count) {
    return '…und $count weitere';
  }

  @override
  String screensSettingsImportDataFailedSection(String section) {
    return 'Fehlgeschlagener Bereich: $section';
  }

  @override
  String get screensSettingsImportDataConfirmTitle => 'Import bestätigen';

  @override
  String get screensSettingsImportDataSelectedSections =>
      'Ausgewählte Bereiche:';

  @override
  String screensSettingsImportDataDuplicatesLabel(String strategy) {
    return 'Duplikate: $strategy';
  }

  @override
  String get screensSettingsImportDataConfirmAction => 'Importieren';

  @override
  String get screensSettingsImportDataBackupFailedTitle =>
      'Sicherung fehlgeschlagen';

  @override
  String get screensSettingsImportDataBackupFailedDescription =>
      'Die automatische Sicherung konnte nicht erstellt werden. Import ohne Sicherung fortsetzen?';

  @override
  String get screensSettingsImportDataContinueWithoutBackup =>
      'Ohne Sicherung fortfahren';

  @override
  String screensSettingsImportDataFileSelectionFailed(String error) {
    return 'Fehler bei der Dateiauswahl: $error';
  }

  @override
  String screensSettingsImportDataCompletedWithErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import mit $count Fehlern abgeschlossen',
      one: 'Import mit 1 Fehler abgeschlossen',
    );
    return '$_temp0';
  }

  @override
  String screensSettingsImportDataFailedDetail(String error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String get screensSettingsImportDataBackupAvailable => 'Sicherung verfügbar';

  @override
  String get screensSettingsImportDataBackupAvailableDescription =>
      'Eine Sicherung deines letzten Imports ist verfügbar.';

  @override
  String screensSettingsImportDataBackupCreated(String date) {
    return 'Erstellt: $date';
  }

  @override
  String screensSettingsImportDataBackupSize(String size) {
    return 'Größe: $size KB';
  }

  @override
  String get screensSettingsImportDataUndoLastImport =>
      'Letzten Import rückgängig machen';

  @override
  String screensSettingsImportDataMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Minuten',
      one: 'vor 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String screensSettingsImportDataHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Stunden',
      one: 'vor 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String screensSettingsImportDataDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get screensSettingsImportDataRestoreTitle =>
      'Aus Sicherung wiederherstellen';

  @override
  String get screensSettingsImportDataRestoreWarning =>
      'Deine Daten werden auf den Stand vor dem letzten Import zurückgesetzt. Alle Änderungen seitdem gehen verloren. Bist du sicher?';

  @override
  String get screensSettingsImportDataRestoreAction => 'Wiederherstellen';

  @override
  String get screensSettingsImportDataRestoreSuccess =>
      'Sicherung erfolgreich wiederhergestellt!';

  @override
  String screensSettingsImportDataRestoreFailedDetail(String error) {
    return 'Wiederherstellung fehlgeschlagen: $error';
  }

  @override
  String get screensSettingsImportDataFileMissing =>
      'Importdatei nicht gefunden. Wähle sie erneut aus.';

  @override
  String screensSettingsImportDataFileTooLarge(int maxSize) {
    return 'Die Datei ist zu groß. Wähle eine Datei mit höchstens $maxSize MB.';
  }

  @override
  String get screensSettingsImportDataInvalidJson =>
      'Die Datei enthält kein gültiges JSON. Prüfe sie und versuche es erneut.';

  @override
  String get screensSettingsImportDataUnsupportedFormat =>
      'Nicht unterstütztes Dateiformat. Wähle eine JSON-, CSV- oder ZIP-Datei.';

  @override
  String get screensSettingsImportDataInvalidData =>
      'Die Datei enthält ungültige Daten. Prüfe die Details und versuche es erneut.';

  @override
  String get screensSettingsImportDataFileSelectionProblem =>
      'Datei konnte nicht ausgewählt werden. Bitte versuche es erneut.';

  @override
  String get screensSettingsImportDataBackupMissing =>
      'Keine Sicherung zur Wiederherstellung gefunden.';

  @override
  String get screensSettingsImportDataBackupUnreadable =>
      'Die Sicherung konnte nicht gelesen werden. Es wurde nichts geändert.';

  @override
  String get screensSettingsImportDataSnapshotFailed =>
      'Deine aktuellen Daten konnten nicht gesichert werden. Es wurde nichts geändert.';

  @override
  String get screensSettingsImportDataRestoreProblem =>
      'Die Sicherung konnte nicht wiederhergestellt werden. Prüfe deine Daten vor einem erneuten Versuch.';

  @override
  String get screensSettingsImportDataRestoreRolledBack =>
      'Die Wiederherstellung ist fehlgeschlagen, aber deine bisherigen Daten blieben unverändert.';

  @override
  String screensSettingsImportDataRestoreCopySaved(String path) {
    return 'Wiederherstellung fehlgeschlagen; deine bisherigen Daten könnten unvollständig sein. Eine Sicherungskopie liegt unter $path.';
  }

  @override
  String get screensSettingsImportProfileCompletionActivityLevel =>
      'Aktivitätslevel';

  @override
  String get screensSettingsImportProfileCompletionAge => 'Alter';

  @override
  String get screensSettingsImportProfileCompletionAgeRange =>
      'Das Alter muss zwischen 13 und 120 liegen';

  @override
  String get screensSettingsImportProfileCompletionBuildMuscle =>
      'Muskeln aufbauen';

  @override
  String get screensSettingsImportProfileCompletionExtraActive =>
      'Extrem aktiv';

  @override
  String get screensSettingsImportProfileCompletionFemale => 'Weiblich';

  @override
  String get screensSettingsImportProfileCompletionFitnessGoal => 'Fitnessziel';

  @override
  String get screensSettingsImportProfileCompletionGainWeight =>
      'Gewicht zunehmen';

  @override
  String get screensSettingsImportProfileCompletionGender => 'Geschlecht';

  @override
  String get screensSettingsImportProfileCompletionHeight => 'Größe';

  @override
  String get screensSettingsImportProfileCompletionHeightRange =>
      'Die Größe muss zwischen 100-250 cm liegen';

  @override
  String get screensSettingsImportProfileCompletionImperial =>
      'Imperial (lb, ft)';

  @override
  String get screensSettingsImportProfileCompletionLightlyActive =>
      'Leicht aktiv';

  @override
  String get screensSettingsImportProfileCompletionLoseWeight =>
      'Gewicht verlieren';

  @override
  String get screensSettingsImportProfileCompletionMaintainWeight =>
      'Gewicht halten';

  @override
  String get screensSettingsImportProfileCompletionMale => 'Männlich';

  @override
  String get screensSettingsImportProfileCompletionMetric =>
      'Metrisch (kg, cm)';

  @override
  String get screensSettingsImportProfileCompletionModeratelyActive =>
      'Mäßig aktiv';

  @override
  String get screensSettingsImportProfileCompletionName => 'Name';

  @override
  String get screensSettingsImportProfileCompletionOther => 'Andere';

  @override
  String get screensSettingsImportProfileCompletionPersonalInformation =>
      'Persönliche Informationen';

  @override
  String get screensSettingsImportProfileCompletionPreferences =>
      'Einstellungen';

  @override
  String get screensSettingsImportProfileCompletionSedentary => 'Sesshaft';

  @override
  String get screensSettingsImportProfileCompletionUnitSystem =>
      'Einheitensystem';

  @override
  String get screensSettingsImportProfileCompletionVeryActive => 'Sehr aktiv';

  @override
  String get screensSettingsImportProfileCompletionWeight => 'Gewicht';

  @override
  String get screensSettingsImportProfileCompletionWeightRange =>
      'Das Gewicht muss zwischen 30-300 kg liegen';

  @override
  String get screensSettingsMacroCustomizationDiscardChanges =>
      'Änderungen verwerfen';

  @override
  String get screensSettingsMacroCustomizationMacroCustomization =>
      'Makro-Anpassung';

  @override
  String get screensSettingsMacroCustomizationMacroCustomizationInfo =>
      'Passe deine Makro-Ziele an. Alle Prozentsätze müssen sich zu 100% addieren.';

  @override
  String get screensSettingsMacroCustomizationMacroTargetsUpdated =>
      'Makro-Ziele erfolgreich aktualisiert';

  @override
  String get screensSettingsMacroCustomizationResetToDefaults =>
      'Auf Standard zurücksetzen';

  @override
  String get screensSettingsMacroCustomizationSaveChanges =>
      'Änderungen speichern';

  @override
  String get screensSettingsMacroCustomizationUnsavedChanges =>
      'Nicht gespeicherte Änderungen';

  @override
  String get screensSettingsMacroCustomizationUnsavedChangesMessage =>
      'Du hast nicht gespeicherte Änderungen. Möchtest du sie vor dem Verlassen speichern?';

  @override
  String get screensSettingsProfileSettingsAnalyzeTargets =>
      'Ziele analysieren';

  @override
  String get screensSettingsProfileSettingsBmi => 'BMI';

  @override
  String get screensSettingsProfileSettingsConnectToHealth =>
      'Mit Gesundheitsdaten verbinden';

  @override
  String get screensSettingsProfileSettingsDangerZone => 'Gefahrenzone';

  @override
  String get screensSettingsProfileSettingsDisconnectHealth =>
      'Gesundheit trennen';

  @override
  String get screensSettingsProfileSettingsFitnessGoals => 'Fitnessziele';

  @override
  String get screensSettingsProfileSettingsHealthConnected =>
      'Gesundheitsdaten verbunden';

  @override
  String get screensSettingsProfileSettingsHealthDataSync =>
      'Gesundheitsdaten-Synchronisation';

  @override
  String get screensSettingsProfileSettingsHealthDisconnected =>
      'Gesundheitsdaten nicht verbunden';

  @override
  String get screensSettingsProfileSettingsHealthNotAvailable =>
      'Gesundheitsdaten Nicht Verfügbar';

  @override
  String get screensSettingsProfileSettingsHealthNotAvailableMessage =>
      'Gesundheitsdaten sind auf diesem Gerät nicht verfügbar. Stelle sicher, dass du Health Connect (Android) oder die Health-App (iOS) installiert und konfiguriert hast.';

  @override
  String get screensSettingsProfileSettingsHealthPermissionDenied =>
      'Gesundheitsberechtigung Verweigert';

  @override
  String get screensSettingsProfileSettingsHealthPermissionDeniedMessage =>
      'Um deine Gesundheitsdaten zu synchronisieren, benötigt PlatePal Zugriff auf deine Gesundheitsinformationen. Du kannst Berechtigungen in den Einstellungen deines Telefons erteilen.';

  @override
  String get screensSettingsProfileSettingsHealthSyncFailed =>
      'Synchronisation der Gesundheitsdaten fehlgeschlagen';

  @override
  String get screensSettingsProfileSettingsHealthSyncSuccess =>
      'Gesundheitsdaten erfolgreich synchronisiert';

  @override
  String get screensSettingsProfileSettingsProfileSettings =>
      'Profil-Einstellungen';

  @override
  String get screensSettingsProfileSettingsProfileUpdated =>
      'Profil erfolgreich aktualisiert';

  @override
  String get screensSettingsProfileSettingsResetApp => 'App Zurücksetzen';

  @override
  String get screensSettingsProfileSettingsResetAppCancel => 'Abbrechen';

  @override
  String get screensSettingsProfileSettingsResetAppConfirm =>
      'Ja, Alles Löschen';

  @override
  String get screensSettingsProfileSettingsResetAppDescription =>
      'Dies wird ALLE deine Daten dauerhaft löschen, einschließlich:\n\n• Deine Profilinformationen\n• Alle Mahlzeitenprotokolle und Ernährungsdaten\n• Alle Einstellungen und Präferenzen\n• Alle gespeicherten Informationen\n\nDiese Aktion kann nicht rückgängig gemacht werden. Bist du sicher, dass du fortfahren möchtest?';

  @override
  String get screensSettingsProfileSettingsResetAppError =>
      'Fehler beim Zurücksetzen der Anwendungsdaten';

  @override
  String get screensSettingsProfileSettingsResetAppSuccess =>
      'Anwendungsdaten wurden erfolgreich zurückgesetzt';

  @override
  String get screensSettingsProfileSettingsResetAppTitle =>
      'Anwendungsdaten Zurücksetzen';

  @override
  String get screensSettingsProfileSettingsSyncHealthData =>
      'Gesundheitsdaten synchronisieren';

  @override
  String get screensSettingsProfileSettingsTargetWeight => 'Zielgewicht';

  @override
  String get screensSettingsStatisticsAllTime => 'Alle Zeit';

  @override
  String get screensSettingsStatisticsBmiHistory => 'BMI-Verlauf';

  @override
  String get screensSettingsStatisticsBmiNormal => 'Normal';

  @override
  String get screensSettingsStatisticsBmiObese => 'Adipös';

  @override
  String get screensSettingsStatisticsBmiOverweight => 'Übergewicht';

  @override
  String get screensSettingsStatisticsBmiStatsTip =>
      'Der Body Mass Index (BMI) wird aus deinen Gewichts- und Größenmessungen berechnet.';

  @override
  String get screensSettingsStatisticsBmiUnderweight => 'Untergewicht';

  @override
  String get screensSettingsStatisticsBodyFat => 'Körperfett';

  @override
  String get screensSettingsStatisticsBodyFatHistory => 'Körperfett-Verlauf';

  @override
  String get screensSettingsStatisticsBodyFatStatsTip =>
      'Der Körperfettanteil hilft dabei, deine Körperzusammensetzung über das Gewicht hinaus zu verfolgen.';

  @override
  String get screensSettingsStatisticsBulking => 'Aufbau';

  @override
  String get screensSettingsStatisticsCalorieBalanceTip =>
      'Verfolge deine tatsächliche Kalorienbilanz mit Gesundheitsdaten. Grün = Erhaltung, Blau = Defizit, Orange = Überschuss.';

  @override
  String get screensSettingsStatisticsCalorieBalanceTitle =>
      'Kalorienbilanz (Aufnahme vs. Verbrauch)';

  @override
  String get screensSettingsStatisticsCalorieIntakeHistory =>
      'Kalorienaufnahme vs. Erhaltung';

  @override
  String get screensSettingsStatisticsCalorieStatsTip =>
      'Vergleiche deine tägliche Kalorienaufnahme mit deinen Erhaltungskalorien. Grün zeigt Erhaltung, Blau ist Definitionsphase, Orange ist Aufbauphase.';

  @override
  String get screensSettingsStatisticsCannotCalculateBmiFromData =>
      'BMI kann aus verfügbaren Daten nicht berechnet werden';

  @override
  String get screensSettingsStatisticsCutting => 'Definition';

  @override
  String get screensSettingsStatisticsErrorLoadingData =>
      'Fehler beim Laden der Daten';

  @override
  String get screensSettingsStatisticsLoadFailedHint =>
      'Die Statistik konnte nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get screensSettingsStatisticsEstimatedBalance => 'Geschätzte Bilanz';

  @override
  String get screensSettingsStatisticsExtremeDeficitWarning =>
      'Warnung: Häufige extreme Kaloriendefizite können den Stoffwechsel verlangsamen und Muskelverlust verursachen.';

  @override
  String get screensSettingsStatisticsGenerateTestData =>
      'Testdaten Generieren';

  @override
  String get screensSettingsStatisticsHealthDataActive =>
      'Deine Gesundheits-App-Daten werden für eine genauere Defizit-/Überschussanalyse verwendet.';

  @override
  String screensSettingsStatisticsHealthDataAlert(String days) {
    return 'Gesundheitsdaten-Warnung: $days Tag(e) mit sehr großen Kaloriendefiziten (>1000 kcal) basierend auf dem tatsächlichen Verbrauch.';
  }

  @override
  String get screensSettingsStatisticsHealthDataInactive =>
      'Aktiviere die Gesundheitsdatensynchronisation in den Profileinstellungen für eine genauere Analyse.';

  @override
  String get screensSettingsStatisticsHealthDataIntegration =>
      'Gesundheitsdaten-Integration';

  @override
  String screensSettingsStatisticsInconsistentDeficitWarning(String variance) {
    return 'Warnung: Dein Kaloriendefizit variiert erheblich von Tag zu Tag (Varianz: $variance kcal). Erwäge eine konsistentere Aufnahme.';
  }

  @override
  String get screensSettingsStatisticsLastMonth => 'Letzter Monat';

  @override
  String get screensSettingsStatisticsLastSixMonths => 'Letzte 6 Monate';

  @override
  String get screensSettingsStatisticsLastThreeMonths => 'Letzte 3 Monate';

  @override
  String get screensSettingsStatisticsLastWeek => 'Letzte Woche';

  @override
  String get screensSettingsStatisticsLastYear => 'Letztes Jahr';

  @override
  String get screensSettingsStatisticsMaintenance => 'Erhaltung';

  @override
  String get screensSettingsStatisticsNoBmiDataAvailable =>
      'Keine BMI-Daten verfügbar';

  @override
  String get screensSettingsStatisticsNoBodyFatDataAvailable =>
      'Keine Körperfettdaten verfügbar';

  @override
  String get screensSettingsStatisticsNoCalorieDataAvailable =>
      'Keine Kaloriendaten verfügbar';

  @override
  String get screensSettingsStatisticsNotEnoughDataTitle =>
      'Nicht genügend Daten';

  @override
  String get screensSettingsStatisticsNoWeightDataAvailable =>
      'Keine Gewichtsdaten verfügbar';

  @override
  String get screensSettingsStatisticsPhaseAnalysis => 'Phasenanalyse';

  @override
  String get screensSettingsStatisticsRealData => 'Echte Daten';

  @override
  String get screensSettingsStatisticsRefresh => 'Aktualisieren';

  @override
  String get screensSettingsStatisticsStatistics => 'Statistiken';

  @override
  String get screensSettingsStatisticsStatisticsEmptyDescription =>
      'Für ein Diagramm brauche ich noch ein paar Tage: mindestens 4 Gewichtseinträge. Schau bald wieder rein.';

  @override
  String get screensSettingsStatisticsTestDataDescription =>
      'Zu Demonstrationszwecken kannst du Beispieldaten generieren, um zu sehen, wie die Statistiken aussehen.';

  @override
  String get screensSettingsStatisticsTimeRange => 'Zeitbereich';

  @override
  String get screensSettingsStatisticsTryAgain => 'Erneut versuchen';

  @override
  String get screensSettingsStatisticsUpdateMetricsNow =>
      'Messwerte jetzt aktualisieren';

  @override
  String screensSettingsStatisticsVeryHighCalorieNotice(String days) {
    return 'Hinweis: $days Tag(e) mit sehr hoher Kalorienaufnahme (>1000 kcal über dem Erhaltungsbedarf).';
  }

  @override
  String screensSettingsStatisticsVeryLowCalorieWarning(String days) {
    return 'Warnung: $days Tag(e) mit extrem niedriger Kalorienaufnahme (<1000 kcal). Dies kann ungesund sein.';
  }

  @override
  String get screensSettingsStatisticsVsExpenditure => 'vs. Verbrauch';

  @override
  String get screensSettingsStatisticsWeeklyAverage =>
      'Wöchentlicher Durchschnitt';

  @override
  String get screensSettingsStatisticsWeightHistory => 'Gewichtsverlauf';

  @override
  String get screensSettingsStatisticsWeightStatsTip =>
      'Das Diagramm zeigt das wöchentliche Mediangewicht, um tägliche Schwankungen durch Wassergewicht zu berücksichtigen.';

  @override
  String utilsLinkHandlerCouldNotOpenUrl(String url) {
    return 'Konnte $url nicht öffnen';
  }

  @override
  String get utilsLinkHandlerNotAvailable => 'Nicht verfügbar';

  @override
  String get utilsLinkHandlerOpeningLink => 'Öffne Buy Me Creatine Seite...';

  @override
  String get screensSettingsIndustrialSystemInfo => 'SYSTEM INFO //';

  @override
  String get screensSettingsIndustrialProjectSchematics => 'PROJEKT-SCHEMATA';

  @override
  String get screensSettingsIndustrialNetworkLinks => 'NETZWERK_LINKS';

  @override
  String get screensSettingsIndustrialNetworkOperatives => 'NETZWERK-AGENTEN';

  @override
  String get screensSettingsIndustrialSourceRepository => 'QUELL-REPOSITORY';

  @override
  String get screensSettingsIndustrialOfficialDomain => 'OFFIZIELLE DOMÄNE';

  @override
  String get screensSettingsIndustrialWantToContribute =>
      'MÖCHTEST DU BEITRAGEN?';

  @override
  String get screensSettingsIndustrialSourceCode => 'QUELLCODE';

  @override
  String screensSettingsIndustrialStableBuild(Object version) {
    return 'STABILER_BUILD_$version';
  }

  @override
  String get screensSettingsContributorsHansRole =>
      'KI-Copilot & Hacker vor Ort';

  @override
  String get screensSettingsContributorsHansDesc =>
      'Automatisiert den Grind und hält die Telemetrie scharf. Cyber-Minimalismus-Architekt.';

  @override
  String get screensSettingsContributorsMrLappesRole => 'Schöpfer & Entwickler';

  @override
  String get screensSettingsContributorsMrLappesDesc =>
      'Hat PlatePal Tracker mit der Vision geschaffen, eine kostenlose, datenschutzorientierte Ernährungs-App für alle zu entwickeln.';

  @override
  String get screensSettingsHealthSettingsTitle => 'HEALTH CONNECT //';

  @override
  String get screensSettingsHealthSettingsConnected => 'Verbunden';

  @override
  String get screensSettingsHealthSettingsNotConnected => 'Nicht verbunden';

  @override
  String screensSettingsHealthSettingsLastSynced(String time) {
    return 'Zuletzt synchronisiert: $time';
  }

  @override
  String get screensSettingsHealthSettingsNotAvailableOnDevice =>
      'Health Connect ist auf diesem Gerät nicht verfügbar.';

  @override
  String get screensSettingsHealthSettingsDisconnectTitle => 'Health trennen';

  @override
  String get screensSettingsHealthSettingsDisconnectMessage =>
      'Damit werden verbrauchte Kalorien nicht mehr gelesen und Mahlzeiten nicht mehr geschrieben, die zwischengespeicherten Kalorien in PlatePal gelöscht und die Berechtigung zurückgezogen. Daten, die schon in Health Connect oder Apple Health liegen, bleiben bestehen.';

  @override
  String get screensSettingsHealthSettingsDisconnect => 'Trennen';

  @override
  String get screensSettingsHealthSettingsDataOverview => 'DATENÜBERSICHT';

  @override
  String get screensSettingsHealthSettingsTodaysBurned => 'Heute verbrannt';

  @override
  String get screensSettingsHealthSettingsNoDataYet => 'Noch keine Daten';

  @override
  String screensSettingsHealthSettingsDaysCached(int count) {
    return '$count Tage an Daten zwischengespeichert';
  }

  @override
  String get screensSettingsHealthSettingsSyncControls => 'SYNC-STEUERUNG';

  @override
  String get screensSettingsHealthSettingsSyncDescription =>
      'Ruft die neuesten Daten zu verbrannten Kalorien aus Health Connect der letzten 7 Tage ab.';

  @override
  String get screensSettingsHealthSettingsOpenHealthConnect =>
      'Health Connect öffnen';

  @override
  String get screensSettingsHealthSettingsWriteBehavior => 'SCHREIBVERHALTEN';

  @override
  String get screensSettingsHealthSettingsWriteMeals =>
      'Mahlzeiten in Health Connect schreiben';

  @override
  String get screensSettingsHealthSettingsWriteMealsDescription =>
      'Ernährungsdaten automatisch beim Speichern einer Mahlzeit protokollieren';

  @override
  String get screensSettingsHealthSettingsTargetAnalysis => 'ZIELANALYSE';

  @override
  String get screensSettingsHealthSettingsTargetAnalysisDescription =>
      'Vergleiche deinen Kalorienverbrauch aus Health Connect mit deinen aktuellen Kalorienzielen, um festzustellen, ob Anpassungen erforderlich sind.';

  @override
  String get screensSettingsHealthSettingsCurrentTarget => 'Aktuelles Ziel';

  @override
  String get screensSettingsHealthSettingsAvgExpenditure =>
      'Durchschn. Verbrauch';

  @override
  String get screensSettingsHealthSettingsSuggestedTarget =>
      'Vorgeschlagenes Ziel';

  @override
  String get screensSettingsHealthSettingsDaysAnalyzed => 'Analysierte Tage';

  @override
  String get screensSettingsHealthSettingsApply => 'Anwenden';

  @override
  String screensSettingsHealthSettingsCalorieTargetUpdated(String target) {
    return 'Kalorienziel auf $target kcal aktualisiert';
  }

  @override
  String get screensSettingsHealthSettingsCalorieTargetUpdateFailed =>
      'Kalorienziel konnte nicht aktualisiert werden';

  @override
  String screensSettingsHealthSettingsAnalysisFailed(String error) {
    return 'Analyse fehlgeschlagen: $error';
  }

  @override
  String get screensSettingsHealthSettingsAboutHealthConnect =>
      'ÜBER HEALTH CONNECT';

  @override
  String get screensSettingsHealthSettingsAboutDescription =>
      'Verbinde PlatePal mit Health Connect (Google Fit), um:';

  @override
  String get screensSettingsHealthSettingsFeatureReadCalories =>
      'Tatsächlich verbrannte Kalorien aus Fitness-Tracking lesen';

  @override
  String get screensSettingsHealthSettingsFeatureWriteMeals =>
      'Ernährungsdaten automatisch in Health Connect schreiben';

  @override
  String get screensSettingsHealthSettingsFeatureNetBalance =>
      'Genaue Netto-Kalorienbilanz sehen (aufgenommen vs. verbrannt)';

  @override
  String get screensSettingsHealthSettingsFeatureRecommendations =>
      'Kalorienziel-Empfehlungen basierend auf tatsächlichem Verbrauch erhalten';

  @override
  String get screensSettingsHealthSettingsAboutNote =>
      'Wenn verbunden, wird Health Connect zur einzigen Quelle der Wahrheit für verbrannte Kalorien — keine geschätzten Werte.';

  @override
  String get screensSettingsHealthSettingsJustNow => 'Gerade eben';

  @override
  String screensSettingsHealthSettingsMinutesAgo(int minutes) {
    return 'vor $minutes Min.';
  }

  @override
  String screensSettingsHealthSettingsHoursAgo(int hours) {
    return 'vor $hours Std.';
  }

  @override
  String screensSettingsHealthSettingsDaysAgo(int days) {
    return 'vor $days T.';
  }

  @override
  String get screensMenuHealthAndFitness => 'Gesundheit & Fitness';

  @override
  String get screensMenuHealthConnect => 'HEALTH CONNECT';

  @override
  String get screensMenuHealthConnectedSubtitle =>
      'Verbunden — synchronisiert mit Google Fit';

  @override
  String get screensMenuHealthDisconnectedSubtitle =>
      'Mit Google Fit & Health Connect synchronisieren';

  @override
  String componentsCalendarMacroSummaryBurned(String calories) {
    return '$calories verbrannt';
  }

  @override
  String componentsCalendarMacroSummaryNetCalories(String value) {
    return 'Netto: $value';
  }

  @override
  String get componentsCalendarMacroSummaryNoBurnData =>
      'Keine Verbrauchsdaten für diesen Tag';

  @override
  String get screensCalendarHealthDeleteWarning =>
      'Der Ernährungseintrag in Health Connect wird nicht entfernt. Du kannst ihn manuell in der Health Connect App löschen.';

  @override
  String get screensSettingsProfileSettingsManageHealthConnect =>
      'Health Connect verwalten';

  @override
  String screensSettingsProfileSettingsLastSynced(String time) {
    return 'Zuletzt synchronisiert: $time';
  }

  @override
  String get servicesChatAgentFallbackParsing =>
      'Entschuldigung, ich habe Probleme, deine Anfrage zu verarbeiten. Könntest du sie bitte umformulieren?';

  @override
  String get servicesChatAgentFallbackCritical =>
      'Ich erlebe gerade technische Schwierigkeiten. Bitte versuche es in einem Moment erneut.';

  @override
  String get servicesChatAgentFallbackNetwork =>
      'Ich habe Verbindungsprobleme. Bitte überprüfe deine Internetverbindung und versuche es erneut.';

  @override
  String get servicesChatAgentFallbackContext =>
      'Deine Anfrage enthält sehr viele Informationen. Könntest du sie in kleinere Fragen aufteilen?';

  @override
  String get servicesChatAgentFallbackGeneric =>
      'Entschuldigung, ein unerwartetes Problem ist aufgetreten. Bitte versuche es erneut.';

  @override
  String get servicesChatAgentFallbackGenerateResponse =>
      'Entschuldigung, beim Generieren einer Antwort ist ein Problem aufgetreten. Bitte versuche es erneut.';

  @override
  String get servicesChatAgentFallbackTemporaryIssue =>
      'Es ist ein vorübergehendes Problem aufgetreten. Bitte versuche es erneut.';

  @override
  String get servicesChatAgentFallbackRephrase =>
      'Entschuldigung, ich habe Schwierigkeiten mit dieser Anfrage. Könntest du sie umformulieren?';

  @override
  String get servicesChatAgentFallbackDishInfo =>
      'Hier sind die Gerichte-Informationen:';

  @override
  String get servicesChatAgentFallbackNoResponse =>
      'Kein Antworttext gefunden.';

  @override
  String get servicesChatAgentFallbackFormatting =>
      'Meine Antwort konnte nicht verarbeitet werden. Bitte versuche es erneut.';

  @override
  String get screensDishCreateImage => 'Bild';

  @override
  String get screensDishCreateNoImageSelected => 'Kein Bild ausgewählt';

  @override
  String get screensDishCreateChangeImage => 'Bild ändern';

  @override
  String get screensDishCreateAddImage => 'Bild hinzufügen';

  @override
  String get screensDishCreateConfirmDiscardChanges =>
      'Ungespeicherte Änderungen verwerfen?';

  @override
  String get screensDishCreateProteinAbbreviation => 'E';

  @override
  String get screensDishCreateCarbsAbbreviation => 'K';

  @override
  String get screensDishCreateFatAbbreviation => 'F';

  @override
  String get componentsDishesDishFormIngredientFormModalUnit => 'Einheit';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionPerPiece =>
      'Nährwerte pro Stück';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionPerSlice =>
      'Nährwerte pro Scheibe';

  @override
  String
  get componentsDishesDishFormIngredientFormModalProductInformationLoaded =>
      'Produktinformationen geladen. Menge anpassen und speichern.';

  @override
  String
  get componentsDishesDishFormSmartNutritionCardRecalculateFromIngredients =>
      'Aus Zutaten neu berechnen';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighProtein =>
      'Proteinreich';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighCarb =>
      'Kohlenhydratreich';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighFat => 'Fettreich';

  @override
  String get componentsDishesDishFormSmartNutritionCardWellBalanced =>
      'Ausgewogen';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighProteinFeedback =>
      'Ausgezeichnet! Der hohe Proteingehalt unterstützt Muskelaufbau und Sättigung.';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighCarbFeedback =>
      'Gute Energiequelle! Ideal vor dem Training oder an aktiven Tagen.';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighFatFeedback =>
      'Hoher Fettgehalt. In Maßen genießen und mit ausgewogenen Mahlzeiten ergänzen.';

  @override
  String get componentsDishesDishFormSmartNutritionCardBalancedFeedback =>
      'Gut ausgewogen! Dieses Gericht bietet eine vielseitige Nährstoffkombination.';

  @override
  String get componentsDishesDishFormSmartNutritionCardUnbalancedFeedback =>
      'Nährwerte eingeben, um die Analyse und Empfehlungen zu sehen.';

  @override
  String get screensSettingsProfileSettingsPhysicalStats => 'Körperdaten';

  @override
  String get screensSettingsProfileSettingsOptional => 'Optional';

  @override
  String get screensSettingsProfileSettingsNameHint => 'Namen eingeben';

  @override
  String get screensSettingsProfileSettingsCustomizeMacroRatios =>
      'Makronährstoffverteilung anpassen';

  @override
  String get screensSettingsProfileSettingsImperialHeightRange =>
      'Die Größe muss zwischen 39 und 98 Zoll liegen';

  @override
  String get screensSettingsProfileSettingsImperialWeightRange =>
      'Das Gewicht muss zwischen 66 und 660 lb liegen';

  @override
  String get screensSettingsProfileSettingsValidNumber =>
      'Bitte eine gültige Zahl eingeben';

  @override
  String get screensSettingsProfileSettingsBodyFatRange =>
      'Der Körperfettanteil muss zwischen 3 % und 50 % liegen';

  @override
  String get screensSettingsProfileSettingsBaseMetabolicRate => 'Grundumsatz';

  @override
  String get screensSettingsProfileSettingsTotalDailyEnergy =>
      'Täglicher Gesamtenergiebedarf';

  @override
  String get screensSettingsProfileSettingsResettingAppData =>
      'App-Daten werden zurückgesetzt...';

  @override
  String screensSettingsProfileSettingsLoadFailed(String error) {
    return 'Profildaten konnten nicht geladen werden: $error';
  }

  @override
  String screensSettingsProfileSettingsUpdateFailed(String error) {
    return 'Profil konnte nicht aktualisiert werden: $error';
  }

  @override
  String screensSettingsMacroCustomizationDailyCalories(String calories) {
    return 'Tägliche Kalorien: $calories kcal';
  }

  @override
  String get screensSettingsMacroCustomizationMacroRatios =>
      'Makronährstoffverteilung';

  @override
  String get screensSettingsMacroCustomizationFiberTarget => 'Ballaststoffziel';

  @override
  String get screensSettingsMacroCustomizationTargetPreview => 'Zielvorschau';

  @override
  String get screensSettingsMacroCustomizationQuickPresets => 'Schnellvorlagen';

  @override
  String screensSettingsMacroCustomizationTotalRatio(String value) {
    return 'Gesamt: $value %';
  }

  @override
  String screensSettingsMacroCustomizationPinMacro(String macro) {
    return '$macro fixieren';
  }

  @override
  String screensSettingsMacroCustomizationUnpinMacro(String macro) {
    return 'Fixierung aufheben: $macro';
  }

  @override
  String get screensSettingsMacroCustomizationPinnedValue =>
      'Fixiert: Wert gesperrt';

  @override
  String get screensSettingsMacroCustomizationTooManyPins =>
      'Keine Anpassung möglich: zu viele Werte fixiert';

  @override
  String screensSettingsMacroCustomizationFiberTotal(String grams) {
    return 'Insgesamt $grams g';
  }

  @override
  String screensSettingsMacroCustomizationFiberPer1000Calories(String grams) {
    return '$grams g pro 1000 Kalorien';
  }

  @override
  String get screensSettingsMacroCustomizationFiberGuidance =>
      'Empfehlung: 14 g pro 1000 Kalorien (FDA-Richtlinie). Bereich: 5-35 g pro 1000 Kalorien';

  @override
  String get screensSettingsMacroCustomizationDailyMacroTargets =>
      'Tägliche Makronährstoffziele';

  @override
  String get screensSettingsMacroCustomizationPresetDescription =>
      'Wähle eine gängige Makronährstoffverteilung';

  @override
  String get screensSettingsMacroCustomizationBalancedPreset =>
      'Ausgewogen (30P / 40K / 30F)';

  @override
  String get screensSettingsMacroCustomizationHighProteinPreset =>
      'Proteinreich (40P / 30K / 30F)';

  @override
  String get screensSettingsMacroCustomizationProfileNotFound =>
      'Profil nicht gefunden. Bitte richte dein Profil ein.';

  @override
  String screensSettingsMacroCustomizationLoadFailed(String error) {
    return 'Profil konnte nicht geladen werden: $error';
  }

  @override
  String screensSettingsMacroCustomizationSaveFailed(String error) {
    return 'Makronährstoffziele konnten nicht gespeichert werden: $error';
  }

  @override
  String get screensSettingsStatisticsProfileNotFound =>
      'Benutzerprofil nicht gefunden';

  @override
  String screensSettingsStatisticsTestDataFailed(String error) {
    return 'Testdaten konnten nicht erstellt werden: $error';
  }

  @override
  String screensSettingsStatisticsPhaseDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '($_temp0)';
  }

  @override
  String screensSettingsStatisticsCalPerDay(String value) {
    return '$value Kalorien/Tag';
  }

  @override
  String screensSettingsStatisticsCalValue(String value) {
    return '$value Kalorien';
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
      other: 'Tage',
      one: 'Tag',
    );
    return 'Abdeckung der Kalorienverbrauchsdaten: $percent% ($healthDays/$totalDays $_temp0)';
  }

  @override
  String get screensSettingsStatisticsActualBalance => 'Tatsächliche Bilanz';

  @override
  String screensSettingsStatisticsChartSummary(
    String chart,
    int count,
    String minimum,
    String maximum,
  ) {
    return 'Diagramm $chart: $count Datenpunkte, Skala von $minimum bis $maximum';
  }

  @override
  String get screensSettingsHealthSettingsAnalysisProfileNotFound =>
      'Benutzerprofil nicht gefunden';

  @override
  String get screensSettingsHealthSettingsAnalysisNoData =>
      'Keine Kalorienverbrauchsdaten für die Analyse verfügbar';

  @override
  String get screensSettingsHealthSettingsAnalysisIncreaseIntake =>
      'Dein Kalorienverbrauch liegt deutlich über deinem aktuellen Ziel. Erwäge, mehr Kalorien zu dir zu nehmen.';

  @override
  String get screensSettingsHealthSettingsAnalysisDecreaseIntake =>
      'Dein Kalorienverbrauch liegt unter deinem aktuellen Ziel. Erwäge, deine Kalorienzufuhr anzupassen oder dich mehr zu bewegen.';

  @override
  String get screensSettingsHealthSettingsAnalysisOnTarget =>
      'Deine aktuellen Kalorienziele passen gut zu deinem Aktivitätsniveau.';

  @override
  String screensSettingsHealthSettingsAnalysisError(String error) {
    return 'Bei der Analyse ist ein Fehler aufgetreten: $error';
  }

  @override
  String get servicesChatAgentThinking =>
      'Deine Anfrage wird analysiert und der Ablauf geplant...';

  @override
  String get servicesChatAgentThinkingDetail =>
      'Deine Anfrage wird aufgeteilt, um den besten Ansatz zu finden';

  @override
  String get servicesChatAgentContext =>
      'Relevanter Kontext und Nutzerdaten werden gesammelt...';

  @override
  String get servicesChatAgentContextDetail =>
      'Profil, Vorlieben und relevante Mahlzeiten werden gesammelt';

  @override
  String get servicesChatAgentResponse =>
      'Deine persönliche Antwort wird erstellt...';

  @override
  String get servicesChatAgentResponseDetail =>
      'Alle Informationen werden zu einer hilfreichen persönlichen Antwort verbunden';

  @override
  String get servicesChatAgentDish =>
      'Gerichte werden verarbeitet und analysiert...';

  @override
  String get servicesChatAgentDishDetail =>
      'Nährwerte, Zutaten und Mahlzeitendetails werden berechnet';

  @override
  String get servicesChatAgentDishValidation =>
      'Gerichte werden geprüft und verfeinert...';

  @override
  String get servicesChatAgentDishValidationDetail =>
      'Nährwerte und Zutaten der Gerichte werden überprüft';

  @override
  String get servicesChatAgentError =>
      'Ein unerwarteter Fehler wird behandelt...';

  @override
  String get servicesChatAgentErrorDetail =>
      'Es wird versucht, den Fehler zu beheben und eine hilfreiche Antwort zu geben';

  @override
  String get servicesChatAgentVerify =>
      'Der Kontext wird für eine optimale Antwort geprüft...';

  @override
  String get servicesChatAgentVerifyDetail =>
      'Der gesammelte Kontext wird für die bestmögliche Antwort analysiert';

  @override
  String get servicesChatAgentImage =>
      'Dein hochgeladenes Bild wird analysiert...';

  @override
  String get servicesChatAgentImageDetail =>
      'Lebensmittel, Zutaten und Portionsgrößen werden im Bild erkannt';

  @override
  String servicesChatAgentUnknownStep(String step) {
    return 'Verarbeitungsschritt: $step...';
  }

  @override
  String servicesChatAgentUnknownDetail(String step) {
    return 'Informationen für den Schritt werden verarbeitet: $step';
  }

  @override
  String servicesChatAgentRestart(int attempt) {
    return 'Neustart mit verbesserter Strategie (Versuch $attempt/3)...';
  }

  @override
  String servicesChatAgentFailedStep(String step) {
    return 'Beim Schritt \"$step\" ist ein Problem aufgetreten; Wiederherstellung läuft...';
  }

  @override
  String get componentsChatMessageBubbleErrorAuth =>
      'Dein API-Schlüssel wurde abgelehnt oder du musst dich bei PlatePal AI anmelden. Prüfe deine Einstellungen.';

  @override
  String get componentsChatMessageBubbleErrorRateLimit =>
      'Das Anfragelimit oder Kontingent deines KI-Anbieters ist erreicht. Warte kurz oder prüfe Tarif und Guthaben und versuche es dann erneut.';

  @override
  String get componentsChatMessageBubbleErrorNetwork =>
      'Der KI-Anbieter war nicht erreichbar oder die Anfrage hat zu lange gedauert. Prüfe deine Internetverbindung und versuche es erneut.';

  @override
  String get componentsChatMessageBubbleErrorServer =>
      'Der KI-Anbieter ist gerade nicht verfügbar. Bitte versuche es gleich noch einmal.';

  @override
  String get componentsChatMessageBubbleErrorKeyUnreadable =>
      'Dein API-Schlüssel konnte auf diesem Gerät nicht gelesen werden. Gib ihn in den API-Schlüssel-Einstellungen erneut ein.';

  @override
  String get componentsChatMessageBubbleErrorUnknown =>
      'Die Nachricht konnte nicht gesendet werden. Bitte versuche es erneut.';

  @override
  String get componentsChatMessageBubbleOpenApiKeySettings =>
      'API-Schlüssel-Einstellungen';

  @override
  String get componentsChatMessageBubbleNoteContextIncomplete =>
      'Einige deiner Daten konnten nicht geladen werden; die Antwort ist daher eventuell weniger persönlich.';

  @override
  String get componentsChatMessageBubbleNoteImageNotAnalyzed =>
      'Das Bild konnte nicht analysiert werden.';

  @override
  String get screensChatHistoryLoadFailed =>
      'Ein Teil deines Chatverlaufs konnte nicht geladen werden.';

  @override
  String get screensChatHistorySaveFailed =>
      'Dein Chatverlauf konnte auf diesem Gerät nicht gespeichert werden.';

  @override
  String get screensChatSettingsFailed =>
      'Die Chat-Einstellungen konnten nicht geladen oder gespeichert werden. Vorerst werden die Standardwerte verwendet.';

  @override
  String get screensChatProfilesLoadFailed =>
      'Die Chat-Profile konnten nicht geladen werden. Es werden Standardprofile angezeigt; deine gespeicherten Profile bleiben unverändert.';

  @override
  String get screensChatProfileSaveFailed =>
      'Deine Profiländerungen konnten nicht gespeichert werden.';

  @override
  String get screensChatApiKeyReadFailedTitle =>
      'Dein API-Schlüssel konnte nicht gelesen werden';

  @override
  String get screensChatApiKeyReadFailedMessage =>
      'Auf den auf diesem Gerät gespeicherten Schlüssel konnte nicht zugegriffen werden. Lade neu, um es erneut zu versuchen, oder gib ihn in den API-Schlüssel-Einstellungen erneut ein.';

  @override
  String get screensSettingsStatisticsPartialLoadFailed =>
      'Einige Gesundheits- oder Kaloriendaten konnten nicht geladen werden, daher sind die Diagramme eventuell unvollständig.';

  @override
  String get screensSettingsHealthSettingsLoadDataFailed =>
      'Die heutigen Gesundheitsdaten konnten nicht geladen werden.';

  @override
  String get screensSettingsHealthSettingsOpenSettingsFailed =>
      'Die Health-Connect-Einstellungen konnten nicht geöffnet werden.';

  @override
  String get screensCalendarProfileLoadFailed =>
      'Dein Profil konnte nicht geladen werden, daher werden keine Tagesziele angezeigt.';

  @override
  String get componentsLowCalorieWarningTitle => 'Sehr niedriges Kalorienziel';

  @override
  String componentsLowCalorieWarningMessage(String calories, String threshold) {
    return 'Ein tägliches Kalorienziel von $calories kcal liegt unter $threshold kcal. Möglicherweise stimmt etwas nicht: Bitte prüfe deine Profilangaben wie Gewicht, Größe, Alter und Aktivitätslevel. Eine sehr niedrige Kalorienzufuhr sollte nur unter ärztlicher Aufsicht erfolgen.';
  }

  @override
  String get screensSettingsProfileSettingsInvalidCalorieTarget =>
      'Aus diesen Angaben lässt sich kein Kalorienziel berechnen. Bitte prüfe dein Gewicht, deine Größe und dein Alter.';

  @override
  String get screensMenuSupport => 'Hilfe & Feedback';

  @override
  String get screensMenuSendFeedback => 'Feedback senden';

  @override
  String get screensMenuSendFeedbackSubtitle =>
      'Schreibe dem Entwickler eine E-Mail';

  @override
  String get screensMenuReportProblem => 'Problem melden';

  @override
  String get screensMenuReportProblemSubtitle =>
      'Teile das Diagnoseprotokoll mit einer App deiner Wahl';

  @override
  String get screensMenuClearDiagnosticLog => 'Diagnoseprotokoll löschen';

  @override
  String get screensMenuClearDiagnosticLogSubtitle =>
      'Löscht die auf diesem Gerät gespeicherten Fehlereinträge';

  @override
  String get screensMenuDiagnosticsNote =>
      'Es wird nichts automatisch gesendet: Fehler werden in einem kurzen lokalen Protokoll ohne persönliche Daten gespeichert und verlassen dein Gerät nur, wenn du sie teilst.';

  @override
  String screensMenuFeedbackSubject(String version) {
    return 'PlatePal Tracker Feedback (v$version)';
  }

  @override
  String screensMenuNoEmailApp(String email) {
    return 'Keine E-Mail-App gefunden. Du kannst an $email schreiben.';
  }

  @override
  String screensMenuReportProblemSubject(String version) {
    return 'PlatePal Tracker Problembericht (v$version)';
  }

  @override
  String screensMenuReportProblemShareText(String email) {
    return 'PlatePal Tracker Diagnoseprotokoll. Kontakt zum Entwickler: $email';
  }

  @override
  String get screensMenuDiagnosticLogEmpty =>
      'Noch keine Probleme aufgezeichnet. Das Diagnoseprotokoll ist leer.';

  @override
  String get screensMenuDiagnosticLogShareFailed =>
      'Das Diagnoseprotokoll konnte nicht geteilt werden. Versuche es erneut.';

  @override
  String get screensMenuDiagnosticLogCleared => 'Diagnoseprotokoll gelöscht.';

  @override
  String get screensMenuDiagnosticLogClearFailed =>
      'Das Diagnoseprotokoll konnte nicht gelöscht werden. Versuche es erneut.';

  @override
  String get screensPrivacyDiagnosticsTitle => 'Diagnoseprotokoll und Feedback';

  @override
  String get screensPrivacyDiagnosticsBody =>
      'Tritt in der App ein unerwarteter Fehler auf, speichert sie einen kurzen technischen Eintrag auf deinem Gerät: Zeitpunkt, App-Version, Fehlertyp, eine gekürzte Fehlermeldung und die Stelle im Code. Text, der persönliche Daten enthalten kann, etwa Werte in Anführungszeichen, E-Mail-Adressen, Schlüssel und Messwerte, wird entfernt, und nur die letzten 20 Einträge bleiben erhalten. Das Protokoll wird nie automatisch gesendet. Es verlässt dein Gerät nur, wenn du „Problem melden“ wählst und es mit einer App deiner Wahl teilst; „Diagnoseprotokoll löschen“ im Menü entfernt es. „Feedback senden“ öffnet deine E-Mail-App, und es wird erst etwas gesendet, wenn du die E-Mail selbst abschickst.';

  @override
  String get screensSettingsImportDataInvalidArchive =>
      'Diese ZIP-Datei ist kein PlatePal-Tracker-Backup.';

  @override
  String get screensSettingsExportDataExportAsZip =>
      'Vollständiges Backup (.zip)';

  @override
  String get screensSettingsExportDataZipDescription =>
      'Daten und Gerichtsfotos in einer Datei, z. B. für ein neues Gerät';

  @override
  String screensSettingsStatisticsNotEnoughMetrics(int count) {
    return 'Erfasse deine Körperwerte mindestens $count-mal, um dieses Diagramm zu sehen.';
  }

  @override
  String componentsScannerBarcodeScannerNotFoundMessage(String barcode) {
    return 'Der Barcode $barcode ist noch nicht in Open Food Facts. Suche nach dem Namen oder gib das Lebensmittel selbst ein.';
  }

  @override
  String get componentsScannerBarcodeScannerSearchByName => 'Nach Namen suchen';

  @override
  String get componentsScannerBarcodeScannerEnterManually => 'Manuell eingeben';

  @override
  String get componentsScannerBarcodeScannerScanAgain => 'Erneut scannen';

  @override
  String componentsDishesDishFormIngredientFormModalBarcode(String barcode) {
    return 'Barcode: $barcode';
  }

  @override
  String get screensMealsScanBarcode => 'Barcode scannen';

  @override
  String get screensMealsSearchFood => 'Lebensmittel suchen';

  @override
  String get componentsScannerProductSearchErrorOffline =>
      'Du bist offline. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get componentsScannerProductSearchErrorTimeout =>
      'Open Food Facts hat zu lange nicht geantwortet. Versuche es erneut.';

  @override
  String get componentsScannerProductSearchErrorServer =>
      'Open Food Facts ist ausgelastet oder nicht erreichbar. Warte kurz und versuche es erneut.';

  @override
  String get componentsModalsLogFoodTitle => 'Essen eintragen';

  @override
  String componentsModalsLogFoodForMealType(String mealType) {
    return 'Für $mealType';
  }

  @override
  String get componentsModalsLogFoodFavorites => 'Favoriten';

  @override
  String get componentsModalsLogFoodRecent => 'Zuletzt gegessen';

  @override
  String get componentsModalsLogFoodAllDishes => 'Alle Gerichte';

  @override
  String get componentsModalsLogFoodQuickAdd => 'Schnelleintrag';

  @override
  String get componentsModalsLogFoodSearchOpenFoodFacts =>
      'Open Food Facts durchsuchen';

  @override
  String get componentsModalsQuickAddCalories => 'Kalorien (kcal)';

  @override
  String get componentsModalsQuickAddCaloriesRequired => 'Gib die Kalorien ein';

  @override
  String get componentsModalsQuickAddInvalidNumber => 'Gib eine Zahl ab 0 ein';

  @override
  String get componentsModalsQuickAddName => 'Name (optional)';

  @override
  String get componentsModalsQuickAddProtein => 'Eiweiß (g)';

  @override
  String get componentsModalsQuickAddCarbs => 'Kohlenhydrate (g)';

  @override
  String get componentsModalsQuickAddFat => 'Fett (g)';

  @override
  String get componentsModalsQuickAddFiber => 'Ballaststoffe (g)';

  @override
  String get componentsModalsQuickAddSaved => 'Schnelleintrag gespeichert';

  @override
  String get componentsModalsQuickAddFailed =>
      'Der Schnelleintrag konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get componentsModalsDishLogModalServings => 'Portionen';

  @override
  String get componentsModalsDishLogModalWeight => 'Gewicht';

  @override
  String componentsModalsDishLogModalAmountInUnit(String unit) {
    return 'Menge ($unit)';
  }

  @override
  String componentsModalsDishLogModalServingWeight(String amount, String unit) {
    return '1 Portion = $amount $unit';
  }

  @override
  String get componentsModalsDishLogModalFewerServings => 'Weniger Portionen';

  @override
  String get componentsModalsDishLogModalMoreServings => 'Mehr Portionen';

  @override
  String componentsModalsDishLogModalAmountRange(String min, String max) {
    return 'Gib einen Wert von $min bis $max ein';
  }

  @override
  String get componentsModalsDishLogModalEditTitle => 'Eintrag bearbeiten';

  @override
  String get componentsModalsDishLogModalEntryUpdated => 'Eintrag aktualisiert';

  @override
  String get componentsModalsDishLogModalUpdateFailed =>
      'Der Eintrag konnte nicht aktualisiert werden. Versuche es erneut.';

  @override
  String get componentsModalsDishLogModalHealthEditWarning =>
      'Health Connect behält den ursprünglichen Eintrag. Ändere oder lösche ihn dort bei Bedarf.';

  @override
  String get screensCalendarEntryActions => 'Weitere Aktionen';

  @override
  String get screensCalendarCopyToToday => 'Nach heute kopieren';

  @override
  String get screensCalendarCopyToDate => 'An Datum kopieren…';

  @override
  String screensCalendarCopyFromPreviousDay(String mealType) {
    return '$mealType vom Vortag kopieren';
  }

  @override
  String screensCalendarAddToMeal(String mealType) {
    return 'Zu $mealType hinzufügen';
  }

  @override
  String screensCalendarEntriesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge kopiert',
      one: '1 Eintrag kopiert',
    );
    return '$_temp0';
  }

  @override
  String screensCalendarNothingToCopy(String mealType) {
    return 'Am Vortag gibt es keine Einträge für $mealType';
  }

  @override
  String get screensCalendarCopyFailed =>
      'Kopieren fehlgeschlagen. Versuche es erneut.';

  @override
  String get screensDishCreateRecipeMakes => 'Dieses Rezept ergibt';

  @override
  String get screensDishCreateServingsSuffix => 'Portionen';

  @override
  String get screensDishCreateServingsHelper =>
      'Die Nährwerte unten gelten für das ganze Rezept';

  @override
  String screensDishCreatePerServingSummary(
    String servings,
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Pro Portion (1 von $servings): $calories kcal · $protein g Eiweiß · $carbs g Kohlenhydrate · $fat g Fett';
  }

  @override
  String componentsChatMealLogProposalSummaryOne(
    String name,
    String mealType,
    String day,
    String calories,
  ) {
    return '1 Portion $name als $mealType $day eintragen – $calories kcal';
  }

  @override
  String componentsChatMealLogProposalSummaryOther(
    String servings,
    String name,
    String mealType,
    String day,
    String calories,
  ) {
    return '$servings Portionen $name als $mealType $day eintragen – $calories kcal';
  }

  @override
  String get componentsChatMealLogProposalToday => 'heute';

  @override
  String get componentsChatMealLogProposalYesterday => 'gestern';

  @override
  String componentsChatMealLogProposalOnDate(String date) {
    return 'am $date';
  }

  @override
  String get componentsChatMealLogProposalConfirm => 'Bestätigen';

  @override
  String get componentsChatMealLogProposalEdit => 'Bearbeiten';

  @override
  String get componentsChatMealLogProposalDismiss => 'Verwerfen';

  @override
  String get componentsChatMealLogProposalLogged => 'Eingetragen';

  @override
  String get componentsChatMealLogProposalDismissed => 'Verworfen';

  @override
  String get componentsChatMealLogProposalDishMissing =>
      'Dieses Gericht gibt es nicht mehr.';

  @override
  String get componentsChatMealLogProposalInvalid =>
      'Der Eintrag des Assistenten konnte nicht gelesen werden. Frag bitte noch einmal.';

  @override
  String get screensBackupTitle => 'Sicherung';

  @override
  String get screensMenuBackupSubtitle => 'Automatische Sicherungen mit Fotos';

  @override
  String get screensBackupAutomatic => 'Automatische Sicherung';

  @override
  String get screensBackupAutomaticSubtitle =>
      'Speichert beim Öffnen der App eine vollständige Sicherung mit Fotos, wenn eine fällig ist';

  @override
  String get screensBackupDaily => 'Täglich';

  @override
  String get screensBackupWeekly => 'Wöchentlich';

  @override
  String get screensBackupFolder => 'Sicherungsordner';

  @override
  String get screensBackupFolderDefault =>
      'App-Speicher (wird beim Deinstallieren gelöscht)';

  @override
  String get screensBackupChooseFolder => 'Auswählen';

  @override
  String get screensBackupUseDefaultFolder => 'App-Speicher verwenden';

  @override
  String get screensBackupFolderPickFailed =>
      'Dieser Ordner kann nicht verwendet werden. Wähle einen anderen.';

  @override
  String screensBackupKeepNote(int count) {
    return 'Die neuesten $count automatischen Sicherungen werden behalten, ältere werden gelöscht.';
  }

  @override
  String get screensBackupNever => 'Noch keine Sicherung';

  @override
  String screensBackupLast(String date) {
    return 'Letzte Sicherung: $date';
  }

  @override
  String screensBackupLastFailed(String date) {
    return 'Letzter Versuch fehlgeschlagen: $date';
  }

  @override
  String get screensBackupNow => 'Jetzt sichern';

  @override
  String get screensBackupDone => 'Sicherung gespeichert';

  @override
  String get screensBackupFailed =>
      'Sicherung fehlgeschlagen. Prüfe den Ordner und den freien Speicher.';

  @override
  String get screensBackupFailureNotice =>
      'Die letzte automatische Sicherung ist fehlgeschlagen.';

  @override
  String get screensBackupOpenSettings => 'Einstellungen';

  @override
  String get screensDishCreateImportedBanner =>
      'Aus PlatePal importiert – prüfe die Zutaten und Mengen';

  @override
  String get screensDishCreateIngredientNeedsDetails =>
      'Menge und Nährwerte ergänzen';

  @override
  String get screensDishCreateImportIncomplete =>
      'Ergänze oder entferne vor dem Speichern die rot markierten Zutaten.';

  @override
  String get screensPlatePalImportTitle => 'Aus PlatePal importieren';

  @override
  String get screensPlatePalImportInvalid =>
      'Dieser PlatePal-Link ist ungültig oder unvollständig. Teile das Gericht erneut aus PlatePal.';

  @override
  String get screensPlatePalImportUnsupported =>
      'Dieses Gericht wurde von einer neueren PlatePal-Version geteilt. Aktualisiere PlatePal Tracker, um es zu importieren.';

  @override
  String get screensMenuPlatePalPromo =>
      'PlatePal – Mahlzeiten mit anderen teilen';

  @override
  String get screensMenuPlatePalPromoSubtitle =>
      'Hol dir die PlatePal-App bei Google Play';

  @override
  String get screensCalendarKcalUnit => 'kcal';

  @override
  String componentsModalsQuickAddTooLarge(String max) {
    return 'Gib höchstens $max ein';
  }

  @override
  String get screensChatTryManagedAi =>
      'PlatePal AI testen – 2 \$ gratis pro Monat';

  @override
  String get screensChatManagedAiSubtitle =>
      'Mit deinem PlatePal-Konto anmelden. Kein API-Schlüssel nötig; 2 \$ pro Monat inklusive.';

  @override
  String get screensChatManagedAiActivateFailed =>
      'PlatePal AI konnte nicht aktiviert werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get screensSettingsManagedAiTitle => 'PlatePal AI';

  @override
  String get screensSettingsManagedAiFreeBadge => '2 \$ gratis / Monat';

  @override
  String get screensSettingsManagedAiDescription =>
      'Melde dich an, um KI ohne eigenen Schlüssel zu nutzen: Jedes PlatePal-Konto erhält 2 \$ Nutzung pro Monat gratis. Ist das aufgebraucht, nutze unten deinen eigenen API-Schlüssel oder warte auf den nächsten Monat.';

  @override
  String get screensSettingsManagedAiActive => 'PlatePal AI ist aktiv';

  @override
  String get screensSettingsManagedAiActivate =>
      'PlatePal AI nutzen – 2 \$/Monat gratis';

  @override
  String get screensSettingsManagedAiLoading => 'Nutzung wird geladen…';

  @override
  String screensSettingsManagedAiUsage(String remaining, String limit) {
    return '$remaining von $limit diesen Monat übrig';
  }

  @override
  String screensSettingsManagedAiResets(String date) {
    return 'Zurückgesetzt am $date';
  }

  @override
  String screensSettingsManagedAiModel(String model) {
    return 'Modell: $model';
  }

  @override
  String get screensSettingsManagedAiRefresh => 'Nutzung aktualisieren';

  @override
  String get screensSettingsManagedAiUnavailable =>
      'PlatePal AI ist gerade nicht verfügbar. Du kannst unten weiterhin deinen eigenen API-Schlüssel nutzen.';

  @override
  String get componentsChatMessageBubbleErrorBudget =>
      'Das gratis PlatePal AI-Kontingent für diesen Monat ist aufgebraucht. Hinterlege in den Einstellungen deinen eigenen API-Schlüssel oder versuche es nächsten Monat erneut.';

  @override
  String get screensMenuAccount => 'PlatePal-Konto';

  @override
  String get screensMenuAccountSubtitle =>
      'Anmelden, KI-Nutzung und Online-Gerichte';

  @override
  String get screensMenuCloudDishes => 'Online-Gerichte';

  @override
  String get screensMenuCloudDishesSubtitle =>
      'Alle Gerichte online synchronisieren oder per E-Mail teilen';

  @override
  String get screensAccountTitle => 'PlatePal-Konto';

  @override
  String get screensAccountDescription =>
      'Melde dich an, um PlatePal AI und optionale Online-Gerichte zu nutzen. Mit eigenem API-Schlüssel geht es auch ohne Konto — er bleibt nur auf diesem Gerät und wird nie an unseren Server gesendet.';

  @override
  String get screensAccountEmail => 'E-Mail';

  @override
  String get screensAccountPassword => 'Passwort';

  @override
  String get screensAccountLogin => 'Anmelden';

  @override
  String get screensAccountRegister => 'Konto erstellen';

  @override
  String get screensAccountSwitchToRegister =>
      'Neu bei PlatePal? Konto erstellen';

  @override
  String get screensAccountSwitchToLogin => 'Schon ein Konto? Anmelden';

  @override
  String get screensAccountEmailInvalid =>
      'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get screensAccountPasswordTooShort =>
      'Das Passwort muss mindestens 8 Zeichen lang sein.';

  @override
  String get screensAccountLoginFailed =>
      'Anmeldung fehlgeschlagen. Prüfe E-Mail und Passwort.';

  @override
  String get screensAccountRegisterFailed =>
      'Konto konnte nicht erstellt werden. Die E-Mail ist eventuell schon registriert.';

  @override
  String screensAccountLoggedInAs(String email) {
    return 'Angemeldet als $email';
  }

  @override
  String screensAccountPlan(String plan) {
    return 'Tarif: $plan';
  }

  @override
  String get screensAccountLogout => 'Abmelden';

  @override
  String get screensAccountLogoutConfirm =>
      'Von PlatePal auf diesem Gerät abmelden? Online-Gerichte bleiben auf dem Server; lokale Daten bleiben auf diesem Gerät.';

  @override
  String get screensAccountRefresh => 'Aktualisieren';

  @override
  String get screensAccountCloudDishes => 'Online-Gerichte';

  @override
  String get screensAccountCloudDishesSubtitle =>
      'Alle Gerichte in deinem PlatePal-Konto spiegeln oder einzelne Gerichte per E-Mail teilen.';

  @override
  String get screensAccountForgotPassword => 'Passwort vergessen?';

  @override
  String get screensAccountResetPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get screensAccountResetCode => 'Zurücksetzungs-Code';

  @override
  String get screensAccountSendResetCode => 'Code senden';

  @override
  String get screensAccountResetCodeSent =>
      'Falls es diese E-Mail gibt, wurde ein Zurücksetzungs-Code gesendet.';

  @override
  String get screensAccountResetMailUnavailable =>
      'Die Passwort-Zurücksetzungs-E-Mail ist gerade nicht verfügbar.';

  @override
  String get screensAccountResetRequestFailed =>
      'Passwort-Zurücksetzung konnte nicht angefordert werden. Prüfe deine Verbindung und versuch es erneut.';

  @override
  String get screensAccountResetPasswordAction => 'Passwort zurücksetzen';

  @override
  String get screensAccountNewPassword => 'Neues Passwort';

  @override
  String get screensAccountConfirmPassword => 'Passwort bestätigen';

  @override
  String get screensAccountPasswordsDontMatch =>
      'Passwörter stimmen nicht überein.';

  @override
  String get screensAccountCurrentPassword => 'Aktuelles Passwort';

  @override
  String get screensAccountCurrentPasswordWrong =>
      'Das aktuelle Passwort ist falsch.';

  @override
  String get screensAccountResetCodeInvalid =>
      'Ungültiger oder abgelaufener Zurücksetzungs-Code.';

  @override
  String get screensAccountResetSuccess =>
      'Passwort zurückgesetzt. Melde dich mit deinem neuen Passwort an.';

  @override
  String get screensAccountChangePassword => 'Passwort ändern';

  @override
  String get screensAccountChangePasswordSubtitle =>
      'Aktualisiert dein Passwort und meldet andere Sitzungen ab.';

  @override
  String get screensAccountPasswordChanged =>
      'Passwort geändert. Andere Sitzungen wurden abgemeldet.';

  @override
  String get screensAccountDelete => 'Konto löschen';

  @override
  String get screensAccountDeleteSubtitle =>
      'Entfernt Konto, Online-Gerichte und Freigaben. Lokale Daten bleiben.';

  @override
  String get screensAccountDeleteConfirmTitle => 'Konto wirklich löschen?';

  @override
  String get screensAccountDeleteConfirmBody =>
      'Dadurch werden dein Konto, deine Online-Gerichte und Freigaben dauerhaft von unserem Server entfernt. Lokale Gerichte und Logs auf diesem Gerät bleiben. Das kann nicht rückgängig gemacht werden.';

  @override
  String get screensAccountDeleteAction => 'Konto löschen';

  @override
  String get screensAccountDeleted => 'Konto gelöscht.';

  @override
  String get screensAccountDeleteFailed =>
      'Konto konnte nicht gelöscht werden. Prüfe Passwort und Verbindung.';

  @override
  String get screensAccountTermsNote =>
      'PlatePal-Konten verwenden deine E-Mail in den PlatePal-Apps. Für PlatePal Tracker liegt dieses Konto vorerst auf unserem einfachen Backend.';

  @override
  String get screensCloudDishesTitle => 'Online-Gerichte';

  @override
  String get screensCloudDishesDescription =>
      'Online-Synchronisierung ist alles oder nichts: Wenn an, wird jedes lokale Gericht in deinem PlatePal-Konto gespiegelt; wenn aus, wird nichts hochgeladen und deine Online-Kopien werden entfernt. Geteilte Gerichte werden per E-Mail PlatePal-Konten zugeordnet.';

  @override
  String get screensCloudDishesYourDishes => 'Deine Gerichte';

  @override
  String get screensCloudDishesSharedWithYou => 'Mit dir geteilt';

  @override
  String get screensCloudDishesNoLocal => 'Noch keine Gerichte.';

  @override
  String get screensCloudDishesNoShared => 'Noch nichts mit dir geteilt.';

  @override
  String get screensCloudDishesSavedOnline => 'Online gespeichert';

  @override
  String get screensCloudDishesSaveFailed =>
      'Gericht konnte nicht online gespeichert werden.';

  @override
  String get screensCloudDishesRemoveFailed =>
      'Online-Kopie konnte nicht entfernt werden.';

  @override
  String get screensCloudDishesShare => 'Teilen';

  @override
  String get screensCloudDishesShareTitle => 'Mit PlatePal-Konto teilen';

  @override
  String get screensCloudDishesShareHint => 'E-Mail-Adresse';

  @override
  String get screensCloudDishesShareAction => 'Teilen';

  @override
  String screensCloudDishesSharedWith(String emails) {
    return 'Geteilt mit: $emails';
  }

  @override
  String get screensCloudDishesRemove => 'Entfernen';

  @override
  String get screensCloudDishesUnshareFailed =>
      'Freigabe konnte nicht geändert werden.';

  @override
  String screensCloudDishesSharedBy(String email) {
    return 'Von $email';
  }

  @override
  String get screensCloudDishesSaveLocalCopy => 'Lokale Kopie speichern';

  @override
  String get screensCloudDishesImported => 'Bei deinen Gerichten gespeichert.';

  @override
  String get screensCloudDishesImportFailed =>
      'Lokale Kopie konnte nicht gespeichert werden.';

  @override
  String get screensCloudDishesOpenAccount => 'Konto öffnen';

  @override
  String get screensCloudDishesSyncTitle =>
      'Alle Gerichte online synchronisieren';

  @override
  String get screensCloudDishesSyncSubtitle =>
      'An: Jedes lokale Gericht wird in deinem Konto gespeichert. Aus: Nichts wird hochgeladen und Online-Kopien werden entfernt.';

  @override
  String get screensCloudDishesSyncConfirmTitle =>
      'Online-Synchronisierung ausschalten?';

  @override
  String get screensCloudDishesSyncConfirmBody =>
      'Dadurch werden alle deine Online-Gerichte und ihre Freigaben vom Server entfernt. Deine lokalen Gerichte bleiben auf diesem Gerät.';

  @override
  String get screensCloudDishesSyncConfirmAction => 'Ausschalten & entfernen';

  @override
  String get screensCloudDishesSyncing => 'Gerichte werden synchronisiert…';

  @override
  String screensCloudDishesSynced(int count) {
    return 'Online synchronisiert: $count';
  }

  @override
  String get screensCloudDishesSyncFailed =>
      'Gerichte konnten nicht synchronisiert werden. Prüfe deine Verbindung und versuch es erneut.';

  @override
  String get screensCloudDishesClearFailed =>
      'Online-Gerichte konnten nicht entfernt werden. Prüfe deine Verbindung und versuch es erneut.';

  @override
  String get screensCloudDishesLocalOnly => 'Nur auf diesem Gerät';

  @override
  String get providersChatProviderUrlConsentTitle => 'URL-Zugriff erlauben?';

  @override
  String get providersChatProviderUrlConsentBody =>
      'Der Assistent möchte diese URL öffnen, um ein Online-Rezept zu analysieren:';

  @override
  String get providersChatProviderUrlConsentRisk =>
      'Mit OK bestätigst du, dass das Öffnen dieser URL in deiner Verantwortung liegt.';

  @override
  String get providersChatProviderUrlConsentCancel => 'Abbrechen';

  @override
  String get providersChatProviderUrlConsentOk => 'OK';

  @override
  String get servicesChatRecipeImportBlockedUrl =>
      'Diese URL ist für den Rezeptimport nicht erlaubt. Bitte gib eine öffentliche http/https-Rezept-URL an.';

  @override
  String get servicesChatRecipeImportFetchFailed =>
      'Ich konnte von dieser URL keine gültige Rezeptseite laden. Bitte versuch eine andere Quelle.';

  @override
  String get servicesChatRecipeImportNoRecipe =>
      'Ich konnte auf dieser Seite keinen Rezeptinhalt erkennen. Bitte teile eine Seite mit Zutaten und Anleitung.';

  @override
  String get servicesChatRecipeImportAnalyzeFailed =>
      'Ich konnte dieses Rezept gerade nicht sicher in ein Gericht umwandeln. Bitte versuch eine andere Rezept-URL.';

  @override
  String get servicesChatRecipeImportIncomplete =>
      'Ich habe das Rezept extrahiert, aber es war für ein Gericht unvollständig. Bitte versuch eine andere Rezeptseite.';

  @override
  String servicesChatRecipeImportSuccess(String name) {
    return 'Rezept \"$name\" von der URL importiert und als neuen Gerichtsentwurf vorbereitet.';
  }

  @override
  String get servicesChatRecipeImportNeedUrl =>
      'Bitte gib eine gültige Rezept-URL zum Importieren an.';

  @override
  String get screensCloudDishesOffline =>
      'Offline — deine Gerichte bleiben auf diesem Gerät und die Synchronisierung läuft weiter, sobald du online bist.';

  @override
  String get screensCloudDishesWaitingForWifi =>
      'Warte auf WLAN — Synchronisierung über mobile Daten ist aus.';

  @override
  String get screensCloudDishesMobileData =>
      'Über mobile Daten synchronisieren';

  @override
  String get screensCloudDishesMobileDataSubtitle =>
      'Aus: nur im WLAN hochladen. An: auch über mobile Daten hochladen.';

  @override
  String get screensCloudDishesLoginRequired =>
      'Melde dich an, um Gerichte online zu speichern oder zu teilen.';

  @override
  String get screensCloudDishesLoadFailed =>
      'Online-Gerichte konnten nicht geladen werden.';

  @override
  String get screensSettingsManagedAiLoginRequired =>
      'Melde dich bei deinem PlatePal-Konto an, um die 2 \$ gratis pro Monat zu nutzen.';

  @override
  String get screensSettingsManagedAiSignIn => 'Anmelden für PlatePal AI';

  @override
  String screensSettingsManagedAiSignedInAs(String email) {
    return 'Angemeldet als $email';
  }

  @override
  String get screensSettingsModelCheckTitle => 'Modellprüfung';

  @override
  String get screensSettingsModelCheckChecking =>
      'Diese API wird auf neuere Modelle geprüft…';

  @override
  String get screensSettingsModelCheckFailed =>
      'Diese API konnte nicht auf neuere Modelle geprüft werden.';

  @override
  String get screensSettingsModelCheckRetry => 'Erneut prüfen';

  @override
  String screensSettingsModelCheckCurrent(String model) {
    return '$model ist aktuell.';
  }

  @override
  String screensSettingsModelCheckRetired(String model) {
    return '$model wird von dieser API nicht mehr angeboten.';
  }

  @override
  String get screensSettingsModelCheckUnknown =>
      'Diese API liefert zu wenig Details für einen Modellvergleich.';

  @override
  String screensSettingsModelCheckNewer(String model) {
    return 'Neueres Modell verfügbar: $model';
  }

  @override
  String screensSettingsModelCheckCheaper(String model) {
    return 'Günstigere Modellklasse verfügbar: $model';
  }

  @override
  String screensSettingsModelCheckNewerCheaper(String model) {
    return 'Neueres Modell in günstigerer Klasse verfügbar: $model';
  }

  @override
  String get screensSettingsModelCheckUse => 'Verwenden';

  @override
  String get componentsAiLabel =>
      'KI-generiert · kann ungenau sein · keine medizinische Beratung';

  @override
  String get componentsAiInfoTooltip => 'Infos zu KI-Antworten';

  @override
  String get componentsAiInputNotice =>
      'KI kann sich irren. Keine medizinische Beratung.';

  @override
  String get componentsAiNoticeTitle => 'Über KI-Antworten';

  @override
  String get componentsAiNoticeEstimates =>
      'PlatePal nutzt KI für Chat, Foto-Schätzungen und Tipps. Antworten werden automatisch erzeugt und können falsch oder unvollständig sein – prüfe wichtige Werte, besonders bei Allergien.';

  @override
  String get componentsAiNoticeNotMedical =>
      'PlatePal ersetzt keine ärztliche oder ernährungsfachliche Beratung.';

  @override
  String get componentsAiNoticeReport =>
      'Falsche oder unangemessene Antworten kannst du direkt in der App melden.';

  @override
  String get componentsAiNoticeClose => 'Verstanden';

  @override
  String get componentsAiMenuCopy => 'Text kopieren';

  @override
  String get componentsAiLockedTitle => 'KI ist ausgeschaltet';

  @override
  String get componentsAiLockedBody =>
      'PlatePal AI braucht dein Okay, bevor etwas gesendet wird. Das Tracking deiner Mahlzeiten funktioniert auch ohne.';

  @override
  String get componentsAiLockedButton => 'Ansehen und zustimmen';

  @override
  String get componentsAiConsentTitle => 'Bevor du mit der KI chattest';

  @override
  String get componentsAiConsentIntroManaged =>
      'PlatePal AI ist optional und gratis zum Ausprobieren. Damit sie antworten kann, müssen einige deiner Daten dein Handy verlassen. Kurz gesagt:';

  @override
  String get componentsAiConsentIntroByok =>
      'Du nutzt deinen eigenen API-Schlüssel. Damit die KI antworten kann, gehen einige deiner Daten an deinen KI-Anbieter. Kurz gesagt:';

  @override
  String get componentsAiConsentSentTitle => 'Was gesendet wird';

  @override
  String get componentsAiConsentSentBody =>
      'Deine Nachrichten, Mahlzeitenfotos, die du anhängst, sowie Profil- und Mahlzeitenkontext, den die Antwort braucht (z. B. deine Ziele oder letzte Mahlzeiten).';

  @override
  String get componentsAiConsentWhereTitle => 'Wohin es geht';

  @override
  String get componentsAiConsentWhereManaged =>
      'Zum PlatePal-Server (gehostet in Deutschland bei Hostinger), dann über OpenRouter zu einem Modellanbieter wie Google. Dieser kann die Daten auch außerhalb der EU verarbeiten.';

  @override
  String get componentsAiConsentWhereByok =>
      'Direkt von deinem Handy an den KI-Anbieter, den du mit deinem Schlüssel eingerichtet hast. Der PlatePal-Server ist nicht beteiligt.';

  @override
  String get componentsAiConsentTrainingTitle => 'Nicht fürs Training';

  @override
  String get componentsAiConsentTrainingManaged =>
      'Wir nutzen nur Anbieter, die deine Eingaben nicht speichern und nicht zum Training verwenden (Datenerfassung: abgelehnt).';

  @override
  String get componentsAiConsentTrainingByok =>
      'Es gelten die Bedingungen deines Anbieters. Prüfe, ob dein Tarif Training mit deinen Daten erlaubt.';

  @override
  String get componentsAiConsentPrivacyLink => 'Datenschutzerklärung lesen';

  @override
  String get componentsAiConsentAgeCheckbox =>
      'Ich bin 16 oder älter, oder meine Eltern haben zugestimmt.';

  @override
  String get componentsAiConsentWithdrawNote =>
      'Du kannst das jederzeit unter Rechtliches & Datenschutz widerrufen.';

  @override
  String get componentsAiConsentAccept => 'Zustimmen und weiter';

  @override
  String get componentsAiConsentLater => 'Jetzt nicht';

  @override
  String get componentsAiReportTooltip => 'Antwort melden';

  @override
  String get componentsAiReportTitle => 'Antwort melden';

  @override
  String get componentsAiReportIntro =>
      'Danke, dass du PlatePal besser und sicherer machst. Was ist schiefgelaufen?';

  @override
  String get componentsAiReportCategoryNutrition => 'Falsche Nährwerte';

  @override
  String get componentsAiReportCategoryHarmful =>
      'Schädlicher oder unsicherer Rat';

  @override
  String get componentsAiReportCategoryOffensive => 'Anstößiger Inhalt';

  @override
  String get componentsAiReportCategoryOther => 'Sonstiges';

  @override
  String get componentsAiReportCommentLabel => 'Erzähl uns mehr (optional)';

  @override
  String get componentsAiReportIncludeText => 'Text dieser Antwort mitsenden';

  @override
  String get componentsAiReportIncludeTextHint =>
      'Standardmäßig aus. Wenn an, werden bis zu 2.000 Zeichen der Antwort gesendet, damit wir sehen, was schiefgelaufen ist.';

  @override
  String get componentsAiReportServerHint =>
      'Geht an das PlatePal-Team. Fotos werden nicht mitgesendet.';

  @override
  String get componentsAiReportEmailHint =>
      'Diese Meldung geht per E-Mail. Es wird nichts gesendet, bis du in deiner Mail-App auf Senden tippst.';

  @override
  String get componentsAiReportSend => 'Meldung senden';

  @override
  String get componentsAiReportWriteEmail => 'E-Mail schreiben';

  @override
  String get componentsAiReportSendByEmailInstead =>
      'Stattdessen per E-Mail senden';

  @override
  String get componentsAiReportThanks =>
      'Danke, Meldung gesendet. Das hilft wirklich!';

  @override
  String get componentsAiReportThanksEmail =>
      'Danke! Dein E-Mail-Entwurf ist bereit zum Senden.';

  @override
  String get componentsAiReportRateLimited =>
      'Du hast heute schon viele Meldungen gesendet. Versuch es morgen wieder.';

  @override
  String get componentsAiReportSignInAgain =>
      'Melde dich bitte erneut in deinem PlatePal-Konto an oder sende die Meldung per E-Mail.';

  @override
  String get componentsAiReportFailed =>
      'Die Meldung konnte nicht gesendet werden. Prüfe deine Verbindung oder sende sie per E-Mail.';

  @override
  String componentsAiReportNoMailApp(String email) {
    return 'Keine E-Mail-App gefunden. Schreib an $email';
  }

  @override
  String get componentsAiReportEmailSubject => 'PlatePal-KI-Meldung';

  @override
  String get componentsAiReportEmailTextLabel => 'Text der Antwort';

  @override
  String get componentsChatMessageBubbleErrorEmailUnverified =>
      'Bestätige zuerst deine E-Mail-Adresse. Öffne dein Konto, um den Code einzugeben.';

  @override
  String get componentsChatMessageBubbleErrorConsentRequired =>
      'Die KI braucht zuerst dein Okay. Öffne den Chat, um es zu prüfen.';

  @override
  String get componentsChatMessageBubbleOpenAccount => 'Konto öffnen';

  @override
  String get screensAccountVerified => 'E-Mail bestätigt';

  @override
  String get screensAccountUnverifiedTitle => 'Bestätige deine E-Mail';

  @override
  String get screensAccountUnverifiedBody =>
      'Wir haben dir einen Code und einen Link geschickt. PlatePal AI funktioniert, sobald deine E-Mail bestätigt ist.';

  @override
  String get screensAccountVerifyResend => 'E-Mail erneut senden';

  @override
  String get screensAccountVerifyEnterCode => 'Code eingeben';

  @override
  String get screensAccountVerifyCodeHelp =>
      'Gib den 6-stelligen Code aus der E-Mail ein.';

  @override
  String get screensAccountVerifyCodeLabel => '6-stelliger Code';

  @override
  String get screensAccountVerifyConfirm => 'Bestätigen';

  @override
  String get screensAccountVerifyCodeInvalid =>
      'Der Code hat nicht funktioniert. Prüfe ihn und versuch es nochmal.';

  @override
  String get screensAccountVerifyResent =>
      'E-Mail gesendet. Schau in dein Postfach.';

  @override
  String get screensAccountVerifyThrottled =>
      'Für heute zu viele E-Mails. Versuch es morgen nochmal.';

  @override
  String get screensAccountVerifyResendFailed =>
      'E-Mail konnte nicht gesendet werden. Versuch es gleich nochmal.';

  @override
  String get screensAccountVerifyDone => 'E-Mail bestätigt. Alles bereit!';

  @override
  String get screensAccountCreated =>
      'Konto erstellt. Willkommen bei PlatePal!';

  @override
  String get screensAccountTermsCheckbox =>
      'Ich akzeptiere die Nutzungsbedingungen';

  @override
  String get screensAccountReadTerms => 'Bedingungen lesen';

  @override
  String get screensAccountAgeCheckbox =>
      'Ich bin 16 oder älter, oder meine Eltern haben zugestimmt.';

  @override
  String get screensAccountConsentRequired =>
      'Bitte setze beide Haken, um ein Konto zu erstellen.';

  @override
  String get screensAccountExport => 'Meine Kontodaten exportieren';

  @override
  String get screensAccountExportSubtitle =>
      'Alles, was wir über dich speichern, als JSON-Datei';

  @override
  String get screensAccountExportSubject => 'PlatePal-Kontodaten';

  @override
  String get screensAccountExportFailed =>
      'Kontodaten konnten nicht exportiert werden. Versuch es später nochmal.';

  @override
  String get screensAccountDeleteWeb => 'Konto im Web löschen';

  @override
  String get screensAccountDeleteWebSubtitle =>
      'Kein Login möglich? Löschung per E-Mail-Link anfordern.';

  @override
  String get screensLegalTitle => 'Rechtliches & Datenschutz';

  @override
  String get screensLegalMenuSubtitle =>
      'Impressum, Datenschutz, Bedingungen, KI-Hinweis';

  @override
  String get screensLegalDisclaimerTitle =>
      'Schätzungen, keine medizinische Beratung';

  @override
  String get screensLegalDisclaimerBody =>
      'PlatePal liefert Schätzungen für Kalorien und Nährstoffe. Das ersetzt keine medizinische oder Ernährungsberatung. Bei Krankheiten oder großen Ernährungsumstellungen frag Fachleute.';

  @override
  String get screensLegalPrivacy => 'Datenschutzerklärung';

  @override
  String get screensLegalPrivacySubtitle =>
      'Die vollständige Erklärung auf unserer Website';

  @override
  String get screensLegalPrivacyInApp => 'Datenschutz im Überblick';

  @override
  String get screensLegalTerms => 'Nutzungsbedingungen';

  @override
  String get screensLegalAiNotice => 'KI-Hinweis';

  @override
  String get screensLegalAiNoticeSubtitle => 'Was die KI kann und was nicht';

  @override
  String get screensLegalLicenses => 'Open-Source-Lizenzen';

  @override
  String get screensLegalImpressum => 'Impressum';

  @override
  String get screensLegalImpressumProvider =>
      'Anbieter dieser App (Privatperson):';

  @override
  String get screensLegalConsentTitle => 'Einwilligung für KI-Daten';

  @override
  String get screensLegalConsentNone =>
      'Du hast der Datenweitergabe an die KI nicht zugestimmt. KI-Funktionen bleiben aus.';

  @override
  String screensLegalConsentGiven(String mode, String date) {
    return '$mode: zugestimmt am $date';
  }

  @override
  String get screensLegalConsentModeManaged => 'PlatePal AI';

  @override
  String get screensLegalConsentModeOwnKey => 'Eigener API-Schlüssel';

  @override
  String get screensLegalConsentWithdraw => 'Einwilligung widerrufen';

  @override
  String get screensLegalConsentWithdrawn =>
      'Einwilligung widerrufen. KI ist ausgeschaltet.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentTitle =>
      'Zustimmung zum Öffnen von Rezept-Links';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentGranted =>
      'Die Zustimmung ist erteilt. Du kannst sie zurücksetzen, um erneut gefragt zu werden.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentNotGranted =>
      'Die Zustimmung fehlt noch. Du wirst gefragt, sobald ein Rezept-Link geöffnet wird.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentReset =>
      'Zustimmung zurücksetzen';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetTitle =>
      'Zustimmung zurücksetzen?';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetBody =>
      'Die App fragt beim nächsten Öffnen eines Rezept-Links erneut nach deiner Zustimmung.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetConfirm =>
      'Zurücksetzen';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetDone =>
      'Die Zustimmung wurde zurückgesetzt.';

  @override
  String get screensSettingsImportShowcaseTitle =>
      'Aus einem Showcase-Link importieren';

  @override
  String get screensSettingsImportShowcaseHint =>
      'Füge einen Link zu einem Beitrag aus dem PlatePal-Showcase ein. Der Beitrag öffnet sich in der App, und importiert wird erst, wenn du es dort selbst übernimmst.';

  @override
  String get screensSettingsImportShowcaseLabel => 'Showcase-Link';

  @override
  String get screensSettingsImportShowcaseFieldHint =>
      'https://plate-pal.de/recipes/p/…';

  @override
  String get screensSettingsImportShowcaseOpen => 'Beitrag öffnen';

  @override
  String get screensSettingsImportShowcaseInvalid =>
      'Das ist kein Showcase-Link. Füge einen Link wie https://plate-pal.de/recipes/p/… ein.';

  @override
  String get componentsAiNoticeData =>
      'Bei PlatePal AI gehen deine Nachrichten, Fotos und ausgewählten Profilangaben über unseren Server an OpenRouter und einen Modellanbieter. Sie werden nicht zum Training verwendet.';

  @override
  String get screensLegalImpressumWeb => 'Impressum im Web';

  @override
  String get screensLegalAiNoticeWeb => 'KI-Hinweis im Web';

  @override
  String get componentsAiConsentEstimates =>
      'Schätzungen, keine medizinische Beratung: PlatePal liefert Schätzwerte und ersetzt keine Ärztin, keinen Arzt und keine Ernährungsberatung.';

  @override
  String get componentsCalendarMacroSummaryEstimatesNote =>
      'Die Werte sind Schätzungen, keine medizinische Beratung.';

  @override
  String get screensMealsShareToPlatePal => 'Mit PlatePal teilen';

  @override
  String get screensMealsPlatePalNotInstalledTitle =>
      'PlatePal ist nicht installiert';

  @override
  String get screensMealsPlatePalNotInstalledMessage =>
      'Installiere PlatePal, um dieses Gericht als Plate zu teilen. Gesendet werden nur Name, Beschreibung und Zutatennamen, nie Kalorien oder persönliche Daten.';

  @override
  String get screensMealsPlatePalGetApp => 'PlatePal holen';

  @override
  String get screensMealsPlatePalShareFailed =>
      'Dieses Gericht kann nicht geteilt werden. Gib ihm zuerst einen Namen.';

  @override
  String get screensMealsPlatePalOpenFailed =>
      'Der Store konnte nicht geöffnet werden.';

  @override
  String get screensPlatePalLinkTitle => 'PlatePal';

  @override
  String get screensPlatePalLinkRowTitle => 'Mit PlatePal verbinden';

  @override
  String get screensPlatePalLinkRowSubtitle =>
      'Optional. Erleichtert das Teilen von Gerichten zwischen den Apps.';

  @override
  String get screensPlatePalLinkConsentTitle => 'Konten verbinden';

  @override
  String get screensPlatePalLinkLead =>
      'Freiwillig. Du kannst die Verbindung jederzeit trennen.';

  @override
  String get screensPlatePalLinkStoredHead => 'Was gespeichert wird';

  @override
  String get screensPlatePalLinkStored1 =>
      'dass dein PlatePal-Tracker-Konto und dein PlatePal-Konto zusammengehören';

  @override
  String get screensPlatePalLinkStored2 => 'das Datum der Verbindung';

  @override
  String get screensPlatePalLinkStored3 =>
      'Teller, die du aus PlatePal hierher schickst (Name, Beschreibung, Zutatennamen, Datum), 30 Tage lang';

  @override
  String get screensPlatePalLinkNotSharedHead => 'Was nicht geteilt wird';

  @override
  String get screensPlatePalLinkNotShared1 =>
      'dein Ernährungstagebuch, Kalorien, Gewicht, Ziele, Health-Connect-Daten';

  @override
  String get screensPlatePalLinkNotShared2 => 'deine KI-Chats';

  @override
  String get screensPlatePalLinkNotShared3 =>
      'deine PlatePal-Chats und Bewertungen';

  @override
  String get screensPlatePalLinkContinue => 'Weiter zu PlatePal';

  @override
  String get screensPlatePalLinkPrivacy => 'Datenschutzerklärung';

  @override
  String get screensPlatePalLinkWaiting =>
      'Warte auf Bestätigung in PlatePal ...';

  @override
  String get screensPlatePalLinkCheckAgain => 'Erneut prüfen';

  @override
  String get screensPlatePalLinkConnected => 'Verbunden mit PlatePal';

  @override
  String screensPlatePalLinkSince(String date) {
    return 'Seit $date';
  }

  @override
  String get screensPlatePalLinkDisconnect => 'Trennen';

  @override
  String get screensPlatePalLinkDisconnectTitle => 'Verbindung trennen?';

  @override
  String get screensPlatePalLinkDisconnectBody =>
      'Deine beiden Konten bleiben bestehen. Der Verbindungseintrag wird in beiden Apps gelöscht und die Teller in deinem Eingang werden entfernt. Bereits übernommene Gerichte bleiben, wo sie sind.';

  @override
  String get screensPlatePalLinkDisconnected => 'Verbindung getrennt.';

  @override
  String get screensPlatePalLinkDone =>
      'Verbunden. Gerichte lassen sich jetzt leichter zwischen den Apps teilen.';

  @override
  String get screensPlatePalLinkExpired =>
      'Die Anfrage ist abgelaufen. Starte sie bitte neu.';

  @override
  String get screensPlatePalLinkConflict =>
      'Dieses PlatePal-Konto ist bereits mit einem anderen Tracker-Konto verbunden. Trenne es dort zuerst.';

  @override
  String get screensPlatePalLinkUnavailable =>
      'Die Verbindung mit PlatePal ist gerade nicht verfügbar.';

  @override
  String get screensPlatePalLinkSignInFirst =>
      'Melde dich zuerst in dieser App mit deinem Konto an. Danach kannst du PlatePal verbinden.';

  @override
  String get screensPlatePalLinkError =>
      'Verbindung konnte nicht geprüft werden. Versuche es erneut.';

  @override
  String get screensPlatePalInboxTitle => 'Von PlatePal';

  @override
  String get screensPlatePalInboxSubtitle =>
      'Teller, die du aus PlatePal geschickt hast';

  @override
  String get screensPlatePalInboxEmpty =>
      'Teller, die du aus PlatePal schickst, erscheinen hier 30 Tage lang.';

  @override
  String get screensPlatePalInboxHosted => 'Du hast diesen Teller angeboten';

  @override
  String get screensPlatePalInboxJoined =>
      'Du hast an diesem Teller teilgenommen';

  @override
  String get screensPlatePalInboxLog => 'Als Gericht hinzufügen';

  @override
  String get screensPlatePalInboxRemove => 'Entfernen';

  @override
  String get screensPlatePalInboxNutritionMissing => 'Nährwerte fehlen';

  @override
  String get screensDishCreateAiFill => 'Nährwerte mit KI ergänzen';

  @override
  String get screensDishCreateAiFillBusy => 'Schätze ...';

  @override
  String get screensDishCreateAiFillDone =>
      'Von der KI aus Name, Beschreibung und Zutaten geschätzt. Prüfe und ändere die Werte, bevor du speicherst.';

  @override
  String get screensDishCreateAiFillFailed =>
      'Die Nährwerte konnten nicht geschätzt werden. Trage sie selbst ein oder versuche es erneut.';

  @override
  String get screensDishCreateAiFillNotConfigured =>
      'Richte die KI in den Einstellungen ein, um Nährwerte zu schätzen.';

  @override
  String get screensDishCreateImportedPhotoHint =>
      'Das Foto aus PlatePal wird nicht übernommen. Du kannst unten ein eigenes hinzufügen.';

  @override
  String get screensLegalHealthConnected =>
      'Der Zugriff auf Gesundheitsdaten (Health Connect oder Apple Health) ist eingeschaltet.';

  @override
  String get screensLegalHealthDisconnect => 'Gesundheitsdaten trennen';

  @override
  String get screensLegalHealthDisconnected =>
      'Gesundheitszugriff ausgeschaltet. Es wird nichts mehr gelesen oder geschrieben.';

  @override
  String get screensSettingsImportDataMergeDescription =>
      'Vorhandenes behalten, Lücken aus der Datei füllen und fehlende Zutaten ergänzen';

  @override
  String get screensSettingsImportDataChecksAlwaysDone =>
      'Jeder Import prüft die Datei zuerst und sichert deine aktuellen Daten, damit du den letzten Import rückgängig machen kannst.';

  @override
  String get componentsUiOfflineBanner =>
      'Keine Verbindung. Deine Einträge sind sicher auf dem Gerät.';

  @override
  String get componentsHabitsWaterTitle => 'Wasser';

  @override
  String componentsHabitsWaterProgress(String total, String goal) {
    return '$total von $goal';
  }

  @override
  String get componentsHabitsWaterEmpty => 'Erstes Glas heute?';

  @override
  String get componentsHabitsWaterGoalReached => 'Wasserziel erreicht.';

  @override
  String get componentsHabitsWaterGlass => 'Glas';

  @override
  String get componentsHabitsWaterBottle => 'Flasche';

  @override
  String get componentsHabitsWaterCustom => 'Andere Menge';

  @override
  String componentsHabitsWaterAddAmount(String amount) {
    return '$amount eintragen';
  }

  @override
  String componentsHabitsWaterLogged(String amount) {
    return '$amount eingetragen.';
  }

  @override
  String get componentsHabitsUndo => 'Rückgängig';

  @override
  String get componentsHabitsWaterOpenDetail => 'Wasser im Detail';

  @override
  String get componentsHabitsWaterSaveFailed =>
      'Wasser konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get componentsHabitsWaterAmountTitle => 'Wassermenge';

  @override
  String componentsHabitsWaterAmountLabel(String unit) {
    return 'Menge ($unit)';
  }

  @override
  String get componentsHabitsWaterAmountInvalid =>
      'Gib eine Menge zwischen 1 und 5000 ml ein.';

  @override
  String get componentsHabitsTime => 'Uhrzeit';

  @override
  String get componentsHabitsCancel => 'Abbrechen';

  @override
  String get componentsHabitsSave => 'Speichern';

  @override
  String componentsHabitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get componentsHabitsStreakFreshStart => 'Neuer Start, jederzeit.';

  @override
  String componentsHabitsStreakMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage diesen Monat eingetragen',
      one: '1 Tag diesen Monat eingetragen',
      zero: 'Diesen Monat noch kein Tag eingetragen',
    );
    return '$_temp0';
  }

  @override
  String get componentsHabitsStreakSheetTitle => 'Eintragsserie';

  @override
  String componentsHabitsStreakExplainer(int grace) {
    String _temp0 = intl.Intl.pluralLogic(
      grace,
      locale: localeName,
      other:
          'Ein Tag zählt, wenn er eine Mahlzeit oder Wasser hat. Heute beendet die Serie nie, Ruhetage und $grace weitere freie Tage pro Woche auch nicht. Keine Erinnerungen, keine Benachrichtigungen.',
      one:
          'Ein Tag zählt, wenn er eine Mahlzeit oder Wasser hat. Heute beendet die Serie nie, Ruhetage und ein weiterer freier Tag pro Woche auch nicht. Keine Erinnerungen, keine Benachrichtigungen.',
      zero:
          'Ein Tag zählt, wenn er eine Mahlzeit oder Wasser hat. Heute beendet die Serie nie, Ruhetage auch nicht. Keine Erinnerungen, keine Benachrichtigungen.',
    );
    return '$_temp0';
  }

  @override
  String componentsHabitsRestDayFor(String date) {
    return '$date ist ein Ruhetag';
  }

  @override
  String get componentsHabitsRestDayDescription =>
      'Ruhetage beenden die Serie nie.';

  @override
  String get componentsHabitsTargetsReached => 'Tagesziele erreicht.';

  @override
  String get screensHabitsTitle => 'Wasser und Serie';

  @override
  String get screensHabitsMenuSubtitle =>
      'Wasserziel, Eintragsserie, kleine Erfolge';

  @override
  String get screensHabitsWaterGoalTitle => 'Tägliches Wasserziel';

  @override
  String get screensHabitsWaterGoalHint =>
      'Ein allgemeiner Richtwert, keine medizinische Empfehlung. Auch Essen liefert Wasser, und der Bedarf hängt von Hitze, Bewegung und Gesundheit ab. Wenn dir eine begrenzte Trinkmenge empfohlen wurde, halte dich daran.';

  @override
  String screensHabitsWaterGoalSuggestion(String amount) {
    return 'Vorschlag aus deinem Profil: $amount';
  }

  @override
  String get screensHabitsWaterGoalUseSuggestion => 'Übernehmen';

  @override
  String get screensHabitsWaterGoalInvalid =>
      'Gib ein Ziel zwischen 500 und 6000 ml ein.';

  @override
  String get screensHabitsShowWaterCard => 'Wasser im Kalender zeigen';

  @override
  String get screensHabitsStreaksEnabled => 'Eintragsserie zeigen';

  @override
  String get screensHabitsStreaksEnabledDescription =>
      'Zählt Tage mit einer Mahlzeit oder Wasser. Keine Erinnerungen, keine Benachrichtigungen.';

  @override
  String get screensHabitsGraceDays => 'Freie Tage pro Woche';

  @override
  String get screensHabitsGraceDaysDescription =>
      'Tage ohne Eintrag, die die Serie nicht beenden, zusätzlich zu Ruhetagen.';

  @override
  String get screensHabitsCelebrationsTitle => 'Kleine Erfolge';

  @override
  String get screensHabitsCelebrationsEnabled => 'Erreichte Tagesziele feiern';

  @override
  String get screensHabitsCelebrationsEnabledDescription =>
      'Höchstens einmal am Tag ein kurzer Hinweis von Tilli, wenn deine heutigen Kalorien- und Proteinziele erreicht sind. Nie zum Gewicht.';

  @override
  String get screensHabitsPrivacyNote =>
      'Wasser, Ruhetage und diese Einstellungen werden nur auf diesem Gerät gespeichert.';

  @override
  String screensWaterGoal(String amount) {
    return 'Ziel: $amount';
  }

  @override
  String get screensWaterEditGoal => 'Ziel ändern';

  @override
  String get screensWaterEntries => 'Einträge';

  @override
  String get screensWaterNoEntries => 'An diesem Tag ist nichts eingetragen.';

  @override
  String get screensWaterLast7Days => 'Letzte 7 Tage';

  @override
  String get screensWaterEdit => 'Bearbeiten';

  @override
  String get screensWaterDelete => 'Löschen';

  @override
  String get screensWaterDeleted => 'Eintrag gelöscht.';

  @override
  String get screensSettingsHealthSettingsWriteWater => 'Wasser schreiben';

  @override
  String get screensSettingsHealthSettingsWriteWaterDescription =>
      'Eingetragenes Wasser als Flüssigkeitszufuhr in Health Connect oder Apple Health speichern. Fragt dafür nach der Berechtigung.';

  @override
  String get screensSettingsHealthSettingsWriteWaterDenied =>
      'Berechtigung nicht erteilt. Wasser bleibt in der App.';

  @override
  String get screensHabitsDataWater => 'Wasser';

  @override
  String get screensHabitsDataWaterDescription =>
      'Wassereinträge mit Menge und Uhrzeit';

  @override
  String get screensHabitsDataRestDays => 'Ruhetage';

  @override
  String get screensHabitsDataRestDaysDescription =>
      'Als Ruhetag markierte Tage der Serie';

  @override
  String get screensPrivacyHabitsTitle => 'Wasser und Serie';

  @override
  String get screensPrivacyHabitsBody =>
      'Wassereinträge, Ruhetage, dein Wasserziel und die Einstellungen für Serie und kleine Erfolge werden nur auf diesem Gerät gespeichert. Wassereinträge und Ruhetage sind Teil von JSON-Exporten und Sicherungen. Wenn du in den Health-Einstellungen \"Wasser schreiben\" einschaltest, wird jeder Wassereintrag auf deinem Gerät auch in Health Connect (Flüssigkeitszufuhr) oder Apple Health (Wasser) geschrieben; Bearbeiten oder Löschen in der App ändert oder entfernt diesen Eintrag. Die Serie hat keine Erinnerungen oder Benachrichtigungen.';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get onboardingSkip => 'Erst mal überspringen';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Hi, ich bin Tilli.';

  @override
  String get onboardingWelcomeBody =>
      'PlatePal Tracker ist dein Ernährungstagebuch. Trag ein, was du isst, sieh Energie und Makros und plan deine Woche.';

  @override
  String get onboardingWelcomeLocal => 'Dein Tagebuch bleibt auf diesem Gerät.';

  @override
  String get onboardingWelcomeNoAccount =>
      'Für das Tagebuch brauchst du kein Konto.';

  @override
  String get onboardingWelcomeAiOnTap =>
      'KI-Funktionen senden nur dann eine Anfrage, wenn du sie antippst.';

  @override
  String get onboardingStart => 'Los geht\'s';

  @override
  String get onboardingPrefsTitle => 'Sprache und Aussehen';

  @override
  String get onboardingPrefsBody => 'Beides kannst du später im Menü ändern.';

  @override
  String get onboardingAboutTitle => 'Über dich';

  @override
  String get onboardingAboutBody =>
      'Mit diesen Angaben schätzt die App deinen täglichen Energiebedarf. Die Angaben bleiben auf diesem Gerät und du kannst sie jederzeit ändern.';

  @override
  String get onboardingAge => 'Alter (Jahre)';

  @override
  String get onboardingSex => 'Geschlecht für die Energieformel';

  @override
  String get onboardingSexHelp =>
      'Die Formel nutzt unterschiedliche Werte. „Keine Angabe“ nimmt den Mittelwert.';

  @override
  String get onboardingSexFemale => 'Weiblich';

  @override
  String get onboardingSexMale => 'Männlich';

  @override
  String get onboardingSexUnspecified => 'Keine Angabe';

  @override
  String get onboardingActivity => 'Wie aktiv ist eine normale Woche?';

  @override
  String get onboardingActivitySedentary => 'Meistens sitzend';

  @override
  String get onboardingActivitySedentaryHint => 'Wenig oder kein Sport';

  @override
  String get onboardingActivityLight => 'Leicht aktiv';

  @override
  String get onboardingActivityLightHint => 'Sport an 1–3 Tagen pro Woche';

  @override
  String get onboardingActivityModerate => 'Mäßig aktiv';

  @override
  String get onboardingActivityModerateHint => 'Sport an 3–5 Tagen pro Woche';

  @override
  String get onboardingActivityVery => 'Sehr aktiv';

  @override
  String get onboardingActivityVeryHint => 'Sport an 6–7 Tagen pro Woche';

  @override
  String get onboardingActivityExtra => 'Besonders aktiv';

  @override
  String get onboardingActivityExtraHint =>
      'Körperliche Arbeit oder zweimal täglich Training';

  @override
  String get onboardingGoal => 'Was ist dein Ziel?';

  @override
  String get onboardingGoalLose => 'Weniger Körpergewicht';

  @override
  String get onboardingGoalLoseHint =>
      'Ziel etwa 500 kcal unter deinem geschätzten Bedarf';

  @override
  String get onboardingGoalMaintain => 'Gewicht halten';

  @override
  String get onboardingGoalMaintainHint =>
      'Ziel entspricht deinem geschätzten Bedarf';

  @override
  String get onboardingGoalGain => 'Mehr Körpergewicht';

  @override
  String get onboardingGoalGainHint =>
      'Ziel etwa 300 kcal über deinem geschätzten Bedarf';

  @override
  String get onboardingGoalMuscle => 'Muskeln aufbauen';

  @override
  String get onboardingGoalMuscleHint =>
      'Ziel etwa 200 kcal über deinem geschätzten Bedarf';

  @override
  String get onboardingBodyTitle => 'Größe und Gewicht';

  @override
  String get onboardingBodyBody =>
      'Wird nur für die Energieschätzung genutzt und auf diesem Gerät gespeichert.';

  @override
  String get onboardingUnitsMetric => 'Metrisch (cm, kg)';

  @override
  String get onboardingUnitsImperial => 'Imperial (in, lb)';

  @override
  String get onboardingHeightCm => 'Größe (cm)';

  @override
  String get onboardingHeightIn => 'Größe (in)';

  @override
  String get onboardingWeightKg => 'Gewicht (kg)';

  @override
  String get onboardingWeightLb => 'Gewicht (lb)';

  @override
  String onboardingHealthTitle(String service) {
    return '$service (optional)';
  }

  @override
  String onboardingHealthBody(String service) {
    return 'Wenn du $service verbindest, macht PlatePal Tracker Folgendes:';
  }

  @override
  String get onboardingHealthReads =>
      'liest die verbrauchte Energie (Gesamt- und Aktivkalorien), um sie neben deinen Mahlzeiten zu zeigen';

  @override
  String get onboardingHealthWrites =>
      'schreibt die Nährwerte deiner eingetragenen Mahlzeiten (Energie und Nährstoffe)';

  @override
  String get onboardingHealthNothingElse =>
      'Sonst wird nichts gelesen. Du kannst die Verbindung jederzeit im Menü unter Gesundheit & Fitness trennen.';

  @override
  String onboardingHealthConnect(String service) {
    return '$service verbinden';
  }

  @override
  String onboardingHealthConnected(String service) {
    return '$service ist verbunden.';
  }

  @override
  String get onboardingHealthFailed =>
      'Nicht verbunden. Du kannst es später im Menü noch einmal versuchen.';

  @override
  String get onboardingAiTitle => 'KI-Hilfe, wenn du magst';

  @override
  String get onboardingAiBody =>
      'Das Tagebuch funktioniert ohne KI. Für Hilfe, etwa eine Mahlzeit per Foto schätzen oder eine Woche planen, gibt es zwei Wege:';

  @override
  String get onboardingAiOwnKey => 'Dein eigener API-Schlüssel';

  @override
  String get onboardingAiOwnKeyHint =>
      'Anfragen gehen von diesem Gerät direkt an den Anbieter, den du wählst.';

  @override
  String get onboardingAiAccount => 'Optionales kostenloses PlatePal-Konto';

  @override
  String get onboardingAiAccountHint =>
      'Melde dich an und nutze die KI mit einem monatlichen Inklusiv-Kontingent, ohne API-Schlüssel.';

  @override
  String get onboardingAiConsent =>
      'Es wird nichts gesendet, bis du eine KI-Funktion antippst. Beim ersten Mal fragt die App nach deiner Einwilligung.';

  @override
  String get onboardingAiLater =>
      'Einrichten kannst du das jederzeit im Menü unter KI & Funktionen.';

  @override
  String get onboardingPlatePalTitle => 'Kochst du mit anderen?';

  @override
  String get onboardingPlatePalBody =>
      'PlatePal ist unsere App, um Mahlzeiten mit anderen zu teilen. Du kannst Gerichte aus PlatePal übernehmen und beide Apps später im Menü verbinden. Das ist optional.';

  @override
  String get onboardingFinishTitle => 'Deine Ziele stehen.';

  @override
  String get onboardingFinishBody =>
      'Geschätzt aus deinen Angaben. Du kannst sie jederzeit ändern.';

  @override
  String get onboardingFinishSkippedTitle => 'Alles bereit.';

  @override
  String get onboardingFinishSkippedBody =>
      'Ohne Profilangaben nutzt die App Standardziele. Deine Angaben kannst du jederzeit im Menü unter Profil ergänzen.';

  @override
  String get onboardingFinishPerDay => 'Pro Tag';

  @override
  String onboardingFinishKcal(String value) {
    return '$value kcal';
  }

  @override
  String onboardingFinishGrams(String value) {
    return '$value g';
  }

  @override
  String get onboardingFinishLogFirst => 'Erste Mahlzeit eintragen';

  @override
  String get onboardingFinishGoToApp => 'Zur App';

  @override
  String get onboardingFinishDone => 'Fertig';

  @override
  String get onboardingSaveFailed =>
      'Das hat nicht geklappt. Versuch\'s bitte nochmal.';

  @override
  String get screensMenuReplayOnboarding => 'Einführung noch einmal zeigen';

  @override
  String get screensMenuReplayOnboardingSubtitle =>
      'Sprache, Profilangaben und was die App kann';

  @override
  String get screensMealPlanTitle => 'Essensplan';

  @override
  String get screensMealPlanOpen => 'Wochenplan';

  @override
  String screensMealPlanWeekRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get screensMealPlanPreviousWeek => 'Vorherige Woche';

  @override
  String get screensMealPlanNextWeek => 'Nächste Woche';

  @override
  String get screensMealPlanThisWeek => 'Diese Woche';

  @override
  String get screensMealPlanCopyLastWeek => 'Letzte Woche übernehmen';

  @override
  String screensMealPlanCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge aus der letzten Woche übernommen.',
      one: '1 Eintrag aus der letzten Woche übernommen.',
      zero: 'Letzte Woche ist nichts geplant.',
    );
    return '$_temp0';
  }

  @override
  String get screensMealPlanClearWeek => 'Woche leeren';

  @override
  String get screensMealPlanClearWeekTitle => 'Diese Woche leeren?';

  @override
  String screensMealPlanClearWeekBody(String range) {
    return 'Damit wird alles entfernt, was für $range geplant ist. Deine Tagebucheinträge bleiben, wie sie sind.';
  }

  @override
  String get screensMealPlanClearWeekConfirm => 'Leeren';

  @override
  String get screensMealPlanCancel => 'Abbrechen';

  @override
  String get screensMealPlanEmptyTitle => 'Noch nichts geplant.';

  @override
  String get screensMealPlanEmptyBody =>
      'Füg einem Tag Gerichte oder Notizen hinzu oder lass dir im Chat einen Wochenplan vorschlagen.';

  @override
  String get screensMealPlanAskChat => 'Im Chat fragen';

  @override
  String screensMealPlanAddTo(String day) {
    return 'Zu $day hinzufügen';
  }

  @override
  String get screensMealPlanNothingThisDay => 'Nichts geplant.';

  @override
  String screensMealPlanPlanned(
    String kcal,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Geplant: $kcal kcal · E $protein g · K $carbs g · F $fat g';
  }

  @override
  String screensMealPlanPlannedSemantics(
    String kcal,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Geplant $kcal Kilokalorien, $protein Gramm Eiweiß, $carbs Gramm Kohlenhydrate, $fat Gramm Fett';
  }

  @override
  String screensMealPlanUnderTarget(String kcal, String target) {
    return '$kcal kcal unter deinem Ziel von $target kcal';
  }

  @override
  String screensMealPlanOverTarget(String kcal, String target) {
    return '$kcal kcal über deinem Ziel von $target kcal';
  }

  @override
  String screensMealPlanOnTarget(String target) {
    return 'Entspricht deinem Ziel von $target kcal';
  }

  @override
  String screensMealPlanWithoutValues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge haben keine Nährwerte.',
      one: '1 Eintrag hat keine Nährwerte.',
    );
    return '$_temp0';
  }

  @override
  String screensMealPlanServings(String servings) {
    return '$servings Portionen';
  }

  @override
  String screensMealPlanItemKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String get screensMealPlanNoValues => 'Keine Werte';

  @override
  String get screensMealPlanDishDeleted =>
      'Gericht gelöscht, gespeicherte Werte werden genutzt';

  @override
  String get screensMealPlanAiBadge => 'KI-Vorschlag';

  @override
  String get screensMealPlanLoggedBadge => 'Eingetragen';

  @override
  String screensMealPlanItemActions(String name) {
    return 'Optionen für $name';
  }

  @override
  String get screensMealPlanLogThis => 'Eintragen';

  @override
  String get screensMealPlanLogAgain => 'Nochmal eintragen';

  @override
  String screensMealPlanLoggedFor(String day) {
    return 'Für $day eingetragen.';
  }

  @override
  String get screensMealPlanMove => 'Verschieben';

  @override
  String get screensMealPlanChangeServings => 'Portionen ändern';

  @override
  String get screensMealPlanRemove => 'Entfernen';

  @override
  String get screensMealPlanSave => 'Speichern';

  @override
  String get screensMealPlanAddTitle => 'Zum Plan hinzufügen';

  @override
  String get screensMealPlanMoveTitle => 'Verschieben nach';

  @override
  String get screensMealPlanDay => 'Tag';

  @override
  String get screensMealPlanMeal => 'Mahlzeit';

  @override
  String get screensMealPlanFromDishes => 'Meine Gerichte';

  @override
  String get screensMealPlanFreeText => 'Freitext';

  @override
  String get screensMealPlanSearchDishes => 'Deine Gerichte durchsuchen';

  @override
  String get screensMealPlanNoDishes =>
      'Keine Gerichte gefunden. Leg stattdessen einen Freitext-Eintrag an.';

  @override
  String get screensMealPlanFreeTextName => 'Was möchtest du essen?';

  @override
  String get screensMealPlanPerServingOptional => 'Pro Portion (optional)';

  @override
  String get screensMealPlanKcalField => 'Energie (kcal)';

  @override
  String get screensMealPlanProteinField => 'Eiweiß (g)';

  @override
  String get screensMealPlanCarbsField => 'Kohlenhydrate (g)';

  @override
  String get screensMealPlanFatField => 'Fett (g)';

  @override
  String get screensMealPlanServingsField => 'Portionen';

  @override
  String get screensMealPlanAdd => 'Hinzufügen';

  @override
  String get screensMealPlanNameRequired => 'Gib einen Namen ein.';

  @override
  String screensMealPlanNumberRange(String min, String max) {
    return 'Gib eine Zahl von $min bis $max ein.';
  }

  @override
  String get screensMealPlanNeedsValuesTitle => 'Werte zum Eintragen ergänzen';

  @override
  String screensMealPlanNeedsValuesBody(String name) {
    return '$name hat noch keine Nährwerte. Gib sie pro Portion ein.';
  }

  @override
  String get screensMealPlanError =>
      'Das hat nicht geklappt. Versuch\'s bitte nochmal.';

  @override
  String screensMealPlanSlotFull(int max) {
    return 'Diese Mahlzeit hat schon $max Einträge.';
  }

  @override
  String get screensMealPlanLocalNote =>
      'Dein Plan wird nur auf diesem Gerät gespeichert.';

  @override
  String get screensMealPlanExportTitle => 'Essenspläne';

  @override
  String get screensMealPlanExportDescription => 'Deine Wochenpläne';

  @override
  String get componentsChatMealPlanProposalTitle =>
      'Vorschlag für einen Wochenplan';

  @override
  String get componentsChatMealPlanProposalAiNote =>
      'Von einer KI erstellt. Nährwerte sind Schätzungen und können falsch sein. Gespeichert wird erst, wenn du es hinzufügst.';

  @override
  String get componentsChatMealPlanProposalWeek => 'Hinzufügen zu';

  @override
  String componentsChatMealPlanProposalSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge zum Plan hinzufügen',
      one: '1 Eintrag zum Plan hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String get componentsChatMealPlanProposalDismiss => 'Verwerfen';

  @override
  String get componentsChatMealPlanProposalSaved =>
      'Zu deinem Essensplan hinzugefügt';

  @override
  String get componentsChatMealPlanProposalDismissed => 'Verworfen';

  @override
  String get componentsChatMealPlanProposalOpenPlan => 'Plan öffnen';

  @override
  String componentsChatMealPlanProposalRemove(String name) {
    return '$name entfernen';
  }

  @override
  String get componentsChatMealPlanProposalInvalid =>
      'Dieser Planvorschlag konnte nicht gelesen werden.';

  @override
  String componentsChatMealPlanProposalDayTotal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String get dishFormScaleAmounts => 'Mengen mit den Portionen skalieren';

  @override
  String get dishFormSomeValuesMissing =>
      'Bei einigen Zutaten fehlen Werte. Die Summe kann zu niedrig sein.';

  @override
  String get dishFormValuesNotChecked =>
      'Diese Werte stammen so vom Autor und wurden nicht geprüft.';

  @override
  String get dishFormValuesScaledNotChecked =>
      'Aus den Werten des Autors hochgerechnet und nicht geprüft.';

  @override
  String get communityMenuTitle => 'Community';

  @override
  String get communityMenuSubtitle =>
      'Stöbere in Gerichten, die andere geteilt haben';

  @override
  String get communityTabLabel => 'Community';

  @override
  String get communityTitle => 'Community';

  @override
  String get communityIntroLine1 =>
      'Stöbere ohne Konto in geteilten Gerichten.';

  @override
  String get communityIntroLine2 =>
      'Mach später mit, um Freunde hinzuzufügen und eigene Gerichte zu teilen.';

  @override
  String get communityIntroLine3 => 'Alles hier ist freiwillig.';

  @override
  String get communityIntroBrowse => 'Stöbern';

  @override
  String get communityIntroNotNow => 'Nicht jetzt';

  @override
  String get communityIntroRules => 'Community-Regeln';

  @override
  String get communityIntroPrivacy => 'Datenschutz';

  @override
  String get communityDiscover => 'Entdecken';

  @override
  String get communityEmptyTitle => 'Hier ist noch nichts';

  @override
  String get communityEmptyText =>
      'Noch hat niemand ein Gericht geteilt. Schau bald wieder vorbei.';

  @override
  String get communityOfflineBanner =>
      'Du bist offline. Die zuletzt gespeicherten Beiträge werden angezeigt.';

  @override
  String get communityLoadFailed => 'Beiträge konnten nicht geladen werden.';

  @override
  String get communityRetry => 'Erneut versuchen';

  @override
  String get communityLoadMore => 'Mehr laden';

  @override
  String get communityFromTracker => 'aus Tracker';

  @override
  String get communityFromPlatePal => 'aus PlatePal';

  @override
  String get communityNoAmounts => 'Noch keine Mengenangaben';

  @override
  String communityCardNutrition(
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return '$calories kcal · E $protein · K $carbs · F $fat pro Portion';
  }

  @override
  String get communityAddToDishes => 'Zu meinen Gerichten';

  @override
  String get communityPostMenuTooltip => 'Mehr';

  @override
  String get communityMenuEatTogether => 'Zusammen essen in PlatePal';

  @override
  String get communityMenuShareLink => 'Link teilen';

  @override
  String get communityMenuReport => 'Melden';

  @override
  String communityMenuBlock(String name) {
    return '@$name blockieren';
  }

  @override
  String communityBlocked(String name) {
    return '@$name blockiert. Die Beiträge sind ausgeblendet.';
  }

  @override
  String get communityUnblock => 'Rückgängig';

  @override
  String get communityAgoNow => 'gerade eben';

  @override
  String communityAgoMinutes(int count) {
    return 'vor $count Min.';
  }

  @override
  String communityAgoHours(int count) {
    return 'vor $count Std.';
  }

  @override
  String communityAgoDays(int count) {
    return 'vor $count T.';
  }

  @override
  String get communityTesterTitle => 'Hilf uns beim Start: werde Tester';

  @override
  String get communityTesterText =>
      'PlatePal ist noch nicht öffentlich bei Google Play. Es braucht 12 Tester für 14 Tage. Es ist kostenlos und auf Android in wenigen kurzen Schritten erledigt.';

  @override
  String get communityTesterTestPlatePal => 'PlatePal testen';

  @override
  String get communityTesterInvite =>
      'Jemanden zum Testen des Trackers einladen';

  @override
  String communityTesterInviteText(String url) {
    return 'Hilf PlatePal Tracker beim Start: werde Tester. $url';
  }

  @override
  String get communityTesterDismiss => 'Schließen';

  @override
  String get communityPostGone => 'Dieser Beitrag ist nicht mehr öffentlich.';

  @override
  String get communityPostNotFound => 'Dieser Beitrag wurde nicht gefunden.';

  @override
  String get communityIngredients => 'Zutaten';

  @override
  String communityPerServing(
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Pro Portion: $calories kcal · P $protein g · K $carbs g · F $fat g';
  }

  @override
  String communityWholeRecipe(
    String servings,
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Ganzes Rezept ($servings Portionen): $calories kcal · P $protein g · K $carbs g · F $fat g';
  }

  @override
  String get communityNoNutritionShared =>
      'Die Autorin oder der Autor hat keine Nährwerte geteilt';

  @override
  String get communityValuesNotChecked =>
      'Die Werte stammen von der Autorin oder dem Autor und werden nicht geprüft.';

  @override
  String get communityLogNow => 'Jetzt eintragen';

  @override
  String communityImportAttribution(String name) {
    return 'Von @$name auf plate-pal.de/recipes';
  }

  @override
  String get communityImportAgainTitle => 'Das hast du schon hinzugefügt';

  @override
  String get communityImportAgainText =>
      'Möchtest du deine Kopie aktualisieren oder als neues Gericht hinzufügen?';

  @override
  String get communityImportUpdateCopy => 'Meine Kopie aktualisieren';

  @override
  String get communityImportAddAsNew => 'Als neu hinzufügen';

  @override
  String get communityEatTogetherFailed =>
      'PlatePal konnte nicht geöffnet werden.';

  @override
  String get communityLinkPromptTitle => 'Diesen Beitrag laden?';

  @override
  String get communityLinkPromptText =>
      'Du hast einen Link zu einem Beitrag geöffnet. Beim Laden wird der PlatePal-Server kontaktiert. Die Community bleibt aus.';

  @override
  String get communityLinkLoad => 'Laden';

  @override
  String get communityLinkCancel => 'Abbrechen';

  @override
  String get communityReportTitle => 'Melden';

  @override
  String get communityReportReasonLabel => 'Warum meldest du das?';

  @override
  String get communityReportExplanation => 'Erklärung (optional)';

  @override
  String get communityReportLegalReason =>
      'Welches Gesetz verletzt es? (optional)';

  @override
  String get communityReportGoodFaith =>
      'Ich bestätige, dass meine Meldung korrekt ist und in gutem Glauben erfolgt.';

  @override
  String get communityReportName => 'Dein Name';

  @override
  String get communityReportEmail => 'Deine E-Mail';

  @override
  String get communityReportSubmit => 'Meldung senden';

  @override
  String get communityReportSent => 'Danke. Wir prüfen deine Meldung.';

  @override
  String get communityReportFailed =>
      'Die Meldung konnte nicht gesendet werden.';

  @override
  String get communityReportRateLimit =>
      'Zu viele Meldungen heute. Versuche es morgen wieder.';

  @override
  String get communityReportInvalidEmail =>
      'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get communityReasonPrankOrNonsense => 'Scherz oder Unsinn';

  @override
  String get communityReasonNotFood => 'Kein Essen';

  @override
  String get communityReasonSpamOrAds => 'Spam oder Werbung';

  @override
  String get communityReasonPeopleInPhoto => 'Personen auf dem Foto';

  @override
  String get communityReasonNotOwnPhoto => 'Nicht das eigene Foto';

  @override
  String get communityReasonMisleadingNutrition => 'Irreführende Nährwerte';

  @override
  String get communityReasonDangerousAdvice => 'Gefährlicher Rat';

  @override
  String get communityReasonHateOrHarassment => 'Hass oder Belästigung';

  @override
  String get communityReasonSexualContent => 'Sexuelle Inhalte';

  @override
  String get communityReasonIllegalContent => 'Rechtswidriger Inhalt';

  @override
  String get communityReasonPersonalData => 'Personenbezogene Daten';

  @override
  String get communityReasonDuplicate => 'Duplikat';

  @override
  String get communityReasonOther => 'Etwas anderes';

  @override
  String get communityStatusInReview => 'In Prüfung';

  @override
  String get communityStatusPublished => 'Veröffentlicht';

  @override
  String get communityStatusRejected => 'Nicht veröffentlicht';

  @override
  String get communityStatusRemoved => 'Entfernt';

  @override
  String get shareMenuEntry => 'Im Showcase teilen';

  @override
  String get shareTitle => 'Im Showcase teilen';

  @override
  String get shareAudienceEveryone =>
      'Alle · wird geprüft, bevor es auf plate-pal.de/recipes erscheint';

  @override
  String get shareReviewNote =>
      'Ein Admin prüft jeden Beitrag, bevor er erscheint. Bis dahin steht er in „Meine Beiträge“ als „In Prüfung“ und nur du siehst ihn.';

  @override
  String get shareProfileLine =>
      'Öffentliche Beiträge erscheinen auch auf deiner öffentlichen Profilseite.';

  @override
  String get sharePreview => 'Vorschau';

  @override
  String get sharePreviewUnavailable =>
      'Keine Vorschau: Dieses Gericht kann noch nicht gepostet werden.';

  @override
  String get shareAddPhoto => 'Foto hinzufügen';

  @override
  String get shareChangePhoto => 'Foto ändern';

  @override
  String get sharePhotoCamera => 'Kamera';

  @override
  String get sharePhotoGallery => 'Galerie';

  @override
  String get sharePhotoRequired => 'Ein Foto von deinem Essen ist nötig.';

  @override
  String get sharePhotoUnreadable =>
      'Dieses Foto konnte nicht gelesen werden. Wähle ein anderes.';

  @override
  String get shareCaptionLabel => 'Beschreibung (optional)';

  @override
  String get shareIncludeNutrition => 'Nährwerte mitteilen';

  @override
  String get shareIncludeNutritionHint =>
      'Kalorien und Makros stehen am Beitrag. Schalte aus, um sie auszublenden.';

  @override
  String get shareRights =>
      'Das ist mein eigenes Foto. Niemand ist darauf erkennbar, oder die Personen haben der öffentlichen Anzeige zugestimmt.';

  @override
  String get shareSubmit => 'Teilen';

  @override
  String get shareSending => 'Wird gesendet …';

  @override
  String get shareSentTitle => 'Zur Prüfung gesendet';

  @override
  String get shareSentText =>
      'Ein Admin prüft jeden Beitrag, bevor er auf plate-pal.de/recipes erscheint. Noch ist nichts öffentlich. Den Status siehst du unter „Meine Beiträge“.';

  @override
  String get shareOpenMyPosts => 'Meine Beiträge öffnen';

  @override
  String get shareDone => 'Fertig';

  @override
  String get shareMobileData =>
      'Du bist im mobilen Netz. Foto und Rezept werden nur hochgeladen, wenn du es erlaubst.';

  @override
  String get shareUseMobileOnce => 'Einmal mobile Daten nutzen';

  @override
  String get shareOffline =>
      'Keine Verbindung. Versuche es noch einmal, wenn du online bist.';

  @override
  String get sharePausedTitle => 'Teilen ist pausiert';

  @override
  String get sharePausedText =>
      'Das Teilen im Showcase ist für dein Konto gerade nicht geöffnet.';

  @override
  String get shareClose => 'Schließen';

  @override
  String get payloadErrEmptyTitle => 'Gib dem Gericht zuerst einen Namen.';

  @override
  String get payloadErrTitleTooLong =>
      'Der Name des Gerichts ist zu lang (höchstens 80 Zeichen).';

  @override
  String get payloadErrCaptionTooLong =>
      'Die Beschreibung ist zu lang (höchstens 600 Zeichen).';

  @override
  String get payloadErrNoIngredients =>
      'Füge dem Gericht zuerst mindestens eine Zutat hinzu.';

  @override
  String get payloadErrTooManyIngredients =>
      'Das Gericht hat zu viele Zutaten (höchstens 50).';

  @override
  String get payloadErrContainsLink =>
      'Namen und Beschreibungen dürfen keinen Link, keine E-Mail-Adresse und keine Telefonnummer enthalten.';

  @override
  String get payloadErrTooLarge => 'Dieses Gericht ist zu groß zum Teilen.';

  @override
  String get payloadErrInvalidText =>
      'Name oder Beschreibung enthalten Zeichen, die nicht angezeigt werden können. Entferne sie und versuche es noch einmal.';

  @override
  String get payloadErrInvalidIngredient =>
      'Eine Zutat hat einen leeren oder zu langen Namen oder eine ungültige Einheit, oder Zeichen, die nicht angezeigt werden können.';

  @override
  String get payloadErrValueTooLarge =>
      'Eine Menge oder ein Nährwert ist zu groß zum Teilen. Prüfe die Zahlen des Gerichts.';

  @override
  String get showcaseErrGeneric =>
      'Das Teilen hat nicht geklappt. Versuche es später noch einmal.';

  @override
  String get showcaseErrNetwork =>
      'Der Server ist nicht erreichbar. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get showcaseErrImageTooLarge =>
      'Das Foto ist zu groß. Wähle ein kleineres.';

  @override
  String get showcaseErrBadImage =>
      'Dieses Foto kann nicht verwendet werden. Wähle ein JPEG- oder PNG-Foto von deinem Essen.';

  @override
  String get showcaseErrRateLimit =>
      'Zu viele Anfragen. Versuche es in einer Weile noch einmal.';

  @override
  String get showcaseErrPostLimit =>
      'Du hast das Limit an Beiträgen vorerst erreicht. Versuche es später noch einmal.';

  @override
  String get showcaseErrPaused =>
      'Das Teilen im Showcase ist für dein Konto gerade nicht geöffnet.';

  @override
  String get showcaseErrProfileRequired =>
      'Lege zuerst dein Community-Profil an.';

  @override
  String get showcaseErrPostExists =>
      'Dieses Gericht wartet schon auf Prüfung oder ist öffentlich. Ziehe den Beitrag zuerst unter „Meine Beiträge“ zurück.';

  @override
  String get showcaseErrHandleTaken =>
      'Dieser Handle ist schon vergeben. Wähle einen anderen.';

  @override
  String get showcaseErrBadProfile =>
      'Deine Profilangaben wurden nicht akzeptiert. Prüfe Handle und Namen.';

  @override
  String get showcaseErrRulesRequired =>
      'Die Regeln konnten nicht angenommen werden. Aktualisiere die App und versuche es noch einmal.';

  @override
  String get showcaseErrEmailUnverified =>
      'Bestätige zuerst die E-Mail-Adresse in deinem PlatePal-Konto.';

  @override
  String get showcaseErrLoginRequired =>
      'Melde dich zuerst in deinem PlatePal-Konto an.';

  @override
  String get showcaseErrQueueFull =>
      'Die Prüfwarteschlange ist gerade voll. Versuche es später noch einmal.';

  @override
  String get showcaseErrBadPost =>
      'Dieser Beitrag wurde nicht akzeptiert. Prüfe Namen, Beschreibung und Zutaten auf Links, Kontaktdaten oder seltsame Zeichen.';

  @override
  String get showcaseErrOff => 'Der Showcase ist im Moment abgeschaltet.';

  @override
  String get joinTitle => 'Der Community beitreten';

  @override
  String get joinIntro =>
      'Wähle den Namen, der bei deinen Beiträgen steht. Nichts ist öffentlich, bis ein Admin einen Beitrag freigibt.';

  @override
  String get joinHandle => 'Handle';

  @override
  String get joinHandleHelp =>
      '3 bis 20 Zeichen: a bis z, 0 bis 9 und _, beginnend mit einem Buchstaben';

  @override
  String get joinHandleInvalid =>
      'Nimm 3 bis 20 Zeichen: a bis z, 0 bis 9 und _, beginnend mit einem Buchstaben.';

  @override
  String get joinDisplayName => 'Anzeigename';

  @override
  String get joinDisplayNameInvalid => 'Nimm 1 bis 30 sichtbare Zeichen.';

  @override
  String get joinAvatar => 'Avatar';

  @override
  String get joinRules =>
      'Ich akzeptiere die Community-Regeln und habe die Datenschutzerklärung gelesen.';

  @override
  String get joinNoPeople =>
      'Poste nur Fotos deiner eigenen Gerichte. Zeige keine Personen ohne ihre Zustimmung.';

  @override
  String get joinAgeTitle => 'Bist du 16 oder älter?';

  @override
  String get joinAgeYes => 'Ja, ich bin 16 oder älter';

  @override
  String get joinAgeNo => 'Nein, ich bin jünger';

  @override
  String get joinUnderAge =>
      'Du musst 16 oder älter sein, um zu posten. Stöbern kannst du trotzdem.';

  @override
  String get joinSubmit => 'Beitreten und weiter';

  @override
  String get joinRulesLink => 'Regeln lesen';

  @override
  String get joinPrivacyLink => 'Datenschutzerklärung';

  @override
  String get myPostsTitle => 'Meine Beiträge';

  @override
  String get myPostsOpen => 'Meine Beiträge';

  @override
  String get myPostsEmpty => 'Du hast noch kein Gericht geteilt.';

  @override
  String get myPostsLoadFailed =>
      'Deine Beiträge konnten nicht geladen werden.';

  @override
  String get myPostsStatusPublic => 'Öffentlich';

  @override
  String get myPostsInReviewHint => 'Wartet auf einen Admin. Nur du siehst es.';

  @override
  String get myPostsDelete => 'Löschen';

  @override
  String get myPostsDeleteTitle => 'Diesen Beitrag löschen?';

  @override
  String get myPostsDeleteText =>
      'Der Beitrag und sein Foto werden aus dem Showcase entfernt. Dein Gericht bleibt in der App.';

  @override
  String get myPostsDeleteConfirm => 'Löschen';

  @override
  String get myPostsDeleteFailed => 'Der Beitrag konnte nicht gelöscht werden.';

  @override
  String get myPostsReasonsTitle => 'Warum dieser Beitrag nicht öffentlich ist';

  @override
  String myPostsRestriction(String value) {
    return 'Was passiert ist: $value';
  }

  @override
  String get myPostsGround => 'Grund';

  @override
  String get myPostsClause => 'Regel';

  @override
  String get myPostsFacts => 'Sachverhalt';

  @override
  String myPostsRedress(String date) {
    return 'Du kannst bis $date widersprechen.';
  }

  @override
  String get myPostsRestrictionNotPublished => 'Nicht veröffentlicht';

  @override
  String get myPostsRestrictionRemoved => 'Entfernt';

  @override
  String get myPostsRestrictionRemovedEverywhere => 'Überall entfernt';

  @override
  String get myPostsMenu => 'Mehr';

  @override
  String get myPostsTurnOff => 'Community ausschalten';

  @override
  String get myPostsTurnOffTitle => 'Die Community ausschalten?';

  @override
  String get myPostsTurnOffText =>
      'Das blendet die Community nur auf diesem Handy aus und beendet jeden Kontakt. Dein Profil und deine Beiträge bleiben auf dem Server, öffentliche Beiträge bleiben öffentlich. Zum Entfernen nimm stattdessen „Community verlassen“.';

  @override
  String get myPostsTurnOffConfirm => 'Ausschalten';

  @override
  String get myPostsCancel => 'Abbrechen';

  @override
  String get myPostsRetry => 'Noch einmal versuchen';

  @override
  String get myPostsLeave => 'Community verlassen und meine Beiträge löschen';

  @override
  String get myPostsLeaveTitle => 'Die Community verlassen?';

  @override
  String get myPostsLeaveText =>
      'Dein Community-Profil und alle deine Beiträge und Fotos werden vom Server gelöscht. Dein PlatePal-Konto und deine eigenen Gerichte in der App bleiben erhalten. Das kann nicht rückgängig gemacht werden.';

  @override
  String get myPostsLeaveConfirm => 'Löschen und verlassen';

  @override
  String get myPostsLeaveFailed =>
      'Das Verlassen hat nicht geklappt. Es wurde nichts geändert. Versuche es später noch einmal.';

  @override
  String get myPostsAutomatedYes => 'Automatische Erkennung: ja';

  @override
  String get myPostsAutomatedNo => 'Automatische Erkennung: nein';

  @override
  String get myPostsDecidedByPerson => 'Von einer Person entschieden';

  @override
  String get myPostsDecidedAutomatically => 'Automatisch entschieden';

  @override
  String get myPostsRedressTitle => 'So kannst du widersprechen';

  @override
  String get myPostsRedressComplaint =>
      '1. Beschwerde bei uns, innerhalb von 6 Monaten: Schreibe an info@plate-pal.de und nenne den Beitrag. Eine Person entscheidet darüber.';

  @override
  String get myPostsRedressOutOfCourt =>
      '2. Außergerichtliche Streitbeilegung: Du kannst dich an eine zertifizierte Stelle deiner Wahl wenden (Art. 21 DSA).';

  @override
  String get myPostsRedressCourt =>
      '3. Gericht: Du kannst jederzeit den Rechtsweg beschreiten.';

  @override
  String get screensAppIconTitle => 'App-Icon';

  @override
  String get screensAppIconSubtitle =>
      'Wähle das Icon auf deinem Startbildschirm';

  @override
  String get screensAppIconHint =>
      'Dein neues Icon erscheint, sobald du die App verlässt. Auf manchen Handys musst du es danach neu auf den Startbildschirm legen.';

  @override
  String get screensAppIconChangeFailed =>
      'Das Icon konnte nicht geändert werden. Versuch es bitte noch einmal.';

  @override
  String get screensAppIconClassic => 'Klassisch';

  @override
  String get screensAppIconNeon => 'Neon';

  @override
  String get screensAppIconBeast => 'Beast-Modus';

  @override
  String get screensAppIconNinja => 'Ninja';

  @override
  String get screensAppIconLift => 'Schwergewicht';

  @override
  String get screensAppIconPixel => '8-Bit';

  @override
  String get communitySoonTitle => 'Die Community öffnet bald';

  @override
  String get communitySoonText =>
      'Der Community-Feed ist noch nicht offen. Wir machen ihn gerade fertig, schau in ein paar Tagen wieder vorbei.';

  @override
  String get screensSettingsChatAgentSettingsFoodPhotoTitle =>
      'Neue Essensfoto-Analyse (Test)';

  @override
  String get screensSettingsChatAgentSettingsFoodPhotoSubtitle =>
      'Ein spezielles Modell schätzt Zutaten und Gewicht aus deinen Essensfotos. Schalte es aus, um zur bisherigen Analyse zurückzukehren und beide zu vergleichen.';

  @override
  String get componentsChatDishSuggestionCardFoodPhotoSource =>
      'Essensfoto-Modell (Test)';

  @override
  String get servicesChatAgentFoodPhotoNeutralReply =>
      'Ich habe dein Foto analysiert. Zutaten, Gewicht und Kalorien siehst du auf der Gerichtskarte unten. Prüfe dort das Gewicht, falls es nicht passt.';
}
