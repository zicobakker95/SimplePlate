// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get update => 'Actualizar';

  @override
  String get reset => 'Restablecer';

  @override
  String get remove => 'Quitar';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Añadir';

  @override
  String get logAction => 'Registrar';

  @override
  String get getStarted => 'Empezar';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get letsGo => '¡Vamos!';

  @override
  String get skipForNow => 'Omitir por ahora';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get navToday => 'Hoy';

  @override
  String get navHistory => 'Historial';

  @override
  String get navGoals => 'Objetivos';

  @override
  String get macroCalories => 'Calorías';

  @override
  String get macroProtein => 'Proteína';

  @override
  String get macroCarbs => 'Carbs';

  @override
  String get macroFat => 'Grasa';

  @override
  String get fieldCalories => 'Calorías';

  @override
  String get fieldProtein => 'Proteína';

  @override
  String get fieldCarbohydrates => 'Carbohidratos';

  @override
  String get fieldFat => 'Grasa';

  @override
  String get fieldDailyCalories => 'Calorías diarias';

  @override
  String get fieldProteinPct => 'Proteína %';

  @override
  String get fieldCarbsPct => 'Carbohidratos %';

  @override
  String get fieldFatPct => 'Grasa %';

  @override
  String get calculatedCalories => 'Calorías calculadas';

  @override
  String get goalModeManual => 'Manual';

  @override
  String get goalModePercent => '% → Macros';

  @override
  String get goalModeMacros => 'Macros → kcal';

  @override
  String get goalModeManualDesc =>
      'Introduce tus calorías y gramos de macros directamente.';

  @override
  String get goalModePercentDesc =>
      'Introduce las calorías totales y la división en % — los gramos se calculan en vivo.';

  @override
  String get goalModeMacrosDesc =>
      'Introduce tus gramos de macros — las calorías totales se calculan en vivo.';

  @override
  String get pctTotalOk => 'Los porcentajes suman 100% ✓';

  @override
  String pctTotalOff(int sum) {
    return 'Los porcentajes suman $sum% (deben ser 100%)';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → $grams g de proteína';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → $grams g de carbohidratos';
  }

  @override
  String pctHintFat(int grams) {
    return '  → $grams g de grasa';
  }

  @override
  String get welcomeTitle => 'Te damos la bienvenida a PlateSimple';

  @override
  String get welcomeSubtitle =>
      'Conteo de calorías rápido y limpio.\nEscaneo de códigos de barras gratis. Sin lío.';

  @override
  String get onbSetGoalsTitle => 'Define tus objetivos diarios';

  @override
  String get onbSetGoalsSubtitle =>
      'Puedes cambiarlos cuando quieras en Objetivos.';

  @override
  String get onbStayOnTrackTitle => 'Mantén el rumbo';

  @override
  String get onbStayOnTrackBody =>
      'Permite las notificaciones para recordarte registrar comidas y mantener tu racha viva.';

  @override
  String get goalsDailyTargets => 'Objetivos nutricionales diarios';

  @override
  String get goalsChooseHow => 'Elige cómo quieres definir tus objetivos.';

  @override
  String get goalsCalcTdee => 'Calcular con TDEE / IMC';

  @override
  String get goalsSaveBtn => 'Guardar objetivos';

  @override
  String get goalsSavedSnack => '¡Objetivos guardados!';

  @override
  String get waterTrackingTitle => 'Registro de agua';

  @override
  String get waterTrackingSubtitle =>
      'Controla tu consumo diario de agua en la pantalla de inicio.';

  @override
  String get waterShowTracker => 'Mostrar registro de agua';

  @override
  String get waterShowTrackerSub =>
      'Muestra la tarjeta de agua en la pantalla Hoy';

  @override
  String get waterDailyGoal => 'Objetivo diario';

  @override
  String get waterGlassesUnit => 'vasos';

  @override
  String get water => 'Agua';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal vasos';
  }

  @override
  String get resetWaterTitle => '¿Restablecer agua?';

  @override
  String get resetWaterBody => '¿Volver a poner a 0 el conteo de agua de hoy?';

  @override
  String get reminderTitle => 'Recordatorio diario';

  @override
  String get reminderSubtitle =>
      'Recibe un aviso diario para registrar tus comidas.';

  @override
  String get reminderEnable => 'Activar recordatorio';

  @override
  String get reminderEnableSub => 'Envía una notificación diaria';

  @override
  String get reminderTimeLabel => 'Hora del recordatorio';

  @override
  String get feedbackTitle => 'Opiniones';

  @override
  String get feedbackBody =>
      'Soy un desarrollador independiente y tu opinión ayuda a mejorar PlateSimple. ¡Menos de un minuto!';

  @override
  String get feedbackShare => 'Compartir opinión';

  @override
  String get rateApp => 'Valorar PlateSimple';

  @override
  String get rateAppSub => 'Una reseña ayuda a otros a encontrar PlateSimple';

  @override
  String get dataExportTitle => 'Copia de seguridad y exportación';

  @override
  String get dataExportSubtitle =>
      'Tus datos se quedan en este dispositivo. Guarda una copia en un lugar seguro.';

  @override
  String get exportCsv => 'Exportar como CSV';

  @override
  String get exportCsvSub => 'Compatible con hojas de cálculo';

  @override
  String get aboutTitle => 'Acerca de PlateSimple';

  @override
  String get moreFromZiba => 'Más de ZiBa';

  @override
  String appVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get foodDataCredit =>
      'Datos de alimentos de Open Food Facts (openfoodfacts.org): una base de datos abierta, hecha entre todos.';

  @override
  String get premiumBannerUpgradeTitle => 'Mejorar a Premium';

  @override
  String get premiumBannerMemberTitle => 'Eres miembro Premium';

  @override
  String get premiumBannerUpgradeSub =>
      'Análisis semanales · Tendencia de peso · Sincronización de Salud · Sin anuncios';

  @override
  String get premiumBannerMemberSub =>
      'Análisis semanales · Tendencia de peso · Sincronización de Salud · Sin anuncios';

  @override
  String get tdeeTitle => 'Calculadora TDEE';

  @override
  String get tdeeSubtitle =>
      'Introduce tus datos para calcular tu gasto energético diario total y fijar tu objetivo de calorías automáticamente.';

  @override
  String get sexMale => 'Hombre';

  @override
  String get sexFemale => 'Mujer';

  @override
  String get fieldAge => 'Edad';

  @override
  String get fieldHeight => 'Altura';

  @override
  String get fieldWeight => 'Peso';

  @override
  String get unitYears => 'años';

  @override
  String get activityLevelLabel => 'Nivel de actividad';

  @override
  String get goalLabel => 'Objetivo';

  @override
  String get calculate => 'Calcular';

  @override
  String get tdeeInvalid => 'Introduce valores válidos en todos los campos.';

  @override
  String get yourResults => 'Tus resultados';

  @override
  String get bmrLabel => 'TMB (tasa metabólica basal)';

  @override
  String get tdeeMaintenance => 'TDEE (mantenimiento)';

  @override
  String get tdeeNoteUnderweight =>
      'Tu peso ya es más bien bajo, así que este objetivo lo mantiene en lugar de reducirlo.';

  @override
  String get tdeeNoteMinor =>
      'Todavía estás creciendo, así que este objetivo cubre lo que necesitas en lugar de recortar calorías.';

  @override
  String get bmiLabel => 'IMC';

  @override
  String get suggestedGoals => 'Objetivos sugeridos';

  @override
  String get applyGoals => 'Aplicar estos objetivos';

  @override
  String get tdeeAppliedSnack =>
      '¡Objetivos actualizados con la calculadora TDEE!';

  @override
  String get activitySedentary => 'Sedentario (poco o nada de ejercicio)';

  @override
  String get activityLight => 'Ligeramente activo (1–3 días/semana)';

  @override
  String get activityModerate => 'Moderadamente activo (3–5 días/semana)';

  @override
  String get activityVery => 'Muy activo (6–7 días/semana)';

  @override
  String get activityExtra =>
      'Extremadamente activo (trabajo físico + entrenamiento)';

  @override
  String get goalLose => 'Perder peso';

  @override
  String get goalMaintain => 'Mantener peso';

  @override
  String get goalGain => 'Ganar peso';

  @override
  String get bmiUnderweight => 'Bajo peso';

  @override
  String get bmiNormal => 'Peso normal';

  @override
  String get bmiOverweight => 'Sobrepeso';

  @override
  String get bmiObese => 'Obesidad';

  @override
  String get todayShareTooltip => 'Comparte tu día';

  @override
  String get todayCopyTooltip => 'Copiar las comidas de ayer';

  @override
  String get logFood => 'Registrar comida';

  @override
  String get emptyTodayTitle => 'Nada registrado hoy todavía';

  @override
  String get emptyTodayBody =>
      'Registra tu primera comida para empezar a controlar calorías y macros.';

  @override
  String get copyYesterdayTitle => '¿Copiar ayer?';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Copiar $count elementos de ayer a hoy?',
      one: '¿Copiar 1 elemento de ayer a hoy?',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => 'No se registró nada ayer.';

  @override
  String get copyAction => 'Copiar';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se copiaron $count elementos de ayer.',
      one: 'Se copió 1 elemento de ayer.',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal consumidas';

  @override
  String get netKcal => 'kcal netas';

  @override
  String kcalLeft(int n) {
    return '$n restantes';
  }

  @override
  String kcalOver(int n) {
    return '$n de más';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n quemadas';
  }

  @override
  String get bodyWeight => 'Peso corporal';

  @override
  String get notLoggedToday => 'No registrado hoy';

  @override
  String get logWeight => 'Registrar peso';

  @override
  String get weightInvalid => 'Introduce un peso válido.';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  registrado hoy';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  registrado el $date';
  }

  @override
  String get healthSync => 'Sincronización de Salud';

  @override
  String get healthConnectApple =>
      'Conecta Apple Salud para importar calorías quemadas y sincronizar tu nutrición.';

  @override
  String get healthConnectGoogle =>
      'Conecta Google Health Connect para importar calorías quemadas y sincronizar tu nutrición.';

  @override
  String get connectHealth => 'Conectar Salud';

  @override
  String get healthDeniedIos =>
      'Abre Ajustes → Privacidad y seguridad → Salud → PlateSimple para conceder acceso.';

  @override
  String get healthDeniedAndroid =>
      'Abre Health Connect y concede permisos a PlateSimple.';

  @override
  String get statSteps => 'Pasos';

  @override
  String get statBurned => 'Quemadas';

  @override
  String get syncNutrition => 'Sincronizar nutrición con Salud';

  @override
  String get healthSynced => '¡Nutrición sincronizada con Salud!';

  @override
  String get healthWriteFailed => 'No se pudo escribir en Salud.';

  @override
  String get healthNotGranted =>
      'Acceso a Salud no concedido. Revisa los permisos.';

  @override
  String get activity => 'Actividad';

  @override
  String get noActivityToday => 'Sin actividad registrada hoy.';

  @override
  String get addActivity => 'Añadir actividad';

  @override
  String get logActivityTitle => 'Registrar actividad';

  @override
  String get presets => 'Predefinidos';

  @override
  String get manual => 'Manual';

  @override
  String get activityNameLabel => 'Nombre de la actividad';

  @override
  String get activityNameHint => 'p. ej. Fútbol, Bailar…';

  @override
  String get caloriesBurnedLabel => 'Calorías quemadas';

  @override
  String get durationLabel => 'Duración';

  @override
  String estimatedBurned(int n) {
    return 'Estimado: ~$n kcal quemadas';
  }

  @override
  String get enterValidDuration => 'Introduce una duración válida.';

  @override
  String get enterCaloriesBurned => 'Introduce las calorías quemadas.';

  @override
  String get selectActivityFirst => 'Selecciona primero una actividad.';

  @override
  String get customActivity => 'Actividad personalizada';

  @override
  String get actWalking => 'Caminar';

  @override
  String get actRunning => 'Correr';

  @override
  String get actCycling => 'Ciclismo';

  @override
  String get actSwimming => 'Natación';

  @override
  String get actWeightTraining => 'Pesas';

  @override
  String get actYoga => 'Yoga';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => 'Senderismo';

  @override
  String get mealBreakfast => 'Desayuno';

  @override
  String get mealLunch => 'Almuerzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnack => 'Tentempié';

  @override
  String get deleteEntryTitle => '¿Eliminar entrada?';

  @override
  String deleteEntryBody(String name, String meal) {
    return '¿Quitar «$name» de $meal?';
  }

  @override
  String get tapToEdit => 'toca para editar';

  @override
  String get servingSizeLabel => 'Tamaño de la ración';

  @override
  String get addFoodTitle => 'Añadir comida';

  @override
  String get pickIngredientTitle => 'Elegir ingrediente';

  @override
  String get tabSearch => 'Buscar';

  @override
  String get tabRecentFav => 'Recientes y favoritos';

  @override
  String get tabRecipes => 'Recetas';

  @override
  String get tabMyFoods => 'Mis alimentos';

  @override
  String get searchHint => 'Buscar alimentos…';

  @override
  String get scanTooltip => 'Escanear código de barras';

  @override
  String get createCustomFood => 'Crear alimento personalizado';

  @override
  String get sectionFavourites => 'Favoritos ⭐';

  @override
  String get sectionRecent => 'Recientes';

  @override
  String get noFoodsYet => 'Aún no hay alimentos.';

  @override
  String get unlockScannerTitle => 'Desbloquear escáner de códigos de barras';

  @override
  String get unlockScannerBody =>
      'Mira un anuncio breve para desbloquear el escáner de códigos de barras el resto del día.';

  @override
  String get watchAd => 'Ver anuncio';

  @override
  String get adUnavailable =>
      'Anuncio no disponible ahora. Inténtalo en un momento.';

  @override
  String get productNotFound => 'Producto no encontrado en la base de datos.';

  @override
  String get createNewRecipe => 'Crear nueva receta';

  @override
  String get noRecipesYet =>
      'Aún no hay recetas.\nToca «Crear nueva receta» para empezar.';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raciones',
      one: '1 ración',
    );
    return '$kcal kcal/ración  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return '$kcal kcal por ración';
  }

  @override
  String get servingsToLog => 'Raciones a registrar';

  @override
  String get createRecipeTitle => 'Crear receta';

  @override
  String get editRecipeTitle => 'Editar receta';

  @override
  String get recipeNameLabel => 'Nombre de la receta';

  @override
  String get recipeNameRequired => 'El nombre de la receta es obligatorio.';

  @override
  String get recipeDescLabel => 'Descripción (opcional)';

  @override
  String get servingsLabel => 'Raciones';

  @override
  String get ingredients => 'Ingredientes';

  @override
  String get addAtLeastOne => 'Añade al menos un ingrediente.';

  @override
  String get noIngredientsYet => 'Aún no hay ingredientes.';

  @override
  String get nutritionSummary => 'Resumen nutricional';

  @override
  String get total => 'Total';

  @override
  String get perServing => 'Por ración';

  @override
  String perServingCount(int count) {
    return 'Por ración ($count raciones)';
  }

  @override
  String get createCustomFoodTitle => 'Crear alimento personalizado';

  @override
  String get foodDetailsSection => 'Detalles del alimento';

  @override
  String get valuesPer100 => 'Los valores son por 100 g / 100 ml.';

  @override
  String get foodNameLabel => 'Nombre del alimento';

  @override
  String get brandOptional => 'Marca (opcional)';

  @override
  String get nutritionPer100 => 'Nutrición por 100 g';

  @override
  String get fieldRequired => 'Obligatorio';

  @override
  String get enterValidNumber => 'Introduce un número válido';

  @override
  String get saveAndLog => 'Guardar y registrar ración';

  @override
  String get removeFavourite => 'Quitar de favoritos';

  @override
  String get addToFavourites => 'Añadir a favoritos';

  @override
  String get servingSizeG => 'Tamaño de la ración (g)';

  @override
  String get unitGram => 'Gramo';

  @override
  String get unitTablespoon => 'Cucharada';

  @override
  String get unitTeaspoon => 'Cucharadita';

  @override
  String get unitCup => 'Taza';

  @override
  String get unitPiece => 'Pieza';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => 'Añadir a';

  @override
  String addToMeal(String meal) {
    return 'Añadir a $meal';
  }

  @override
  String get scanBarcodeTitle => 'Escanear código de barras';

  @override
  String get historyTitle => 'Historial';

  @override
  String get noLoggedDays => 'Aún no hay días registrados.';

  @override
  String get noEntriesThatDay => 'No se registraron alimentos este día.';

  @override
  String get today => 'Hoy';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get weeklyInsights => 'Análisis semanales';

  @override
  String get premiumFeature => 'Función Premium';

  @override
  String get upgradeToPremium => 'Mejorar a Premium';

  @override
  String get sevenDayAverage => 'Media de 7 días';

  @override
  String kcalAvg(int n) {
    return '$n kcal med.';
  }

  @override
  String get kcalAvgEmpty => '— kcal med.';

  @override
  String get weightTrend => 'Tendencia de peso';

  @override
  String get prevMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get shareDayTitle => 'Comparte tu día';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => '¡Objetivo logrado!';

  @override
  String ofGoal(int n) {
    return 'objetivo: $n';
  }

  @override
  String get trackedWith => 'registrado con PlateSimple';

  @override
  String get preparing => 'Preparando…';

  @override
  String get share => 'Compartir';

  @override
  String shareText(String url) {
    return 'Mi nutrición de hoy — registrada con PlateSimple 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple Premium';

  @override
  String get premiumSubtitle =>
      'Análisis semanales · Tendencia de peso · Sincronización de Salud · Sin anuncios';

  @override
  String get featInsightsTitle => 'Análisis semanales (7 días)';

  @override
  String get featInsightsSub =>
      'Ve tu gráfico de calorías y tu media de 7 días de un vistazo.';

  @override
  String get featAdFreeTitle => 'Sin anuncios';

  @override
  String get featAdFreeSub =>
      'Sin anuncios intersticiales ni recompensados. Nunca.';

  @override
  String get featSupportTitle => 'Apoya a un desarrollador independiente';

  @override
  String get featSupportSub =>
      'PlateSimple lo crea y mantiene una sola persona. Tu suscripción lo mantiene en marcha.';

  @override
  String get loadPricingError =>
      'No se pudieron cargar los precios.\nComprueba tu conexión e inténtalo de nuevo.';

  @override
  String get choosePlan => 'Elige un plan';

  @override
  String get alreadyPremium => 'Ya eres Premium ✓';

  @override
  String get subscribe => 'Suscribirse';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get termsOfUse => 'Términos de uso';

  @override
  String get subsRenew =>
      'Las suscripciones se renuevan automáticamente. Cancela cuando quieras en los ajustes de tu dispositivo.';

  @override
  String get premiumRestored => '¡Premium restaurado correctamente!';

  @override
  String get noSubFound => 'No se encontró ninguna suscripción activa.';

  @override
  String get paymentPending =>
      'Pago pendiente. Premium se activará automáticamente en cuanto se complete el pago.';

  @override
  String get planYearly => 'Anual';

  @override
  String get planMonthly => 'Mensual';

  @override
  String get bestValue => 'MEJOR VALOR';

  @override
  String get billedYearly => 'Se cobra una vez al año';

  @override
  String get billedMonthly => 'Se cobra mensualmente';

  @override
  String get freeTrial => 'Prueba gratis';

  @override
  String get legendUnder => 'Por debajo';

  @override
  String get legendOnTarget => 'En objetivo';

  @override
  String get legendOver => 'Por encima';

  @override
  String get notifTitle => 'Hora de registrar tus comidas 🥗';

  @override
  String get notifBody => 'Mantén tu racha — ¡registra lo que comiste hoy!';

  @override
  String get notifChannelName => 'Recordatorios diarios';

  @override
  String get notifChannelDesc => 'Te recuerda registrar tus comidas cada día';

  @override
  String get servingOne => '1 ración';

  @override
  String servingMany(String count) {
    return '$count raciones';
  }

  @override
  String get gramsPerServingLabel => 'Tamaño de ración (g)';

  @override
  String get gramsPerServingHint =>
      'Opcional. Muestra las cantidades también como raciones, p. ej. 100 g (2 raciones).';

  @override
  String get unlockWithAdToday => 'Ver un anuncio para verlo hoy';

  @override
  String get unlockedForToday => 'Desbloqueado por hoy';

  @override
  String get unlockAdUnavailable =>
      'No hay ningún vídeo disponible ahora. Inténtalo en un momento.';

  @override
  String get retry => 'Reintentar';

  @override
  String get sectionYourFoods => 'Tus alimentos';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => 'Resultados guardados';

  @override
  String get searchOfflineCached => 'Sin conexión · resultados guardados';

  @override
  String get searchTypeMore => 'Buscando en Open Food Facts mientras escribes…';

  @override
  String get searchEmptyPrompt =>
      'Busca en Open Food Facts o escanea un código de barras.\nLos alimentos que registres aparecerán aquí.';

  @override
  String noMatchFor(String query) {
    return 'Sin resultados para «$query»';
  }

  @override
  String get noMatchHint =>
      'Añádelo tú mismo: tarda unos segundos y podrás reutilizarlo.';

  @override
  String get addAsCustomFood => 'Añadir como alimento personalizado';

  @override
  String get quickAddCalories => 'Añadir calorías rápido';

  @override
  String get quickAddTitle => 'Añadir rápido';

  @override
  String get quickAddNameLabel => 'Nombre (opcional)';

  @override
  String get optionalMacros => 'Macros (opcional)';

  @override
  String get weightUnitTitle => 'Unidad de peso';

  @override
  String get weightUnitSub => 'Para registrar y para el gráfico de tendencia.';

  @override
  String get goalsWeightSubtitle =>
      'Registra tu peso aquí o desde Hoy. El gráfico de tendencia está en Historial.';

  @override
  String weightTrendDays(int n) {
    return '$n días';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return '$delta en $days días';
  }

  @override
  String get weightTrendNoChange =>
      'Vuelve a registrarlo en unos días para ver el cambio.';

  @override
  String get weightTrendNeedMore =>
      'Registra tu peso un par de veces más y la tendencia aparecerá aquí.';

  @override
  String get weightTrendTeaserSub =>
      'Gráfico de 30 y 90 días con una media de 7 días que suaviza las variaciones diarias.';

  @override
  String get weightTrendLoggedLegend => 'Registrado';

  @override
  String get weightTrendAverageLegend => 'Media de 7 días';

  @override
  String get healthSyncSettingApple => 'Sincronizar con Apple Salud';

  @override
  String get healthSyncSettingGoogle => 'Sincronizar con Health Connect';

  @override
  String get healthSyncSettingSubtitle =>
      'Mantén tu app de salud al día con lo que registras aquí.';

  @override
  String get healthSyncExplainApple =>
      'Si está activo, PlateSimple escribe en Apple Salud las calorías, los macros y el peso que registras, y lee de ahí tus pasos, calorías activas y peso. Tú decides exactamente qué permitir en el aviso de Salud. No se envía nada a ningún otro sitio.';

  @override
  String get healthSyncExplainGoogle =>
      'Si está activo, PlateSimple escribe en Health Connect las calorías, los macros y el peso que registras, y lee de ahí tus calorías activas y peso. Tú decides exactamente qué permitir en el aviso de Health Connect. No se envía nada a ningún otro sitio.';

  @override
  String get healthSyncPremiumOnly =>
      'La sincronización de Salud forma parte de Premium.';

  @override
  String get healthSyncTeaserSub =>
      'Envía lo que registras a Apple Salud o Health Connect y recupera pasos y peso.';

  @override
  String get statWeight => 'Peso';

  @override
  String get healthWeightImported => 'Peso de Salud añadido a tu registro.';

  @override
  String healthAddWeightToLog(String weight) {
    return 'Añadir $weight al registro';
  }

  @override
  String get featWeightTrendTitle => 'Tendencia de peso';

  @override
  String get featWeightTrendSub =>
      'Gráfico de 30 y 90 días con media de 7 días y tu cambio en el periodo.';

  @override
  String get featHealthSyncTitle => 'Sincronización de Salud';

  @override
  String get featHealthSyncSub =>
      'Las calorías y el peso registrados van a Apple Salud o Health Connect; los pasos y el peso vuelven.';

  @override
  String get privacyOptions => 'Opciones de privacidad';

  @override
  String get privacyOptionsSubtitle =>
      'Cambia tu consentimiento para anuncios personalizados';

  @override
  String get appearanceTitle => 'Apariencia';

  @override
  String get appearanceSubtitle => 'Igual que tu teléfono o elige un estilo.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get goalReachedToast => '¡Justo en tu objetivo hoy! Bien hecho.';

  @override
  String get waterGoalToast => '¡Meta de agua alcanzada! Salud.';

  @override
  String foodLoggedToast(String food, String meal) {
    return '$food añadido a $meal';
  }

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get searchStartTitle => '¿Qué hay en tu plato?';

  @override
  String get mealEmptyHint => 'Nada aún';

  @override
  String get scanHint => 'Coloca el código de barras dentro del marco';

  @override
  String get torchTooltip => 'Linterna';

  @override
  String get waterAddGlass => 'Añadir un vaso';

  @override
  String get waterRemoveGlass => 'Quitar un vaso';

  @override
  String get premiumTag => 'Premium';

  @override
  String get adNotReadyTitle => 'Ahora no hay vídeo';

  @override
  String get adNotReadyPremiumHint =>
      'Con Premium lo tienes siempre, sin anuncios.';

  @override
  String get shareFailed => 'No se pudo compartir. Inténtalo de nuevo.';

  @override
  String get reminderPermissionDenied =>
      'Las notificaciones de PlateSimple están desactivadas. Actívalas en Ajustes para recibir recordatorios.';

  @override
  String get privacyPolicySubtitle => 'Cómo trata PlateSimple tus datos';

  @override
  String get foodSearchUnreachable =>
      'No se pudo conectar con la base de datos de alimentos. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get unitServing => 'Ración';

  @override
  String get yesterday => 'Ayer';

  @override
  String get undo => 'Deshacer';

  @override
  String get chooseDay => 'Elegir un día';

  @override
  String get sameAsYesterday => 'Lo mismo que ayer';

  @override
  String get copyToToday => 'Copiar a hoy';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se copiaron $count elementos a hoy.',
      one: 'Se copió 1 elemento a hoy.',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories =>
      'Este producto no tiene calorías en la base de datos. Cópialas del envase.';

  @override
  String get recipeWithoutWeight =>
      'Los ingredientes de esta receta aún no tienen peso. Edita primero la receta.';

  @override
  String get backupCreate => 'Hacer copia de todo';

  @override
  String get backupCreateSub =>
      'Un archivo con tu diario, alimentos, recetas y ajustes';

  @override
  String get backupSubject => 'Copia de PlateSimple';

  @override
  String get backupSaveHere => 'Guardar en este dispositivo';

  @override
  String get backupSend => 'Enviar a otra app';

  @override
  String get backupSaved => 'Copia guardada';

  @override
  String get backupNotSaved =>
      'No se pudo guardar la copia. Inténtalo de nuevo.';

  @override
  String get backupRestore => 'Restaurar una copia';

  @override
  String get backupRestoreSub => 'Elige un archivo que guardaste antes';

  @override
  String get restoreTitle => '¿Restaurar esta copia?';

  @override
  String restoreMadeOn(String date) {
    return 'Creada el $date';
  }

  @override
  String get restoreNote =>
      'Se añade lo nuevo. Lo que ya está en este dispositivo no cambia.';

  @override
  String get restoreDiary => 'Registros del diario';

  @override
  String get restoreHere => 'Ya está en este dispositivo';

  @override
  String get restoreSettings => 'Objetivos y ajustes';

  @override
  String get restoreSettingsSub =>
      'Sustituye tus objetivos, unidades, recordatorio y apariencia';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos no se pueden leer y se omiten.',
      one: '1 elemento no se puede leer y se omite.',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere =>
      'Todo lo de esta copia ya está en este dispositivo.';

  @override
  String get restoreButton => 'Restaurar';

  @override
  String get restoreDone => 'Copia restaurada';

  @override
  String get restoreNotABackup =>
      'Este archivo no es una copia de PlateSimple.';

  @override
  String get restoreTooNew =>
      'Esta copia es de una versión más reciente de PlateSimple. Actualiza primero la app.';

  @override
  String get restoreFavourites => 'Favoritos';

  @override
  String get targetWeight => 'Peso objetivo';

  @override
  String get targetWeightSub =>
      'Elige el peso que quieres alcanzar y mira cuándo llegarás.';

  @override
  String get targetWeightNeeds =>
      'Para planificarlo de forma segura hacen falta tu edad, tu altura y tu actividad.';

  @override
  String get targetWeightNow => 'Tu peso actual';

  @override
  String get targetWeightPace => 'Cambio por semana';

  @override
  String targetWeightToGo(String weight) {
    return 'Faltan $weight';
  }

  @override
  String targetWeightAround(String date) {
    return 'Hacia el $date';
  }

  @override
  String get targetWeightSteady => 'Mantener el peso';

  @override
  String kcalADay(int kcal) {
    return '$kcal kcal al día';
  }

  @override
  String get targetWeightUseGoal => 'Usar como objetivo diario';

  @override
  String targetWeightGoalNow(int kcal) {
    return 'Tu objetivo diario es ahora de $kcal kcal.';
  }

  @override
  String targetWeightTooLow(String weight) {
    return 'Eso está por debajo de un peso sano para tu altura. Elige $weight o más.';
  }

  @override
  String get targetWeightMinor =>
      'Todavía estás creciendo, así que PlateSimple no te planifica perder peso. Si tu peso te preocupa, habla con un médico.';

  @override
  String get targetWeightLimited =>
      'Comer menos que esto no es sano, así que irá más despacio de lo que elegiste. Moverte más ayuda.';

  @override
  String get targetWeightRemoved => 'Peso objetivo eliminado';

  @override
  String get targetWeightReached => '¡Has alcanzado tu peso objetivo!';

  @override
  String get targetWeightKeep => 'Mantener este peso';

  @override
  String get targetWeightNew => 'Nuevo objetivo';

  @override
  String get adaptiveGoal => 'Objetivo adaptable';

  @override
  String get adaptiveGoalSub =>
      'Aprende de tus comidas y tu peso cuánto gastas de verdad y revisa tu objetivo diario cada semana.';

  @override
  String adaptiveMeals(int count, int needed) {
    return '$count de $needed días con todas las comidas';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return '$count de $needed pesajes';
  }

  @override
  String get adaptiveMeasuring =>
      'Registra todas tus comidas y pésate unas cuantas veces. En dos semanas PlateSimple sabrá cuánto gastas de verdad.';

  @override
  String adaptiveBurns(int kcal) {
    return 'Gastas unas $kcal kcal al día, sin contar el ejercicio registrado.';
  }

  @override
  String adaptiveChange(String change) {
    return 'Tu peso: $change por semana.';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return 'Nuevo objetivo diario: $kcal kcal';
  }

  @override
  String get adaptiveUse => 'Usar este objetivo';

  @override
  String get notNow => 'Ahora no';

  @override
  String get adaptiveFits => 'Tu objetivo diario sigue siendo adecuado.';

  @override
  String adaptiveNextCheck(String date) {
    return 'Próxima revisión: $date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return 'Tus últimas semanas indican que te van mejor $kcal kcal al día.';
  }

  @override
  String get nutrientFiber => 'Fibra';

  @override
  String get nutrientSugar => 'Azúcares';

  @override
  String get nutrientSaturatedFat => 'Grasas saturadas';

  @override
  String get nutrientSalt => 'Sal';

  @override
  String get nutrientsTitle => 'Fibra, azúcares y sal';

  @override
  String get nutrientsSub =>
      'Mira cuánta fibra, azúcares, grasas saturadas y sal suma tu día.';

  @override
  String nutrientAtLeast(String grams) {
    return 'al menos $grams g';
  }

  @override
  String nutrientAtMost(String grams) {
    return 'como máximo $grams g';
  }

  @override
  String get nutrientUnknown => 'sin datos';

  @override
  String nutrientsKnown(int known, int total) {
    return 'Indicado en $known de $total alimentos. El total real puede ser mayor.';
  }

  @override
  String get nutrientsNoneKnown =>
      'Los alimentos de este día no indican estos valores.';

  @override
  String get nutrientsReference =>
      'Las cantidades diarias son las habituales para un adulto medio.';

  @override
  String get moreFromLabel => 'Más datos de la etiqueta';

  @override
  String get moreFromLabelHint =>
      'Opcional. Deja vacío lo que la etiqueta no indique.';

  @override
  String get sugarAboveCarbs =>
      'Los azúcares son parte de los carbohidratos y no pueden ser más.';

  @override
  String get saturatedAboveFat =>
      'Las grasas saturadas son parte de las grasas y no pueden ser más.';

  @override
  String get editFoodTitle => 'Editar alimento';

  @override
  String get deleteFoodTitle => '¿Eliminar este alimento?';

  @override
  String get deleteFoodBody =>
      'Lo que registraste con él se queda en tu diario.';

  @override
  String get foodSaved => 'Alimento guardado';

  @override
  String barcodeKept(String code) {
    return 'La próxima vez que escanees $code, aparecerá este alimento.';
  }

  @override
  String get adaptiveMealsMissing =>
      'Tu diario suma menos de lo que un cuerpo necesita, así que seguramente faltan comidas. Registra todo lo que comes y bebes y aparecerá tu cifra real.';

  @override
  String get mealRemindersTitle => 'Recordatorios de comidas';

  @override
  String get mealRemindersSub => 'Solo si aún no has registrado la comida';

  @override
  String get mealRemindersNote =>
      'Si la comida ya está en tu diario, no te avisamos. Si no abres la app durante dos semanas, los recordatorios se detienen solos.';

  @override
  String get mealReminderBreakfast => '¿Qué has desayunado?';

  @override
  String get mealReminderLunch => '¿Qué has almorzado?';

  @override
  String get mealReminderDinner => '¿Qué has cenado?';

  @override
  String get mealReminderBody => 'Toca para añadirlo a tu diario.';

  @override
  String mealReminderTime(String meal) {
    return '$meal: hora';
  }

  @override
  String get fastingTitle => 'Ayuno';

  @override
  String get fastingSub =>
      'Un temporizador para las horas entre la cena y la siguiente comida.';

  @override
  String get fastingShow => 'Mostrar temporizador de ayuno';

  @override
  String get fastingShowSub => 'Una tarjeta en la pantalla Hoy';

  @override
  String get fastingNoteTitle => 'El ayuno no es para todos';

  @override
  String get fastingNote =>
      'No ayunes si estás embarazada, das el pecho o tienes o has tenido un trastorno alimentario. Si tienes diabetes u otra enfermedad, o tomas medicación, consulta antes a tu médico. Para si te encuentras mal.';

  @override
  String get fastingTurnOn => 'Activar';

  @override
  String get fastingForAdults =>
      'El temporizador de ayuno es para mayores de 18 años.';

  @override
  String get fastingUnderweight =>
      'Tu peso está por debajo del rango saludable para tu altura, así que el temporizador de ayuno queda desactivado.';

  @override
  String get fastingNotify => 'Avisarme al llegar a mi objetivo';

  @override
  String fastHours(int hours) {
    return '$hours h';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get fastStart => 'Empezar ayuno';

  @override
  String get fastEnd => 'Terminar ayuno';

  @override
  String get fastStartedEarlier => 'Empecé antes';

  @override
  String get fastEndedEarlier => 'Comí antes';

  @override
  String get fastStarted => 'Inicio';

  @override
  String fastUntil(String hours, String time) {
    return 'Objetivo: $hours, hasta las $time';
  }

  @override
  String fastReached(String hours) {
    return 'Objetivo de $hours cumplido. Come cuando quieras.';
  }

  @override
  String fastLast(String length) {
    return 'Última vez: $length';
  }

  @override
  String get fastRecent => 'Tus últimos ayunos';

  @override
  String fastSaved(String length) {
    return 'Guardado: $length';
  }

  @override
  String get fastTooShort => 'Terminado. Menos de una hora no se guarda.';

  @override
  String fastForgotten(String day) {
    return 'En marcha desde: $day. ¿Cuándo volviste a comer?';
  }

  @override
  String fastFood(String time) {
    return 'Registraste comida a las $time.';
  }

  @override
  String fastEndAt(String time) {
    return 'Terminar a las $time';
  }

  @override
  String get fastGoOn => 'Sigo en ayunas';

  @override
  String get fastNotYet => 'Esa hora aún no ha llegado.';

  @override
  String get fastOverlap => 'Entonces tu último ayuno seguía en marcha.';

  @override
  String fastNotifTitle(String hours) {
    return 'Has ayunado $hours';
  }

  @override
  String get fastNotifBody =>
      'Objetivo cumplido. Come cuando quieras y termina el ayuno en la app.';

  @override
  String get fastDeleted => 'Ayuno eliminado';

  @override
  String get sectionBasicFoods => 'Alimentos comunes';

  @override
  String get basicFoodsHint => 'Valores medios, también sin conexión';

  @override
  String get reportTitle => 'Informe';

  @override
  String get reportSub =>
      'Medias, comidas, días de la semana y los alimentos que más registras en 30 días, 3 meses o un año.';

  @override
  String reportMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String get reportPerDay => 'Media diaria';

  @override
  String reportMore(String kcal) {
    return '$kcal kcal más que en el periodo anterior';
  }

  @override
  String reportLess(String kcal) {
    return '$kcal kcal menos que en el periodo anterior';
  }

  @override
  String get reportSame => 'Más o menos igual que en el periodo anterior';

  @override
  String get reportLoggedDays => 'Días con registros';

  @override
  String reportOnGoal(String goal) {
    return 'Días cerca de tu objetivo de $goal kcal';
  }

  @override
  String get reportByMeal => 'Por comida';

  @override
  String get reportByWeekday => 'Por día de la semana';

  @override
  String get reportFoods => 'Lo que más registras';

  @override
  String get reportNote =>
      'Hoy aún no ha terminado, así que no cuenta. Los días sin registros se dejan fuera.';

  @override
  String get reportEmptyTitle => 'Aún faltan días';

  @override
  String get reportEmptyBody =>
      'Un informe necesita al menos 3 días con alimentos registrados, sin contar hoy.';

  @override
  String get macSettings => 'Ajustes';

  @override
  String get macPreviousDay => 'Día anterior';

  @override
  String get macNextDay => 'Día siguiente';

  @override
  String get macSearchHint => 'Busca un alimento o escribe un código';

  @override
  String get macSearchEmpty =>
      'Busca en Open Food Facts o escribe un código de barras.\nLos alimentos que registres aparecerán aquí.';

  @override
  String get macBarcodeTitle => 'Escribir un código de barras';

  @override
  String get macBarcodeHint => 'Cifras bajo las barras';

  @override
  String get macBarcodeBody =>
      'Escribe las cifras que hay bajo las barras y pulsa Intro. También funciona un lector USB.';

  @override
  String get macBarcodeInvalid =>
      'Un código de barras tiene 8, 12, 13 o 14 cifras. Revisa el número e inténtalo de nuevo.';

  @override
  String macBarcodeKept(String code) {
    return 'La próxima vez que escribas $code, aparecerá este alimento.';
  }

  @override
  String get macChoose => 'Elegir';

  @override
  String get macAddAgain => 'Como la última vez';

  @override
  String get macBack => 'Atrás';

  @override
  String macMoveTo(String meal) {
    return 'Mover a $meal';
  }

  @override
  String macShowAll(int count) {
    return 'Mostrar todo ($count)';
  }

  @override
  String get macNoRecipes =>
      'Aún no hay recetas. Reúne lo que cocinas a menudo y regístralo como un solo alimento.';

  @override
  String get macWelcome =>
      'Conteo de calorías rápido y limpio.\nTodo tu día en una ventana. Sin lío.';

  @override
  String get macSubsRenew =>
      'Las suscripciones se renuevan automáticamente. Cancela cuando quieras en la App Store.';

  @override
  String get macAppearanceSub => 'Igual que tu Mac o elige un estilo.';

  @override
  String get macReminderBody => 'Haz clic para añadirlo a tu diario.';

  @override
  String get macRemindersOff =>
      'Las notificaciones de PlateSimple están desactivadas. Actívalas en Ajustes del Sistema para recibir recordatorios.';

  @override
  String get macOpenSystemSettings => 'Abrir Ajustes del Sistema';

  @override
  String get macPremiumEverywhere =>
      'Una sola suscripción para tu iPhone, tu iPad y tu Mac.';

  @override
  String get macManageSubscription => 'Gestionar suscripción';

  @override
  String get macExportSaved => 'Exportación guardada';

  @override
  String get macExportFailed =>
      'No se pudo guardar la exportación. Inténtalo de nuevo.';

  @override
  String get macSaveHere => 'Guardar aquí';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días gratis',
      one: '1 día gratis',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => '¿Cerrar sin guardar?';

  @override
  String get macUnsavedBody => 'Se perderá lo que has escrito aquí.';

  @override
  String get macDontSave => 'No guardar';
}
