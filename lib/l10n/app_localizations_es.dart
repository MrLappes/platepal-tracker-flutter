// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get screensCalendarHasMealsLogged => 'tiene registros';

  @override
  String get screensCalendarFailedToLoadDates =>
      'No se pudieron cargar las fechas del calendario';

  @override
  String get screensCalendarFailedToLoadSummary =>
      'No se pudo cargar el resumen nutricional';

  @override
  String get screensCalendarProfileNudge =>
      'Configura tu perfil para obtener objetivos diarios';

  @override
  String get screensCalendarSetUpProfile => 'Configurar perfil';

  @override
  String get screensCalendarLogMeal => 'Registrar comida';

  @override
  String get screensCalendarEmptyToday =>
      'Hoy aún no hay nada registrado. ¿Qué has comido?';

  @override
  String get screensCalendarEmptyPast =>
      'Este día no hay nada registrado. No pasa nada.';

  @override
  String get screensCalendarEmptyFuture => 'Este día está libre.';

  @override
  String screensCalendarCaloriesPerServing(int calories) {
    return '$calories kcal por ración';
  }

  @override
  String get componentsCalendarCalendarDayDetailErrorLoadingMeals =>
      'No se pudieron cargar las comidas de este día';

  @override
  String get componentsCalendarCalendarDayDetailNoMealsLoggedForDay =>
      'No hay comidas registradas para este día';

  @override
  String get componentsCalendarCalendarDayDetailUnknownDish =>
      'Plato Desconocido';

  @override
  String get componentsCalendarMacroSummaryCalories => 'Calorías';

  @override
  String get componentsCalendarMacroSummaryCarbs => 'Carbohidratos';

  @override
  String get componentsCalendarMacroSummaryEstimatedCalories =>
      'Calorías Estimadas';

  @override
  String get componentsCalendarMacroSummaryEstimatedCaloriesMessage =>
      'Estos datos están estimados basándose en la configuración de tu perfil y nivel de actividad ya que los datos de salud no estaban disponibles para esta fecha.';

  @override
  String get componentsCalendarMacroSummaryEstimatedCaloriesToday =>
      'Calorías Estimadas (Hoy)';

  @override
  String get componentsCalendarMacroSummaryEstimatedCaloriesTodayMessage =>
      'Este es tu gasto calórico estimado para hoy basado en tu nivel de actividad. Como el día aún no está completo, esto representa tu tasa metabólica basal más actividad estimada. Tus calorías realmente quemadas pueden ser mayores si realizas más actividades hoy.';

  @override
  String get componentsCalendarMacroSummaryFat => 'Grasa';

  @override
  String get componentsCalendarMacroSummaryFiber => 'Fibra';

  @override
  String get componentsCalendarMacroSummaryGetAiTip => 'Obtener Consejo IA';

  @override
  String componentsCalendarMacroSummaryPercentOfGoal(int percent) {
    return '$percent % del objetivo';
  }

  @override
  String componentsCalendarMacroSummaryOverBy(String amount, String unit) {
    return 'Por encima del objetivo en $amount $unit';
  }

  @override
  String get componentsCalendarMacroSummaryHealthDataMessage =>
      'Estos datos fueron recopilados de los datos de salud en tu teléfono, proporcionando información precisa sobre las calorías quemadas de tus actividades de fitness para este día completo.';

  @override
  String get componentsCalendarMacroSummaryHealthDataTitle => 'Datos de Salud';

  @override
  String get componentsCalendarMacroSummaryHealthDataTodayMessage =>
      'Estos datos fueron recopilados de los datos de salud en tu teléfono. Como el día de hoy aún no está completo, esto representa las calorías quemadas hasta ahora. Tu total puede aumentar mientras continúes con actividades durante el día.';

  @override
  String get componentsCalendarMacroSummaryHealthDataTodayPartial =>
      'Datos de Salud (Hoy - Parcial)';

  @override
  String get componentsCalendarMacroSummaryNutritionSummary =>
      'Resumen Nutricional';

  @override
  String get componentsCalendarMacroSummaryProtein => 'Proteína';

  @override
  String get componentsCalendarMacroSummaryCompactProtein => 'Proteína';

  @override
  String get componentsCalendarMacroSummaryCompactCarbs => 'Carb.';

  @override
  String get componentsCalendarMacroSummaryCompactFat => 'Grasa';

  @override
  String get componentsCommonOk => 'Aceptar';

  @override
  String get componentsChatAgentStepsModalAgentProcessingSteps =>
      'Pasos de procesamiento del agente';

  @override
  String get componentsChatAgentStepsModalCopiedToClipboard =>
      'Copiado al portapapeles';

  @override
  String get componentsChatAgentStepsModalCopyAll => 'Copiar todo';

  @override
  String get componentsChatAgentStepsModalViewFullData => 'Ver datos completos';

  @override
  String get componentsChatAgentStepsModalViewFullPrompt =>
      'Ver prompt completo';

  @override
  String get componentsChatAgentStepsModalThinkingProcessTitle =>
      '🧠 Proceso de Pensamiento';

  @override
  String get componentsChatAgentStepsModalThinkingProcessSubtitle =>
      'Pasos de pensamiento del agente en tiempo real';

  @override
  String get componentsChatAgentStepsModalProcessingStepsTitle =>
      '⚙️ Pasos de Procesamiento';

  @override
  String get componentsChatAgentStepsModalProcessingStepsSubtitle =>
      'Ejecución detallada paso a paso';

  @override
  String get componentsChatAgentStepsModalProcessingSummary =>
      'Resumen de Procesamiento';

  @override
  String get componentsChatAgentStepsModalCopySummaryTooltip =>
      'Copiar datos de resumen';

  @override
  String get componentsChatAgentStepsModalProcessingTime =>
      'Tiempo de Procesamiento';

  @override
  String get componentsChatAgentStepsModalBotType => 'Tipo de Bot';

  @override
  String get componentsChatAgentStepsModalTotalSteps => 'Pasos Totales';

  @override
  String get componentsChatAgentStepsModalSkippedSteps => 'Pasos Omitidos';

  @override
  String get componentsChatAgentStepsModalFailedSteps => 'Pasos Fallidos';

  @override
  String get componentsChatAgentStepsModalErrorRecovery =>
      'Recuperación de Errores';

  @override
  String get componentsChatAgentStepsModalCompletedSteps => 'Pasos Completados';

  @override
  String get componentsChatAgentStepsModalDeepSearch => 'Búsqueda Profunda';

  @override
  String get componentsChatAgentStepsModalEnabled => 'Habilitado';

  @override
  String get componentsChatAgentStepsModalDisabled => 'Deshabilitado';

  @override
  String get componentsChatAgentStepsModalModifications => 'Modificaciones';

  @override
  String get componentsChatAgentStepsModalNoModifications =>
      'Ninguna necesaria ✨';

  @override
  String get componentsChatAgentStepsModalPerfectProcessing =>
      '¡Procesamiento perfecto! No se necesitaron correcciones ni modificaciones.';

  @override
  String get componentsChatAgentStepsModalPipelineModificationsTitle =>
      '✨ Modificaciones del Pipeline';

  @override
  String get componentsChatAgentStepsModalPipelineModificationsSubtitle =>
      'No se necesitaron modificaciones - ¡tu solicitud se procesó sin problemas!';

  @override
  String get componentsChatAgentStepsModalStepModifications =>
      '🔧 Modificaciones de Paso';

  @override
  String get componentsChatAgentStepsModalCopyModifications =>
      'Copiar modificaciones';

  @override
  String componentsChatAgentStepsModalSummaryLabel(String summary) {
    return 'Resumen: $summary';
  }

  @override
  String get componentsChatAgentStepsModalEnhancedSystemPrompt =>
      '🤖 Prompt de Sistema Mejorado';

  @override
  String get componentsChatAgentStepsModalCopyEnhancedPrompt =>
      'Copiar prompt de sistema mejorado';

  @override
  String get componentsChatDishSuggestionCardHighProtein =>
      'Plato alto en proteína';

  @override
  String get componentsChatDishSuggestionCardHighCarb =>
      'Plato alto en carbohidratos';

  @override
  String get componentsChatDishSuggestionCardHighFat => 'Plato alto en grasa';

  @override
  String get componentsChatDishSuggestionCardBalanced => 'Plato equilibrado';

  @override
  String get componentsChatDishSuggestionCardUnbalanced =>
      'Plato desequilibrado';

  @override
  String get componentsChatDishSuggestionCardProtein => 'Proteína';

  @override
  String get componentsChatDishSuggestionCardCarbs => 'Carbohidratos';

  @override
  String get componentsChatDishSuggestionCardFat => 'Grasa';

  @override
  String get componentsChatMessageBubbleYou => 'Tú';

  @override
  String get componentsChatMessageBubbleAssistant => 'Tilli';

  @override
  String get componentsChatMessageBubbleBotTag => 'Bot';

  @override
  String get componentsChatMessageBubbleSending => 'Enviando...';

  @override
  String get componentsChatMessageBubbleSuggestedDishes => 'Platos sugeridos';

  @override
  String get componentsChatMessageBubbleRecommendation => 'Recomendación';

  @override
  String get componentsChatMessageBubbleNoRecommendationsAvailable =>
      'No hay recomendaciones disponibles.';

  @override
  String componentsChatAgentStepsModalLengthLabel(int count) {
    return 'Longitud: $count caracteres';
  }

  @override
  String get componentsChatAgentStepsModalTechnicalDetails =>
      'Detalles Técnicos';

  @override
  String get componentsChatAgentStepsModalDataChanges => 'Cambios de Datos';

  @override
  String get componentsChatAgentStepsModalBefore => 'Antes';

  @override
  String get componentsChatAgentStepsModalAfter => 'Después';

  @override
  String get componentsChatAgentStepsModalStatusSkipped => 'Omitido';

  @override
  String get componentsChatAgentStepsModalStatusErrorRecovered =>
      'Error recuperado';

  @override
  String get componentsChatAgentStepsModalStatusErrorHandlingFailed =>
      'Fallo en manejo de error';

  @override
  String get componentsChatAgentStepsModalStatusCompletedSuccessfully =>
      'Completado con éxito';

  @override
  String get componentsChatAgentStepsModalFailed => 'Fallido';

  @override
  String get componentsChatAgentStepsModalSeverityLow => 'Bajo';

  @override
  String get componentsChatAgentStepsModalSeverityMedium => 'Medio';

  @override
  String get componentsChatAgentStepsModalSeverityHigh => 'Alto';

  @override
  String get componentsChatAgentStepsModalSeverityCritical => 'Crítico';

  @override
  String get componentsChatAgentStepsModalBadgeEmergencyOverrides =>
      'Sobrescrituras de emergencia';

  @override
  String get componentsChatAgentStepsModalBadgeAiValidations =>
      'Validaciones IA';

  @override
  String get componentsChatAgentStepsModalBadgeAutomaticFixes =>
      'Correcciones automáticas';

  @override
  String componentsChatAgentStepsModalTotalModifications(int count) {
    return 'Total de modificaciones: $count';
  }

  @override
  String get componentsChatAgentStepsModalSkipDetails => '⏭️ Omitir Detalles';

  @override
  String get componentsChatAgentStepsModalMetadata => '📊 Metadatos';

  @override
  String get componentsChatAgentStepsModalDataOutput => '📤 Salida de Datos';

  @override
  String get componentsChatAgentStepsModalErrorDetails =>
      '❌ Detalles del Error';

  @override
  String get componentsChatAgentStepsModalRawStepData =>
      '🔍 Datos Brutos del Paso';

  @override
  String componentsChatAgentStepsModalIdLabel(String id) {
    return 'ID: $id';
  }

  @override
  String componentsChatAgentStepsModalTimeLabel(String time) {
    return 'Tiempo: $time';
  }

  @override
  String get componentsChatAgentStepsModalUnknownStep => 'Paso desconocido';

  @override
  String get componentsChatAgentStepsModalNoReasonProvided =>
      'No se indicó ningún motivo';

  @override
  String get componentsChatAgentStepsModalNoSummaryAvailable =>
      'No hay ningún resumen disponible';

  @override
  String componentsChatAgentStepsModalListItems(int count) {
    return 'Lista con $count elementos';
  }

  @override
  String componentsChatAgentStepsModalMapKeys(int count) {
    return 'Mapa con $count claves';
  }

  @override
  String componentsChatAgentStepsModalMoreItems(int count) {
    return '... y $count elementos más';
  }

  @override
  String get componentsCommonCopyToClipboard => 'Copiar al portapapeles';

  @override
  String get componentsChatBotProfileCustomizationDialogAngryGreg =>
      'Greg Enojado';

  @override
  String get componentsChatBotProfileCustomizationDialogBotName =>
      'Nombre del Bot';

  @override
  String get componentsChatBotProfileCustomizationDialogCancel => 'Cancelar';

  @override
  String get componentsChatBotProfileCustomizationDialogCasualGymBro =>
      'Gym Bro Casual';

  @override
  String get componentsChatBotProfileCustomizationDialogChangeAvatar =>
      'Cambiar Avatar';

  @override
  String get componentsChatBotProfileCustomizationDialogChooseFromGallery =>
      'Elegir de Galería';

  @override
  String get componentsChatBotProfileCustomizationDialogEditBotProfile =>
      'Editar Perfil del Bot';

  @override
  String get componentsChatBotProfileCustomizationDialogFitnessCoach =>
      'Entrenador de Fitness';

  @override
  String get componentsChatBotProfileCustomizationDialogNiceAndFriendly =>
      'Amable y Amigable';

  @override
  String get componentsChatBotProfileCustomizationDialogPersonality =>
      'Personalidad';

  @override
  String
  get componentsChatBotProfileCustomizationDialogProfessionalNutritionist =>
      'Nutricionista Profesional';

  @override
  String get componentsChatBotProfileCustomizationDialogProfileSaved =>
      'Perfil guardado exitosamente';

  @override
  String get componentsChatBotProfileCustomizationDialogProfileSaveFailed =>
      'Error al guardar perfil';

  @override
  String get componentsChatBotProfileCustomizationDialogRemoveAvatar =>
      'Eliminar Avatar';

  @override
  String get componentsChatBotProfileCustomizationDialogRequiredField =>
      'Este campo es requerido';

  @override
  String get componentsChatBotProfileCustomizationDialogSave => 'Guardar';

  @override
  String get componentsChatBotProfileCustomizationDialogTakePhoto =>
      'Tomar Foto';

  @override
  String get componentsChatBotProfileCustomizationDialogVeryAngryBro =>
      'Bro Muy Enojado';

  @override
  String get componentsChatBotPersonalityDescriptionNutritionist =>
      'Profesional y Basado en Evidencia';

  @override
  String get componentsChatBotPersonalityDescriptionCasualGymbro =>
      'Casual y Motivador';

  @override
  String get componentsChatBotPersonalityDescriptionAngryGreg =>
      'Intenso y Enfocado en Suplementos';

  @override
  String get componentsChatBotPersonalityDescriptionVeryAngryBro =>
      'Extremadamente Intenso';

  @override
  String get componentsChatBotPersonalityDescriptionFitnessCoach =>
      'Alentador y Solidario';

  @override
  String get componentsChatBotPersonalityDescriptionNice =>
      'Amable y Servicial';

  @override
  String get componentsChatEditBotProfileTooltip => 'Editar perfil del bot';

  @override
  String componentsChatChatInputErrorPickingImage(Object error) {
    return 'Error al seleccionar la imagen: $error';
  }

  @override
  String componentsChatMessageBubbleModificationEmergency(int count) {
    return '$count correcciones de emergencia aplicadas';
  }

  @override
  String componentsChatMessageBubbleModificationAi(int count) {
    return '$count mejoras de IA aplicadas';
  }

  @override
  String componentsChatMessageBubbleModificationAutomatic(int count) {
    return '$count mejoras automáticas aplicadas';
  }

  @override
  String get componentsChatChatInputImageAttached => 'Imagen adjuntada';

  @override
  String get componentsChatChatInputIngredientsAdded =>
      'Ingredientes agregados';

  @override
  String componentsChatChatInputRemoveIngredient(String name) {
    return 'Quitar $name';
  }

  @override
  String get componentsChatChatInputIngredientAdded =>
      'Ingrediente añadido al chat';

  @override
  String get componentsChatChatInputAttachments => 'Añadir archivos adjuntos';

  @override
  String get componentsChatChatInputScanBarcode => 'Escanear Código de Barras';

  @override
  String get componentsChatChatInputSearchProduct => 'Buscar Producto';

  @override
  String get componentsChatChatInputSendMessage => 'Enviar mensaje';

  @override
  String get componentsChatChatInputTypeMessage => 'Escribe un mensaje...';

  @override
  String get componentsChatChatWelcomeAnalyzeNutrition => 'Analizar nutrición';

  @override
  String get componentsChatChatWelcomeCalculateMacros => 'Calcular macros';

  @override
  String get componentsChatChatWelcomeChatWelcomeSubtitle =>
      'Tu asistente de nutrición con IA. Pregúntame lo que quieras sobre comida.';

  @override
  String componentsChatChatWelcomeChatWelcomeTitle(String name) {
    return 'Hola, soy $name';
  }

  @override
  String get componentsChatChatWelcomeSubtitleNutritionist =>
      'Tu asistente de nutrición con IA: riguroso, claro y basado en la evidencia.';

  @override
  String get componentsChatChatWelcomeSubtitleCasualGymbro =>
      'Tu asistente de nutrición con IA. Tranqui, come bien y sigue dándole.';

  @override
  String get componentsChatChatWelcomeSubtitleAngryGreg =>
      'Tu asistente de nutrición con IA. Sin rodeos, mucha proteína y cero excusas.';

  @override
  String get componentsChatChatWelcomeSubtitleVeryAngryBro =>
      'Tu asistente de nutrición con IA. A tope. Venga, ¿qué comes hoy?';

  @override
  String get componentsChatChatWelcomeSubtitleFitnessCoach =>
      'Tu asistente de nutrición con IA. Paso a paso, estoy contigo.';

  @override
  String get componentsChatUserAvatarBuddyAvocado => 'Aguacate';

  @override
  String get componentsChatUserAvatarBuddyStrawberry => 'Fresa';

  @override
  String get componentsChatUserAvatarBuddyLemon => 'Limón';

  @override
  String get componentsChatUserAvatarBuddyCarrot => 'Zanahoria';

  @override
  String get componentsChatUserAvatarBuddyBlueberry => 'Arándano';

  @override
  String get componentsChatUserAvatarBuddyToast => 'Tostada';

  @override
  String get componentsChatUserAvatarBuddyEgg => 'Huevo';

  @override
  String get componentsChatUserAvatarBuddyOnigiri => 'Onigiri';

  @override
  String get componentsChatUserAvatarBuddyBroccoli => 'Brócoli';

  @override
  String get componentsChatUserAvatarBuddyMushroom => 'Seta';

  @override
  String get componentsChatUserAvatarChoose => 'Elige un avatar';

  @override
  String get componentsChatUserAvatarUpload => 'Sube tu propia imagen';

  @override
  String get componentsChatUserAvatarLocalHint =>
      'Tu imagen se queda en este dispositivo.';

  @override
  String get componentsChatUserAvatarOwnPicture => 'Tu propia imagen';

  @override
  String get componentsChatChatWelcomeFindAlternatives =>
      'Encontrar alternativas';

  @override
  String get componentsChatChatWelcomeGetStartedToday => 'Comienza hoy';

  @override
  String get componentsChatChatWelcomeIngredientInfo => 'Info de ingredientes';

  @override
  String get componentsChatChatWelcomeMealPlan => 'Ayuda con plan de comidas';

  @override
  String get componentsChatChatWelcomeSuggestMeal => 'Sugerir comida';

  @override
  String get componentsChatChatWelcomeSuggestMealSubtitle =>
      'Obtén recomendaciones personalizadas de comidas';

  @override
  String get componentsChatChatWelcomeSuggestMealMessage =>
      'Sugiéreme una comida saludable basada en mis objetivos de fitness';

  @override
  String get componentsChatChatWelcomeAnalyzeNutritionSubtitle =>
      'Analiza los valores nutricionales de tus comidas';

  @override
  String get componentsChatChatWelcomeAnalyzeNutritionMessage =>
      'Ayúdame a analizar los valores nutricionales de mi comida';

  @override
  String get componentsChatChatWelcomeFindAlternativesSubtitle =>
      'Descubre alternativas saludables de alimentos';

  @override
  String get componentsChatChatWelcomeFindAlternativesMessage =>
      'Encuentra alternativas saludables para mi comida actual';

  @override
  String get componentsChatChatWelcomeCalculateMacrosSubtitle =>
      'Calcula los macros para tus comidas';

  @override
  String get componentsChatChatWelcomeCalculateMacrosMessage =>
      'Ayúdame a calcular los macros para mis comidas';

  @override
  String get componentsChatChatWelcomeMealPlanSubtitle =>
      'Crea planes de comidas semanales';

  @override
  String get componentsChatChatWelcomeMealPlanMessage =>
      'Ayúdame a crear un plan de comidas semanal';

  @override
  String get componentsChatChatWelcomeIngredientInfoSubtitle =>
      'Aprende más sobre los ingredientes y sus beneficios';

  @override
  String get componentsChatChatWelcomeIngredientInfoMessage =>
      'Háblame sobre los beneficios nutricionales de los ingredientes';

  @override
  String get componentsChatChatWelcomeWhatCanIHelpWith =>
      '¿En qué puedo ayudarte?';

  @override
  String get componentsChatDishSuggestionCardDetails => 'Detalles';

  @override
  String componentsChatDishSuggestionCardErrorOpeningDishScreen(Object error) {
    return 'Error al abrir la pantalla del plato: $error';
  }

  @override
  String get componentsChatDishSuggestionCardLogDish => 'Registrar Plato';

  @override
  String get componentsChatDishSuggestionCardWeightCheckTitle => '¿Cuánto era?';

  @override
  String componentsChatDishSuggestionCardWeightCheckChipLabel(String grams) {
    return '$grams gramos';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckEstimateChipLabel(
    String grams,
  ) {
    return 'unos $grams gramos';
  }

  @override
  String get componentsChatDishSuggestionCardWeightCheckFullPlateHint =>
      '400 g es más o menos un plato lleno';

  @override
  String get componentsChatDishSuggestionCardWeightCheckEnterWeight =>
      'Introducir peso';

  @override
  String componentsChatDishSuggestionCardWeightCheckTypedWeight(String grams) {
    return '$grams g (tuyo)';
  }

  @override
  String get componentsChatDishSuggestionCardWeightCheckDialogTitle =>
      'Peso total';

  @override
  String get componentsChatDishSuggestionCardWeightCheckDialogField =>
      'Peso en gramos';

  @override
  String get componentsChatDishSuggestionCardWeightCheckApply => 'Aplicar';

  @override
  String componentsChatDishSuggestionCardWeightCheckTotal(String grams) {
    return '$grams g en total';
  }

  @override
  String get componentsChatDishSuggestionCardWeightCheckAdjustIngredients =>
      'Ajustar ingredientes';

  @override
  String componentsChatDishSuggestionCardWeightCheckLess(String name) {
    return 'Menos $name';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckMore(String name) {
    return 'Más $name';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckAmount(String name) {
    return 'Cantidad de $name';
  }

  @override
  String componentsChatDishSuggestionCardWeightCheckCaloriesApprox(
    String kcal,
  ) {
    return 'unos $kcal kcal';
  }

  @override
  String get componentsChatMessageBubbleClose => 'Cerrar';

  @override
  String get componentsChatMessageBubbleIngredients => 'Ingredientes';

  @override
  String get componentsChatMessageBubbleMessageCopied =>
      'Mensaje copiado al portapapeles';

  @override
  String get componentsChatMessageBubbleRetryMessage => 'Reintentar';

  @override
  String get componentsChatMessageBubbleSelect => 'Seleccionar';

  @override
  String get componentsChatMessageBubbleTapToViewAgentSteps =>
      'Toca para ver los pasos del agente';

  @override
  String get componentsChatMessageBubbleYesterday => 'Ayer';

  @override
  String get componentsChatNutritionAnalysisCardDishName => 'Nombre del Plato';

  @override
  String get componentsChatNutritionAnalysisCardNutritionAnalysis =>
      'Análisis Nutricional';

  @override
  String get componentsChatQuickActionsQuickActions => 'Acciones Rápidas';

  @override
  String get componentsChatUserProfileCustomizationDialogEditUserProfile =>
      'Editar Perfil de Usuario';

  @override
  String get componentsChatUserProfileCustomizationDialogUsername =>
      'Nombre de usuario';

  @override
  String get componentsDishesDishCardDelete => 'Eliminar';

  @override
  String get componentsDishesDishCardEdit => 'Editar';

  @override
  String get componentsDishesDishFormIngredientFormModalAddIngredient =>
      'Agregar Ingrediente';

  @override
  String get componentsDishesDishFormIngredientFormModalEditIngredient =>
      'Editar Ingrediente';

  @override
  String get componentsDishesDishFormIngredientFormModalGrams => 'g';

  @override
  String get componentsDishesDishFormIngredientFormModalIngredientName =>
      'Nombre del Ingrediente';

  @override
  String
  get componentsDishesDishFormIngredientFormModalIngredientNamePlaceholder =>
      'Ingrese nombre del ingrediente';

  @override
  String get componentsDishesDishFormIngredientFormModalKcal => 'kcal';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionInformation =>
      'Información Nutricional';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionPer100g =>
      'Nutrición por 100g';

  @override
  String
  get componentsDishesDishFormIngredientFormModalPleaseEnterIngredientName =>
      'Por favor ingresa un nombre para el ingrediente';

  @override
  String get componentsDishesDishFormIngredientFormModalPleaseEnterQuantity =>
      'Por favor ingrese una cantidad';

  @override
  String
  get componentsDishesDishFormIngredientFormModalPleaseEnterValidNumber =>
      'Por favor ingrese un número válido';

  @override
  String get componentsDishesDishFormIngredientFormModalQuantity => 'Cantidad';

  @override
  String get componentsDishesDishFormIngredientFormModalQuantityPlaceholder =>
      'Ingrese cantidad';

  @override
  String get componentsDishesDishFormSmartNutritionCardNutritionalInformation =>
      'Información Nutricional';

  @override
  String get componentsModalsDishLogModalAddNotes => 'Agregar notas (opcional)';

  @override
  String get componentsModalsDishLogModalBreakfast => 'Desayuno';

  @override
  String get componentsModalsDishLogModalCalculatedNutrition =>
      'Nutrición Calculada';

  @override
  String get componentsModalsDishLogModalDinner => 'Cena';

  @override
  String get componentsModalsDishLogModalDishLoggedSuccessfully =>
      '¡Plato registrado exitosamente!';

  @override
  String get componentsModalsDishLogModalErrorLoggingDish =>
      'Error al registrar el plato';

  @override
  String get componentsModalsDishLogModalLogDishTitle => 'Registrar Plato';

  @override
  String get componentsModalsDishLogModalLunch => 'Almuerzo';

  @override
  String get componentsModalsDishLogModalNotes => 'Notas';

  @override
  String get componentsModalsDishLogModalPortionSize => 'Tamaño de Porción';

  @override
  String get componentsModalsDishLogModalSelectDate => 'Seleccionar Fecha';

  @override
  String get componentsModalsDishLogModalSelectMealType =>
      'Seleccionar Tipo de Comida';

  @override
  String get componentsModalsDishLogModalSelectTime => 'Seleccionar hora';

  @override
  String get componentsModalsDishLogModalSnack => 'Merienda';

  @override
  String get componentsScannerBarcodeScannerBarcodeScanner =>
      'Escáner de código de barras';

  @override
  String componentsScannerBarcodeScannerErrorScanningBarcode(String error) {
    return 'Error al escanear el código de barras';
  }

  @override
  String get componentsScannerBarcodeScannerOpenSettings =>
      'Abrir Configuración';

  @override
  String get componentsScannerBarcodeScannerProductNotFound =>
      'Producto no encontrado';

  @override
  String get componentsScannerBarcodeScannerScanBarcodeToAddProduct =>
      'Escanea el código de barras para agregar producto';

  @override
  String get componentsScannerBarcodeScannerScanningBarcode =>
      'Escaneando código de barras...';

  @override
  String get componentsScannerBarcodeScannerClose => 'Cerrar';

  @override
  String get componentsScannerBarcodeScannerPermissionHint =>
      'Permite el acceso a la cámara para esta aplicación en los ajustes del sistema.';

  @override
  String componentsScannerBarcodeScannerScannerError(String errorCode) {
    return 'Error del escáner: $errorCode';
  }

  @override
  String get componentsScannerBarcodeScannerServiceUnavailable =>
      'El servicio de alimentos no está disponible. Inténtalo de nuevo.';

  @override
  String get componentsScannerBarcodeScannerTorchOn => 'Encender la linterna';

  @override
  String get componentsScannerBarcodeScannerTorchOff => 'Apagar la linterna';

  @override
  String get componentsScannerProductSearchSearchProducts => 'Buscar productos';

  @override
  String get componentsScannerProductSearchFiltersAndSort => 'Filtros y orden';

  @override
  String get componentsScannerProductSearchNutriScore => 'NUTRI-SCORE';

  @override
  String get componentsScannerProductSearchAny => 'Cualquiera';

  @override
  String get componentsScannerProductSearchSortBy => 'Ordenar por';

  @override
  String get componentsScannerProductSearchPopular => 'Populares';

  @override
  String componentsScannerProductSearchResultsFor(String query) {
    return 'Resultados para \"$query\"';
  }

  @override
  String get componentsScannerProductSearchMyDatabase => 'Mi base de datos';

  @override
  String get componentsScannerProductSearchGlobalFeed => 'Catálogo global';

  @override
  String get componentsScannerProductSearchEndOfResults =>
      'Fin de los resultados';

  @override
  String get componentsScannerProductSearchSelectCategoryOrSearch =>
      'Elige una categoría o escribe para buscar';

  @override
  String componentsScannerProductSearchNoResultsFor(String query) {
    return 'Sin resultados para \"$query\"';
  }

  @override
  String get componentsScannerProductSearchUnknown => 'Desconocido';

  @override
  String get componentsScannerProductSearchKcal => 'kcal';

  @override
  String get componentsScannerProductSearchProteinAbbreviation => 'P:';

  @override
  String get componentsScannerProductSearchCarbsAbbreviation => 'C:';

  @override
  String get componentsScannerProductSearchFatAbbreviation => 'G:';

  @override
  String get componentsScannerProductSearchGramsAbbreviation => 'g';

  @override
  String get componentsScannerProductSearchIngredient => 'Ingrediente';

  @override
  String componentsScannerProductSearchDishIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredientes — plato',
      one: '1 ingrediente — plato',
    );
    return '$_temp0';
  }

  @override
  String get componentsScannerProductSearchBrowseUnavailable =>
      'No se pueden cargar los productos. Inténtalo de nuevo.';

  @override
  String get componentsScannerProductSearchUnknownProduct =>
      'Producto desconocido';

  @override
  String get componentsScannerProductSearchCategoryAll => 'Todos';

  @override
  String get componentsScannerProductSearchCategoryFruits => 'Frutas';

  @override
  String get componentsScannerProductSearchCategoryVegetables => 'Verduras';

  @override
  String get componentsScannerProductSearchCategoryDairy => 'Lácteos';

  @override
  String get componentsScannerProductSearchCategoryMeat => 'Carnes';

  @override
  String get componentsScannerProductSearchCategorySeafood =>
      'Pescados y mariscos';

  @override
  String get componentsScannerProductSearchCategoryBeverages => 'Bebidas';

  @override
  String get componentsScannerProductSearchCategoryCereals => 'Cereales';

  @override
  String get componentsScannerProductSearchCategoryBreads => 'Panes';

  @override
  String get componentsScannerProductSearchCategorySnacks => 'Aperitivos';

  @override
  String get componentsScannerProductSearchCategorySweets => 'Dulces';

  @override
  String get componentsScannerProductSearchCategoryLegumes => 'Legumbres';

  @override
  String get componentsScannerProductSearchCategoryNuts => 'Frutos secos';

  @override
  String get componentsScannerProductSearchCategoryCondiments => 'Condimentos';

  @override
  String get componentsScannerProductSearchCategoryOilsAndFats =>
      'Aceites y grasas';

  @override
  String get componentsScannerProductSearchCategoryFrozen => 'Congelados';

  @override
  String get componentsScannerProductSearchCategoryReadyMeals =>
      'Platos preparados';

  @override
  String get componentsScannerProductSearchCategoryBabyFoods =>
      'Alimentos infantiles';

  @override
  String get componentsScannerProductSearchSortPopularity => 'Más populares';

  @override
  String get componentsScannerProductSearchSortName => 'Nombre A–Z';

  @override
  String get componentsScannerProductSearchSortNewest => 'Más recientes';

  @override
  String get componentsScannerProductSearchSortCompleteness => 'Más completos';

  @override
  String get componentsSharedErrorDisplayRetry => 'Reintentar';

  @override
  String get componentsUiCustomTabBarCalendar => 'Calendario';

  @override
  String get componentsUiCustomTabBarChat => 'Chat';

  @override
  String get componentsUiCustomTabBarMeals => 'Comidas';

  @override
  String get componentsUiCustomTabBarMenu => 'Menú';

  @override
  String get providersChatProviderAiThinking => 'La IA está pensando...';

  @override
  String get providersChatProviderIngredientsPrompt =>
      '¿Qué puedo preparar con estos ingredientes?';

  @override
  String get providersChatProviderTestChatResponse =>
      '¡Gracias por probar PlatePal! Esta es una respuesta de prueba para mostrarte cómo funciona nuestro asistente IA. Para obtener consejos nutricionales reales y sugerencias de comidas, por favor configura tu clave API de OpenAI en ajustes.';

  @override
  String get providersChatProviderTestChatWelcome =>
      '¡Este es el modo de prueba! Puedo ayudarte a explorar las características de PlatePal. Intenta preguntarme sobre nutrición, planificación de comidas o recomendaciones de alimentos.';

  @override
  String get providersChatProviderWelcomeToChat =>
      '¡Bienvenido a tu asistente nutricional IA! Pregúntame cualquier cosa sobre comidas, nutrición o tus objetivos de fitness.';

  @override
  String get screensCalendarAiNutritionTip => 'Consejo de Nutrición IA';

  @override
  String get screensCalendarConfigureApiKeyForAiTips =>
      'Configura tu clave de OpenAI en ajustes para usar consejos de IA';

  @override
  String get screensCalendarDeleteLog => 'Eliminar Registro';

  @override
  String get screensCalendarDeleteLogConfirmation =>
      '¿Está seguro de que desea eliminar esta comida registrada?';

  @override
  String get screensCalendarFailedToDeleteMealLog =>
      'Error al eliminar el registro de comida';

  @override
  String get screensCalendarFailedToGetAiTip =>
      'Error al obtener el consejo de IA. Inténtalo de nuevo.';

  @override
  String get screensCalendarMealLogDeletedSuccessfully =>
      'Registro de comida eliminado exitosamente';

  @override
  String get screensCalendarOk => 'OK';

  @override
  String get screensChatChatAssistant => 'Asistente de Chat IA';

  @override
  String get screensChatSystemAnalyzing => 'SISTEMA ANALIZANDO ::';

  @override
  String get screensChatChatCleared => 'Historial del chat eliminado';

  @override
  String get screensChatClearChat => 'Limpiar Chat';

  @override
  String get screensChatClearChatConfirmation =>
      '¿Estás seguro de que quieres limpiar el historial del chat? Esta acción no se puede deshacer.';

  @override
  String get screensChatConfigureApiKeyButton => 'Configurar Clave API';

  @override
  String get screensChatConfigureApiKeyToUseChat =>
      'Por favor configura tu clave API de OpenAI en ajustes para usar el asistente de chat IA.';

  @override
  String get screensChatLoading => 'Cargando...';

  @override
  String get screensChatNoApiKeyConfigured => 'No hay clave API configurada';

  @override
  String get screensDishCreateBasicInfo => 'Información Básica';

  @override
  String get screensDishCreateCamera => 'Cámara';

  @override
  String get screensDishCreateCategory => 'Categoría';

  @override
  String get screensDishCreateConfirmDeleteIngredient =>
      '¿Está seguro de que desea eliminar este ingrediente?';

  @override
  String get screensDishCreateCreateDish => 'Crear Plato';

  @override
  String get screensDishCreateDeleteIngredient => 'Eliminar Ingrediente';

  @override
  String get screensDishCreateDescription => 'Descripción';

  @override
  String get screensDishCreateDescriptionPlaceholder =>
      'Ingrese la descripción (opcional)';

  @override
  String get screensDishCreateDishCreatedSuccessfully =>
      'Plato creado exitosamente';

  @override
  String get screensDishCreateDishNamePlaceholder =>
      'Ingrese el nombre del plato';

  @override
  String get screensDishCreateDishUpdatedSuccessfully =>
      'Plato actualizado exitosamente';

  @override
  String get screensDishCreateEditDish => 'Editar Plato';

  @override
  String get screensDishCreateErrorSavingDish => 'Error al guardar el plato';

  @override
  String get screensDishCreateFavorite => 'Favoritos';

  @override
  String get screensDishCreateGallery => 'Galería';

  @override
  String get screensDishCreateIngredientDeleted => 'Ingrediente eliminado';

  @override
  String get screensDishCreateMarkAsFavorite => 'Marcar como plato favorito';

  @override
  String get screensDishCreateNoIngredientsAdded =>
      'No se han agregado ingredientes aún';

  @override
  String get screensDishCreateNutritionRecalculated =>
      'Nutrición recalculada desde ingredientes';

  @override
  String get screensDishCreateOptions => 'Opciones';

  @override
  String get screensDishCreatePleaseEnterDishName =>
      'Por favor ingresa un nombre para el plato';

  @override
  String get screensDishCreateProductAddedSuccessfully =>
      'Producto agregado exitosamente';

  @override
  String get screensDishCreateRemoveImage => 'Quitar imagen';

  @override
  String get screensDishCreateSaveDish => 'Guardar Plato';

  @override
  String get screensHomeAppTitle => 'PlatePal Tracker';

  @override
  String get providersStorageError => 'No se pudieron cargar tus datos.';

  @override
  String get providersStorageRetry => 'Reintentar';

  @override
  String get screensMealsAddedToFavorites => 'Agregado a favoritos';

  @override
  String get screensMealsAddToFavorites => 'Agregar a Favoritos';

  @override
  String get screensMealsAllCategories => 'Todas las Categorías';

  @override
  String get screensMealsCreateFirstDish =>
      'Añade el primero: escanea un código, busca un producto o escríbelo.';

  @override
  String get screensMealsDeleteDish => 'Eliminar Plato';

  @override
  String screensMealsDeleteDishConfirmation(String dishName) {
    return '¿Estás seguro de que quieres eliminar \"$dishName\"?';
  }

  @override
  String get screensMealsDishDeletedSuccessfully =>
      'Plato eliminado exitosamente';

  @override
  String get screensMealsErrorLoadingDishes => 'Error al cargar los platos';

  @override
  String get screensMealsLoadFailedHint =>
      'No se pudieron cargar tus platos. Inténtalo de nuevo.';

  @override
  String get screensMealsErrorUpdatingDish => 'Error al actualizar el plato';

  @override
  String get screensMealsFailedToDeleteDish => 'Error al eliminar el plato';

  @override
  String get screensMealsNoDishesCreated => 'Aún no hay platos';

  @override
  String get screensMealsNoDishesFound => 'No se encontraron platos';

  @override
  String get screensMealsOtherCategory => 'Otros';

  @override
  String get screensMealsRemovedFromFavorites => 'Removido de favoritos';

  @override
  String get screensMealsRemoveFromFavorites => 'Remover de Favoritos';

  @override
  String get screensMealsSearchDishes => 'Buscar platos...';

  @override
  String get screensMealsTryAdjustingSearch =>
      'Intenta ajustar tus términos de búsqueda';

  @override
  String get screensMenuAbout => 'Acerca de';

  @override
  String get screensMenuAiFeatures => 'IA y Características';

  @override
  String get screensMenuApiKeySettings => 'Ajustes de IA';

  @override
  String get screensMenuAppearance => 'Apariencia';

  @override
  String get screensMenuChatAgentOptions => 'Opciones de Agente de Chat';

  @override
  String get screensMenuConfigureApiKey =>
      'PlatePal AI (2 \$ gratis/mes) o tu propia clave de API';

  @override
  String get screensMenuContributors => 'Contribuidores';

  @override
  String get screensMenuCurrentStats => 'Estadísticas Actuales';

  @override
  String get screensMenuDark => 'Oscuro';

  @override
  String get screensMenuDataManagement => 'Gestión de Datos';

  @override
  String get screensMenuEditPersonalInfo => 'Edita tu información personal';

  @override
  String get screensMenuEnableAgentModeDeepSearch =>
      'Habilitar modo agente, búsqueda profunda y más';

  @override
  String get screensMenuExportData => 'Exportar Datos';

  @override
  String get screensMenuExportMealData => 'Exporta tus datos de comidas';

  @override
  String get screensMenuImportData => 'Importar Datos';

  @override
  String get screensMenuImportMealDataBackup =>
      'Importa datos de comidas desde respaldo';

  @override
  String get screensMenuInformation => 'Información';

  @override
  String get screensMenuLanguage => 'Idioma';

  @override
  String get screensMenuSystemDefault => 'Predeterminado del sistema';

  @override
  String get screensMenuLearnMorePlatePal => 'Aprende más sobre PlatePal';

  @override
  String get screensMenuLight => 'Claro';

  @override
  String get screensMenuMadeBy => 'Hecho por MrLappes';

  @override
  String get screensMenuNutritionGoals => 'Objetivos Nutricionales';

  @override
  String get screensMenuOceanic => 'Oceánico';

  @override
  String get screensMenuForest => 'Bosque';

  @override
  String get screensMenuPlatePal => 'PlatePal';

  @override
  String get screensMenuProfile => 'Perfil';

  @override
  String get screensMenuSetNutritionTargets =>
      'Establece tus objetivos nutricionales diarios';

  @override
  String get screensMenuSystem => 'Sistema';

  @override
  String get screensMenuTheme => 'Tema';

  @override
  String get screensMenuUserProfile => 'Perfil de Usuario';

  @override
  String get screensMenuViewContributors => 'Ver contribuidores del proyecto';

  @override
  String get screensMenuViewStatistics => 'Ver Estadísticas';

  @override
  String get screensPrivacyTitle => 'Política de privacidad';

  @override
  String get screensPrivacyEffectiveDate =>
      'Fecha de entrada en vigor: 2026-12-19';

  @override
  String get screensPrivacyOverviewTitle => 'En resumen';

  @override
  String get screensPrivacyOverviewBody =>
      'PlatePal Tracker es una aplicación de seguimiento nutricional que funciona principalmente sin conexión. Las comidas locales y tu propia clave API no necesitan cuenta, y la aplicación no incluye herramientas de análisis, publicidad ni rastreo. Las cuentas PlatePal opcionales, la IA gestionada y los platos en línea contactan con nuestro backend solo cuando los usas; las demás funciones de red contactan con sus proveedores cuando las usas.';

  @override
  String get screensPrivacyStorageTitle => 'Datos en tu dispositivo';

  @override
  String get screensPrivacyStorageBody =>
      'Los platos, registros de comidas, datos de perfil (incluidas las medidas corporales), objetivos, historial del chat y ajustes se guardan en tu dispositivo mediante SQLite o SharedPreferences. Las fotos de alimentos guardadas también pueden conservarse en el almacenamiento de la aplicación. La clave API que introduces se guarda en el almacenamiento seguro del sistema y nunca se envía a nuestro backend; las claves antiguas de SharedPreferences se migran cuando es posible. El token de sesión de la cuenta PlatePal también se guarda en el almacenamiento seguro, y el correo de la cuenta en las preferencias de la aplicación.';

  @override
  String get screensPrivacyAiTitle => 'Chat con IA';

  @override
  String get screensPrivacyAiBody =>
      'La IA es opcional y pide tu consentimiento antes del primer uso, por separado para cada modo. Con PlatePal AI, tus mensajes, las fotos de comidas que adjuntes y el contexto de perfil y comidas necesario para responder van al servidor de PlatePal (alojado por Hostinger en Fráncfort, Alemania) y de ahí a OpenRouter y a un proveedor de modelos como Google, que puede procesarlos fuera de la UE. Pedimos a OpenRouter usar solo proveedores que no guarden los mensajes ni entrenen con ellos (data_collection=deny); guardamos el correo de tu cuenta, el coste mensual de uso y metadatos de las solicitudes, pero no el contenido del chat. Con tu propia clave API, la clave permanece en el almacenamiento seguro del sistema y tus datos van directamente de tu teléfono al proveedor que elegiste, según sus condiciones; nosotros no recibimos esas solicitudes. Las respuestas de la IA se generan automáticamente y pueden ser incorrectas; no son consejo médico. Puedes denunciar una respuesta en la app y retirar tu consentimiento en cualquier momento en Legal y privacidad. «Completar nutrición con IA» envía el nombre, la descripción, los ingredientes y las raciones del plato solo cuando lo pulsas y después de aceptar.';

  @override
  String get screensPrivacyAccountTitle => 'Cuentas PlatePal y platos en línea';

  @override
  String get screensPrivacyAccountBody =>
      'Usar PlatePal AI requiere una cuenta PlatePal con tu correo y contraseña; los platos opcionales en línea usan el mismo correo en las aplicaciones de PlatePal. En nuestro backend guardamos tu correo, un hash de contraseña, tokens de sesión y el coste mensual del uso de IA; el contenido de los platos en línea se cifra en reposo con AES-256-GCM. Las contraseñas se guardan como hash, nunca en texto plano. Tu propia clave API nunca se envía ni se guarda en nuestro servidor. Los platos solo se suben cuando activas la sincronización en línea de tu cuenta; al desactivarla se eliminan del servidor tus platos en línea y comparticiones. Al compartir, el plato se envía a la cuenta con el correo que introduzcas. Puedes cambiar tu contraseña, restablecerla por correo cuando el envío esté configurado o eliminar tu cuenta en la aplicación. Eliminar la cuenta borra la cuenta, los platos en línea, las comparticiones y el historial de uso de IA. Si conectas una cuenta de PlatePal, nuestro servidor guarda una referencia seudónima (sin nombre ni correo) y los platos que envíes a tu bandeja durante 30 días o hasta que los añadas o quites; al desconectar se borran ambos. En Android, Google Play Integrity puede comprobar al iniciar sesión y con la IA de PlatePal que la solicitud viene de la app original: Google Play Services crea un token en tu dispositivo, nuestro servidor lo envía a Google para comprobarlo y no guarda el resultado.';

  @override
  String get screensPrivacyFoodFactsTitle => 'Open Food Facts';

  @override
  String get screensPrivacyFoodFactsBody =>
      'Al buscar alimentos o escanear un código de barras, la aplicación envía el texto de búsqueda o el número del código y los filtros elegidos a world.openfoodfacts.org. También puede descargar información e imágenes de productos de Open Food Facts.';

  @override
  String get screensPrivacyHealthTitle => 'Health Connect y Apple Health';

  @override
  String get screensPrivacyHealthBody =>
      'Con tu permiso, la aplicación lee las calorías quemadas (totales y activas en Android; activas y basales en iOS) de Health Connect o Apple Health y escribe allí los datos nutricionales de las comidas que registras. Las lecturas se guardan temporalmente en este dispositivo y se usan para cálculos de energía y objetivos dentro de la aplicación; no se incluyen en las solicitudes a la IA ni se envían a un servidor del desarrollador. Health Connect y Apple Health gestionan sus propios registros. Puedes desconectar los datos de salud en los ajustes de salud o en Legal y privacidad: la app deja de leer y escribir, borra sus lecturas guardadas y retira el permiso (en iOS quitas el acceso en la app Salud).';

  @override
  String get screensPrivacyExternalTitle => 'Enlaces e imágenes externos';

  @override
  String get screensPrivacyExternalBody =>
      'La pantalla de colaboradores carga avatares de avatars.githubusercontent.com, de GitHub. Al abrir GitHub, la política en línea, otros sitios externos o imágenes de productos remotas, contactas con esos servicios, que pueden conocer tu dirección IP y tratar las solicitudes según sus propias políticas.';

  @override
  String get screensPrivacyExportTitle => 'Exportación e importación';

  @override
  String get screensPrivacyExportBody =>
      'Los archivos de exportación (JSON, CSV o una copia completa en ZIP que también incluye las fotos de tus platos) se crean localmente cuando decides exportar y puedes compartirlos desde tu dispositivo. La importación lee el archivo que eliges y antes crea una copia de seguridad local, salvo que decidas continuar expresamente si falla esa copia. No subimos estos datos a ningún servidor propio. Si activas la copia automática, la app también guarda copias completas en ZIP en una carpeta que elijas (o en el almacenamiento de la app) cuando toca y conserva las cinco más recientes. Los enlaces de la app PlatePal solo rellenan un formulario de plato nuevo; no se guarda nada hasta que tú lo guardes.';

  @override
  String get screensPrivacyBackupTitle => 'Copia de seguridad de Android';

  @override
  String get screensPrivacyBackupBody =>
      'La copia de seguridad en la nube de Android no incluye la base de datos de la aplicación, las preferencias (donde se guardan tu historial de chat y las calorías de salud en caché) ni los archivos, y los archivos de almacenamiento seguro con tu clave API y token de sesión siempre se excluyen. La transferencia de dispositivo a dispositivo de Android aún puede pasar la base de datos y las preferencias a un teléfono nuevo. Usa la exportación o la copia de seguridad de la app para conservar una copia.';

  @override
  String get screensPrivacyDeletionTitle => 'Eliminar tus datos';

  @override
  String get screensPrivacyDeletionBody =>
      'En Perfil, Restablecer la aplicación elimina la base de datos SQLite, SharedPreferences y la clave API guardada en este dispositivo. Desinstalarla elimina los datos privados de la aplicación. Restablecerla no elimina las imágenes guardadas, archivos exportados o copias previas a una importación, copias compartidas en otros lugares, registros ya escritos en Health Connect o Apple Health ni copias del sistema; bórralos por separado cuando corresponda. Tampoco elimina tu cuenta PlatePal, los platos en línea guardados en nuestro servidor ni el historial de uso de IA; usa Eliminar cuenta en la aplicación para borrarlos o contáctanos si no puedes iniciar sesión.';

  @override
  String get screensPrivacyChildrenTitle => 'Menores';

  @override
  String get screensPrivacyChildrenBody =>
      'El diario de comidas local funciona para todo el mundo sin cuenta. Para crear una cuenta y usar PlatePal AI debes tener 16 años o más, o contar con el permiso de tus padres; la app te pide confirmarlo y no verifica tu edad. Madres, padres y tutores pueden acompañar el uso, especialmente antes de activar servicios externos o compartir información sensible.';

  @override
  String get screensPrivacyChangesTitle => 'Cambios en esta política';

  @override
  String get screensPrivacyChangesBody =>
      'Podemos actualizar esta política cuando cambie la aplicación. La fecha de entrada en vigor indicada arriba corresponde a esta versión; consulta la política vigente en la aplicación o en el repositorio de GitHub.';

  @override
  String get screensPrivacyContactTitle => 'Contacto';

  @override
  String get screensPrivacyContactBody =>
      'Si tienes preguntas sobre privacidad, escribe a info@plate-pal.de o abre una incidencia en github.com/MrLappes/platepal-tracker-flutter/issues. No podemos acceder a los datos almacenados únicamente en tu dispositivo; usa los controles de la aplicación y del sistema descritos arriba para eliminarlos. Para eliminar tu cuenta o platos en línea, contáctanos en la dirección anterior.';

  @override
  String get screensPrivacyMenuSubtitle =>
      'Qué datos salen del dispositivo y cómo controlarlos';

  @override
  String get screensPrivacyViewOnline => 'Ver en línea';

  @override
  String get screensPrivacyLinkError =>
      'No se pudo abrir la política de privacidad.';

  @override
  String get screensSettingsAboutAboutAppTitle => 'Acerca de la Aplicación';

  @override
  String get screensSettingsAboutAboutDescription =>
      'PlatePal Tracker fue creado para ofrecer una alternativa de código abierto y centrada en la privacidad a las costosas aplicaciones de seguimiento nutricional. Creemos en poner el control en tus manos: sin suscripciones, sin anuncios, y tus datos se quedan en tu dispositivo salvo que elijas una función en línea.';

  @override
  String get screensSettingsAboutAppMotto =>
      'Hecho por deportistas para deportistas que odian las aplicaciones de pago';

  @override
  String get screensSettingsAboutDataStaysOnDevice =>
      'Tus datos permanecen en tu dispositivo';

  @override
  String get screensSettingsAboutFreeOpenSource =>
      '100% gratuito y de código abierto';

  @override
  String get screensSettingsAboutGithubRepository =>
      'github.com/MrLappes/platepal-tracker-flutter';

  @override
  String get screensSettingsAboutUseOwnAiKey =>
      'Usa tu propia clave de IA para control total';

  @override
  String get screensSettingsAboutWebsite => 'plate-pal.de';

  @override
  String get screensSettingsAboutWhyPlatePal => '¿Por qué PlatePal?';

  @override
  String get screensSettingsApiKeySettingsAboutOpenAiApiKey =>
      'Acerca de la clave API de OpenAI';

  @override
  String get screensSettingsApiKeySettingsAiFeaturesEnabled =>
      'Las funciones de IA están habilitadas';

  @override
  String get screensSettingsApiKeySettingsApiKeyBulletPoints =>
      '• Obtén tu clave API desde platform.openai.com\n• Tu clave se almacena localmente en tu dispositivo\n• Los cargos por uso se aplican directamente a tu cuenta de OpenAI';

  @override
  String get screensSettingsApiKeySettingsApiKeyConfigured =>
      'Clave API configurada';

  @override
  String get screensSettingsApiKeySettingsApiKeyDescription =>
      'Para usar funciones de IA como análisis de comidas y sugerencias, necesitas proporcionar tu propia clave API de OpenAI. Esto asegura que tus datos permanezcan privados y tengas control total.';

  @override
  String get screensSettingsApiKeySettingsApiKeyHelperText =>
      'Ingresa tu clave API de OpenAI o déjalo vacío para desactivar las funciones de IA';

  @override
  String get screensSettingsApiKeySettingsApiKeyMustStartWith =>
      'La clave API debe comenzar con \"sk-\"';

  @override
  String get screensSettingsApiKeySettingsApiKeyPlaceholder => 'sk-...';

  @override
  String get screensSettingsApiKeySettingsApiKeyRemovedSuccessfully =>
      'Clave API eliminada exitosamente';

  @override
  String get screensSettingsApiKeySettingsApiKeySavedSuccessfully =>
      'Clave API guardada exitosamente';

  @override
  String get screensSettingsApiKeySettingsApiKeyTestWarning =>
      'Su clave API será probada con una pequeña solicitud para verificar que funcione. La clave solo se almacena en su dispositivo y nunca se envía a nuestros servidores';

  @override
  String get screensSettingsApiKeySettingsApiKeyTooShort =>
      'La clave API parece ser demasiado corta';

  @override
  String get screensSettingsApiKeySettingsClipboardEmpty =>
      'El portapapeles está vacío';

  @override
  String get screensSettingsApiKeySettingsCouldNotLoadModels =>
      'No se pudieron cargar los modelos disponibles. Usando lista de modelos predeterminada';

  @override
  String get screensSettingsApiKeySettingsFailedToAccessClipboard =>
      'Error al acceder al portapapeles';

  @override
  String get screensSettingsApiKeySettingsFailedToLoadApiKey =>
      'Error al cargar la clave API';

  @override
  String get screensSettingsApiKeySettingsFailedToRemoveApiKey =>
      'Error al eliminar la clave API';

  @override
  String get screensSettingsApiKeySettingsInvalidBaseUrl =>
      'La URL base debe empezar con https:// (http:// solo se permite para localhost)';

  @override
  String get screensSettingsApiKeySettingsGetApiKeyFromOpenAi =>
      'Obtener clave API de OpenAI';

  @override
  String get screensSettingsApiKeySettingsGpt35ModelsInfo =>
      'Los modelos GPT-3.5 son más rentables para análisis básicos';

  @override
  String get screensSettingsApiKeySettingsGpt4ModelsInfo =>
      'Los modelos GPT-4 proporcionan el mejor análisis pero cuestan más';

  @override
  String get screensSettingsApiKeySettingsLinkError =>
      'Ocurrió un error al abrir el enlace';

  @override
  String get screensSettingsApiKeySettingsOpenAiApiKey => 'Clave API de OpenAI';

  @override
  String get screensSettingsApiKeySettingsPastedFromClipboard =>
      'Pegado desde portapapeles';

  @override
  String get screensSettingsApiKeySettingsPasteFromClipboard =>
      'Pegar desde portapapeles';

  @override
  String get screensSettingsApiKeySettingsRemove => 'Eliminar';

  @override
  String get screensSettingsApiKeySettingsRemoveApiKey => 'Eliminar clave API';

  @override
  String get screensSettingsApiKeySettingsShowKey => 'Mostrar clave API';

  @override
  String get screensSettingsApiKeySettingsHideKey => 'Ocultar clave API';

  @override
  String get screensSettingsApiKeySettingsDeleteKey => 'Eliminar clave API';

  @override
  String get screensSettingsApiKeySettingsRemoveApiKeyConfirmation =>
      '¿Estás seguro de que quieres eliminar tu clave API? Esto desactivará las funciones de IA.';

  @override
  String get screensSettingsApiKeySettingsSelectModel => 'Seleccionar Modelo';

  @override
  String get screensSettingsApiKeySettingsTestAndSaveApiKey =>
      'Probar y Guardar Clave API';

  @override
  String get screensSettingsApiKeySettingsTestingApiKey =>
      'Probando clave API...';

  @override
  String get screensSettingsApiKeySettingsUpdateApiKey =>
      'Actualizar clave API';

  @override
  String get screensSettingsApiKeySettingsApiMode => 'Modo de API';

  @override
  String get screensSettingsApiKeySettingsCompatibleApi =>
      'API compatible con OpenAI';

  @override
  String get screensSettingsApiKeySettingsUsingCustomEndpoint =>
      'Usando un servidor API personalizado compatible con OpenAI';

  @override
  String get screensSettingsApiKeySettingsUsingOfficialApi =>
      'Usando la API oficial de OpenAI';

  @override
  String get screensSettingsApiKeySettingsBaseUrl => 'URL base';

  @override
  String get screensSettingsApiKeySettingsBaseUrlHelper =>
      'Introduce la URL base de tu API compatible con OpenAI';

  @override
  String get screensSettingsApiKeySettingsBaseUrlRequired =>
      'La URL base es obligatoria en modo compatible';

  @override
  String get screensSettingsApiKeySettingsApiKeyGeneric => 'Clave de API';

  @override
  String get screensSettingsApiKeySettingsCompatibilityKeyHelper =>
      'Introduce tu clave de API o déjala vacía para desactivar las funciones de IA';

  @override
  String get screensSettingsApiKeySettingsCompatibilityKeyRequired =>
      'La clave de API es obligatoria en modo compatible';

  @override
  String get screensSettingsApiKeySettingsCompatibilityKeyTooShort =>
      'La clave de API parece demasiado corta';

  @override
  String get screensSettingsApiKeySettingsModelName => 'Nombre del modelo';

  @override
  String get screensSettingsApiKeySettingsModelNameHelper =>
      'Introduce el nombre exacto del modelo admitido por tu API';

  @override
  String get screensSettingsApiKeySettingsModelNameRequired =>
      'El nombre del modelo es obligatorio en modo compatible';

  @override
  String get screensSettingsChatAgentSettingsChatAgentDeepSearchSubtitle =>
      'Permite que el agente use búsqueda profunda para respuestas más precisas';

  @override
  String get screensSettingsChatAgentSettingsChatAgentDeepSearchTitle =>
      'Activar Búsqueda Profunda';

  @override
  String get screensSettingsChatAgentSettingsChatAgentEnableSubtitle =>
      'Usa la canalización de agente de varios pasos para el chat';

  @override
  String get screensSettingsChatAgentSettingsChatAgentEnableTitle =>
      'Activar Modo Agente';

  @override
  String get screensSettingsChatAgentSettingsChatAgentInfoDescription =>
      'El modo agente activa la avanzada canalización de razonamiento de varios pasos de PlatePal para el chat. Esto permite que el asistente analice tu consulta, recopile contexto y proporcione respuestas más precisas y explicables. La Búsqueda Profunda permite al agente usar más datos para obtener mejores resultados.';

  @override
  String get screensSettingsChatAgentSettingsChatAgentInfoTitle =>
      '¿Qué es el Modo Agente?';

  @override
  String get screensSettingsChatAgentSettingsChatAgentSettingsTitle =>
      'Configuración del Agente de Chat';

  @override
  String get screensSettingsChatAgentSettingsChatSettingsSaved =>
      'Configuración de chat guardada correctamente';

  @override
  String get screensSettingsChatAgentSettingsSaveFailed =>
      'No se pudo guardar la configuración del chat';

  @override
  String screensSettingsContributorsOpenGitHubProfile(String name) {
    return 'Abrir el perfil de $name en GitHub';
  }

  @override
  String get screensSettingsContributorsContributorsThankYou =>
      '¡Gracias a todos los que han contribuido a hacer posible PlatePal Tracker!';

  @override
  String get screensSettingsContributorsOpenSourceMessage =>
      'PlatePal Tracker es de código abierto: ¡únete a nosotros en GitHub!';

  @override
  String get screensSettingsExportDataAllData => 'Todos los Datos';

  @override
  String get screensSettingsExportDataDishes => 'Platos';

  @override
  String get screensSettingsExportDataExportAsCsv => 'Exportar como CSV';

  @override
  String get screensSettingsExportDataExportAsJson => 'Exportar como JSON';

  @override
  String screensSettingsExportDataExportedItemsCount(int count) {
    return 'Se exportaron $count elementos';
  }

  @override
  String get screensSettingsExportDataExportProgress => 'Exportando datos...';

  @override
  String get screensSettingsExportDataMealLogs => 'Registros de Comidas';

  @override
  String get screensSettingsExportDataNutritionGoalsData =>
      'Objetivos Nutricionales';

  @override
  String get screensSettingsExportDataSelectDataToExport =>
      'Seleccionar datos para exportar';

  @override
  String get screensSettingsExportDataUserProfiles => 'Perfiles de Usuario';

  @override
  String get screensSettingsImportDataHowToHandleDuplicates =>
      '¿Cómo manejar duplicados?';

  @override
  String screensSettingsImportDataImportedItemsCount(int count) {
    return 'Se importaron $count elementos';
  }

  @override
  String get screensSettingsImportDataImportFailed => 'Error en la importación';

  @override
  String get screensSettingsImportDataImportFromFile =>
      'Importar desde Archivo';

  @override
  String get screensSettingsImportDataImportProgress => 'Importando datos...';

  @override
  String get screensSettingsImportDataMergeDuplicates => 'Fusionar Duplicados';

  @override
  String get screensSettingsImportDataOverwriteDuplicates =>
      'Sobrescribir Duplicados';

  @override
  String get screensSettingsImportDataSelectDataToImport =>
      'Seleccionar datos para importar';

  @override
  String get screensSettingsImportDataSelectFile => 'Seleccionar Archivo';

  @override
  String get screensSettingsImportDataSkipDuplicates => 'Omitir Duplicados';

  @override
  String get screensSettingsExportDataPreparing => 'Preparando tus datos...';

  @override
  String get screensSettingsExportDataPreview =>
      'Vista previa de la exportación';

  @override
  String screensSettingsExportDataFormatLabel(String format) {
    return 'Formato: $format';
  }

  @override
  String screensSettingsExportDataTypesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tipos',
      one: '1 tipo',
    );
    return 'Tipos de datos seleccionados: $_temp0';
  }

  @override
  String get screensSettingsExportDataReady => 'Listo para exportar';

  @override
  String get screensSettingsExportDataDishesDescription =>
      'Tus recetas y platos guardados';

  @override
  String get screensSettingsExportDataMealLogsDescription =>
      'Tu historial de comidas y registros nutricionales';

  @override
  String get screensSettingsExportDataUserProfilesDescription =>
      'Perfil de usuario y preferencias';

  @override
  String get screensSettingsExportDataIngredientsDescription =>
      'Base de datos de ingredientes';

  @override
  String get screensSettingsExportDataFitnessGoalsDescription =>
      'Objetivos de ejercicio y nutrición';

  @override
  String get screensSettingsExportDataAllDataDescription =>
      'Exportar todos tus datos';

  @override
  String get screensSettingsExportDataFormatTitle => 'Formato de exportación';

  @override
  String get screensSettingsExportDataJsonDescription =>
      'Formato estructurado, ideal para copias de seguridad';

  @override
  String get screensSettingsExportDataCsvDescription =>
      'ZIP con archivos de hoja de cálculo (CSV) para Excel, Numbers o Sheets, uno por tipo de dato';

  @override
  String get screensSettingsExportDataError => 'Error de exportación';

  @override
  String get screensSettingsExportDataResults => 'Resultados de la exportación';

  @override
  String screensSettingsExportDataFileLabel(String fileName) {
    return 'Archivo: $fileName';
  }

  @override
  String screensSettingsExportDataLocationLabel(String path) {
    return 'Ubicación: $path';
  }

  @override
  String get screensSettingsExportDataItemsExported => 'Elementos exportados:';

  @override
  String get screensSettingsExportDataShare => 'Compartir';

  @override
  String get screensSettingsExportDataShowFileLocation =>
      'Mostrar ubicación del archivo';

  @override
  String get screensSettingsExportDataLocationTitle =>
      'Ubicación de la exportación';

  @override
  String get screensSettingsExportDataLocationDescription =>
      'El archivo exportado se encuentra en:';

  @override
  String get screensSettingsExportDataNoFileToShare =>
      'No hay archivo para compartir. Exporta tus datos primero.';

  @override
  String get screensSettingsExportDataFileNotFound =>
      'No se encuentra el archivo exportado. Exporta los datos de nuevo.';

  @override
  String screensSettingsExportDataShareFailed(String error) {
    return 'No se pudo compartir el archivo: $error';
  }

  @override
  String screensSettingsExportDataShareText(String fileName) {
    return 'Exportación de datos de PlatePal - $fileName';
  }

  @override
  String get screensSettingsExportDataShareSubject =>
      'Exportación de datos de PlatePal';

  @override
  String screensSettingsExportDataFailedDetail(String error) {
    return 'Error de exportación: $error';
  }

  @override
  String get screensSettingsExportDataSectionFailed =>
      'No se pudieron exportar los datos seleccionados. No se creó ningún archivo. Inténtalo de nuevo.';

  @override
  String get screensSettingsExportDataWriteFailed =>
      'No se pudo guardar el archivo de exportación. Inténtalo de nuevo.';

  @override
  String get screensSettingsExportDataShareProblem =>
      'No se pudo compartir el archivo. Inténtalo de nuevo.';

  @override
  String get screensSettingsImportDataRestoring =>
      'Restaurando desde la copia de seguridad...';

  @override
  String screensSettingsImportDataProcessingItems(int current, int total) {
    return 'Procesando $current de $total elementos';
  }

  @override
  String screensSettingsImportDataCurrentType(String type) {
    return 'Actual: $type';
  }

  @override
  String get screensSettingsImportDataUndoing =>
      'Deshaciendo la última importación...';

  @override
  String get screensSettingsImportDataFileSelection => 'Selección de archivo';

  @override
  String get screensSettingsImportDataRemoveFile =>
      'Quitar el archivo seleccionado';

  @override
  String get screensSettingsImportDataChangeFile => 'Cambiar archivo';

  @override
  String get screensSettingsImportDataSupportedFormats =>
      'Formatos admitidos: JSON, CSV, ZIP (copia completa)';

  @override
  String get screensSettingsImportDataAllDataDescription =>
      'Importar todos los datos del archivo';

  @override
  String get screensSettingsImportDataSkipDescription =>
      'Conservar los datos existentes; omitir los duplicados importados';

  @override
  String get screensSettingsImportDataOverwriteDescription =>
      'Reemplazar los datos existentes con los importados';

  @override
  String get screensSettingsImportDataAdvancedOptions => 'Opciones avanzadas';

  @override
  String get screensSettingsImportDataIssues => 'Problemas de importación';

  @override
  String get screensSettingsImportDataDetailedErrors => 'Errores detallados:';

  @override
  String get screensSettingsImportDataTechnicalDetails =>
      'Detalles del archivo y las filas (pueden aparecer en inglés):';

  @override
  String get screensSettingsImportDataResults => 'Resultados de la importación';

  @override
  String get screensSettingsImportDataPartialResults =>
      'Importación completada con elementos omitidos';

  @override
  String screensSettingsImportDataImportedSkipped(int imported, int skipped) {
    return 'Importados: $imported; omitidos: $skipped';
  }

  @override
  String get screensSettingsImportDataShowReasons => 'Mostrar motivos';

  @override
  String screensSettingsImportDataMoreReasons(int count) {
    return '…y $count más';
  }

  @override
  String screensSettingsImportDataFailedSection(String section) {
    return 'Sección fallida: $section';
  }

  @override
  String get screensSettingsImportDataConfirmTitle => 'Confirmar importación';

  @override
  String get screensSettingsImportDataSelectedSections =>
      'Secciones seleccionadas:';

  @override
  String screensSettingsImportDataDuplicatesLabel(String strategy) {
    return 'Duplicados: $strategy';
  }

  @override
  String get screensSettingsImportDataConfirmAction => 'Importar';

  @override
  String get screensSettingsImportDataBackupFailedTitle =>
      'Falló la copia de seguridad';

  @override
  String get screensSettingsImportDataBackupFailedDescription =>
      'No se pudo crear la copia de seguridad automática. ¿Continuar con la importación sin copia de seguridad?';

  @override
  String get screensSettingsImportDataContinueWithoutBackup =>
      'Continuar sin copia de seguridad';

  @override
  String screensSettingsImportDataFileSelectionFailed(String error) {
    return 'Error al seleccionar el archivo: $error';
  }

  @override
  String screensSettingsImportDataCompletedWithErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importación completada con $count errores',
      one: 'Importación completada con 1 error',
    );
    return '$_temp0';
  }

  @override
  String screensSettingsImportDataFailedDetail(String error) {
    return 'Error de importación: $error';
  }

  @override
  String get screensSettingsImportDataBackupAvailable =>
      'Copia de seguridad disponible';

  @override
  String get screensSettingsImportDataBackupAvailableDescription =>
      'Hay una copia de seguridad de tu última importación.';

  @override
  String screensSettingsImportDataBackupCreated(String date) {
    return 'Creada: $date';
  }

  @override
  String screensSettingsImportDataBackupSize(String size) {
    return 'Tamaño: $size KB';
  }

  @override
  String get screensSettingsImportDataUndoLastImport =>
      'Deshacer última importación';

  @override
  String screensSettingsImportDataMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count minutos',
      one: 'hace 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String screensSettingsImportDataHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count horas',
      one: 'hace 1 hora',
    );
    return '$_temp0';
  }

  @override
  String screensSettingsImportDataDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get screensSettingsImportDataRestoreTitle =>
      'Restaurar desde la copia de seguridad';

  @override
  String get screensSettingsImportDataRestoreWarning =>
      'Esto restaurará los datos al estado anterior a la última importación. Se perderán todos los cambios realizados desde entonces. ¿Quieres continuar?';

  @override
  String get screensSettingsImportDataRestoreAction => 'Restaurar';

  @override
  String get screensSettingsImportDataRestoreSuccess =>
      '¡Restauración completada desde la copia de seguridad!';

  @override
  String screensSettingsImportDataRestoreFailedDetail(String error) {
    return 'Error de restauración: $error';
  }

  @override
  String get screensSettingsImportDataFileMissing =>
      'No se encontró el archivo. Selecciónalo de nuevo.';

  @override
  String screensSettingsImportDataFileTooLarge(int maxSize) {
    return 'El archivo es demasiado grande. Selecciona uno de hasta $maxSize MB.';
  }

  @override
  String get screensSettingsImportDataInvalidJson =>
      'El archivo no contiene JSON válido. Revísalo e inténtalo de nuevo.';

  @override
  String get screensSettingsImportDataUnsupportedFormat =>
      'Formato de archivo no admitido. Selecciona un archivo JSON, CSV o ZIP.';

  @override
  String get screensSettingsImportDataInvalidData =>
      'El archivo contiene datos no válidos. Revisa los detalles e inténtalo de nuevo.';

  @override
  String get screensSettingsImportDataFileSelectionProblem =>
      'No se pudo seleccionar un archivo. Inténtalo de nuevo.';

  @override
  String get screensSettingsImportDataBackupMissing =>
      'No se encontró ninguna copia de seguridad para restaurar.';

  @override
  String get screensSettingsImportDataBackupUnreadable =>
      'No se pudo leer la copia de seguridad. No se modificaron los datos.';

  @override
  String get screensSettingsImportDataSnapshotFailed =>
      'No se pudieron proteger tus datos actuales. No se modificaron los datos.';

  @override
  String get screensSettingsImportDataRestoreProblem =>
      'No se pudo restaurar la copia de seguridad. Comprueba tus datos antes de reintentar.';

  @override
  String get screensSettingsImportDataRestoreRolledBack =>
      'La restauración falló, pero tus datos anteriores no se modificaron.';

  @override
  String screensSettingsImportDataRestoreCopySaved(String path) {
    return 'La restauración falló y tus datos anteriores pueden estar incompletos. Hay una copia de recuperación en $path.';
  }

  @override
  String get screensSettingsImportProfileCompletionActivityLevel =>
      'Nivel de Actividad';

  @override
  String get screensSettingsImportProfileCompletionAge => 'Edad';

  @override
  String get screensSettingsImportProfileCompletionAgeRange =>
      'La edad debe estar entre 13 y 120';

  @override
  String get screensSettingsImportProfileCompletionBuildMuscle =>
      'Construir Músculo';

  @override
  String get screensSettingsImportProfileCompletionExtraActive =>
      'Extremadamente Activo';

  @override
  String get screensSettingsImportProfileCompletionFemale => 'Femenino';

  @override
  String get screensSettingsImportProfileCompletionFitnessGoal =>
      'Objetivo de Fitness';

  @override
  String get screensSettingsImportProfileCompletionGainWeight => 'Ganar Peso';

  @override
  String get screensSettingsImportProfileCompletionGender => 'Género';

  @override
  String get screensSettingsImportProfileCompletionHeight => 'Altura';

  @override
  String get screensSettingsImportProfileCompletionHeightRange =>
      'La altura debe estar entre 100-250 cm';

  @override
  String get screensSettingsImportProfileCompletionImperial =>
      'Imperial (lb, ft)';

  @override
  String get screensSettingsImportProfileCompletionLightlyActive =>
      'Ligeramente Activo';

  @override
  String get screensSettingsImportProfileCompletionLoseWeight => 'Perder Peso';

  @override
  String get screensSettingsImportProfileCompletionMaintainWeight =>
      'Mantener Peso';

  @override
  String get screensSettingsImportProfileCompletionMale => 'Masculino';

  @override
  String get screensSettingsImportProfileCompletionMetric => 'Métrico (kg, cm)';

  @override
  String get screensSettingsImportProfileCompletionModeratelyActive =>
      'Moderadamente Activo';

  @override
  String get screensSettingsImportProfileCompletionName => 'Nombre';

  @override
  String get screensSettingsImportProfileCompletionOther => 'Otro';

  @override
  String get screensSettingsImportProfileCompletionPersonalInformation =>
      'Información Personal';

  @override
  String get screensSettingsImportProfileCompletionPreferences =>
      'Preferencias';

  @override
  String get screensSettingsImportProfileCompletionSedentary => 'Sedentario';

  @override
  String get screensSettingsImportProfileCompletionUnitSystem =>
      'Sistema de Unidades';

  @override
  String get screensSettingsImportProfileCompletionVeryActive => 'Muy Activo';

  @override
  String get screensSettingsImportProfileCompletionWeight => 'Peso';

  @override
  String get screensSettingsImportProfileCompletionWeightRange =>
      'El peso debe estar entre 30-300 kg';

  @override
  String get screensSettingsMacroCustomizationDiscardChanges =>
      'Descartar Cambios';

  @override
  String get screensSettingsMacroCustomizationMacroCustomization =>
      'Personalización de Macros';

  @override
  String get screensSettingsMacroCustomizationMacroCustomizationInfo =>
      'Personaliza tus objetivos de macros. Todos los porcentajes deben sumar 100%.';

  @override
  String get screensSettingsMacroCustomizationMacroTargetsUpdated =>
      'Objetivos de macros actualizados exitosamente';

  @override
  String get screensSettingsMacroCustomizationResetToDefaults =>
      'Restablecer por Defecto';

  @override
  String get screensSettingsMacroCustomizationSaveChanges => 'Guardar Cambios';

  @override
  String get screensSettingsMacroCustomizationUnsavedChanges =>
      'Cambios No Guardados';

  @override
  String get screensSettingsMacroCustomizationUnsavedChangesMessage =>
      'Tienes cambios no guardados. ¿Quieres guardarlos antes de salir?';

  @override
  String get screensSettingsProfileSettingsAnalyzeTargets =>
      'Analizar Objetivos';

  @override
  String get screensSettingsProfileSettingsBmi => 'IMC';

  @override
  String get screensSettingsProfileSettingsConnectToHealth =>
      'Conectar con Salud';

  @override
  String get screensSettingsProfileSettingsDangerZone => 'Zona de Peligro';

  @override
  String get screensSettingsProfileSettingsDisconnectHealth =>
      'Desconectar Salud';

  @override
  String get screensSettingsProfileSettingsFitnessGoals =>
      'Objetivos de Fitness';

  @override
  String get screensSettingsProfileSettingsHealthConnected =>
      'Datos de salud conectados';

  @override
  String get screensSettingsProfileSettingsHealthDataSync =>
      'Sincronización de Datos de Salud';

  @override
  String get screensSettingsProfileSettingsHealthDisconnected =>
      'Datos de salud no conectados';

  @override
  String get screensSettingsProfileSettingsHealthNotAvailable =>
      'Datos de Salud No Disponibles';

  @override
  String get screensSettingsProfileSettingsHealthNotAvailableMessage =>
      'Los datos de salud no están disponibles en este dispositivo. Asegúrate de tener Health Connect (Android) o la app Salud (iOS) instalada y configurada.';

  @override
  String get screensSettingsProfileSettingsHealthPermissionDenied =>
      'Permiso de Salud Denegado';

  @override
  String get screensSettingsProfileSettingsHealthPermissionDeniedMessage =>
      'Para sincronizar tus datos de salud, PlatePal necesita acceso a tu información de salud. Puedes otorgar permisos en la configuración de tu teléfono.';

  @override
  String get screensSettingsProfileSettingsHealthSyncFailed =>
      'Error al sincronizar datos de salud';

  @override
  String get screensSettingsProfileSettingsHealthSyncSuccess =>
      'Datos de salud sincronizados exitosamente';

  @override
  String get screensSettingsProfileSettingsProfileSettings =>
      'Configuración de Perfil';

  @override
  String get screensSettingsProfileSettingsProfileUpdated =>
      'Perfil actualizado exitosamente';

  @override
  String get screensSettingsProfileSettingsResetApp => 'Restablecer App';

  @override
  String get screensSettingsProfileSettingsResetAppCancel => 'Cancelar';

  @override
  String get screensSettingsProfileSettingsResetAppConfirm =>
      'Sí, Eliminar Todo';

  @override
  String get screensSettingsProfileSettingsResetAppDescription =>
      'Esto eliminará permanentemente TODOS tus datos incluyendo:\n\n• Tu información de perfil\n• Todos los registros de comidas y datos nutricionales\n• Todas las preferencias y configuraciones\n• Toda la información almacenada\n\nEsta acción no se puede deshacer. ¿Estás seguro de que quieres continuar?';

  @override
  String get screensSettingsProfileSettingsResetAppError =>
      'Error al restablecer los datos de la aplicación';

  @override
  String get screensSettingsProfileSettingsResetAppSuccess =>
      'Los datos de la aplicación se han restablecido exitosamente';

  @override
  String get screensSettingsProfileSettingsResetAppTitle =>
      'Restablecer Datos de la Aplicación';

  @override
  String get screensSettingsProfileSettingsSyncHealthData =>
      'Sincronizar Datos de Salud';

  @override
  String get screensSettingsProfileSettingsTargetWeight => 'Peso Objetivo';

  @override
  String get screensSettingsStatisticsAllTime => 'Todo el Tiempo';

  @override
  String get screensSettingsStatisticsBmiHistory => 'Historial de IMC';

  @override
  String get screensSettingsStatisticsBmiNormal => 'Normal';

  @override
  String get screensSettingsStatisticsBmiObese => 'Obeso';

  @override
  String get screensSettingsStatisticsBmiOverweight => 'Sobrepeso';

  @override
  String get screensSettingsStatisticsBmiStatsTip =>
      'El Índice de Masa Corporal (IMC) se calcula a partir de tus medidas de peso y altura.';

  @override
  String get screensSettingsStatisticsBmiUnderweight => 'Bajo peso';

  @override
  String get screensSettingsStatisticsBodyFat => 'Grasa Corporal';

  @override
  String get screensSettingsStatisticsBodyFatHistory =>
      'Historial de Grasa Corporal';

  @override
  String get screensSettingsStatisticsBodyFatStatsTip =>
      'El porcentaje de grasa corporal ayuda a rastrear tu composición corporal más allá del peso.';

  @override
  String get screensSettingsStatisticsBulking => 'Volumen';

  @override
  String get screensSettingsStatisticsCalorieBalanceTip =>
      'Rastrea tu balance calórico real usando datos de salud. Verde = mantenimiento, Azul = déficit, Naranja = superávit.';

  @override
  String get screensSettingsStatisticsCalorieBalanceTitle =>
      'Balance Calórico (Ingesta vs Gasto)';

  @override
  String get screensSettingsStatisticsCalorieIntakeHistory =>
      'Ingesta de Calorías vs Mantenimiento';

  @override
  String get screensSettingsStatisticsCalorieStatsTip =>
      'Compara tu ingesta diaria de calorías con tus calorías de mantenimiento. Verde indica mantenimiento, azul es fase de corte, naranja es fase de volumen.';

  @override
  String get screensSettingsStatisticsCannotCalculateBmiFromData =>
      'No se puede calcular el IMC con los datos disponibles';

  @override
  String get screensSettingsStatisticsCutting => 'Corte';

  @override
  String get screensSettingsStatisticsErrorLoadingData =>
      'Error al cargar datos';

  @override
  String get screensSettingsStatisticsLoadFailedHint =>
      'No se pudieron cargar las estadísticas. Inténtalo de nuevo.';

  @override
  String get screensSettingsStatisticsEstimatedBalance => 'Balance Estimado';

  @override
  String get screensSettingsStatisticsExtremeDeficitWarning =>
      'Advertencia: Los déficits calóricos extremos frecuentes pueden ralentizar el metabolismo y causar pérdida muscular.';

  @override
  String get screensSettingsStatisticsGenerateTestData =>
      'Generar Datos de Prueba';

  @override
  String get screensSettingsStatisticsHealthDataActive =>
      'Usando los datos de tu aplicación de salud para proporcionar un análisis más preciso de déficit/superávit.';

  @override
  String screensSettingsStatisticsHealthDataAlert(String days) {
    return 'Alerta de Datos de Salud: $days día(s) con déficits calóricos muy grandes (>1000 cal) basados en el gasto real.';
  }

  @override
  String get screensSettingsStatisticsHealthDataInactive =>
      'Activa la sincronización de datos de salud en Configuración de Perfil para un análisis más preciso.';

  @override
  String get screensSettingsStatisticsHealthDataIntegration =>
      'Integración de Datos de Salud';

  @override
  String screensSettingsStatisticsInconsistentDeficitWarning(String variance) {
    return 'Advertencia: Tu déficit calórico varía significativamente día a día (varianza: $variance cal). Considera una ingesta más consistente.';
  }

  @override
  String get screensSettingsStatisticsLastMonth => 'Último Mes';

  @override
  String get screensSettingsStatisticsLastSixMonths => 'Últimos 6 Meses';

  @override
  String get screensSettingsStatisticsLastThreeMonths => 'Últimos 3 Meses';

  @override
  String get screensSettingsStatisticsLastWeek => 'Última Semana';

  @override
  String get screensSettingsStatisticsLastYear => 'Último Año';

  @override
  String get screensSettingsStatisticsMaintenance => 'Mantenimiento';

  @override
  String get screensSettingsStatisticsNoBmiDataAvailable =>
      'No hay datos de IMC disponibles';

  @override
  String get screensSettingsStatisticsNoBodyFatDataAvailable =>
      'No hay datos de grasa corporal disponibles';

  @override
  String get screensSettingsStatisticsNoCalorieDataAvailable =>
      'No hay datos de calorías disponibles';

  @override
  String get screensSettingsStatisticsNotEnoughDataTitle =>
      'No Hay Suficientes Datos';

  @override
  String get screensSettingsStatisticsNoWeightDataAvailable =>
      'No hay datos de peso disponibles';

  @override
  String get screensSettingsStatisticsPhaseAnalysis => 'Análisis de Fase';

  @override
  String get screensSettingsStatisticsRealData => 'Datos Reales';

  @override
  String get screensSettingsStatisticsRefresh => 'Actualizar';

  @override
  String get screensSettingsStatisticsStatistics => 'Estadísticas';

  @override
  String get screensSettingsStatisticsStatisticsEmptyDescription =>
      'Necesito unos días más para el gráfico: al menos 4 registros de peso. Vuelve pronto.';

  @override
  String get screensSettingsStatisticsTestDataDescription =>
      'Para fines de demostración, puedes generar datos de muestra para ver cómo se ven las estadísticas.';

  @override
  String get screensSettingsStatisticsTimeRange => 'Rango de Tiempo';

  @override
  String get screensSettingsStatisticsTryAgain => 'Intentar de Nuevo';

  @override
  String get screensSettingsStatisticsUpdateMetricsNow =>
      'Actualizar Métricas Ahora';

  @override
  String screensSettingsStatisticsVeryHighCalorieNotice(String days) {
    return 'Aviso: $days día(s) con ingesta calórica muy alta (>1000 cal por encima del mantenimiento).';
  }

  @override
  String screensSettingsStatisticsVeryLowCalorieWarning(String days) {
    return 'Advertencia: $days día(s) con ingesta calórica extremadamente baja (<1000 cal). Esto puede ser poco saludable.';
  }

  @override
  String get screensSettingsStatisticsVsExpenditure => 'vs gasto';

  @override
  String get screensSettingsStatisticsWeeklyAverage => 'Promedio Semanal';

  @override
  String get screensSettingsStatisticsWeightHistory => 'Historial de Peso';

  @override
  String get screensSettingsStatisticsWeightStatsTip =>
      'El gráfico muestra el peso promedio semanal para tener en cuenta las fluctuaciones diarias debido al peso del agua.';

  @override
  String utilsLinkHandlerCouldNotOpenUrl(String url) {
    return 'No se pudo abrir $url';
  }

  @override
  String get utilsLinkHandlerNotAvailable => 'No disponible';

  @override
  String get utilsLinkHandlerOpeningLink =>
      'Abriendo página de Buy Me Creatine...';

  @override
  String get screensSettingsIndustrialSystemInfo =>
      'INFORMACIÓN DEL SISTEMA //';

  @override
  String get screensSettingsIndustrialProjectSchematics =>
      'ESQUEMÁTICOS DEL PROYECTO';

  @override
  String get screensSettingsIndustrialNetworkLinks => 'ENLACES_DE_RED';

  @override
  String get screensSettingsIndustrialNetworkOperatives => 'OPERATIVOS_DE_RED';

  @override
  String get screensSettingsIndustrialSourceRepository => 'REPOSITORIO_FUENTE';

  @override
  String get screensSettingsIndustrialOfficialDomain => 'DOMINIO_OFICIAL';

  @override
  String get screensSettingsIndustrialWantToContribute =>
      '¿QUIERES CONTRIBUIR?';

  @override
  String get screensSettingsIndustrialSourceCode => 'CÓDIGO_FUENTE';

  @override
  String screensSettingsIndustrialStableBuild(Object version) {
    return 'VERSIÓN_ESTABLE_$version';
  }

  @override
  String get screensSettingsContributorsHansRole =>
      'Copiloto de IA y Hacker Residente';

  @override
  String get screensSettingsContributorsHansDesc =>
      'Automatizando el esfuerzo y manteniendo la telemetría nítida. Arquitecto de ciber-minimalismo.';

  @override
  String get screensSettingsContributorsMrLappesRole =>
      'Creador y Desarrollador';

  @override
  String get screensSettingsContributorsMrLappesDesc =>
      'Creó PlatePal Tracker con la visión de hacer una aplicación de nutrición gratuita y centrada en la privacidad para todos.';

  @override
  String get screensSettingsHealthSettingsTitle => 'HEALTH CONNECT //';

  @override
  String get screensSettingsHealthSettingsConnected => 'Conectado';

  @override
  String get screensSettingsHealthSettingsNotConnected => 'No conectado';

  @override
  String screensSettingsHealthSettingsLastSynced(String time) {
    return 'Última sincronización: $time';
  }

  @override
  String get screensSettingsHealthSettingsNotAvailableOnDevice =>
      'Health Connect no está disponible en este dispositivo.';

  @override
  String get screensSettingsHealthSettingsDisconnectTitle =>
      'Desconectar Health';

  @override
  String get screensSettingsHealthSettingsDisconnectMessage =>
      'Se dejan de leer las calorías gastadas y de escribir comidas, se borra la copia de calorías gastadas guardada en PlatePal y se retira el permiso. Los datos que ya están en Health Connect o Apple Health no se borran.';

  @override
  String get screensSettingsHealthSettingsDisconnect => 'Desconectar';

  @override
  String get screensSettingsHealthSettingsDataOverview => 'RESUMEN DE DATOS';

  @override
  String get screensSettingsHealthSettingsTodaysBurned => 'Quemadas hoy';

  @override
  String get screensSettingsHealthSettingsNoDataYet => 'Sin datos aún';

  @override
  String screensSettingsHealthSettingsDaysCached(int count) {
    return '$count días de datos en caché';
  }

  @override
  String get screensSettingsHealthSettingsSyncControls =>
      'CONTROLES DE SINCRONIZACIÓN';

  @override
  String get screensSettingsHealthSettingsSyncDescription =>
      'Obtiene los últimos datos de calorías quemadas de Health Connect de los últimos 7 días.';

  @override
  String get screensSettingsHealthSettingsOpenHealthConnect =>
      'Abrir Health Connect';

  @override
  String get screensSettingsHealthSettingsWriteBehavior =>
      'COMPORTAMIENTO DE ESCRITURA';

  @override
  String get screensSettingsHealthSettingsWriteMeals =>
      'Escribir comidas en Health Connect';

  @override
  String get screensSettingsHealthSettingsWriteMealsDescription =>
      'Registrar nutrición automáticamente al guardar una comida';

  @override
  String get screensSettingsHealthSettingsTargetAnalysis =>
      'ANÁLISIS DE OBJETIVOS';

  @override
  String get screensSettingsHealthSettingsTargetAnalysisDescription =>
      'Compare su gasto calórico de Health Connect con sus objetivos calóricos actuales para ver si se necesitan ajustes.';

  @override
  String get screensSettingsHealthSettingsCurrentTarget => 'Objetivo actual';

  @override
  String get screensSettingsHealthSettingsAvgExpenditure => 'Gasto promedio';

  @override
  String get screensSettingsHealthSettingsSuggestedTarget =>
      'Objetivo sugerido';

  @override
  String get screensSettingsHealthSettingsDaysAnalyzed => 'Días analizados';

  @override
  String get screensSettingsHealthSettingsApply => 'Aplicar';

  @override
  String screensSettingsHealthSettingsCalorieTargetUpdated(String target) {
    return 'Objetivo calórico actualizado a $target kcal';
  }

  @override
  String get screensSettingsHealthSettingsCalorieTargetUpdateFailed =>
      'Error al actualizar el objetivo calórico';

  @override
  String screensSettingsHealthSettingsAnalysisFailed(String error) {
    return 'Análisis fallido: $error';
  }

  @override
  String get screensSettingsHealthSettingsAboutHealthConnect =>
      'ACERCA DE HEALTH CONNECT';

  @override
  String get screensSettingsHealthSettingsAboutDescription =>
      'Conecta PlatePal a Health Connect (Google Fit) para:';

  @override
  String get screensSettingsHealthSettingsFeatureReadCalories =>
      'Leer las calorías reales quemadas del seguimiento de actividad';

  @override
  String get screensSettingsHealthSettingsFeatureWriteMeals =>
      'Escribir automáticamente datos de nutrición en Health Connect';

  @override
  String get screensSettingsHealthSettingsFeatureNetBalance =>
      'Ver el balance calórico neto preciso (consumidas vs quemadas)';

  @override
  String get screensSettingsHealthSettingsFeatureRecommendations =>
      'Obtener recomendaciones de objetivos calóricos basadas en gasto real';

  @override
  String get screensSettingsHealthSettingsAboutNote =>
      'Cuando está conectado, Health Connect se convierte en la única fuente de verdad para las calorías quemadas — sin valores estimados.';

  @override
  String get screensSettingsHealthSettingsJustNow => 'Ahora mismo';

  @override
  String screensSettingsHealthSettingsMinutesAgo(int minutes) {
    return 'hace $minutes min';
  }

  @override
  String screensSettingsHealthSettingsHoursAgo(int hours) {
    return 'hace $hours h';
  }

  @override
  String screensSettingsHealthSettingsDaysAgo(int days) {
    return 'hace $days d';
  }

  @override
  String get screensMenuHealthAndFitness => 'Salud y Fitness';

  @override
  String get screensMenuHealthConnect => 'HEALTH CONNECT';

  @override
  String get screensMenuHealthConnectedSubtitle =>
      'Conectado — sincronizando con Google Fit';

  @override
  String get screensMenuHealthDisconnectedSubtitle =>
      'Sincronizar con Google Fit y Health Connect';

  @override
  String componentsCalendarMacroSummaryBurned(String calories) {
    return '$calories quemadas';
  }

  @override
  String componentsCalendarMacroSummaryNetCalories(String value) {
    return 'Neto: $value';
  }

  @override
  String get componentsCalendarMacroSummaryNoBurnData =>
      'Sin datos de gasto para este día';

  @override
  String get screensCalendarHealthDeleteWarning =>
      'La entrada de nutrición en Health Connect no se eliminará. Puede eliminarla manualmente en la aplicación Health Connect.';

  @override
  String get screensSettingsProfileSettingsManageHealthConnect =>
      'Gestionar Health Connect';

  @override
  String screensSettingsProfileSettingsLastSynced(String time) {
    return 'Última sincronización: $time';
  }

  @override
  String get servicesChatAgentFallbackParsing =>
      'Me disculpo, pero tengo problemas para procesar tu solicitud. ¿Podrías reformularla?';

  @override
  String get servicesChatAgentFallbackCritical =>
      'Estoy experimentando dificultades técnicas. Por favor, inténtalo de nuevo en unos momentos.';

  @override
  String get servicesChatAgentFallbackNetwork =>
      'Tengo problemas para conectarme. Por favor, comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get servicesChatAgentFallbackContext =>
      'Tu solicitud contiene mucha información. ¿Podrías dividirla en preguntas más pequeñas?';

  @override
  String get servicesChatAgentFallbackGeneric =>
      'Me disculpo, pero encontré un problema inesperado. Por favor, inténtalo de nuevo.';

  @override
  String get servicesChatAgentFallbackGenerateResponse =>
      'Me disculpo, pero encontré un problema al generar una respuesta. Por favor, inténtalo de nuevo.';

  @override
  String get servicesChatAgentFallbackTemporaryIssue =>
      'Encontré un problema temporal al procesar tu solicitud. Por favor, inténtalo de nuevo.';

  @override
  String get servicesChatAgentFallbackRephrase =>
      'Me disculpo, pero tengo dificultades con esa solicitud. ¿Podrías reformularla?';

  @override
  String get servicesChatAgentFallbackDishInfo =>
      'Aquí está la información del plato:';

  @override
  String get servicesChatAgentFallbackNoResponse =>
      'No se encontró texto de respuesta.';

  @override
  String get servicesChatAgentFallbackFormatting =>
      'No pude procesar mi respuesta. Inténtalo de nuevo.';

  @override
  String get screensDishCreateImage => 'Imagen';

  @override
  String get screensDishCreateNoImageSelected =>
      'No se ha seleccionado ninguna imagen';

  @override
  String get screensDishCreateChangeImage => 'Cambiar imagen';

  @override
  String get screensDishCreateAddImage => 'Añadir imagen';

  @override
  String get screensDishCreateConfirmDiscardChanges =>
      '¿Descartar los cambios sin guardar?';

  @override
  String get screensDishCreateProteinAbbreviation => 'P';

  @override
  String get screensDishCreateCarbsAbbreviation => 'C';

  @override
  String get screensDishCreateFatAbbreviation => 'G';

  @override
  String get componentsDishesDishFormIngredientFormModalUnit => 'Unidad';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionPerPiece =>
      'Valores nutricionales por pieza';

  @override
  String get componentsDishesDishFormIngredientFormModalNutritionPerSlice =>
      'Valores nutricionales por rebanada';

  @override
  String
  get componentsDishesDishFormIngredientFormModalProductInformationLoaded =>
      'Datos del producto cargados. Ajusta la cantidad y guarda.';

  @override
  String
  get componentsDishesDishFormSmartNutritionCardRecalculateFromIngredients =>
      'Recalcular a partir de los ingredientes';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighProtein =>
      'Alto en proteínas';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighCarb =>
      'Alto en carbohidratos';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighFat =>
      'Alto en grasas';

  @override
  String get componentsDishesDishFormSmartNutritionCardWellBalanced =>
      'Bien equilibrado';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighProteinFeedback =>
      '¡Excelente! Su alto contenido de proteínas favorece el desarrollo muscular y la saciedad.';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighCarbFeedback =>
      '¡Una buena fuente de energía! Ideal antes de entrenar o en días de mucha actividad.';

  @override
  String get componentsDishesDishFormSmartNutritionCardHighFatFeedback =>
      'Alto contenido de grasas. Disfrútalo con moderación y acompáñalo con comidas equilibradas.';

  @override
  String get componentsDishesDishFormSmartNutritionCardBalancedFeedback =>
      '¡Muy equilibrado! Este plato aporta una combinación variada de nutrientes.';

  @override
  String get componentsDishesDishFormSmartNutritionCardUnbalancedFeedback =>
      'Introduce los valores nutricionales para ver el análisis y las recomendaciones.';

  @override
  String get screensSettingsProfileSettingsPhysicalStats => 'Datos físicos';

  @override
  String get screensSettingsProfileSettingsOptional => 'Opcional';

  @override
  String get screensSettingsProfileSettingsNameHint => 'Introduce tu nombre';

  @override
  String get screensSettingsProfileSettingsCustomizeMacroRatios =>
      'Personalizar proporciones de macronutrientes';

  @override
  String get screensSettingsProfileSettingsImperialHeightRange =>
      'La altura debe estar entre 39 y 98 pulgadas';

  @override
  String get screensSettingsProfileSettingsImperialWeightRange =>
      'El peso debe estar entre 66 y 660 lb';

  @override
  String get screensSettingsProfileSettingsValidNumber =>
      'Introduce un número válido';

  @override
  String get screensSettingsProfileSettingsBodyFatRange =>
      'La grasa corporal debe estar entre el 3 % y el 50 %';

  @override
  String get screensSettingsProfileSettingsBaseMetabolicRate =>
      'Tasa metabólica basal';

  @override
  String get screensSettingsProfileSettingsTotalDailyEnergy =>
      'Gasto energético diario total';

  @override
  String get screensSettingsProfileSettingsResettingAppData =>
      'Restableciendo los datos de la aplicación...';

  @override
  String screensSettingsProfileSettingsLoadFailed(String error) {
    return 'No se pudieron cargar los datos del perfil: $error';
  }

  @override
  String screensSettingsProfileSettingsUpdateFailed(String error) {
    return 'No se pudo actualizar el perfil: $error';
  }

  @override
  String screensSettingsMacroCustomizationDailyCalories(String calories) {
    return 'Calorías diarias: $calories kcal';
  }

  @override
  String get screensSettingsMacroCustomizationMacroRatios =>
      'Proporciones de macronutrientes';

  @override
  String get screensSettingsMacroCustomizationFiberTarget =>
      'Objetivo de fibra';

  @override
  String get screensSettingsMacroCustomizationTargetPreview =>
      'Vista previa del objetivo';

  @override
  String get screensSettingsMacroCustomizationQuickPresets => 'Ajustes rápidos';

  @override
  String screensSettingsMacroCustomizationTotalRatio(String value) {
    return 'Total: $value %';
  }

  @override
  String screensSettingsMacroCustomizationPinMacro(String macro) {
    return 'Fijar $macro';
  }

  @override
  String screensSettingsMacroCustomizationUnpinMacro(String macro) {
    return 'Desfijar $macro';
  }

  @override
  String get screensSettingsMacroCustomizationPinnedValue =>
      'Fijado: valor bloqueado';

  @override
  String get screensSettingsMacroCustomizationTooManyPins =>
      'No se puede ajustar: hay demasiados valores fijados';

  @override
  String screensSettingsMacroCustomizationFiberTotal(String grams) {
    return '$grams g en total';
  }

  @override
  String screensSettingsMacroCustomizationFiberPer1000Calories(String grams) {
    return '$grams g por cada 1000 calorías';
  }

  @override
  String get screensSettingsMacroCustomizationFiberGuidance =>
      'Recomendación: 14 g por cada 1000 calorías (guía de la FDA). Intervalo: 5-35 g por cada 1000 calorías';

  @override
  String get screensSettingsMacroCustomizationDailyMacroTargets =>
      'Objetivos diarios de macronutrientes';

  @override
  String get screensSettingsMacroCustomizationPresetDescription =>
      'Elige una distribución habitual de macronutrientes';

  @override
  String get screensSettingsMacroCustomizationBalancedPreset =>
      'Equilibrado (30P / 40C / 30G)';

  @override
  String get screensSettingsMacroCustomizationHighProteinPreset =>
      'Alto en proteínas (40P / 30C / 30G)';

  @override
  String get screensSettingsMacroCustomizationProfileNotFound =>
      'No se encontró el perfil. Configura tu perfil.';

  @override
  String screensSettingsMacroCustomizationLoadFailed(String error) {
    return 'No se pudo cargar el perfil: $error';
  }

  @override
  String screensSettingsMacroCustomizationSaveFailed(String error) {
    return 'No se pudieron guardar los objetivos de macronutrientes: $error';
  }

  @override
  String get screensSettingsStatisticsProfileNotFound =>
      'No se encontró el perfil de usuario';

  @override
  String screensSettingsStatisticsTestDataFailed(String error) {
    return 'No se pudieron generar los datos de prueba: $error';
  }

  @override
  String screensSettingsStatisticsPhaseDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '($_temp0)';
  }

  @override
  String screensSettingsStatisticsCalPerDay(String value) {
    return '$value calorías/día';
  }

  @override
  String screensSettingsStatisticsCalValue(String value) {
    return '$value calorías';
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
      other: 'días',
      one: 'día',
    );
    return 'Cobertura de datos del gasto calórico: $percent% ($healthDays/$totalDays $_temp0)';
  }

  @override
  String get screensSettingsStatisticsActualBalance => 'Balance real';

  @override
  String screensSettingsStatisticsChartSummary(
    String chart,
    int count,
    String minimum,
    String maximum,
  ) {
    return 'Gráfico de $chart: $count puntos, escala de $minimum a $maximum';
  }

  @override
  String get screensSettingsHealthSettingsAnalysisProfileNotFound =>
      'No se encontró el perfil de usuario';

  @override
  String get screensSettingsHealthSettingsAnalysisNoData =>
      'No hay datos de gasto calórico disponibles para el análisis';

  @override
  String get screensSettingsHealthSettingsAnalysisIncreaseIntake =>
      'Tu gasto calórico es mucho mayor de lo que indica tu objetivo actual. Considera aumentar la ingesta de calorías.';

  @override
  String get screensSettingsHealthSettingsAnalysisDecreaseIntake =>
      'Tu gasto calórico es menor de lo que indica tu objetivo actual. Considera ajustar la ingesta de calorías o aumentar la actividad.';

  @override
  String get screensSettingsHealthSettingsAnalysisOnTarget =>
      'Tus objetivos calóricos actuales parecen adecuados para tu nivel de actividad.';

  @override
  String screensSettingsHealthSettingsAnalysisError(String error) {
    return 'Se produjo un error durante el análisis: $error';
  }

  @override
  String get servicesChatAgentThinking =>
      'Analizando tu solicitud y planificando cómo proceder...';

  @override
  String get servicesChatAgentThinkingDetail =>
      'Desglosando tu solicitud para decidir el mejor enfoque';

  @override
  String get servicesChatAgentContext =>
      'Reuniendo contexto y datos relevantes...';

  @override
  String get servicesChatAgentContextDetail =>
      'Recopilando tu perfil, preferencias e historial de comidas';

  @override
  String get servicesChatAgentResponse =>
      'Preparando una respuesta personalizada...';

  @override
  String get servicesChatAgentResponseDetail =>
      'Combinando la información para darte una respuesta útil y personalizada';

  @override
  String get servicesChatAgentDish => 'Procesando y analizando platos...';

  @override
  String get servicesChatAgentDishDetail =>
      'Calculando los valores nutricionales, ingredientes y detalles de las comidas';

  @override
  String get servicesChatAgentDishValidation =>
      'Validando y ajustando los platos...';

  @override
  String get servicesChatAgentDishValidationDetail =>
      'Comprobando los valores nutricionales y los ingredientes de los platos';

  @override
  String get servicesChatAgentError => 'Gestionando un error inesperado...';

  @override
  String get servicesChatAgentErrorDetail =>
      'Intentando recuperarse del error y ofrecer una respuesta útil';

  @override
  String get servicesChatAgentVerify =>
      'Verificando que el contexto permita una respuesta óptima...';

  @override
  String get servicesChatAgentVerifyDetail =>
      'Analizando el contexto reunido para ofrecer la mejor respuesta posible';

  @override
  String get servicesChatAgentImage => 'Analizando la imagen que has subido...';

  @override
  String get servicesChatAgentImageDetail =>
      'Identificando alimentos, ingredientes y porciones de tu imagen';

  @override
  String servicesChatAgentUnknownStep(String step) {
    return 'Procesando el paso: $step...';
  }

  @override
  String servicesChatAgentUnknownDetail(String step) {
    return 'Procesando información para el paso: $step';
  }

  @override
  String servicesChatAgentRestart(int attempt) {
    return 'Reiniciando con una estrategia mejorada (intento $attempt/3)...';
  }

  @override
  String servicesChatAgentFailedStep(String step) {
    return 'Se produjo un problema en el paso \"$step\"; intentando recuperarse...';
  }

  @override
  String get componentsChatMessageBubbleErrorAuth =>
      'Tu clave de API fue rechazada o necesitas iniciar sesión en PlatePal AI. Revisa tus ajustes.';

  @override
  String get componentsChatMessageBubbleErrorRateLimit =>
      'Se alcanzó el límite de solicitudes o la cuota de tu proveedor de IA. Espera un momento o revisa tu plan y tu saldo, y vuelve a intentarlo.';

  @override
  String get componentsChatMessageBubbleErrorNetwork =>
      'No se pudo conectar con el proveedor de IA o la solicitud tardó demasiado. Comprueba tu conexión a internet y vuelve a intentarlo.';

  @override
  String get componentsChatMessageBubbleErrorServer =>
      'El proveedor de IA no está disponible en este momento. Vuelve a intentarlo en un momento.';

  @override
  String get componentsChatMessageBubbleErrorKeyUnreadable =>
      'No se pudo leer tu clave de API en este dispositivo. Vuelve a introducirla en los ajustes de la clave de API.';

  @override
  String get componentsChatMessageBubbleErrorUnknown =>
      'No se pudo enviar el mensaje. Vuelve a intentarlo.';

  @override
  String get componentsChatMessageBubbleOpenApiKeySettings =>
      'Ajustes de la clave de API';

  @override
  String get componentsChatMessageBubbleNoteContextIncomplete =>
      'No se pudieron cargar algunos de tus datos; la respuesta puede ser menos personalizada.';

  @override
  String get componentsChatMessageBubbleNoteImageNotAnalyzed =>
      'No se pudo analizar la imagen.';

  @override
  String get screensChatHistoryLoadFailed =>
      'No se pudo cargar parte de tu historial de chat.';

  @override
  String get screensChatHistorySaveFailed =>
      'No se pudo guardar tu historial de chat en este dispositivo.';

  @override
  String get screensChatSettingsFailed =>
      'No se pudieron cargar o guardar los ajustes del chat. Por ahora se usan los valores predeterminados.';

  @override
  String get screensChatProfilesLoadFailed =>
      'No se pudieron cargar los perfiles del chat. Se muestran los predeterminados; tus perfiles guardados no se modificaron.';

  @override
  String get screensChatProfileSaveFailed =>
      'No se pudieron guardar los cambios del perfil.';

  @override
  String get screensChatApiKeyReadFailedTitle =>
      'No se pudo leer tu clave de API';

  @override
  String get screensChatApiKeyReadFailedMessage =>
      'No se pudo acceder a la clave guardada en este dispositivo. Recarga para volver a intentarlo o introdúcela de nuevo en los ajustes de la clave de API.';

  @override
  String get screensSettingsStatisticsPartialLoadFailed =>
      'No se pudieron cargar algunos datos de salud o de calorías, por lo que los gráficos pueden estar incompletos.';

  @override
  String get screensSettingsHealthSettingsLoadDataFailed =>
      'No se pudieron cargar los datos de salud de hoy.';

  @override
  String get screensSettingsHealthSettingsOpenSettingsFailed =>
      'No se pudieron abrir los ajustes de Health Connect.';

  @override
  String get screensCalendarProfileLoadFailed =>
      'No se pudo cargar tu perfil, por eso no se muestran los objetivos diarios.';

  @override
  String get componentsLowCalorieWarningTitle => 'Objetivo calórico muy bajo';

  @override
  String componentsLowCalorieWarningMessage(String calories, String threshold) {
    return 'Un objetivo calórico diario de $calories kcal está por debajo de $threshold kcal. Puede que algo no esté bien: revisa los datos de tu perfil, como peso, altura, edad y nivel de actividad. Una ingesta calórica muy baja solo debe seguirse bajo supervisión médica.';
  }

  @override
  String get screensSettingsProfileSettingsInvalidCalorieTarget =>
      'Con estos datos no se puede calcular un objetivo calórico. Revisa tu peso, altura y edad.';

  @override
  String get screensMenuSupport => 'Ayuda y comentarios';

  @override
  String get screensMenuSendFeedback => 'Enviar comentarios';

  @override
  String get screensMenuSendFeedbackSubtitle =>
      'Escribe un correo al desarrollador';

  @override
  String get screensMenuReportProblem => 'Informar de un problema';

  @override
  String get screensMenuReportProblemSubtitle =>
      'Comparte el registro de diagnóstico con la app que elijas';

  @override
  String get screensMenuClearDiagnosticLog => 'Borrar registro de diagnóstico';

  @override
  String get screensMenuClearDiagnosticLogSubtitle =>
      'Elimina los registros de errores guardados en este dispositivo';

  @override
  String get screensMenuDiagnosticsNote =>
      'No se envía nada automáticamente: los errores se guardan en un breve registro local sin datos personales y solo salen de tu dispositivo si los compartes.';

  @override
  String screensMenuFeedbackSubject(String version) {
    return 'Comentarios sobre PlatePal Tracker (v$version)';
  }

  @override
  String screensMenuNoEmailApp(String email) {
    return 'No se encontró ninguna app de correo. Puedes escribir a $email.';
  }

  @override
  String screensMenuReportProblemSubject(String version) {
    return 'Informe de problema de PlatePal Tracker (v$version)';
  }

  @override
  String screensMenuReportProblemShareText(String email) {
    return 'Registro de diagnóstico de PlatePal Tracker. Contacto del desarrollador: $email';
  }

  @override
  String get screensMenuDiagnosticLogEmpty =>
      'Aún no se ha registrado ningún problema. El registro de diagnóstico está vacío.';

  @override
  String get screensMenuDiagnosticLogShareFailed =>
      'No se pudo compartir el registro de diagnóstico. Inténtalo de nuevo.';

  @override
  String get screensMenuDiagnosticLogCleared =>
      'Registro de diagnóstico borrado.';

  @override
  String get screensMenuDiagnosticLogClearFailed =>
      'No se pudo borrar el registro de diagnóstico. Inténtalo de nuevo.';

  @override
  String get screensPrivacyDiagnosticsTitle =>
      'Registro de diagnóstico y comentarios';

  @override
  String get screensPrivacyDiagnosticsBody =>
      'Si la app sufre un error inesperado, guarda en tu dispositivo un breve registro técnico: la hora, la versión de la app, el tipo de error, un mensaje de error abreviado y la ubicación en el código. Se elimina el texto que pueda contener datos personales, como valores entre comillas, direcciones de correo, claves y medidas, y solo se conservan las últimas 20 entradas. El registro nunca se envía automáticamente. Solo sale de tu dispositivo si eliges «Informar de un problema» y lo compartes con la app que prefieras; «Borrar registro de diagnóstico» en el menú lo elimina. «Enviar comentarios» abre tu app de correo y no se envía nada hasta que tú mismo envíes el correo.';

  @override
  String get screensSettingsImportDataInvalidArchive =>
      'Este archivo ZIP no es una copia de seguridad de PlatePal Tracker.';

  @override
  String get screensSettingsExportDataExportAsZip => 'Copia completa (.zip)';

  @override
  String get screensSettingsExportDataZipDescription =>
      'Datos y fotos de los platos en un solo archivo, para pasar a otro dispositivo';

  @override
  String screensSettingsStatisticsNotEnoughMetrics(int count) {
    return 'Registra tus medidas corporales al menos $count veces para ver este gráfico.';
  }

  @override
  String componentsScannerBarcodeScannerNotFoundMessage(String barcode) {
    return 'El código $barcode aún no está en Open Food Facts. Busca por nombre o introduce el alimento tú mismo.';
  }

  @override
  String get componentsScannerBarcodeScannerSearchByName => 'Buscar por nombre';

  @override
  String get componentsScannerBarcodeScannerEnterManually =>
      'Introducir manualmente';

  @override
  String get componentsScannerBarcodeScannerScanAgain => 'Escanear de nuevo';

  @override
  String componentsDishesDishFormIngredientFormModalBarcode(String barcode) {
    return 'Código de barras: $barcode';
  }

  @override
  String get screensMealsScanBarcode => 'Escanear código de barras';

  @override
  String get screensMealsSearchFood => 'Buscar alimento';

  @override
  String get componentsScannerProductSearchErrorOffline =>
      'Estás sin conexión. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get componentsScannerProductSearchErrorTimeout =>
      'Open Food Facts tardó demasiado en responder. Inténtalo de nuevo.';

  @override
  String get componentsScannerProductSearchErrorServer =>
      'Open Food Facts está saturado o no disponible. Espera un momento e inténtalo de nuevo.';

  @override
  String get componentsModalsLogFoodTitle => 'Registrar comida';

  @override
  String componentsModalsLogFoodForMealType(String mealType) {
    return 'Para $mealType';
  }

  @override
  String get componentsModalsLogFoodFavorites => 'Favoritos';

  @override
  String get componentsModalsLogFoodRecent => 'Recientes';

  @override
  String get componentsModalsLogFoodAllDishes => 'Todos los platos';

  @override
  String get componentsModalsLogFoodQuickAdd => 'Añadido rápido';

  @override
  String get componentsModalsLogFoodSearchOpenFoodFacts =>
      'Buscar en Open Food Facts';

  @override
  String get componentsModalsQuickAddCalories => 'Calorías (kcal)';

  @override
  String get componentsModalsQuickAddCaloriesRequired =>
      'Introduce las calorías';

  @override
  String get componentsModalsQuickAddInvalidNumber =>
      'Introduce un número mayor o igual que 0';

  @override
  String get componentsModalsQuickAddName => 'Nombre (opcional)';

  @override
  String get componentsModalsQuickAddProtein => 'Proteína (g)';

  @override
  String get componentsModalsQuickAddCarbs => 'Carbohidratos (g)';

  @override
  String get componentsModalsQuickAddFat => 'Grasa (g)';

  @override
  String get componentsModalsQuickAddFiber => 'Fibra (g)';

  @override
  String get componentsModalsQuickAddSaved => 'Añadido rápido registrado';

  @override
  String get componentsModalsQuickAddFailed =>
      'No se pudo guardar el añadido rápido. Inténtalo de nuevo.';

  @override
  String get componentsModalsDishLogModalServings => 'Raciones';

  @override
  String get componentsModalsDishLogModalWeight => 'Peso';

  @override
  String componentsModalsDishLogModalAmountInUnit(String unit) {
    return 'Cantidad ($unit)';
  }

  @override
  String componentsModalsDishLogModalServingWeight(String amount, String unit) {
    return '1 ración = $amount $unit';
  }

  @override
  String get componentsModalsDishLogModalFewerServings => 'Menos raciones';

  @override
  String get componentsModalsDishLogModalMoreServings => 'Más raciones';

  @override
  String componentsModalsDishLogModalAmountRange(String min, String max) {
    return 'Introduce un valor de $min a $max';
  }

  @override
  String get componentsModalsDishLogModalEditTitle => 'Editar entrada';

  @override
  String get componentsModalsDishLogModalEntryUpdated => 'Entrada actualizada';

  @override
  String get componentsModalsDishLogModalUpdateFailed =>
      'No se pudo actualizar la entrada. Inténtalo de nuevo.';

  @override
  String get componentsModalsDishLogModalHealthEditWarning =>
      'Health Connect conserva la entrada original. Cámbiala o elimínala allí si es necesario.';

  @override
  String get screensCalendarEntryActions => 'Más acciones';

  @override
  String get screensCalendarCopyToToday => 'Copiar a hoy';

  @override
  String get screensCalendarCopyToDate => 'Copiar a fecha…';

  @override
  String screensCalendarCopyFromPreviousDay(String mealType) {
    return 'Copiar $mealType del día anterior';
  }

  @override
  String screensCalendarAddToMeal(String mealType) {
    return 'Añadir a $mealType';
  }

  @override
  String screensCalendarEntriesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas copiadas',
      one: '1 entrada copiada',
    );
    return '$_temp0';
  }

  @override
  String screensCalendarNothingToCopy(String mealType) {
    return 'El día anterior no tiene entradas de $mealType';
  }

  @override
  String get screensCalendarCopyFailed =>
      'No se pudo copiar. Inténtalo de nuevo.';

  @override
  String get screensDishCreateRecipeMakes => 'Esta receta rinde';

  @override
  String get screensDishCreateServingsSuffix => 'raciones';

  @override
  String get screensDishCreateServingsHelper =>
      'Los valores nutricionales de abajo son para toda la receta';

  @override
  String screensDishCreatePerServingSummary(
    String servings,
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Por ración (1 de $servings): $calories kcal · $protein g proteína · $carbs g carbohidratos · $fat g grasa';
  }

  @override
  String componentsChatMealLogProposalSummaryOne(
    String name,
    String mealType,
    String day,
    String calories,
  ) {
    return 'Registrar 1 ración de $name como $mealType $day – $calories kcal';
  }

  @override
  String componentsChatMealLogProposalSummaryOther(
    String servings,
    String name,
    String mealType,
    String day,
    String calories,
  ) {
    return 'Registrar $servings raciones de $name como $mealType $day – $calories kcal';
  }

  @override
  String get componentsChatMealLogProposalToday => 'hoy';

  @override
  String get componentsChatMealLogProposalYesterday => 'ayer';

  @override
  String componentsChatMealLogProposalOnDate(String date) {
    return 'el $date';
  }

  @override
  String get componentsChatMealLogProposalConfirm => 'Confirmar';

  @override
  String get componentsChatMealLogProposalEdit => 'Editar';

  @override
  String get componentsChatMealLogProposalDismiss => 'Descartar';

  @override
  String get componentsChatMealLogProposalLogged => 'Registrado';

  @override
  String get componentsChatMealLogProposalDismissed => 'Descartado';

  @override
  String get componentsChatMealLogProposalDishMissing =>
      'Este plato ya no existe.';

  @override
  String get componentsChatMealLogProposalInvalid =>
      'No se pudo leer la entrada del asistente. Vuelve a preguntar.';

  @override
  String get screensBackupTitle => 'Copia de seguridad';

  @override
  String get screensMenuBackupSubtitle => 'Copias automáticas con fotos';

  @override
  String get screensBackupAutomatic => 'Copia de seguridad automática';

  @override
  String get screensBackupAutomaticSubtitle =>
      'Guarda una copia completa con fotos al abrir la app cuando toca';

  @override
  String get screensBackupDaily => 'Diaria';

  @override
  String get screensBackupWeekly => 'Semanal';

  @override
  String get screensBackupFolder => 'Carpeta de copias';

  @override
  String get screensBackupFolderDefault =>
      'Almacenamiento de la app (se borra al desinstalarla)';

  @override
  String get screensBackupChooseFolder => 'Elegir';

  @override
  String get screensBackupUseDefaultFolder => 'Usar almacenamiento de la app';

  @override
  String get screensBackupFolderPickFailed =>
      'No se puede usar esa carpeta. Elige otra.';

  @override
  String screensBackupKeepNote(int count) {
    return 'Se conservan las $count copias automáticas más recientes; las anteriores se eliminan.';
  }

  @override
  String get screensBackupNever => 'Aún no hay copias';

  @override
  String screensBackupLast(String date) {
    return 'Última copia: $date';
  }

  @override
  String screensBackupLastFailed(String date) {
    return 'Último intento fallido: $date';
  }

  @override
  String get screensBackupNow => 'Hacer copia ahora';

  @override
  String get screensBackupDone => 'Copia guardada';

  @override
  String get screensBackupFailed =>
      'La copia falló. Revisa la carpeta y el espacio libre.';

  @override
  String get screensBackupFailureNotice => 'La última copia automática falló.';

  @override
  String get screensBackupOpenSettings => 'Ajustes';

  @override
  String get screensDishCreateImportedBanner =>
      'Importado de PlatePal: revisa los ingredientes y las cantidades';

  @override
  String get screensDishCreateIngredientNeedsDetails =>
      'Añade cantidad y valores nutricionales';

  @override
  String get screensDishCreateImportIncomplete =>
      'Completa o elimina los ingredientes marcados en rojo antes de guardar.';

  @override
  String get screensPlatePalImportTitle => 'Importar de PlatePal';

  @override
  String get screensPlatePalImportInvalid =>
      'Este enlace de PlatePal no es válido o está incompleto. Vuelve a compartir el plato desde PlatePal.';

  @override
  String get screensPlatePalImportUnsupported =>
      'Este plato se compartió desde una versión más reciente de PlatePal. Actualiza PlatePal Tracker para importarlo.';

  @override
  String get screensMenuPlatePalPromo => 'PlatePal: comparte comidas con otros';

  @override
  String get screensMenuPlatePalPromoSubtitle =>
      'Consigue la app PlatePal en Google Play';

  @override
  String get screensCalendarKcalUnit => 'kcal';

  @override
  String componentsModalsQuickAddTooLarge(String max) {
    return 'Introduce como máximo $max';
  }

  @override
  String get screensChatTryManagedAi =>
      'Probar PlatePal AI: 2 \$ gratis al mes';

  @override
  String get screensChatManagedAiSubtitle =>
      'Inicia sesión con tu cuenta PlatePal. Sin clave de API; 2 \$ incluidos cada mes.';

  @override
  String get screensChatManagedAiActivateFailed =>
      'No se pudo activar PlatePal AI. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get screensSettingsManagedAiTitle => 'PlatePal AI';

  @override
  String get screensSettingsManagedAiFreeBadge => '2 \$ gratis / mes';

  @override
  String get screensSettingsManagedAiDescription =>
      'Inicia sesión para usar IA sin clave propia: cada cuenta PlatePal recibe 2 \$ de uso gratis al mes. Cuando se agote, usa tu propia clave de API abajo o espera al próximo mes.';

  @override
  String get screensSettingsManagedAiActive => 'PlatePal AI está activo';

  @override
  String get screensSettingsManagedAiActivate =>
      'Usar PlatePal AI: 2 \$/mes gratis';

  @override
  String get screensSettingsManagedAiLoading => 'Cargando uso…';

  @override
  String screensSettingsManagedAiUsage(String remaining, String limit) {
    return 'Quedan $remaining de $limit este mes';
  }

  @override
  String screensSettingsManagedAiResets(String date) {
    return 'Se reinicia el $date';
  }

  @override
  String screensSettingsManagedAiModel(String model) {
    return 'Modelo: $model';
  }

  @override
  String get screensSettingsManagedAiRefresh => 'Actualizar uso';

  @override
  String get screensSettingsManagedAiUnavailable =>
      'PlatePal AI no está disponible ahora mismo. Puedes seguir usando tu propia clave de API abajo.';

  @override
  String get componentsChatMessageBubbleErrorBudget =>
      'Se agotó el uso gratuito de PlatePal AI de este mes. Añade tu propia clave de API en ajustes o vuelve a intentarlo el próximo mes.';

  @override
  String get screensMenuAccount => 'Cuenta PlatePal';

  @override
  String get screensMenuAccountSubtitle =>
      'Iniciar sesión, uso de IA y platos en línea';

  @override
  String get screensMenuCloudDishes => 'Platos en línea';

  @override
  String get screensMenuCloudDishesSubtitle =>
      'Sincronizar todos los platos en línea o compartirlos por correo';

  @override
  String get screensAccountTitle => 'Cuenta PlatePal';

  @override
  String get screensAccountDescription =>
      'Inicia sesión para usar PlatePal AI y platos opcionales en línea. También puedes usar tu propia clave de API sin cuenta: se guarda solo en este dispositivo y nunca se envía a nuestro servidor.';

  @override
  String get screensAccountEmail => 'Correo electrónico';

  @override
  String get screensAccountPassword => 'Contraseña';

  @override
  String get screensAccountLogin => 'Iniciar sesión';

  @override
  String get screensAccountRegister => 'Crear cuenta';

  @override
  String get screensAccountSwitchToRegister =>
      '¿Nuevo en PlatePal? Crear una cuenta';

  @override
  String get screensAccountSwitchToLogin => '¿Ya tienes cuenta? Iniciar sesión';

  @override
  String get screensAccountEmailInvalid =>
      'Introduce una dirección de correo válida.';

  @override
  String get screensAccountPasswordTooShort =>
      'La contraseña debe tener al menos 8 caracteres.';

  @override
  String get screensAccountLoginFailed =>
      'No se pudo iniciar sesión. Comprueba el correo y la contraseña.';

  @override
  String get screensAccountRegisterFailed =>
      'No se pudo crear la cuenta. Puede que el correo ya esté registrado.';

  @override
  String screensAccountLoggedInAs(String email) {
    return 'Sesión iniciada como $email';
  }

  @override
  String screensAccountPlan(String plan) {
    return 'Plan: $plan';
  }

  @override
  String get screensAccountLogout => 'Cerrar sesión';

  @override
  String get screensAccountLogoutConfirm =>
      '¿Cerrar sesión de PlatePal en este dispositivo? Los platos en línea siguen en el servidor; los datos locales se quedan en este dispositivo.';

  @override
  String get screensAccountRefresh => 'Actualizar';

  @override
  String get screensAccountCloudDishes => 'Platos en línea';

  @override
  String get screensAccountCloudDishesSubtitle =>
      'Refleja todos tus platos en tu cuenta PlatePal o comparte platos individuales por correo.';

  @override
  String get screensAccountForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get screensAccountResetPasswordTitle => 'Restablecer contraseña';

  @override
  String get screensAccountResetCode => 'Código de restablecimiento';

  @override
  String get screensAccountSendResetCode => 'Enviar código';

  @override
  String get screensAccountResetCodeSent =>
      'Si este correo existe, se envió un código de restablecimiento.';

  @override
  String get screensAccountResetMailUnavailable =>
      'El correo de restablecimiento de contraseña no está disponible ahora mismo.';

  @override
  String get screensAccountResetRequestFailed =>
      'No se pudo solicitar el restablecimiento de contraseña. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get screensAccountResetPasswordAction => 'Restablecer contraseña';

  @override
  String get screensAccountNewPassword => 'Nueva contraseña';

  @override
  String get screensAccountConfirmPassword => 'Confirmar contraseña';

  @override
  String get screensAccountPasswordsDontMatch =>
      'Las contraseñas no coinciden.';

  @override
  String get screensAccountCurrentPassword => 'Contraseña actual';

  @override
  String get screensAccountCurrentPasswordWrong =>
      'La contraseña actual es incorrecta.';

  @override
  String get screensAccountResetCodeInvalid =>
      'Código de restablecimiento no válido o caducado.';

  @override
  String get screensAccountResetSuccess =>
      'Contraseña restablecida. Inicia sesión con tu nueva contraseña.';

  @override
  String get screensAccountChangePassword => 'Cambiar contraseña';

  @override
  String get screensAccountChangePasswordSubtitle =>
      'Actualiza tu contraseña y cierra las demás sesiones.';

  @override
  String get screensAccountPasswordChanged =>
      'Contraseña cambiada. Las demás sesiones se cerraron.';

  @override
  String get screensAccountDelete => 'Eliminar cuenta';

  @override
  String get screensAccountDeleteSubtitle =>
      'Elimina la cuenta, los platos en línea y las comparticiones. Los datos locales permanecen.';

  @override
  String get screensAccountDeleteConfirmTitle => '¿Eliminar tu cuenta?';

  @override
  String get screensAccountDeleteConfirmBody =>
      'Esto elimina permanentemente tu cuenta, tus platos en línea y comparticiones de nuestro servidor. Los platos y registros locales de este dispositivo permanecen. No se puede deshacer.';

  @override
  String get screensAccountDeleteAction => 'Eliminar cuenta';

  @override
  String get screensAccountDeleted => 'Cuenta eliminada.';

  @override
  String get screensAccountDeleteFailed =>
      'No se pudo eliminar la cuenta. Comprueba la contraseña y la conexión.';

  @override
  String get screensAccountTermsNote =>
      'Las cuentas PlatePal usan tu correo en las apps de PlatePal. En PlatePal Tracker, esta cuenta se guarda por ahora en nuestro backend sencillo.';

  @override
  String get screensCloudDishesTitle => 'Platos en línea';

  @override
  String get screensCloudDishesDescription =>
      'La sincronización en línea es todo o nada: si está activada, todos los platos locales se reflejan en tu cuenta PlatePal; si está desactivada, no se sube nada y se eliminan tus copias en línea. Los platos compartidos se asocian a cuentas PlatePal por correo.';

  @override
  String get screensCloudDishesYourDishes => 'Tus platos';

  @override
  String get screensCloudDishesSharedWithYou => 'Compartidos contigo';

  @override
  String get screensCloudDishesNoLocal => 'Aún no hay platos.';

  @override
  String get screensCloudDishesNoShared =>
      'Aún no hay nada compartido contigo.';

  @override
  String get screensCloudDishesSavedOnline => 'Guardado en línea';

  @override
  String get screensCloudDishesSaveFailed =>
      'No se pudo guardar el plato en línea.';

  @override
  String get screensCloudDishesRemoveFailed =>
      'No se pudo eliminar la copia en línea.';

  @override
  String get screensCloudDishesShare => 'Compartir';

  @override
  String get screensCloudDishesShareTitle =>
      'Compartir con una cuenta PlatePal';

  @override
  String get screensCloudDishesShareHint => 'Correo electrónico';

  @override
  String get screensCloudDishesShareAction => 'Compartir';

  @override
  String screensCloudDishesSharedWith(String emails) {
    return 'Compartido con: $emails';
  }

  @override
  String get screensCloudDishesRemove => 'Quitar';

  @override
  String get screensCloudDishesUnshareFailed =>
      'No se pudo actualizar el uso compartido.';

  @override
  String screensCloudDishesSharedBy(String email) {
    return 'De $email';
  }

  @override
  String get screensCloudDishesSaveLocalCopy => 'Guardar copia local';

  @override
  String get screensCloudDishesImported => 'Guardado en tus platos.';

  @override
  String get screensCloudDishesImportFailed =>
      'No se pudo guardar la copia local.';

  @override
  String get screensCloudDishesOpenAccount => 'Abrir cuenta';

  @override
  String get screensCloudDishesSyncTitle =>
      'Sincronizar todos los platos en línea';

  @override
  String get screensCloudDishesSyncSubtitle =>
      'Activado: todos los platos locales se guardan en tu cuenta. Desactivado: no se sube nada y se eliminan las copias en línea.';

  @override
  String get screensCloudDishesSyncConfirmTitle =>
      '¿Desactivar la sincronización en línea?';

  @override
  String get screensCloudDishesSyncConfirmBody =>
      'Esto elimina del servidor todos tus platos en línea y sus comparticiones. Tus platos locales permanecen en este dispositivo.';

  @override
  String get screensCloudDishesSyncConfirmAction => 'Desactivar y eliminar';

  @override
  String get screensCloudDishesSyncing => 'Sincronizando tus platos…';

  @override
  String screensCloudDishesSynced(int count) {
    return 'Sincronizados en línea: $count';
  }

  @override
  String get screensCloudDishesSyncFailed =>
      'No se pudieron sincronizar tus platos. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get screensCloudDishesClearFailed =>
      'No se pudieron eliminar tus platos en línea. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get screensCloudDishesLocalOnly => 'Solo en este dispositivo';

  @override
  String get providersChatProviderUrlConsentTitle =>
      '¿Permitir acceso a la URL?';

  @override
  String get providersChatProviderUrlConsentBody =>
      'El asistente quiere abrir esta URL para analizar una receta en línea:';

  @override
  String get providersChatProviderUrlConsentRisk =>
      'Al pulsar OK, aceptas que abrir esta URL es responsabilidad tuya.';

  @override
  String get providersChatProviderUrlConsentCancel => 'Cancelar';

  @override
  String get providersChatProviderUrlConsentOk => 'OK';

  @override
  String get servicesChatRecipeImportBlockedUrl =>
      'Esa URL no está permitida para importar recetas. Proporciona una URL pública http/https de una receta.';

  @override
  String get servicesChatRecipeImportFetchFailed =>
      'No pude obtener una página de receta válida de esa URL. Prueba con otra fuente.';

  @override
  String get servicesChatRecipeImportNoRecipe =>
      'No pude detectar contenido de receta en esa página. Comparte una página con ingredientes e instrucciones.';

  @override
  String get servicesChatRecipeImportAnalyzeFailed =>
      'No pude convertir esa receta en un plato de forma segura ahora mismo. Prueba con otra URL de receta.';

  @override
  String get servicesChatRecipeImportIncomplete =>
      'Extraje la receta, pero estaba incompleta para crear un plato. Prueba con otra página de receta.';

  @override
  String servicesChatRecipeImportSuccess(String name) {
    return 'Receta \"$name\" importada desde la URL y preparada como borrador de plato nuevo.';
  }

  @override
  String get servicesChatRecipeImportNeedUrl =>
      'Proporciona una URL de receta válida para importar.';

  @override
  String get screensCloudDishesOffline =>
      'Sin conexión: tus platos permanecen en este dispositivo y la sincronización se reanuda cuando vuelvas a estar en línea.';

  @override
  String get screensCloudDishesWaitingForWifi =>
      'Esperando Wi-Fi: la sincronización por datos móviles está desactivada.';

  @override
  String get screensCloudDishesMobileData => 'Sincronizar con datos móviles';

  @override
  String get screensCloudDishesMobileDataSubtitle =>
      'Desactivado: subir solo por Wi-Fi. Activado: subir también con datos móviles.';

  @override
  String get screensCloudDishesLoginRequired =>
      'Inicia sesión para guardar o compartir platos en línea.';

  @override
  String get screensCloudDishesLoadFailed =>
      'No se pudieron cargar los platos en línea.';

  @override
  String get screensSettingsManagedAiLoginRequired =>
      'Inicia sesión en tu cuenta PlatePal para usar los 2 \$ gratis al mes.';

  @override
  String get screensSettingsManagedAiSignIn =>
      'Iniciar sesión para PlatePal AI';

  @override
  String screensSettingsManagedAiSignedInAs(String email) {
    return 'Sesión iniciada como $email';
  }

  @override
  String get screensSettingsModelCheckTitle => 'Comprobación de modelo';

  @override
  String get screensSettingsModelCheckChecking =>
      'Comprobando si esta API ofrece modelos más recientes…';

  @override
  String get screensSettingsModelCheckFailed =>
      'No se pudo comprobar si esta API ofrece modelos más recientes.';

  @override
  String get screensSettingsModelCheckRetry => 'Comprobar de nuevo';

  @override
  String screensSettingsModelCheckCurrent(String model) {
    return '$model está actualizado.';
  }

  @override
  String screensSettingsModelCheckRetired(String model) {
    return '$model ya no está disponible en esta API.';
  }

  @override
  String get screensSettingsModelCheckUnknown =>
      'Esta API no ofrece suficientes detalles para comparar modelos.';

  @override
  String screensSettingsModelCheckNewer(String model) {
    return 'Modelo más reciente disponible: $model';
  }

  @override
  String screensSettingsModelCheckCheaper(String model) {
    return 'Categoría más económica disponible: $model';
  }

  @override
  String screensSettingsModelCheckNewerCheaper(String model) {
    return 'Modelo más reciente en una categoría más económica: $model';
  }

  @override
  String get screensSettingsModelCheckUse => 'Usar';

  @override
  String get componentsAiLabel =>
      'Generado por IA · puede ser inexacto · no es consejo médico';

  @override
  String get componentsAiInfoTooltip => 'Sobre las respuestas de IA';

  @override
  String get componentsAiInputNotice =>
      'La IA puede equivocarse. No es consejo médico.';

  @override
  String get componentsAiNoticeTitle => 'Sobre las respuestas de IA';

  @override
  String get componentsAiNoticeEstimates =>
      'PlatePal usa IA para el chat, las estimaciones por foto y los consejos. Las respuestas se generan automáticamente y pueden ser incorrectas o incompletas: revisa los valores importantes, sobre todo si tienes alergias.';

  @override
  String get componentsAiNoticeNotMedical =>
      'PlatePal no sustituye el consejo médico ni nutricional.';

  @override
  String get componentsAiNoticeReport =>
      'Puedes denunciar respuestas incorrectas o inapropiadas directamente en la app.';

  @override
  String get componentsAiNoticeClose => 'Entendido';

  @override
  String get componentsAiMenuCopy => 'Copiar texto';

  @override
  String get componentsAiLockedTitle => 'La IA está desactivada';

  @override
  String get componentsAiLockedBody =>
      'PlatePal AI necesita tu permiso antes de enviar nada. El registro de comidas funciona perfectamente sin ella.';

  @override
  String get componentsAiLockedButton => 'Revisar y aceptar';

  @override
  String get componentsAiConsentTitle => 'Antes de chatear con la IA';

  @override
  String get componentsAiConsentIntroManaged =>
      'PlatePal AI es opcional y gratuita para probar. Para responder, algunos de tus datos tienen que salir de tu teléfono. En resumen:';

  @override
  String get componentsAiConsentIntroByok =>
      'Estás usando tu propia clave API. Para responder, algunos de tus datos van a tu proveedor de IA. En resumen:';

  @override
  String get componentsAiConsentSentTitle => 'Qué se envía';

  @override
  String get componentsAiConsentSentBody =>
      'Tus mensajes, las fotos de comidas que adjuntes y el contexto de perfil y comidas necesario para responder (como tus objetivos o comidas recientes).';

  @override
  String get componentsAiConsentWhereTitle => 'Adónde va';

  @override
  String get componentsAiConsentWhereManaged =>
      'Al servidor de PlatePal (alojado en Alemania en Hostinger) y luego, vía OpenRouter, a un proveedor de modelos como Google. Ese proveedor puede procesarlos fuera de la UE.';

  @override
  String get componentsAiConsentWhereByok =>
      'Directamente desde tu teléfono al proveedor de IA que configuraste con tu clave. El servidor de PlatePal no interviene.';

  @override
  String get componentsAiConsentTrainingTitle => 'Sin usarse para entrenar';

  @override
  String get componentsAiConsentTrainingManaged =>
      'Solo usamos proveedores que no conservan tus mensajes ni entrenan con ellos (recopilación de datos: denegada).';

  @override
  String get componentsAiConsentTrainingByok =>
      'Se aplican las condiciones de tu proveedor. Comprueba si tu plan permite entrenar con tus datos.';

  @override
  String get componentsAiConsentPrivacyLink => 'Leer la política de privacidad';

  @override
  String get componentsAiConsentAgeCheckbox =>
      'Tengo 16 años o más, o mis padres lo han aceptado.';

  @override
  String get componentsAiConsentWithdrawNote =>
      'Puedes retirarlo cuando quieras en Legal y privacidad.';

  @override
  String get componentsAiConsentAccept => 'Aceptar y continuar';

  @override
  String get componentsAiConsentLater => 'Ahora no';

  @override
  String get componentsAiReportTooltip => 'Denunciar esta respuesta';

  @override
  String get componentsAiReportTitle => 'Denunciar esta respuesta';

  @override
  String get componentsAiReportIntro =>
      'Gracias por ayudar a mejorar PlatePal y hacerlo más seguro. ¿Qué salió mal?';

  @override
  String get componentsAiReportCategoryNutrition =>
      'Valores nutricionales incorrectos';

  @override
  String get componentsAiReportCategoryHarmful => 'Consejo dañino o inseguro';

  @override
  String get componentsAiReportCategoryOffensive => 'Contenido ofensivo';

  @override
  String get componentsAiReportCategoryOther => 'Otro';

  @override
  String get componentsAiReportCommentLabel => 'Cuéntanos más (opcional)';

  @override
  String get componentsAiReportIncludeText =>
      'Incluir el texto de esta respuesta';

  @override
  String get componentsAiReportIncludeTextHint =>
      'Desactivado por defecto. Si lo activas, se envían hasta 2.000 caracteres de la respuesta para ver qué falló.';

  @override
  String get componentsAiReportServerHint =>
      'Llega al equipo de PlatePal. No se incluyen fotos.';

  @override
  String get componentsAiReportEmailHint =>
      'Este informe se envía por correo. No se envía nada hasta que pulses enviar en tu app de correo.';

  @override
  String get componentsAiReportSend => 'Enviar informe';

  @override
  String get componentsAiReportWriteEmail => 'Escribir correo';

  @override
  String get componentsAiReportSendByEmailInstead => 'Enviar por correo';

  @override
  String get componentsAiReportThanks =>
      'Gracias, informe enviado. ¡Ayuda mucho!';

  @override
  String get componentsAiReportThanksEmail =>
      '¡Gracias! Tu borrador de correo está listo para enviar.';

  @override
  String get componentsAiReportRateLimited =>
      'Has enviado muchos informes hoy. Inténtalo de nuevo mañana.';

  @override
  String get componentsAiReportSignInAgain =>
      'Inicia sesión de nuevo en tu cuenta de PlatePal o envía el informe por correo.';

  @override
  String get componentsAiReportFailed =>
      'No se pudo enviar el informe. Revisa tu conexión o envíalo por correo.';

  @override
  String componentsAiReportNoMailApp(String email) {
    return 'No se encontró ninguna app de correo. Escribe a $email';
  }

  @override
  String get componentsAiReportEmailSubject =>
      'Informe sobre la IA de PlatePal';

  @override
  String get componentsAiReportEmailTextLabel => 'Texto de la respuesta';

  @override
  String get componentsChatMessageBubbleErrorEmailUnverified =>
      'Confirma primero tu correo. Abre tu cuenta para introducir el código.';

  @override
  String get componentsChatMessageBubbleErrorConsentRequired =>
      'La IA necesita primero tu permiso. Abre el chat para revisarlo.';

  @override
  String get componentsChatMessageBubbleOpenAccount => 'Abrir cuenta';

  @override
  String get screensAccountVerified => 'Correo verificado';

  @override
  String get screensAccountUnverifiedTitle => 'Confirma tu correo';

  @override
  String get screensAccountUnverifiedBody =>
      'Te enviamos un código y un enlace. PlatePal AI funcionará en cuanto confirmes tu correo.';

  @override
  String get screensAccountVerifyResend => 'Reenviar correo';

  @override
  String get screensAccountVerifyEnterCode => 'Introducir código';

  @override
  String get screensAccountVerifyCodeHelp =>
      'Escribe el código de 6 dígitos del correo.';

  @override
  String get screensAccountVerifyCodeLabel => 'Código de 6 dígitos';

  @override
  String get screensAccountVerifyConfirm => 'Confirmar';

  @override
  String get screensAccountVerifyCodeInvalid =>
      'Ese código no funcionó. Compruébalo e inténtalo de nuevo.';

  @override
  String get screensAccountVerifyResent =>
      'Correo enviado. Revisa tu bandeja de entrada.';

  @override
  String get screensAccountVerifyThrottled =>
      'Demasiados correos por hoy. Inténtalo de nuevo mañana.';

  @override
  String get screensAccountVerifyResendFailed =>
      'No se pudo enviar el correo. Inténtalo de nuevo en un momento.';

  @override
  String get screensAccountVerifyDone => 'Correo confirmado. ¡Todo listo!';

  @override
  String get screensAccountCreated =>
      'Cuenta creada. ¡Te damos la bienvenida a PlatePal!';

  @override
  String get screensAccountTermsCheckbox => 'Acepto las condiciones de uso';

  @override
  String get screensAccountReadTerms => 'Leer las condiciones';

  @override
  String get screensAccountAgeCheckbox =>
      'Tengo 16 años o más, o mis padres lo han aceptado.';

  @override
  String get screensAccountConsentRequired =>
      'Marca las dos casillas para crear una cuenta.';

  @override
  String get screensAccountExport => 'Exportar los datos de mi cuenta';

  @override
  String get screensAccountExportSubtitle =>
      'Todo lo que guardamos sobre ti en un archivo JSON';

  @override
  String get screensAccountExportSubject => 'Datos de la cuenta de PlatePal';

  @override
  String get screensAccountExportFailed =>
      'No se pudieron exportar los datos de tu cuenta. Inténtalo más tarde.';

  @override
  String get screensAccountDeleteWeb => 'Eliminar la cuenta en la web';

  @override
  String get screensAccountDeleteWebSubtitle =>
      '¿No puedes iniciar sesión? Solicita la eliminación con un enlace por correo.';

  @override
  String get screensLegalTitle => 'Legal y privacidad';

  @override
  String get screensLegalMenuSubtitle =>
      'Aviso legal, privacidad, condiciones, aviso de IA';

  @override
  String get screensLegalDisclaimerTitle => 'Estimaciones, no consejo médico';

  @override
  String get screensLegalDisclaimerBody =>
      'PlatePal ofrece estimaciones de calorías y nutrientes. No sustituye el consejo médico ni nutricional. Si tienes una enfermedad o vas a cambiar mucho tu dieta, consulta a un profesional.';

  @override
  String get screensLegalPrivacy => 'Política de privacidad';

  @override
  String get screensLegalPrivacySubtitle =>
      'La política completa en nuestra web';

  @override
  String get screensLegalPrivacyInApp => 'Privacidad de un vistazo';

  @override
  String get screensLegalTerms => 'Condiciones de uso';

  @override
  String get screensLegalAiNotice => 'Aviso sobre la IA';

  @override
  String get screensLegalAiNoticeSubtitle =>
      'Lo que la IA puede y no puede hacer';

  @override
  String get screensLegalLicenses => 'Licencias de código abierto';

  @override
  String get screensLegalImpressum => 'Aviso legal (Impressum)';

  @override
  String get screensLegalImpressumProvider =>
      'Proveedor de esta app (persona física):';

  @override
  String get screensLegalConsentTitle => 'Consentimiento de datos de IA';

  @override
  String get screensLegalConsentNone =>
      'No has aceptado el envío de datos a la IA. Las funciones de IA siguen desactivadas.';

  @override
  String screensLegalConsentGiven(String mode, String date) {
    return '$mode: aceptado el $date';
  }

  @override
  String get screensLegalConsentModeManaged => 'PlatePal AI';

  @override
  String get screensLegalConsentModeOwnKey => 'Clave API propia';

  @override
  String get screensLegalConsentWithdraw => 'Retirar consentimiento';

  @override
  String get screensLegalConsentWithdrawn =>
      'Consentimiento retirado. La IA está desactivada.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentTitle =>
      'Permiso para abrir enlaces de recetas';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentGranted =>
      'El permiso está concedido. Puedes restablecerlo para que te lo vuelvan a pedir.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentNotGranted =>
      'Aún no has dado el permiso. Se te preguntará al abrir un enlace de receta.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentReset =>
      'Restablecer permiso';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetTitle =>
      '¿Restablecer el permiso?';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetBody =>
      'La app te pedirá permiso de nuevo la próxima vez que se abra un enlace de receta.';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetConfirm =>
      'Restablecer';

  @override
  String get screensSettingsChatAgentSettingsUrlConsentResetDone =>
      'El permiso se ha restablecido.';

  @override
  String get screensSettingsImportShowcaseTitle =>
      'Importar desde un enlace del showcase';

  @override
  String get screensSettingsImportShowcaseHint =>
      'Pega un enlace a una publicación del showcase de PlatePal. La publicación se abre en la app y no se importa nada hasta que decidas importarla allí.';

  @override
  String get screensSettingsImportShowcaseLabel => 'Enlace del showcase';

  @override
  String get screensSettingsImportShowcaseFieldHint =>
      'https://plate-pal.de/recipes/p/…';

  @override
  String get screensSettingsImportShowcaseOpen => 'Abrir publicación';

  @override
  String get screensSettingsImportShowcaseInvalid =>
      'Ese no es un enlace de publicación del showcase. Pega un enlace como https://plate-pal.de/recipes/p/…';

  @override
  String get componentsAiNoticeData =>
      'Con PlatePal AI, tus mensajes, fotos y datos de perfil seleccionados pasan por nuestro servidor a OpenRouter y a un proveedor de modelos. No se usan para entrenar.';

  @override
  String get screensLegalImpressumWeb => 'Aviso legal en la web';

  @override
  String get screensLegalAiNoticeWeb => 'Aviso de IA en la web';

  @override
  String get componentsAiConsentEstimates =>
      'Estimaciones, no consejo médico: PlatePal ofrece valores estimados y no sustituye a un médico ni a un dietista.';

  @override
  String get componentsCalendarMacroSummaryEstimatesNote =>
      'Los valores son estimaciones, no consejo médico.';

  @override
  String get screensMealsShareToPlatePal => 'Compartir en PlatePal';

  @override
  String get screensMealsPlatePalNotInstalledTitle =>
      'PlatePal no está instalado';

  @override
  String get screensMealsPlatePalNotInstalledMessage =>
      'Instala PlatePal para compartir este plato como plate. Solo se envían el nombre, la descripción y los nombres de los ingredientes, nunca calorías ni datos personales.';

  @override
  String get screensMealsPlatePalGetApp => 'Obtener PlatePal';

  @override
  String get screensMealsPlatePalShareFailed =>
      'No se puede compartir este plato. Ponle primero un nombre.';

  @override
  String get screensMealsPlatePalOpenFailed => 'No se pudo abrir la tienda.';

  @override
  String get screensPlatePalLinkTitle => 'PlatePal';

  @override
  String get screensPlatePalLinkRowTitle => 'Conectar con PlatePal';

  @override
  String get screensPlatePalLinkRowSubtitle =>
      'Opcional. Facilita compartir platos entre las apps.';

  @override
  String get screensPlatePalLinkConsentTitle => 'Conectar cuentas';

  @override
  String get screensPlatePalLinkLead =>
      'Voluntario. Puedes desconectar en cualquier momento.';

  @override
  String get screensPlatePalLinkStoredHead => 'Qué se guarda';

  @override
  String get screensPlatePalLinkStored1 =>
      'que tu cuenta de PlatePal Tracker y tu cuenta de PlatePal van juntas';

  @override
  String get screensPlatePalLinkStored2 => 'la fecha de la conexión';

  @override
  String get screensPlatePalLinkStored3 =>
      'los platos que envías desde PlatePal a tu bandeja aquí (nombre, descripción, nombres de ingredientes, fecha), durante 30 días';

  @override
  String get screensPlatePalLinkNotSharedHead => 'Qué no se comparte';

  @override
  String get screensPlatePalLinkNotShared1 =>
      'tu diario de comidas, calorías, peso, objetivos ni datos de Health Connect';

  @override
  String get screensPlatePalLinkNotShared2 => 'tus chats con la IA';

  @override
  String get screensPlatePalLinkNotShared3 =>
      'tus chats y valoraciones de PlatePal';

  @override
  String get screensPlatePalLinkContinue => 'Continuar a PlatePal';

  @override
  String get screensPlatePalLinkPrivacy => 'Política de privacidad';

  @override
  String get screensPlatePalLinkWaiting =>
      'Esperando la confirmación en PlatePal ...';

  @override
  String get screensPlatePalLinkCheckAgain => 'Comprobar de nuevo';

  @override
  String get screensPlatePalLinkConnected => 'Conectado con PlatePal';

  @override
  String screensPlatePalLinkSince(String date) {
    return 'Desde el $date';
  }

  @override
  String get screensPlatePalLinkDisconnect => 'Desconectar';

  @override
  String get screensPlatePalLinkDisconnectTitle => '¿Desconectar?';

  @override
  String get screensPlatePalLinkDisconnectBody =>
      'Las dos cuentas se mantienen. El registro de la conexión se elimina en ambas apps y se quitan los platos de tu bandeja. Los platos ya importados se quedan donde están.';

  @override
  String get screensPlatePalLinkDisconnected => 'Desconectado.';

  @override
  String get screensPlatePalLinkDone =>
      'Conectado. Ahora es más fácil compartir platos entre las apps.';

  @override
  String get screensPlatePalLinkExpired =>
      'La solicitud ha caducado. Vuelve a iniciarla.';

  @override
  String get screensPlatePalLinkConflict =>
      'Esta cuenta de PlatePal ya está conectada con otra cuenta de Tracker. Desconéctala allí primero.';

  @override
  String get screensPlatePalLinkUnavailable =>
      'Conectar con PlatePal no está disponible ahora.';

  @override
  String get screensPlatePalLinkSignInFirst =>
      'Primero inicia sesión con tu cuenta en esta app. Después puedes conectar PlatePal.';

  @override
  String get screensPlatePalLinkError =>
      'No se ha podido comprobar la conexión. Inténtalo de nuevo.';

  @override
  String get screensPlatePalInboxTitle => 'Desde PlatePal';

  @override
  String get screensPlatePalInboxSubtitle =>
      'Platos que enviaste desde PlatePal';

  @override
  String get screensPlatePalInboxEmpty =>
      'Los platos que envías desde PlatePal aparecen aquí durante 30 días.';

  @override
  String get screensPlatePalInboxHosted => 'Organizaste este plato';

  @override
  String get screensPlatePalInboxJoined => 'Te uniste a este plato';

  @override
  String get screensPlatePalInboxLog => 'Añadir como plato';

  @override
  String get screensPlatePalInboxRemove => 'Quitar';

  @override
  String get screensPlatePalInboxNutritionMissing =>
      'Faltan los valores nutricionales';

  @override
  String get screensDishCreateAiFill =>
      'Completar valores nutricionales con IA';

  @override
  String get screensDishCreateAiFillBusy => 'Estimando ...';

  @override
  String get screensDishCreateAiFillDone =>
      'Estimado por la IA a partir del nombre, la descripción y los ingredientes. Revisa y edita los valores antes de guardar.';

  @override
  String get screensDishCreateAiFillFailed =>
      'No se han podido estimar los valores. Introdúcelos tú o inténtalo de nuevo.';

  @override
  String get screensDishCreateAiFillNotConfigured =>
      'Configura la IA en los ajustes para estimar los valores nutricionales.';

  @override
  String get screensDishCreateImportedPhotoHint =>
      'La foto de PlatePal no se transfiere. Puedes añadir una propia abajo.';

  @override
  String get screensLegalHealthConnected =>
      'El acceso a los datos de salud (Health Connect o Apple Health) está activado.';

  @override
  String get screensLegalHealthDisconnect => 'Desconectar datos de salud';

  @override
  String get screensLegalHealthDisconnected =>
      'Acceso a salud desactivado. Ya no se lee ni se escribe nada.';

  @override
  String get screensSettingsImportDataMergeDescription =>
      'Conserva lo que tienes, completa los huecos con el archivo y añade los ingredientes que falten';

  @override
  String get screensSettingsImportDataChecksAlwaysDone =>
      'Cada importación revisa primero el archivo y guarda una copia de tus datos actuales, para que puedas deshacer la última importación.';

  @override
  String get componentsUiOfflineBanner =>
      'Sin conexión. Tus entradas están a salvo en el dispositivo.';

  @override
  String get componentsHabitsWaterTitle => 'Agua';

  @override
  String componentsHabitsWaterProgress(String total, String goal) {
    return '$total de $goal';
  }

  @override
  String get componentsHabitsWaterEmpty => '¿El primer vaso del día?';

  @override
  String get componentsHabitsWaterGoalReached => 'Objetivo de agua alcanzado.';

  @override
  String get componentsHabitsWaterGlass => 'Vaso';

  @override
  String get componentsHabitsWaterBottle => 'Botella';

  @override
  String get componentsHabitsWaterCustom => 'Otra cantidad';

  @override
  String componentsHabitsWaterAddAmount(String amount) {
    return 'Añadir $amount';
  }

  @override
  String componentsHabitsWaterLogged(String amount) {
    return '$amount registrado.';
  }

  @override
  String get componentsHabitsUndo => 'Deshacer';

  @override
  String get componentsHabitsWaterOpenDetail => 'Detalles del agua';

  @override
  String get componentsHabitsWaterSaveFailed =>
      'No se pudo guardar el agua. Inténtalo de nuevo.';

  @override
  String get componentsHabitsWaterAmountTitle => 'Cantidad de agua';

  @override
  String componentsHabitsWaterAmountLabel(String unit) {
    return 'Cantidad ($unit)';
  }

  @override
  String get componentsHabitsWaterAmountInvalid =>
      'Introduce una cantidad entre 1 y 5000 ml.';

  @override
  String get componentsHabitsTime => 'Hora';

  @override
  String get componentsHabitsCancel => 'Cancelar';

  @override
  String get componentsHabitsSave => 'Guardar';

  @override
  String componentsHabitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días seguidos',
      one: '1 día seguido',
    );
    return '$_temp0';
  }

  @override
  String get componentsHabitsStreakFreshStart =>
      'Nuevo comienzo, cuando quieras.';

  @override
  String componentsHabitsStreakMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días registrados este mes',
      one: '1 día registrado este mes',
      zero: 'Aún ningún día registrado este mes',
    );
    return '$_temp0';
  }

  @override
  String get componentsHabitsStreakSheetTitle => 'Racha de registros';

  @override
  String componentsHabitsStreakExplainer(int grace) {
    String _temp0 = intl.Intl.pluralLogic(
      grace,
      locale: localeName,
      other:
          'Un día cuenta cuando tiene una comida o agua. Hoy nunca termina la racha, ni tampoco los días de descanso ni otros $grace días libres por semana. Sin recordatorios ni notificaciones.',
      one:
          'Un día cuenta cuando tiene una comida o agua. Hoy nunca termina la racha, ni tampoco los días de descanso ni otro día libre por semana. Sin recordatorios ni notificaciones.',
      zero:
          'Un día cuenta cuando tiene una comida o agua. Hoy nunca termina la racha, ni tampoco los días de descanso. Sin recordatorios ni notificaciones.',
    );
    return '$_temp0';
  }

  @override
  String componentsHabitsRestDayFor(String date) {
    return '$date es un día de descanso';
  }

  @override
  String get componentsHabitsRestDayDescription =>
      'Los días de descanso nunca terminan la racha.';

  @override
  String get componentsHabitsTargetsReached => 'Objetivos de hoy alcanzados.';

  @override
  String get screensHabitsTitle => 'Agua y racha';

  @override
  String get screensHabitsMenuSubtitle =>
      'Objetivo de agua, racha, celebraciones';

  @override
  String get screensHabitsWaterGoalTitle => 'Objetivo diario de agua';

  @override
  String get screensHabitsWaterGoalHint =>
      'Una orientación general, no un consejo médico. La comida también aporta agua, y la necesidad varía con el calor, la actividad y la salud. Si te han indicado limitar los líquidos, sigue esa indicación.';

  @override
  String screensHabitsWaterGoalSuggestion(String amount) {
    return 'Sugerencia según tu perfil: $amount';
  }

  @override
  String get screensHabitsWaterGoalUseSuggestion => 'Usar';

  @override
  String get screensHabitsWaterGoalInvalid =>
      'Introduce un objetivo entre 500 y 6000 ml.';

  @override
  String get screensHabitsShowWaterCard => 'Mostrar el agua en el calendario';

  @override
  String get screensHabitsStreaksEnabled => 'Mostrar la racha de registros';

  @override
  String get screensHabitsStreaksEnabledDescription =>
      'Cuenta los días con una comida o agua. Sin recordatorios ni notificaciones.';

  @override
  String get screensHabitsGraceDays => 'Días libres por semana';

  @override
  String get screensHabitsGraceDaysDescription =>
      'Días sin registros que no terminan la racha, además de los días de descanso.';

  @override
  String get screensHabitsCelebrationsTitle => 'Celebraciones';

  @override
  String get screensHabitsCelebrationsEnabled =>
      'Celebrar objetivos alcanzados';

  @override
  String get screensHabitsCelebrationsEnabledDescription =>
      'Una breve nota de Tilli, como mucho una vez al día, cuando alcanzas tus objetivos de calorías y proteína de hoy. Nunca sobre el peso.';

  @override
  String get screensHabitsPrivacyNote =>
      'El agua, los días de descanso y estos ajustes se guardan solo en este dispositivo.';

  @override
  String screensWaterGoal(String amount) {
    return 'Objetivo: $amount';
  }

  @override
  String get screensWaterEditGoal => 'Cambiar objetivo';

  @override
  String get screensWaterEntries => 'Entradas';

  @override
  String get screensWaterNoEntries => 'No hay nada registrado este día.';

  @override
  String get screensWaterLast7Days => 'Últimos 7 días';

  @override
  String get screensWaterEdit => 'Editar';

  @override
  String get screensWaterDelete => 'Eliminar';

  @override
  String get screensWaterDeleted => 'Entrada eliminada.';

  @override
  String get screensSettingsHealthSettingsWriteWater => 'Escribir agua';

  @override
  String get screensSettingsHealthSettingsWriteWaterDescription =>
      'Guarda el agua que registras como hidratación en Health Connect o Apple Health. Pide ese permiso.';

  @override
  String get screensSettingsHealthSettingsWriteWaterDenied =>
      'Permiso no concedido. El agua se queda en la aplicación.';

  @override
  String get screensHabitsDataWater => 'Agua';

  @override
  String get screensHabitsDataWaterDescription =>
      'Entradas de agua con cantidad y hora';

  @override
  String get screensHabitsDataRestDays => 'Días de descanso';

  @override
  String get screensHabitsDataRestDaysDescription =>
      'Días marcados como descanso para la racha';

  @override
  String get screensPrivacyHabitsTitle => 'Agua y racha';

  @override
  String get screensPrivacyHabitsBody =>
      'Las entradas de agua, los días de descanso, tu objetivo de agua y los ajustes de racha y celebraciones se guardan solo en este dispositivo. Las entradas de agua y los días de descanso forman parte de las exportaciones JSON y las copias de seguridad. Si activas \"Escribir agua\" en los ajustes de Health, cada entrada de agua también se escribe en tu dispositivo en Health Connect (hidratación) o Apple Health (agua), y editarla o eliminarla en la aplicación actualiza o elimina ese registro. La racha no tiene recordatorios ni notificaciones.';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingSkip => 'Omitir por ahora';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Hola, soy Tilli.';

  @override
  String get onboardingWelcomeBody =>
      'PlatePal Tracker es tu diario de comidas. Registra lo que comes, consulta energía y macros y planifica tu semana.';

  @override
  String get onboardingWelcomeLocal =>
      'Tu diario se queda en este dispositivo.';

  @override
  String get onboardingWelcomeNoAccount =>
      'No necesitas una cuenta para el diario.';

  @override
  String get onboardingWelcomeAiOnTap =>
      'Las funciones de IA solo envían una solicitud cuando las tocas.';

  @override
  String get onboardingStart => 'Empezamos';

  @override
  String get onboardingPrefsTitle => 'Idioma y aspecto';

  @override
  String get onboardingPrefsBody =>
      'Puedes cambiar ambas cosas más tarde en el menú.';

  @override
  String get onboardingAboutTitle => 'Sobre ti';

  @override
  String get onboardingAboutBody =>
      'Con estos datos la app estima tus necesidades diarias de energía. Se quedan en este dispositivo y puedes cambiarlos cuando quieras.';

  @override
  String get onboardingAge => 'Edad (años)';

  @override
  String get onboardingSex => 'Sexo para la fórmula de energía';

  @override
  String get onboardingSexHelp =>
      'La fórmula usa valores distintos. «Sin especificar» usa el punto medio.';

  @override
  String get onboardingSexFemale => 'Mujer';

  @override
  String get onboardingSexMale => 'Hombre';

  @override
  String get onboardingSexUnspecified => 'Sin especificar';

  @override
  String get onboardingActivity => '¿Qué tan activa es una semana normal?';

  @override
  String get onboardingActivitySedentary => 'Sobre todo sentado';

  @override
  String get onboardingActivitySedentaryHint => 'Poco o nada de ejercicio';

  @override
  String get onboardingActivityLight => 'Ligeramente activo';

  @override
  String get onboardingActivityLightHint => 'Ejercicio 1–3 días a la semana';

  @override
  String get onboardingActivityModerate => 'Moderadamente activo';

  @override
  String get onboardingActivityModerateHint => 'Ejercicio 3–5 días a la semana';

  @override
  String get onboardingActivityVery => 'Muy activo';

  @override
  String get onboardingActivityVeryHint => 'Ejercicio 6–7 días a la semana';

  @override
  String get onboardingActivityExtra => 'Extra activo';

  @override
  String get onboardingActivityExtraHint =>
      'Trabajo físico o entrenamiento dos veces al día';

  @override
  String get onboardingGoal => '¿Cuál es tu objetivo?';

  @override
  String get onboardingGoalLose => 'Menos peso corporal';

  @override
  String get onboardingGoalLoseHint =>
      'Objetivo unas 500 kcal por debajo de tus necesidades estimadas';

  @override
  String get onboardingGoalMaintain => 'Mantener mi peso';

  @override
  String get onboardingGoalMaintainHint =>
      'El objetivo coincide con tus necesidades estimadas';

  @override
  String get onboardingGoalGain => 'Más peso corporal';

  @override
  String get onboardingGoalGainHint =>
      'Objetivo unas 300 kcal por encima de tus necesidades estimadas';

  @override
  String get onboardingGoalMuscle => 'Ganar músculo';

  @override
  String get onboardingGoalMuscleHint =>
      'Objetivo unas 200 kcal por encima de tus necesidades estimadas';

  @override
  String get onboardingBodyTitle => 'Altura y peso';

  @override
  String get onboardingBodyBody =>
      'Solo se usa para estimar la energía y se guarda en este dispositivo.';

  @override
  String get onboardingUnitsMetric => 'Métrico (cm, kg)';

  @override
  String get onboardingUnitsImperial => 'Imperial (in, lb)';

  @override
  String get onboardingHeightCm => 'Altura (cm)';

  @override
  String get onboardingHeightIn => 'Altura (in)';

  @override
  String get onboardingWeightKg => 'Peso (kg)';

  @override
  String get onboardingWeightLb => 'Peso (lb)';

  @override
  String onboardingHealthTitle(String service) {
    return '$service (opcional)';
  }

  @override
  String onboardingHealthBody(String service) {
    return 'Si conectas $service, PlatePal Tracker:';
  }

  @override
  String get onboardingHealthReads =>
      'lee la energía que gastas (calorías totales y activas) para mostrarla junto a lo que has comido';

  @override
  String get onboardingHealthWrites =>
      'escribe los valores nutricionales de las comidas que registras (energía y nutrientes)';

  @override
  String get onboardingHealthNothingElse =>
      'No se lee nada más. Puedes desconectarlo cuando quieras en el menú, en Salud y fitness.';

  @override
  String onboardingHealthConnect(String service) {
    return 'Conectar $service';
  }

  @override
  String onboardingHealthConnected(String service) {
    return '$service está conectado.';
  }

  @override
  String get onboardingHealthFailed =>
      'No conectado. Puedes intentarlo de nuevo más tarde en el menú.';

  @override
  String get onboardingAiTitle => 'Ayuda de IA, si la quieres';

  @override
  String get onboardingAiBody =>
      'El diario funciona sin IA. Para recibir ayuda, como estimar una comida con una foto o planificar una semana, hay dos opciones:';

  @override
  String get onboardingAiOwnKey => 'Tu propia clave de API';

  @override
  String get onboardingAiOwnKeyHint =>
      'Las solicitudes van desde este dispositivo directamente al proveedor que elijas.';

  @override
  String get onboardingAiAccount => 'Cuenta gratuita y opcional de PlatePal';

  @override
  String get onboardingAiAccountHint =>
      'Inicia sesión y usa la IA con un uso mensual incluido, sin clave de API.';

  @override
  String get onboardingAiConsent =>
      'No se envía nada hasta que tocas una función de IA. La primera vez, la app te pide tu consentimiento.';

  @override
  String get onboardingAiLater =>
      'Puedes configurarlo cuando quieras en el menú, en IA y funciones.';

  @override
  String get onboardingPlatePalTitle => '¿Cocinas con otras personas?';

  @override
  String get onboardingPlatePalBody =>
      'PlatePal es nuestra app para compartir comidas con otras personas. Puedes traer platos desde PlatePal y conectar ambas apps más tarde en el menú. Es opcional.';

  @override
  String get onboardingFinishTitle => 'Tus objetivos están listos.';

  @override
  String get onboardingFinishBody =>
      'Estimados a partir de tus datos. Puedes cambiarlos cuando quieras.';

  @override
  String get onboardingFinishSkippedTitle => 'Todo listo.';

  @override
  String get onboardingFinishSkippedBody =>
      'Sin datos de perfil, la app usa objetivos estándar. Puedes añadir tus datos cuando quieras en el menú, en Perfil.';

  @override
  String get onboardingFinishPerDay => 'Por día';

  @override
  String onboardingFinishKcal(String value) {
    return '$value kcal';
  }

  @override
  String onboardingFinishGrams(String value) {
    return '$value g';
  }

  @override
  String get onboardingFinishLogFirst => 'Registrar tu primera comida';

  @override
  String get onboardingFinishGoToApp => 'Ir a la app';

  @override
  String get onboardingFinishDone => 'Listo';

  @override
  String get onboardingSaveFailed => 'No ha funcionado. Inténtalo de nuevo.';

  @override
  String get screensMenuReplayOnboarding => 'Ver la introducción otra vez';

  @override
  String get screensMenuReplayOnboardingSubtitle =>
      'Idioma, datos de perfil y qué hace la app';

  @override
  String get screensMealPlanTitle => 'Plan de comidas';

  @override
  String get screensMealPlanOpen => 'Plan semanal';

  @override
  String screensMealPlanWeekRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get screensMealPlanPreviousWeek => 'Semana anterior';

  @override
  String get screensMealPlanNextWeek => 'Semana siguiente';

  @override
  String get screensMealPlanThisWeek => 'Esta semana';

  @override
  String get screensMealPlanCopyLastWeek => 'Copiar la semana pasada';

  @override
  String screensMealPlanCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se copiaron $count elementos de la semana pasada.',
      one: 'Se copió 1 elemento de la semana pasada.',
      zero: 'La semana pasada no tiene nada planificado.',
    );
    return '$_temp0';
  }

  @override
  String get screensMealPlanClearWeek => 'Vaciar semana';

  @override
  String get screensMealPlanClearWeekTitle => '¿Vaciar esta semana?';

  @override
  String screensMealPlanClearWeekBody(String range) {
    return 'Se eliminará todo lo planificado para $range. Las entradas de tu diario no cambian.';
  }

  @override
  String get screensMealPlanClearWeekConfirm => 'Vaciar';

  @override
  String get screensMealPlanCancel => 'Cancelar';

  @override
  String get screensMealPlanEmptyTitle => 'Aún no hay nada planificado.';

  @override
  String get screensMealPlanEmptyBody =>
      'Añade platos o notas a cualquier día o pide al chat un plan semanal.';

  @override
  String get screensMealPlanAskChat => 'Preguntar en el chat';

  @override
  String screensMealPlanAddTo(String day) {
    return 'Añadir a $day';
  }

  @override
  String get screensMealPlanNothingThisDay => 'Nada planificado.';

  @override
  String screensMealPlanPlanned(
    String kcal,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Planificado: $kcal kcal · P $protein g · C $carbs g · G $fat g';
  }

  @override
  String screensMealPlanPlannedSemantics(
    String kcal,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Planificado $kcal kilocalorías, $protein gramos de proteína, $carbs gramos de carbohidratos, $fat gramos de grasa';
  }

  @override
  String screensMealPlanUnderTarget(String kcal, String target) {
    return '$kcal kcal por debajo de tu objetivo de $target kcal';
  }

  @override
  String screensMealPlanOverTarget(String kcal, String target) {
    return '$kcal kcal por encima de tu objetivo de $target kcal';
  }

  @override
  String screensMealPlanOnTarget(String target) {
    return 'Coincide con tu objetivo de $target kcal';
  }

  @override
  String screensMealPlanWithoutValues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos no tienen valores nutricionales.',
      one: '1 elemento no tiene valores nutricionales.',
    );
    return '$_temp0';
  }

  @override
  String screensMealPlanServings(String servings) {
    return '$servings porciones';
  }

  @override
  String screensMealPlanItemKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String get screensMealPlanNoValues => 'Sin valores';

  @override
  String get screensMealPlanDishDeleted =>
      'Plato eliminado, se usan los valores guardados';

  @override
  String get screensMealPlanAiBadge => 'Sugerencia de IA';

  @override
  String get screensMealPlanLoggedBadge => 'Registrado';

  @override
  String screensMealPlanItemActions(String name) {
    return 'Opciones de $name';
  }

  @override
  String get screensMealPlanLogThis => 'Registrar';

  @override
  String get screensMealPlanLogAgain => 'Registrar otra vez';

  @override
  String screensMealPlanLoggedFor(String day) {
    return 'Registrado para $day.';
  }

  @override
  String get screensMealPlanMove => 'Mover';

  @override
  String get screensMealPlanChangeServings => 'Cambiar porciones';

  @override
  String get screensMealPlanRemove => 'Quitar';

  @override
  String get screensMealPlanSave => 'Guardar';

  @override
  String get screensMealPlanAddTitle => 'Añadir al plan';

  @override
  String get screensMealPlanMoveTitle => 'Mover a';

  @override
  String get screensMealPlanDay => 'Día';

  @override
  String get screensMealPlanMeal => 'Comida';

  @override
  String get screensMealPlanFromDishes => 'Mis platos';

  @override
  String get screensMealPlanFreeText => 'Texto libre';

  @override
  String get screensMealPlanSearchDishes => 'Busca en tus platos';

  @override
  String get screensMealPlanNoDishes =>
      'No se encontraron platos. Añade una entrada de texto libre.';

  @override
  String get screensMealPlanFreeTextName => '¿Qué tienes pensado comer?';

  @override
  String get screensMealPlanPerServingOptional => 'Por porción (opcional)';

  @override
  String get screensMealPlanKcalField => 'Energía (kcal)';

  @override
  String get screensMealPlanProteinField => 'Proteína (g)';

  @override
  String get screensMealPlanCarbsField => 'Carbohidratos (g)';

  @override
  String get screensMealPlanFatField => 'Grasa (g)';

  @override
  String get screensMealPlanServingsField => 'Porciones';

  @override
  String get screensMealPlanAdd => 'Añadir';

  @override
  String get screensMealPlanNameRequired => 'Escribe un nombre.';

  @override
  String screensMealPlanNumberRange(String min, String max) {
    return 'Escribe un número de $min a $max.';
  }

  @override
  String get screensMealPlanNeedsValuesTitle =>
      'Añade valores para registrarlo';

  @override
  String screensMealPlanNeedsValuesBody(String name) {
    return '$name aún no tiene valores nutricionales. Introdúcelos por porción.';
  }

  @override
  String get screensMealPlanError => 'No ha funcionado. Inténtalo de nuevo.';

  @override
  String screensMealPlanSlotFull(int max) {
    return 'Esta comida ya tiene $max elementos.';
  }

  @override
  String get screensMealPlanLocalNote =>
      'Tu plan se guarda solo en este dispositivo.';

  @override
  String get screensMealPlanExportTitle => 'Planes de comidas';

  @override
  String get screensMealPlanExportDescription => 'Tus planes semanales';

  @override
  String get componentsChatMealPlanProposalTitle => 'Propuesta de plan semanal';

  @override
  String get componentsChatMealPlanProposalAiNote =>
      'Generado por IA. Los valores nutricionales son estimaciones y pueden ser incorrectos. No se guarda nada hasta que lo añadas.';

  @override
  String get componentsChatMealPlanProposalWeek => 'Añadir a';

  @override
  String componentsChatMealPlanProposalSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count elementos al plan',
      one: 'Añadir 1 elemento al plan',
    );
    return '$_temp0';
  }

  @override
  String get componentsChatMealPlanProposalDismiss => 'Descartar';

  @override
  String get componentsChatMealPlanProposalSaved =>
      'Añadido a tu plan de comidas';

  @override
  String get componentsChatMealPlanProposalDismissed => 'Descartado';

  @override
  String get componentsChatMealPlanProposalOpenPlan => 'Abrir plan';

  @override
  String componentsChatMealPlanProposalRemove(String name) {
    return 'Quitar $name';
  }

  @override
  String get componentsChatMealPlanProposalInvalid =>
      'No se pudo leer esta propuesta de plan.';

  @override
  String componentsChatMealPlanProposalDayTotal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String get dishFormScaleAmounts => 'Escalar las cantidades con las porciones';

  @override
  String get dishFormSomeValuesMissing =>
      'Faltan valores en algunos ingredientes. El total puede ser demasiado bajo.';

  @override
  String get dishFormValuesNotChecked =>
      'Estos valores son los indicados por el autor y no se han comprobado.';

  @override
  String get dishFormValuesScaledNotChecked =>
      'Calculado a partir de los valores del autor y no comprobado.';

  @override
  String get communityMenuTitle => 'Comunidad';

  @override
  String get communityMenuSubtitle =>
      'Explora comidas que otras personas compartieron';

  @override
  String get communityTabLabel => 'Comunidad';

  @override
  String get communityTitle => 'Comunidad';

  @override
  String get communityIntroLine1 => 'Explora comidas compartidas sin cuenta.';

  @override
  String get communityIntroLine2 =>
      'Únete más tarde para añadir amigos y compartir las tuyas.';

  @override
  String get communityIntroLine3 => 'Todo aquí es opcional.';

  @override
  String get communityIntroBrowse => 'Explorar';

  @override
  String get communityIntroNotNow => 'Ahora no';

  @override
  String get communityIntroRules => 'Reglas de la comunidad';

  @override
  String get communityIntroPrivacy => 'Privacidad';

  @override
  String get communityDiscover => 'Descubrir';

  @override
  String get communityEmptyTitle => 'Aún no hay nada';

  @override
  String get communityEmptyText =>
      'Todavía nadie ha compartido una comida. Vuelve pronto.';

  @override
  String get communityOfflineBanner =>
      'Estás sin conexión. Se muestran las últimas publicaciones guardadas.';

  @override
  String get communityLoadFailed => 'No se pudieron cargar las publicaciones.';

  @override
  String get communityRetry => 'Reintentar';

  @override
  String get communityLoadMore => 'Cargar más';

  @override
  String get communityFromTracker => 'desde Tracker';

  @override
  String get communityFromPlatePal => 'desde PlatePal';

  @override
  String get communityNoAmounts => 'Aún sin cantidades';

  @override
  String communityCardNutrition(
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return '$calories kcal · P $protein · C $carbs · G $fat por ración';
  }

  @override
  String get communityAddToDishes => 'Añadir a mis platos';

  @override
  String get communityPostMenuTooltip => 'Más';

  @override
  String get communityMenuEatTogether => 'Comer juntos en PlatePal';

  @override
  String get communityMenuShareLink => 'Compartir enlace';

  @override
  String get communityMenuReport => 'Denunciar';

  @override
  String communityMenuBlock(String name) {
    return 'Bloquear a @$name';
  }

  @override
  String communityBlocked(String name) {
    return '@$name bloqueado. Sus publicaciones están ocultas.';
  }

  @override
  String get communityUnblock => 'Deshacer';

  @override
  String get communityAgoNow => 'ahora mismo';

  @override
  String communityAgoMinutes(int count) {
    return 'hace $count min';
  }

  @override
  String communityAgoHours(int count) {
    return 'hace $count h';
  }

  @override
  String communityAgoDays(int count) {
    return 'hace $count d';
  }

  @override
  String get communityTesterTitle => 'Ayúdanos a lanzar: hazte tester';

  @override
  String get communityTesterText =>
      'PlatePal aún no es público en Google Play. Necesita 12 testers durante 14 días. Es gratis y en Android son unos pasos cortos.';

  @override
  String get communityTesterTestPlatePal => 'Probar PlatePal';

  @override
  String get communityTesterInvite => 'Invitar a alguien a probar el Tracker';

  @override
  String communityTesterInviteText(String url) {
    return 'Ayuda a lanzar PlatePal Tracker: hazte tester. $url';
  }

  @override
  String get communityTesterDismiss => 'Cerrar';

  @override
  String get communityPostGone => 'Esta publicación ya no es pública.';

  @override
  String get communityPostNotFound => 'No se encontró esta publicación.';

  @override
  String get communityIngredients => 'Ingredientes';

  @override
  String communityPerServing(
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Por ración: $calories kcal · P $protein g · C $carbs g · G $fat g';
  }

  @override
  String communityWholeRecipe(
    String servings,
    String calories,
    String protein,
    String carbs,
    String fat,
  ) {
    return 'Receta completa ($servings raciones): $calories kcal · P $protein g · C $carbs g · G $fat g';
  }

  @override
  String get communityNoNutritionShared =>
      'El autor no compartió valores nutricionales';

  @override
  String get communityValuesNotChecked =>
      'Los valores provienen del autor y no se comprueban.';

  @override
  String get communityLogNow => 'Registrar ahora';

  @override
  String communityImportAttribution(String name) {
    return 'De @$name en plate-pal.de/recipes';
  }

  @override
  String get communityImportAgainTitle => 'Ya lo añadiste';

  @override
  String get communityImportAgainText =>
      '¿Quieres actualizar tu copia o añadirla como plato nuevo?';

  @override
  String get communityImportUpdateCopy => 'Actualizar mi copia';

  @override
  String get communityImportAddAsNew => 'Añadir como nuevo';

  @override
  String get communityEatTogetherFailed => 'No se pudo abrir PlatePal.';

  @override
  String get communityLinkPromptTitle => '¿Cargar esta publicación?';

  @override
  String get communityLinkPromptText =>
      'Abriste un enlace a una publicación. Al cargarla se contacta con el servidor de PlatePal. La comunidad sigue desactivada.';

  @override
  String get communityLinkLoad => 'Cargar';

  @override
  String get communityLinkCancel => 'Cancelar';

  @override
  String get communityReportTitle => 'Denunciar';

  @override
  String get communityReportReasonLabel => '¿Por qué lo denuncias?';

  @override
  String get communityReportExplanation => 'Explicación (opcional)';

  @override
  String get communityReportLegalReason => '¿Qué ley infringe? (opcional)';

  @override
  String get communityReportGoodFaith =>
      'Confirmo que mi denuncia es veraz y se hace de buena fe.';

  @override
  String get communityReportName => 'Tu nombre';

  @override
  String get communityReportEmail => 'Tu correo electrónico';

  @override
  String get communityReportSubmit => 'Enviar denuncia';

  @override
  String get communityReportSent => 'Gracias. Revisaremos tu denuncia.';

  @override
  String get communityReportFailed => 'No se pudo enviar la denuncia.';

  @override
  String get communityReportRateLimit =>
      'Demasiadas denuncias hoy. Inténtalo de nuevo mañana.';

  @override
  String get communityReportInvalidEmail =>
      'Introduce un correo electrónico válido.';

  @override
  String get communityReasonPrankOrNonsense => 'Broma o sinsentido';

  @override
  String get communityReasonNotFood => 'No es comida';

  @override
  String get communityReasonSpamOrAds => 'Spam o publicidad';

  @override
  String get communityReasonPeopleInPhoto => 'Personas en la foto';

  @override
  String get communityReasonNotOwnPhoto => 'No es la foto del autor';

  @override
  String get communityReasonMisleadingNutrition =>
      'Valores nutricionales engañosos';

  @override
  String get communityReasonDangerousAdvice => 'Consejo peligroso';

  @override
  String get communityReasonHateOrHarassment => 'Odio o acoso';

  @override
  String get communityReasonSexualContent => 'Contenido sexual';

  @override
  String get communityReasonIllegalContent => 'Contenido ilegal';

  @override
  String get communityReasonPersonalData => 'Datos personales';

  @override
  String get communityReasonDuplicate => 'Duplicado';

  @override
  String get communityReasonOther => 'Otro motivo';

  @override
  String get communityStatusInReview => 'En revisión';

  @override
  String get communityStatusPublished => 'Publicada';

  @override
  String get communityStatusRejected => 'No publicada';

  @override
  String get communityStatusRemoved => 'Eliminada';

  @override
  String get shareMenuEntry => 'Compartir en el escaparate';

  @override
  String get shareTitle => 'Compartir en el escaparate';

  @override
  String get shareAudienceEveryone =>
      'Todos · se revisa antes de aparecer en plate-pal.de/recipes';

  @override
  String get shareReviewNote =>
      'Un administrador revisa cada publicación antes de que aparezca. Hasta entonces aparece como «En revisión» en Mis publicaciones y solo la ves tú.';

  @override
  String get shareProfileLine =>
      'Las publicaciones públicas también aparecen en tu página de perfil pública.';

  @override
  String get sharePreview => 'Vista previa';

  @override
  String get sharePreviewUnavailable =>
      'Sin vista previa: este plato aún no se puede publicar.';

  @override
  String get shareAddPhoto => 'Añadir una foto';

  @override
  String get shareChangePhoto => 'Cambiar la foto';

  @override
  String get sharePhotoCamera => 'Cámara';

  @override
  String get sharePhotoGallery => 'Galería';

  @override
  String get sharePhotoRequired => 'Hace falta una foto de tu comida.';

  @override
  String get sharePhotoUnreadable => 'No se pudo leer esta foto. Elige otra.';

  @override
  String get shareCaptionLabel => 'Descripción (opcional)';

  @override
  String get shareIncludeNutrition => 'Compartir los valores nutricionales';

  @override
  String get shareIncludeNutritionHint =>
      'Las calorías y los macros se ven en la publicación. Desactívalo para ocultarlos.';

  @override
  String get shareRights =>
      'Es mi propia foto. Nadie se puede reconocer en ella, o han aceptado que se muestre públicamente.';

  @override
  String get shareSubmit => 'Compartir';

  @override
  String get shareSending => 'Enviando…';

  @override
  String get shareSentTitle => 'Enviado para revisión';

  @override
  String get shareSentText =>
      'Un administrador revisa cada publicación antes de que aparezca en plate-pal.de/recipes. Todavía no es público nada. Puedes seguir el estado en Mis publicaciones.';

  @override
  String get shareOpenMyPosts => 'Abrir Mis publicaciones';

  @override
  String get shareDone => 'Listo';

  @override
  String get shareMobileData =>
      'Estás con datos móviles. La foto y la receta solo se suben si lo permites.';

  @override
  String get shareUseMobileOnce => 'Usar datos móviles una vez';

  @override
  String get shareOffline =>
      'Sin conexión. Inténtalo de nuevo cuando estés en línea.';

  @override
  String get sharePausedTitle => 'Compartir está en pausa';

  @override
  String get sharePausedText =>
      'Compartir en el escaparate no está disponible para tu cuenta ahora mismo.';

  @override
  String get shareClose => 'Cerrar';

  @override
  String get payloadErrEmptyTitle => 'Ponle primero un nombre al plato.';

  @override
  String get payloadErrTitleTooLong =>
      'El nombre del plato es demasiado largo (80 caracteres como máximo).';

  @override
  String get payloadErrCaptionTooLong =>
      'La descripción es demasiado larga (600 caracteres como máximo).';

  @override
  String get payloadErrNoIngredients =>
      'Añade primero al menos un ingrediente al plato.';

  @override
  String get payloadErrTooManyIngredients =>
      'El plato tiene demasiados ingredientes (50 como máximo).';

  @override
  String get payloadErrContainsLink =>
      'Los nombres y las descripciones no pueden contener enlaces, direcciones de correo ni números de teléfono.';

  @override
  String get payloadErrTooLarge =>
      'Este plato es demasiado grande para compartirlo.';

  @override
  String get payloadErrInvalidText =>
      'El nombre o la descripción tienen caracteres que no se pueden mostrar. Quítalos e inténtalo de nuevo.';

  @override
  String get payloadErrInvalidIngredient =>
      'Un ingrediente tiene un nombre o una unidad vacíos o demasiado largos, o caracteres que no se pueden mostrar.';

  @override
  String get payloadErrValueTooLarge =>
      'Una cantidad o un valor nutricional es demasiado grande para compartirlo. Revisa los números del plato.';

  @override
  String get showcaseErrGeneric => 'No se pudo compartir. Inténtalo más tarde.';

  @override
  String get showcaseErrNetwork =>
      'No se pudo conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get showcaseErrImageTooLarge =>
      'La foto es demasiado grande. Elige una más pequeña.';

  @override
  String get showcaseErrBadImage =>
      'No se puede usar esta foto. Elige una foto JPEG o PNG de tu comida.';

  @override
  String get showcaseErrRateLimit =>
      'Demasiadas solicitudes. Inténtalo de nuevo en un rato.';

  @override
  String get showcaseErrPostLimit =>
      'Has alcanzado el límite de publicaciones por ahora. Inténtalo más tarde.';

  @override
  String get showcaseErrPaused =>
      'Compartir en el escaparate no está disponible para tu cuenta ahora mismo.';

  @override
  String get showcaseErrProfileRequired =>
      'Crea primero tu perfil de la comunidad.';

  @override
  String get showcaseErrPostExists =>
      'Este plato ya está en revisión o es público. Retira primero esa publicación en Mis publicaciones.';

  @override
  String get showcaseErrHandleTaken =>
      'Ese nombre de usuario ya está en uso. Elige otro.';

  @override
  String get showcaseErrBadProfile =>
      'No se aceptaron los datos de tu perfil. Revisa el nombre de usuario y el nombre.';

  @override
  String get showcaseErrRulesRequired =>
      'No se pudieron aceptar las normas. Actualiza la app e inténtalo de nuevo.';

  @override
  String get showcaseErrEmailUnverified =>
      'Confirma primero la dirección de correo de tu cuenta PlatePal.';

  @override
  String get showcaseErrLoginRequired =>
      'Inicia sesión primero en tu cuenta PlatePal.';

  @override
  String get showcaseErrQueueFull =>
      'La cola de revisión está llena ahora mismo. Inténtalo más tarde.';

  @override
  String get showcaseErrBadPost =>
      'No se aceptó esta publicación. Revisa el nombre, la descripción y los ingredientes por si hay enlaces, datos de contacto o caracteres raros.';

  @override
  String get showcaseErrOff =>
      'El escaparate está desactivado en este momento.';

  @override
  String get joinTitle => 'Unirte a la comunidad';

  @override
  String get joinIntro =>
      'Elige el nombre que se muestra en tus publicaciones. Nada es público hasta que un administrador apruebe una publicación.';

  @override
  String get joinHandle => 'Nombre de usuario';

  @override
  String get joinHandleHelp =>
      'De 3 a 20 caracteres: a a z, 0 a 9 y _, empezando por una letra';

  @override
  String get joinHandleInvalid =>
      'Usa de 3 a 20 caracteres: a a z, 0 a 9 y _, empezando por una letra.';

  @override
  String get joinDisplayName => 'Nombre visible';

  @override
  String get joinDisplayNameInvalid => 'Usa de 1 a 30 caracteres visibles.';

  @override
  String get joinAvatar => 'Avatar';

  @override
  String get joinRules =>
      'Acepto las normas de la comunidad y he leído la política de privacidad.';

  @override
  String get joinNoPeople =>
      'Publica solo fotos de tus propias comidas. No muestres a personas sin su consentimiento.';

  @override
  String get joinAgeTitle => '¿Tienes 16 años o más?';

  @override
  String get joinAgeYes => 'Sí, tengo 16 años o más';

  @override
  String get joinAgeNo => 'No, soy menor';

  @override
  String get joinUnderAge =>
      'Debes tener 16 años o más para publicar. Aun así puedes explorar la comunidad.';

  @override
  String get joinSubmit => 'Unirme y continuar';

  @override
  String get joinRulesLink => 'Leer las normas';

  @override
  String get joinPrivacyLink => 'Política de privacidad';

  @override
  String get myPostsTitle => 'Mis publicaciones';

  @override
  String get myPostsOpen => 'Mis publicaciones';

  @override
  String get myPostsEmpty => 'Todavía no has compartido ninguna comida.';

  @override
  String get myPostsLoadFailed => 'No se pudieron cargar tus publicaciones.';

  @override
  String get myPostsStatusPublic => 'Público';

  @override
  String get myPostsInReviewHint =>
      'Esperando a un administrador. Solo la ves tú.';

  @override
  String get myPostsDelete => 'Eliminar';

  @override
  String get myPostsDeleteTitle => '¿Eliminar esta publicación?';

  @override
  String get myPostsDeleteText =>
      'La publicación y su foto se quitan del escaparate. Tu plato se queda en la app.';

  @override
  String get myPostsDeleteConfirm => 'Eliminar';

  @override
  String get myPostsDeleteFailed => 'No se pudo eliminar la publicación.';

  @override
  String get myPostsReasonsTitle => 'Por qué esta publicación no es pública';

  @override
  String myPostsRestriction(String value) {
    return 'Qué ha pasado: $value';
  }

  @override
  String get myPostsGround => 'Motivo';

  @override
  String get myPostsClause => 'Norma';

  @override
  String get myPostsFacts => 'Hechos';

  @override
  String myPostsRedress(String date) {
    return 'Puedes recurrir hasta el $date.';
  }

  @override
  String get myPostsRestrictionNotPublished => 'No publicada';

  @override
  String get myPostsRestrictionRemoved => 'Eliminada';

  @override
  String get myPostsRestrictionRemovedEverywhere => 'Eliminada en todas partes';

  @override
  String get myPostsMenu => 'Más';

  @override
  String get myPostsTurnOff => 'Desactivar la comunidad';

  @override
  String get myPostsTurnOffTitle => '¿Desactivar la comunidad?';

  @override
  String get myPostsTurnOffText =>
      'Esto solo oculta la comunidad en este teléfono y detiene todo contacto con ella. Tu perfil y tus publicaciones siguen en el servidor y las públicas siguen siendo públicas. Para quitarlas, usa «Salir de la comunidad».';

  @override
  String get myPostsTurnOffConfirm => 'Desactivar';

  @override
  String get myPostsCancel => 'Cancelar';

  @override
  String get myPostsRetry => 'Reintentar';

  @override
  String get myPostsLeave =>
      'Salir de la comunidad y eliminar mis publicaciones';

  @override
  String get myPostsLeaveTitle => '¿Salir de la comunidad?';

  @override
  String get myPostsLeaveText =>
      'Tu perfil de la comunidad y todas tus publicaciones y fotos se eliminan del servidor. Tu cuenta PlatePal y tus propios platos en la app se conservan. No se puede deshacer.';

  @override
  String get myPostsLeaveConfirm => 'Eliminar y salir';

  @override
  String get myPostsLeaveFailed =>
      'No se pudo salir. No se cambió nada. Inténtalo más tarde.';

  @override
  String get myPostsAutomatedYes => 'Detección automática: sí';

  @override
  String get myPostsAutomatedNo => 'Detección automática: no';

  @override
  String get myPostsDecidedByPerson => 'Decidido por una persona';

  @override
  String get myPostsDecidedAutomatically => 'Decidido automáticamente';

  @override
  String get myPostsRedressTitle => 'Cómo puedes recurrir';

  @override
  String get myPostsRedressComplaint =>
      '1. Reclamación ante nosotros, en un plazo de 6 meses: escribe a info@plate-pal.de e indica la publicación. La decide una persona.';

  @override
  String get myPostsRedressOutOfCourt =>
      '2. Resolución extrajudicial de litigios: puedes acudir a un organismo certificado de tu elección (art. 21 DSA).';

  @override
  String get myPostsRedressCourt =>
      '3. Tribunales: siempre puedes acudir a los tribunales.';

  @override
  String get screensAppIconTitle => 'Icono de la app';

  @override
  String get screensAppIconSubtitle =>
      'Elige el icono de tu pantalla de inicio';

  @override
  String get screensAppIconHint =>
      'Tu nuevo icono aparece en cuanto sales de la app. En algunos móviles tendrás que volver a ponerlo en la pantalla de inicio.';

  @override
  String get screensAppIconChangeFailed =>
      'No se pudo cambiar el icono. Inténtalo de nuevo.';

  @override
  String get screensAppIconClassic => 'Clásico';

  @override
  String get screensAppIconNeon => 'Neón';

  @override
  String get screensAppIconBeast => 'Modo bestia';

  @override
  String get screensAppIconNinja => 'Ninja';

  @override
  String get screensAppIconLift => 'Peso pesado';

  @override
  String get screensAppIconPixel => '8 bits';

  @override
  String get communitySoonTitle => 'La comunidad abre pronto';

  @override
  String get communitySoonText =>
      'El feed de la comunidad aún no está abierto. Lo estamos preparando, así que vuelve a mirar dentro de poco.';

  @override
  String get screensSettingsChatAgentSettingsFoodPhotoTitle =>
      'Nuevo análisis de fotos de comida (prueba)';

  @override
  String get screensSettingsChatAgentSettingsFoodPhotoSubtitle =>
      'Un modelo especializado estima ingredientes y pesos a partir de tus fotos de comida. Desactívalo para volver al análisis anterior y poder comparar ambos.';

  @override
  String get componentsChatDishSuggestionCardFoodPhotoSource =>
      'Modelo de fotos de comida (prueba)';

  @override
  String get servicesChatAgentFoodPhotoNeutralReply =>
      'He analizado tu foto. Los ingredientes, el peso y las calorías están en la tarjeta del plato de abajo. Revisa allí el peso si no te parece correcto.';
}
