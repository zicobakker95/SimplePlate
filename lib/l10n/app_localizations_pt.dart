// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String get delete => 'Excluir';

  @override
  String get update => 'Atualizar';

  @override
  String get reset => 'Redefinir';

  @override
  String get remove => 'Remover';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Adicionar';

  @override
  String get logAction => 'Registrar';

  @override
  String get getStarted => 'Começar';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get letsGo => 'Vamos lá!';

  @override
  String get skipForNow => 'Pular por enquanto';

  @override
  String get openSettings => 'Abrir Ajustes';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get navToday => 'Hoje';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navGoals => 'Metas';

  @override
  String get macroCalories => 'Calorias';

  @override
  String get macroProtein => 'Proteína';

  @override
  String get macroCarbs => 'Carbs';

  @override
  String get macroFat => 'Gordura';

  @override
  String get fieldCalories => 'Calorias';

  @override
  String get fieldProtein => 'Proteína';

  @override
  String get fieldCarbohydrates => 'Carboidratos';

  @override
  String get fieldFat => 'Gordura';

  @override
  String get fieldDailyCalories => 'Calorias diárias';

  @override
  String get fieldProteinPct => 'Proteína %';

  @override
  String get fieldCarbsPct => 'Carboidratos %';

  @override
  String get fieldFatPct => 'Gordura %';

  @override
  String get calculatedCalories => 'Calorias calculadas';

  @override
  String get goalModeManual => 'Manual';

  @override
  String get goalModePercent => '% → Macros';

  @override
  String get goalModeMacros => 'Macros → kcal';

  @override
  String get goalModeManualDesc =>
      'Insira suas calorias e gramas de macros diretamente.';

  @override
  String get goalModePercentDesc =>
      'Insira as calorias totais e a divisão em % — os gramas são calculados ao vivo.';

  @override
  String get goalModeMacrosDesc =>
      'Insira seus gramas de macros — as calorias totais são calculadas ao vivo.';

  @override
  String get pctTotalOk => 'As porcentagens somam 100% ✓';

  @override
  String pctTotalOff(int sum) {
    return 'As porcentagens somam $sum% (devem ser 100%)';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → $grams g de proteína';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → $grams g de carboidratos';
  }

  @override
  String pctHintFat(int grams) {
    return '  → $grams g de gordura';
  }

  @override
  String get welcomeTitle => 'Boas-vindas ao PlateSimple';

  @override
  String get welcomeSubtitle =>
      'Contagem de calorias rápida e limpa.\nLeitura de código de barras grátis. Sem bagunça.';

  @override
  String get onbSetGoalsTitle => 'Defina suas metas diárias';

  @override
  String get onbSetGoalsSubtitle =>
      'Você pode alterá-las quando quiser em Metas.';

  @override
  String get onbStayOnTrackTitle => 'Mantenha o foco';

  @override
  String get onbStayOnTrackBody =>
      'Permita as notificações para lembrarmos você de registrar as refeições e manter sua sequência viva.';

  @override
  String get goalsDailyTargets => 'Metas nutricionais diárias';

  @override
  String get goalsChooseHow => 'Escolha como deseja definir suas metas.';

  @override
  String get goalsCalcTdee => 'Calcular com TDEE / IMC';

  @override
  String get goalsSaveBtn => 'Salvar metas';

  @override
  String get goalsSavedSnack => 'Metas salvas!';

  @override
  String get waterTrackingTitle => 'Controle de água';

  @override
  String get waterTrackingSubtitle =>
      'Acompanhe seu consumo diário de água na tela inicial.';

  @override
  String get waterShowTracker => 'Mostrar controle de água';

  @override
  String get waterShowTrackerSub => 'Exibe o cartão de água na tela Hoje';

  @override
  String get waterDailyGoal => 'Meta diária';

  @override
  String get waterGlassesUnit => 'copos';

  @override
  String get water => 'Água';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal copos';
  }

  @override
  String get resetWaterTitle => 'Redefinir água?';

  @override
  String get resetWaterBody => 'Voltar a contagem de água de hoje para 0?';

  @override
  String get reminderTitle => 'Lembrete diário';

  @override
  String get reminderSubtitle =>
      'Receba um lembrete diário para registrar suas refeições.';

  @override
  String get reminderEnable => 'Ativar lembrete';

  @override
  String get reminderEnableSub => 'Envia uma notificação diária';

  @override
  String get reminderTimeLabel => 'Horário do lembrete';

  @override
  String get feedbackTitle => 'Comentários';

  @override
  String get feedbackBody =>
      'Sou um desenvolvedor solo e seu comentário ajuda a melhorar o PlateSimple. Leva menos de um minuto!';

  @override
  String get feedbackShare => 'Compartilhar comentário';

  @override
  String get rateApp => 'Avaliar o PlateSimple';

  @override
  String get rateAppSub =>
      'Uma avaliação ajuda outras pessoas a encontrar o PlateSimple';

  @override
  String get dataExportTitle => 'Backup e exportação';

  @override
  String get dataExportSubtitle =>
      'Seus dados ficam neste aparelho. Guarde uma cópia em um lugar seguro.';

  @override
  String get exportCsv => 'Exportar como CSV';

  @override
  String get exportCsvSub => 'Compatível com planilhas';

  @override
  String get aboutTitle => 'Sobre o PlateSimple';

  @override
  String get moreFromZiba => 'Mais da ZiBa';

  @override
  String appVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get foodDataCredit =>
      'Dados de alimentos do Open Food Facts (openfoodfacts.org): um banco de dados aberto, feito por todos.';

  @override
  String get premiumBannerUpgradeTitle => 'Assinar o Premium';

  @override
  String get premiumBannerMemberTitle => 'Você é membro Premium';

  @override
  String get premiumBannerUpgradeSub =>
      'Análises semanais · Tendência de peso · Sincronização com Saúde · Sem anúncios';

  @override
  String get premiumBannerMemberSub =>
      'Análises semanais · Tendência de peso · Sincronização com Saúde · Sem anúncios';

  @override
  String get tdeeTitle => 'Calculadora de TDEE';

  @override
  String get tdeeSubtitle =>
      'Insira seus dados para calcular seu gasto energético diário total e definir sua meta de calorias automaticamente.';

  @override
  String get sexMale => 'Masculino';

  @override
  String get sexFemale => 'Feminino';

  @override
  String get fieldAge => 'Idade';

  @override
  String get fieldHeight => 'Altura';

  @override
  String get fieldWeight => 'Peso';

  @override
  String get unitYears => 'anos';

  @override
  String get activityLevelLabel => 'Nível de atividade';

  @override
  String get goalLabel => 'Meta';

  @override
  String get calculate => 'Calcular';

  @override
  String get tdeeInvalid => 'Insira valores válidos em todos os campos.';

  @override
  String get yourResults => 'Seus resultados';

  @override
  String get bmrLabel => 'TMB (taxa metabólica basal)';

  @override
  String get tdeeMaintenance => 'TDEE (manutenção)';

  @override
  String get tdeeNoteUnderweight =>
      'Seu peso já está um pouco baixo, então esta meta o mantém estável em vez de reduzi-lo.';

  @override
  String get tdeeNoteMinor =>
      'Você ainda está em fase de crescimento, então esta meta cobre o que você precisa em vez de cortar calorias.';

  @override
  String get bmiLabel => 'IMC';

  @override
  String get suggestedGoals => 'Metas sugeridas';

  @override
  String get applyGoals => 'Aplicar estas metas';

  @override
  String get tdeeAppliedSnack => 'Metas atualizadas pela calculadora de TDEE!';

  @override
  String get activitySedentary => 'Sedentário (pouco ou nenhum exercício)';

  @override
  String get activityLight => 'Levemente ativo (1–3 dias/semana)';

  @override
  String get activityModerate => 'Moderadamente ativo (3–5 dias/semana)';

  @override
  String get activityVery => 'Muito ativo (6–7 dias/semana)';

  @override
  String get activityExtra => 'Extremamente ativo (trabalho físico + treino)';

  @override
  String get goalLose => 'Perder peso';

  @override
  String get goalMaintain => 'Manter peso';

  @override
  String get goalGain => 'Ganhar peso';

  @override
  String get bmiUnderweight => 'Abaixo do peso';

  @override
  String get bmiNormal => 'Peso normal';

  @override
  String get bmiOverweight => 'Sobrepeso';

  @override
  String get bmiObese => 'Obesidade';

  @override
  String get todayShareTooltip => 'Compartilhe seu dia';

  @override
  String get todayCopyTooltip => 'Copiar refeições de ontem';

  @override
  String get logFood => 'Registrar comida';

  @override
  String get emptyTodayTitle => 'Nada registrado hoje ainda';

  @override
  String get emptyTodayBody =>
      'Registre sua primeira refeição para começar a acompanhar calorias e macros.';

  @override
  String get copyYesterdayTitle => 'Copiar ontem?';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiar $count itens de ontem para hoje?',
      one: 'Copiar 1 item de ontem para hoje?',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => 'Nada registrado ontem.';

  @override
  String get copyAction => 'Copiar';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens de ontem copiados.',
      one: '1 item de ontem copiado.',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal ingeridas';

  @override
  String get netKcal => 'kcal líquidas';

  @override
  String kcalLeft(int n) {
    return '$n restantes';
  }

  @override
  String kcalOver(int n) {
    return '$n a mais';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n queimadas';
  }

  @override
  String get bodyWeight => 'Peso corporal';

  @override
  String get notLoggedToday => 'Não registrado hoje';

  @override
  String get logWeight => 'Registrar peso';

  @override
  String get weightInvalid => 'Insira um peso válido.';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  registrado hoje';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  registrado em $date';
  }

  @override
  String get healthSync => 'Sincronização com Saúde';

  @override
  String get healthConnectApple =>
      'Conecte o Apple Saúde para importar calorias queimadas e sincronizar sua nutrição.';

  @override
  String get healthConnectGoogle =>
      'Conecte o Google Health Connect para importar calorias queimadas e sincronizar sua nutrição.';

  @override
  String get connectHealth => 'Conectar Saúde';

  @override
  String get healthDeniedIos =>
      'Abra Ajustes → Privacidade e Segurança → Saúde → PlateSimple para conceder acesso.';

  @override
  String get healthDeniedAndroid =>
      'Abra o Health Connect e conceda as permissões ao PlateSimple.';

  @override
  String get statSteps => 'Passos';

  @override
  String get statBurned => 'Queimadas';

  @override
  String get syncNutrition => 'Sincronizar nutrição com Saúde';

  @override
  String get healthSynced => 'Nutrição sincronizada com Saúde!';

  @override
  String get healthWriteFailed => 'Não foi possível gravar no Saúde.';

  @override
  String get healthNotGranted =>
      'Acesso ao Saúde não concedido. Verifique as permissões.';

  @override
  String get activity => 'Atividade';

  @override
  String get noActivityToday => 'Nenhuma atividade registrada hoje.';

  @override
  String get addActivity => 'Adicionar atividade';

  @override
  String get logActivityTitle => 'Registrar atividade';

  @override
  String get presets => 'Predefinições';

  @override
  String get manual => 'Manual';

  @override
  String get activityNameLabel => 'Nome da atividade';

  @override
  String get activityNameHint => 'ex.: Futebol, Dança…';

  @override
  String get caloriesBurnedLabel => 'Calorias queimadas';

  @override
  String get durationLabel => 'Duração';

  @override
  String estimatedBurned(int n) {
    return 'Estimativa: ~$n kcal queimadas';
  }

  @override
  String get enterValidDuration => 'Insira uma duração válida.';

  @override
  String get enterCaloriesBurned => 'Insira as calorias queimadas.';

  @override
  String get selectActivityFirst => 'Selecione uma atividade primeiro.';

  @override
  String get customActivity => 'Atividade personalizada';

  @override
  String get actWalking => 'Caminhada';

  @override
  String get actRunning => 'Corrida';

  @override
  String get actCycling => 'Ciclismo';

  @override
  String get actSwimming => 'Natação';

  @override
  String get actWeightTraining => 'Musculação';

  @override
  String get actYoga => 'Ioga';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => 'Trilha';

  @override
  String get mealBreakfast => 'Café da manhã';

  @override
  String get mealLunch => 'Almoço';

  @override
  String get mealDinner => 'Jantar';

  @override
  String get mealSnack => 'Lanche';

  @override
  String get deleteEntryTitle => 'Excluir item?';

  @override
  String deleteEntryBody(String name, String meal) {
    return 'Remover \"$name\" de $meal?';
  }

  @override
  String get tapToEdit => 'toque para editar';

  @override
  String get servingSizeLabel => 'Tamanho da porção';

  @override
  String get addFoodTitle => 'Adicionar comida';

  @override
  String get pickIngredientTitle => 'Escolher ingrediente';

  @override
  String get tabSearch => 'Buscar';

  @override
  String get tabRecentFav => 'Recentes e favoritos';

  @override
  String get tabRecipes => 'Receitas';

  @override
  String get tabMyFoods => 'Meus alimentos';

  @override
  String get searchHint => 'Buscar alimentos…';

  @override
  String get scanTooltip => 'Escanear código de barras';

  @override
  String get createCustomFood => 'Criar alimento personalizado';

  @override
  String get sectionFavourites => 'Favoritos ⭐';

  @override
  String get sectionRecent => 'Recentes';

  @override
  String get noFoodsYet => 'Ainda sem alimentos.';

  @override
  String get unlockScannerTitle => 'Desbloquear leitor de código de barras';

  @override
  String get unlockScannerBody =>
      'Assista a um anúncio curto para desbloquear o leitor de código de barras pelo resto do dia.';

  @override
  String get watchAd => 'Assistir anúncio';

  @override
  String get adUnavailable =>
      'Anúncio indisponível agora. Tente novamente em instantes.';

  @override
  String get productNotFound => 'Produto não encontrado no banco de dados.';

  @override
  String get createNewRecipe => 'Criar nova receita';

  @override
  String get noRecipesYet =>
      'Ainda sem receitas.\nToque em \"Criar nova receita\" para começar.';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porções',
      one: '1 porção',
    );
    return '$kcal kcal/porção  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return '$kcal kcal por porção';
  }

  @override
  String get servingsToLog => 'Porções a registrar';

  @override
  String get createRecipeTitle => 'Criar receita';

  @override
  String get editRecipeTitle => 'Editar receita';

  @override
  String get recipeNameLabel => 'Nome da receita';

  @override
  String get recipeNameRequired => 'O nome da receita é obrigatório.';

  @override
  String get recipeDescLabel => 'Descrição (opcional)';

  @override
  String get servingsLabel => 'Porções';

  @override
  String get ingredients => 'Ingredientes';

  @override
  String get addAtLeastOne => 'Adicione pelo menos um ingrediente.';

  @override
  String get noIngredientsYet => 'Ainda sem ingredientes.';

  @override
  String get nutritionSummary => 'Resumo nutricional';

  @override
  String get total => 'Total';

  @override
  String get perServing => 'Por porção';

  @override
  String perServingCount(int count) {
    return 'Por porção ($count porções)';
  }

  @override
  String get createCustomFoodTitle => 'Criar alimento personalizado';

  @override
  String get foodDetailsSection => 'Detalhes do alimento';

  @override
  String get valuesPer100 => 'Os valores são por 100 g / 100 ml.';

  @override
  String get foodNameLabel => 'Nome do alimento';

  @override
  String get brandOptional => 'Marca (opcional)';

  @override
  String get nutritionPer100 => 'Nutrição por 100 g';

  @override
  String get fieldRequired => 'Obrigatório';

  @override
  String get enterValidNumber => 'Insira um número válido';

  @override
  String get saveAndLog => 'Salvar e registrar porção';

  @override
  String get removeFavourite => 'Remover dos favoritos';

  @override
  String get addToFavourites => 'Adicionar aos favoritos';

  @override
  String get servingSizeG => 'Tamanho da porção (g)';

  @override
  String get unitGram => 'Grama';

  @override
  String get unitTablespoon => 'Colher de sopa';

  @override
  String get unitTeaspoon => 'Colher de chá';

  @override
  String get unitCup => 'Xícara';

  @override
  String get unitPiece => 'Unidade';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => 'Adicionar a';

  @override
  String addToMeal(String meal) {
    return 'Adicionar a $meal';
  }

  @override
  String get scanBarcodeTitle => 'Escanear código de barras';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get noLoggedDays => 'Ainda sem dias registrados.';

  @override
  String get noEntriesThatDay => 'Nenhum alimento registrado neste dia.';

  @override
  String get today => 'Hoje';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get weeklyInsights => 'Análises semanais';

  @override
  String get premiumFeature => 'Recurso Premium';

  @override
  String get upgradeToPremium => 'Assinar o Premium';

  @override
  String get sevenDayAverage => 'Média de 7 dias';

  @override
  String kcalAvg(int n) {
    return '$n kcal méd.';
  }

  @override
  String get kcalAvgEmpty => '— kcal méd.';

  @override
  String get weightTrend => 'Tendência de peso';

  @override
  String get prevMonth => 'Mês anterior';

  @override
  String get nextMonth => 'Próximo mês';

  @override
  String get shareDayTitle => 'Compartilhe seu dia';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => 'Meta batida!';

  @override
  String ofGoal(int n) {
    return 'meta: $n';
  }

  @override
  String get trackedWith => 'registrado com PlateSimple';

  @override
  String get preparing => 'Preparando…';

  @override
  String get share => 'Compartilhar';

  @override
  String shareText(String url) {
    return 'Minha nutrição hoje — registrada com PlateSimple 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple Premium';

  @override
  String get premiumSubtitle =>
      'Análises semanais · Tendência de peso · Sincronização com Saúde · Sem anúncios';

  @override
  String get featInsightsTitle => 'Análises semanais (7 dias)';

  @override
  String get featInsightsSub =>
      'Veja seu gráfico de calorias e a média de 7 dias num relance.';

  @override
  String get featAdFreeTitle => 'Sem anúncios';

  @override
  String get featAdFreeSub => 'Sem anúncios intersticiais ou premiados. Nunca.';

  @override
  String get featSupportTitle => 'Apoie um desenvolvedor solo';

  @override
  String get featSupportSub =>
      'O PlateSimple é criado e mantido por uma só pessoa. Sua assinatura o mantém funcionando.';

  @override
  String get loadPricingError =>
      'Não foi possível carregar os preços.\nVerifique sua conexão e tente de novo.';

  @override
  String get choosePlan => 'Escolha um plano';

  @override
  String get alreadyPremium => 'Você já é Premium ✓';

  @override
  String get subscribe => 'Assinar';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get privacyPolicy => 'Privacidade';

  @override
  String get termsOfUse => 'Termos de uso';

  @override
  String get subsRenew =>
      'As assinaturas são renovadas automaticamente. Cancele quando quiser nos ajustes do dispositivo.';

  @override
  String get premiumRestored => 'Premium restaurado com sucesso!';

  @override
  String get noSubFound => 'Nenhuma assinatura ativa encontrada.';

  @override
  String get paymentPending =>
      'Pagamento pendente. O Premium será liberado automaticamente assim que o pagamento for concluído.';

  @override
  String get planYearly => 'Anual';

  @override
  String get planMonthly => 'Mensal';

  @override
  String get bestValue => 'MELHOR VALOR';

  @override
  String get billedYearly => 'Cobrado uma vez por ano';

  @override
  String get billedMonthly => 'Cobrado mensalmente';

  @override
  String get freeTrial => 'Teste grátis';

  @override
  String get legendUnder => 'Abaixo';

  @override
  String get legendOnTarget => 'Na meta';

  @override
  String get legendOver => 'Acima';

  @override
  String get notifTitle => 'Hora de registrar suas refeições 🥗';

  @override
  String get notifBody =>
      'Mantenha sua sequência — registre o que você comeu hoje!';

  @override
  String get notifChannelName => 'Lembretes diários';

  @override
  String get notifChannelDesc =>
      'Lembra você de registrar suas refeições todos os dias';

  @override
  String get servingOne => '1 porção';

  @override
  String servingMany(String count) {
    return '$count porções';
  }

  @override
  String get gramsPerServingLabel => 'Tamanho da porção (g)';

  @override
  String get gramsPerServingHint =>
      'Opcional. Mostra as quantidades também como porções, ex. 100 g (2 porções).';

  @override
  String get unlockWithAdToday => 'Assista a um anúncio para ver hoje';

  @override
  String get unlockedForToday => 'Desbloqueado por hoje';

  @override
  String get unlockAdUnavailable =>
      'Nenhum vídeo disponível agora. Tente novamente daqui a pouco.';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get sectionYourFoods => 'Seus alimentos';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => 'Resultados salvos';

  @override
  String get searchOfflineCached => 'Off-line · resultados salvos';

  @override
  String get searchTypeMore =>
      'Buscando no Open Food Facts enquanto você digita…';

  @override
  String get searchEmptyPrompt =>
      'Busque no Open Food Facts ou escaneie um código de barras.\nOs alimentos que você registrar aparecerão aqui.';

  @override
  String noMatchFor(String query) {
    return 'Nenhum resultado para \"$query\"';
  }

  @override
  String get noMatchHint =>
      'Adicione você mesmo: leva alguns segundos e fica salvo para reutilizar.';

  @override
  String get addAsCustomFood => 'Adicionar como alimento personalizado';

  @override
  String get quickAddCalories => 'Adicionar calorias rapidamente';

  @override
  String get quickAddTitle => 'Adição rápida';

  @override
  String get quickAddNameLabel => 'Nome (opcional)';

  @override
  String get optionalMacros => 'Macros (opcional)';

  @override
  String get weightUnitTitle => 'Unidade de peso';

  @override
  String get weightUnitSub => 'Para o registro e o gráfico de tendência.';

  @override
  String get goalsWeightSubtitle =>
      'Registre seu peso aqui ou na tela Hoje. O gráfico de tendência fica em Histórico.';

  @override
  String weightTrendDays(int n) {
    return '$n dias';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return '$delta em $days dias';
  }

  @override
  String get weightTrendNoChange =>
      'Registre de novo em alguns dias para ver a variação.';

  @override
  String get weightTrendNeedMore =>
      'Registre seu peso mais algumas vezes e a tendência aparecerá aqui.';

  @override
  String get weightTrendTeaserSub =>
      'Gráfico de 30 e 90 dias com média de 7 dias que suaviza as oscilações diárias.';

  @override
  String get weightTrendLoggedLegend => 'Registrado';

  @override
  String get weightTrendAverageLegend => 'Média de 7 dias';

  @override
  String get healthSyncSettingApple => 'Sincronizar com o Apple Saúde';

  @override
  String get healthSyncSettingGoogle => 'Sincronizar com o Health Connect';

  @override
  String get healthSyncSettingSubtitle =>
      'Mantenha seu app de saúde em dia com o que você registra aqui.';

  @override
  String get healthSyncExplainApple =>
      'Quando ativo, o PlateSimple grava no Apple Saúde as calorias, os macros e o peso que você registra, e lê de lá seus passos, calorias ativas e peso. Você escolhe exatamente o que permitir no aviso do Saúde. Nada é enviado para outro lugar.';

  @override
  String get healthSyncExplainGoogle =>
      'Quando ativo, o PlateSimple grava no Health Connect as calorias, os macros e o peso que você registra, e lê de lá suas calorias ativas e peso. Você escolhe exatamente o que permitir no aviso do Health Connect. Nada é enviado para outro lugar.';

  @override
  String get healthSyncPremiumOnly =>
      'A sincronização com Saúde faz parte do Premium.';

  @override
  String get healthSyncTeaserSub =>
      'Envie o que você registra para o Apple Saúde ou Health Connect e traga passos e peso de volta.';

  @override
  String get statWeight => 'Peso';

  @override
  String get healthWeightImported =>
      'Peso do Saúde adicionado ao seu registro.';

  @override
  String healthAddWeightToLog(String weight) {
    return 'Adicionar $weight ao registro';
  }

  @override
  String get featWeightTrendTitle => 'Tendência de peso';

  @override
  String get featWeightTrendSub =>
      'Gráfico de 30 e 90 dias com média de 7 dias e sua variação no período.';

  @override
  String get featHealthSyncTitle => 'Sincronização com Saúde';

  @override
  String get featHealthSyncSub =>
      'Calorias e peso registrados vão para o Apple Saúde ou Health Connect; passos e peso voltam.';

  @override
  String get privacyOptions => 'Opções de privacidade';

  @override
  String get privacyOptionsSubtitle =>
      'Altere seu consentimento para anúncios personalizados';

  @override
  String get appearanceTitle => 'Aparência';

  @override
  String get appearanceSubtitle => 'Siga o telefone ou escolha um visual.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get goalReachedToast => 'No alvo hoje. Muito bem!';

  @override
  String get waterGoalToast => 'Meta de água atingida. Saúde!';

  @override
  String foodLoggedToast(String food, String meal) {
    return '$food adicionado a $meal';
  }

  @override
  String get greetingMorning => 'Bom dia';

  @override
  String get greetingAfternoon => 'Boa tarde';

  @override
  String get greetingEvening => 'Boa noite';

  @override
  String get searchStartTitle => 'O que tem no seu prato?';

  @override
  String get mealEmptyHint => 'Nada ainda';

  @override
  String get scanHint => 'Alinhe o código de barras dentro da moldura';

  @override
  String get torchTooltip => 'Lanterna';

  @override
  String get waterAddGlass => 'Adicionar um copo';

  @override
  String get waterRemoveGlass => 'Remover um copo';

  @override
  String get premiumTag => 'Premium';

  @override
  String get adNotReadyTitle => 'Nenhum vídeo agora';

  @override
  String get adNotReadyPremiumHint =>
      'Com o Premium isso fica liberado de vez, sem anúncios.';

  @override
  String get shareFailed => 'Não foi possível compartilhar. Tente novamente.';

  @override
  String get reminderPermissionDenied =>
      'As notificações do PlateSimple estão desativadas. Ative-as nas Configurações para receber lembretes.';

  @override
  String get privacyPolicySubtitle => 'Como o PlateSimple trata seus dados';

  @override
  String get foodSearchUnreachable =>
      'Não foi possível acessar o banco de dados de alimentos. Verifique sua conexão e tente novamente.';

  @override
  String get unitServing => 'Porção';

  @override
  String get yesterday => 'Ontem';

  @override
  String get undo => 'Desfazer';

  @override
  String get chooseDay => 'Escolher um dia';

  @override
  String get sameAsYesterday => 'Igual a ontem';

  @override
  String get copyToToday => 'Copiar para hoje';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens copiados para hoje.',
      one: '1 item copiado para hoje.',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories =>
      'Este produto não tem calorias no banco de dados. Copie-as da embalagem.';

  @override
  String get recipeWithoutWeight =>
      'Os ingredientes desta receita ainda não têm peso. Edite primeiro a receita.';

  @override
  String get backupCreate => 'Fazer backup de tudo';

  @override
  String get backupCreateSub =>
      'Um arquivo com seu diário, alimentos, receitas e ajustes';

  @override
  String get backupSubject => 'Backup do PlateSimple';

  @override
  String get backupSaveHere => 'Salvar neste aparelho';

  @override
  String get backupSend => 'Enviar para outro app';

  @override
  String get backupSaved => 'Backup salvo';

  @override
  String get backupNotSaved =>
      'Não foi possível salvar o backup. Tente novamente.';

  @override
  String get backupRestore => 'Restaurar um backup';

  @override
  String get backupRestoreSub => 'Escolha um arquivo salvo antes';

  @override
  String get restoreTitle => 'Restaurar este backup?';

  @override
  String restoreMadeOn(String date) {
    return 'Criado em $date';
  }

  @override
  String get restoreNote =>
      'O que é novo é adicionado. O que já está neste aparelho continua como está.';

  @override
  String get restoreDiary => 'Registros do diário';

  @override
  String get restoreHere => 'Já está neste aparelho';

  @override
  String get restoreSettings => 'Metas e ajustes';

  @override
  String get restoreSettingsSub =>
      'Substitui suas metas, unidades, lembrete e aparência';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens não podem ser lidos e ficam de fora.',
      one: '1 item não pode ser lido e fica de fora.',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere =>
      'Tudo o que está neste backup já está neste aparelho.';

  @override
  String get restoreButton => 'Restaurar';

  @override
  String get restoreDone => 'Backup restaurado';

  @override
  String get restoreNotABackup =>
      'Este arquivo não é um backup do PlateSimple.';

  @override
  String get restoreTooNew =>
      'Este backup foi feito em uma versão mais nova do PlateSimple. Atualize o app primeiro.';

  @override
  String get restoreFavourites => 'Favoritos';

  @override
  String get targetWeight => 'Peso-alvo';

  @override
  String get targetWeightSub =>
      'Escolha o peso que quer alcançar e veja quando vai chegar lá.';

  @override
  String get targetWeightNeeds =>
      'Para planejar com segurança, precisamos da sua idade, altura e atividade.';

  @override
  String get targetWeightNow => 'Seu peso atual';

  @override
  String get targetWeightPace => 'Mudança por semana';

  @override
  String targetWeightToGo(String weight) {
    return 'Faltam $weight';
  }

  @override
  String targetWeightAround(String date) {
    return 'Por volta de $date';
  }

  @override
  String get targetWeightSteady => 'Manter o peso';

  @override
  String kcalADay(int kcal) {
    return '$kcal kcal por dia';
  }

  @override
  String get targetWeightUseGoal => 'Usar como meta diária';

  @override
  String targetWeightGoalNow(int kcal) {
    return 'Sua meta diária agora é de $kcal kcal.';
  }

  @override
  String targetWeightTooLow(String weight) {
    return 'Isso fica abaixo de um peso saudável para sua altura. Escolha $weight ou mais.';
  }

  @override
  String get targetWeightMinor =>
      'Você ainda está crescendo, então o PlateSimple não planeja perda de peso para você. Se o seu peso preocupa você, fale com um médico.';

  @override
  String get targetWeightLimited =>
      'Comer menos que isso não é saudável, então será mais devagar do que você escolheu. Movimentar-se mais ajuda.';

  @override
  String get targetWeightRemoved => 'Peso-alvo removido';

  @override
  String get targetWeightReached => 'Você alcançou seu peso-alvo!';

  @override
  String get targetWeightKeep => 'Manter este peso';

  @override
  String get targetWeightNew => 'Nova meta';

  @override
  String get adaptiveGoal => 'Meta adaptável';

  @override
  String get adaptiveGoalSub =>
      'Aprende com suas refeições e pesagens quanto você realmente gasta e confere sua meta diária toda semana.';

  @override
  String adaptiveMeals(int count, int needed) {
    return '$count de $needed dias com todas as refeições';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return '$count de $needed pesagens';
  }

  @override
  String get adaptiveMeasuring =>
      'Registre todas as suas refeições e se pese algumas vezes. Depois de duas semanas o PlateSimple saberá quanto você realmente gasta.';

  @override
  String adaptiveBurns(int kcal) {
    return 'Você gasta cerca de $kcal kcal por dia, sem contar o exercício registrado.';
  }

  @override
  String adaptiveChange(String change) {
    return 'Seu peso: $change por semana.';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return 'Nova meta diária: $kcal kcal';
  }

  @override
  String get adaptiveUse => 'Usar esta meta';

  @override
  String get notNow => 'Agora não';

  @override
  String get adaptiveFits => 'Sua meta diária continua adequada.';

  @override
  String adaptiveNextCheck(String date) {
    return 'Próxima revisão: $date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return 'Suas últimas semanas mostram que $kcal kcal por dia combinam mais com você.';
  }

  @override
  String get nutrientFiber => 'Fibras';

  @override
  String get nutrientSugar => 'Açúcares';

  @override
  String get nutrientSaturatedFat => 'Gorduras saturadas';

  @override
  String get nutrientSalt => 'Sal';

  @override
  String get nutrientsTitle => 'Fibras, açúcares e sal';

  @override
  String get nutrientsSub =>
      'Veja quanto de fibras, açúcares, gorduras saturadas e sal soma o seu dia.';

  @override
  String nutrientAtLeast(String grams) {
    return 'pelo menos $grams g';
  }

  @override
  String nutrientAtMost(String grams) {
    return 'no máximo $grams g';
  }

  @override
  String get nutrientUnknown => 'sem dados';

  @override
  String nutrientsKnown(int known, int total) {
    return 'Informado em $known de $total alimentos. O total real pode ser maior.';
  }

  @override
  String get nutrientsNoneKnown =>
      'Os alimentos deste dia não informam esses valores.';

  @override
  String get nutrientsReference =>
      'As quantidades diárias são as usuais para um adulto médio.';

  @override
  String get moreFromLabel => 'Mais dados do rótulo';

  @override
  String get moreFromLabelHint =>
      'Opcional. Deixe vazio o que o rótulo não informa.';

  @override
  String get sugarAboveCarbs =>
      'Os açúcares fazem parte dos carboidratos e não podem ser mais.';

  @override
  String get saturatedAboveFat =>
      'As gorduras saturadas fazem parte das gorduras e não podem ser mais.';

  @override
  String get editFoodTitle => 'Editar alimento';

  @override
  String get deleteFoodTitle => 'Excluir este alimento?';

  @override
  String get deleteFoodBody =>
      'O que você já registrou continua no seu diário.';

  @override
  String get foodSaved => 'Alimento salvo';

  @override
  String barcodeKept(String code) {
    return 'Na próxima vez que você escanear $code, este alimento vai aparecer.';
  }

  @override
  String get adaptiveMealsMissing =>
      'Seu diário soma menos do que um corpo precisa, então devem faltar refeições. Registre tudo o que você come e bebe, e seu número real vai aparecer.';

  @override
  String get mealRemindersTitle => 'Lembretes de refeições';

  @override
  String get mealRemindersSub =>
      'Só quando a refeição ainda não foi registrada';

  @override
  String get mealRemindersNote =>
      'Se a refeição já está no diário, nada aparece. Se você não abrir o app por duas semanas, os lembretes param sozinhos.';

  @override
  String get mealReminderBreakfast => 'O que você comeu no café da manhã?';

  @override
  String get mealReminderLunch => 'O que você comeu no almoço?';

  @override
  String get mealReminderDinner => 'O que você comeu no jantar?';

  @override
  String get mealReminderBody => 'Toque para adicionar ao seu diário.';

  @override
  String mealReminderTime(String meal) {
    return '$meal: horário';
  }

  @override
  String get fastingTitle => 'Jejum';

  @override
  String get fastingSub =>
      'Um timer para as horas entre o jantar e a próxima refeição.';

  @override
  String get fastingShow => 'Mostrar o timer de jejum';

  @override
  String get fastingShowSub => 'Um cartão na tela Hoje';

  @override
  String get fastingNoteTitle => 'Jejum não é para todo mundo';

  @override
  String get fastingNote =>
      'Não faça jejum se você estiver grávida, amamentando ou se tem ou já teve um transtorno alimentar. Com diabetes, outra doença ou remédios de uso contínuo, fale antes com seu médico. Pare se não se sentir bem.';

  @override
  String get fastingTurnOn => 'Ativar';

  @override
  String get fastingForAdults =>
      'O timer de jejum é para pessoas a partir de 18 anos.';

  @override
  String get fastingUnderweight =>
      'Seu peso está abaixo da faixa saudável para a sua altura, por isso o timer de jejum fica desativado.';

  @override
  String get fastingNotify => 'Avisar quando eu atingir a meta';

  @override
  String fastHours(int hours) {
    return '$hours h';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get fastStart => 'Começar jejum';

  @override
  String get fastEnd => 'Encerrar jejum';

  @override
  String get fastStartedEarlier => 'Comecei antes';

  @override
  String get fastEndedEarlier => 'Comi antes';

  @override
  String get fastStarted => 'Início';

  @override
  String fastUntil(String hours, String time) {
    return 'Meta: $hours, até $time';
  }

  @override
  String fastReached(String hours) {
    return 'Meta de $hours atingida. Coma quando quiser.';
  }

  @override
  String fastLast(String length) {
    return 'Última vez: $length';
  }

  @override
  String get fastRecent => 'Seus últimos jejuns';

  @override
  String fastSaved(String length) {
    return 'Salvo: $length';
  }

  @override
  String get fastTooShort => 'Encerrado. Menos de uma hora não é salvo.';

  @override
  String fastForgotten(String day) {
    return 'Em andamento desde: $day. Quando você comeu de novo?';
  }

  @override
  String fastFood(String time) {
    return 'Você registrou comida às $time.';
  }

  @override
  String fastEndAt(String time) {
    return 'Encerrar às $time';
  }

  @override
  String get fastGoOn => 'Ainda em jejum';

  @override
  String get fastNotYet => 'Esse horário ainda não chegou.';

  @override
  String get fastOverlap =>
      'Nesse horário o último jejum ainda estava em andamento.';

  @override
  String fastNotifTitle(String hours) {
    return 'Você jejuou por $hours';
  }

  @override
  String get fastNotifBody =>
      'Meta atingida. Coma quando quiser e encerre o jejum no app.';

  @override
  String get fastDeleted => 'Jejum excluído';

  @override
  String get sectionBasicFoods => 'Alimentos comuns';

  @override
  String get basicFoodsHint => 'Valores médios, também off-line';

  @override
  String get reportTitle => 'Relatório';

  @override
  String get reportSub =>
      'Médias, refeições, dias da semana e os alimentos que você mais registra em 30 dias, 3 meses ou um ano.';

  @override
  String reportMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String get reportPerDay => 'Média por dia';

  @override
  String reportMore(String kcal) {
    return '$kcal kcal a mais que no período anterior';
  }

  @override
  String reportLess(String kcal) {
    return '$kcal kcal a menos que no período anterior';
  }

  @override
  String get reportSame => 'Mais ou menos igual ao período anterior';

  @override
  String get reportLoggedDays => 'Dias registrados';

  @override
  String reportOnGoal(String goal) {
    return 'Dias perto da sua meta de $goal kcal';
  }

  @override
  String get reportByMeal => 'Por refeição';

  @override
  String get reportByWeekday => 'Por dia da semana';

  @override
  String get reportFoods => 'O que você mais registra';

  @override
  String get reportNote =>
      'Hoje ainda não acabou, então não conta. Dias sem registros ficam de fora.';

  @override
  String get reportEmptyTitle => 'Ainda faltam dias';

  @override
  String get reportEmptyBody =>
      'Um relatório precisa de pelo menos 3 dias com alimentos registrados, sem contar hoje.';

  @override
  String get macSettings => 'Ajustes';

  @override
  String get macPreviousDay => 'Dia anterior';

  @override
  String get macNextDay => 'Próximo dia';

  @override
  String get macSearchHint => 'Busque um alimento ou digite um código';

  @override
  String get macSearchEmpty =>
      'Busque no Open Food Facts ou digite um código de barras.\nOs alimentos que você registrar aparecerão aqui.';

  @override
  String get macBarcodeTitle => 'Digitar código de barras';

  @override
  String get macBarcodeHint => 'Números abaixo das barras';

  @override
  String get macBarcodeBody =>
      'Digite os números abaixo das barras e pressione Return. Um leitor USB também funciona.';

  @override
  String get macBarcodeInvalid =>
      'Um código de barras tem 8, 12, 13 ou 14 números. Confira e tente novamente.';

  @override
  String macBarcodeKept(String code) {
    return 'Na próxima vez que você digitar $code, este alimento vai aparecer.';
  }

  @override
  String get macChoose => 'Escolher';

  @override
  String get macAddAgain => 'Como da última vez';

  @override
  String get macBack => 'Voltar';

  @override
  String macMoveTo(String meal) {
    return 'Mover para $meal';
  }

  @override
  String macShowAll(int count) {
    return 'Mostrar tudo ($count)';
  }

  @override
  String get macNoRecipes =>
      'Ainda sem receitas. Monte o que você costuma cozinhar e registre como um só alimento.';

  @override
  String get macWelcome =>
      'Contagem de calorias rápida e limpa.\nSeu dia inteiro em uma janela. Sem bagunça.';

  @override
  String get macSubsRenew =>
      'As assinaturas são renovadas automaticamente. Cancele quando quiser na App Store.';

  @override
  String get macAppearanceSub => 'Siga o Mac ou escolha um visual.';

  @override
  String get macReminderBody => 'Clique para adicionar ao seu diário.';

  @override
  String get macRemindersOff =>
      'As notificações do PlateSimple estão desativadas. Ative-as nos Ajustes do Sistema para receber lembretes.';

  @override
  String get macOpenSystemSettings => 'Abrir Ajustes do Sistema';

  @override
  String get macPremiumEverywhere =>
      'Uma única assinatura para iPhone, iPad e Mac.';

  @override
  String get macManageSubscription => 'Gerenciar assinatura';

  @override
  String get macExportSaved => 'Exportação salva';

  @override
  String get macExportFailed =>
      'Não foi possível salvar a exportação. Tente novamente.';

  @override
  String get macSaveHere => 'Salvar aqui';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias grátis',
      one: '1 dia grátis',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => 'Fechar sem salvar?';

  @override
  String get macUnsavedBody => 'O que você digitou aqui será perdido.';

  @override
  String get macDontSave => 'Não salvar';
}
