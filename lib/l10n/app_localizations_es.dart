// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get retry => 'Reintentar';

  @override
  String get favorites => 'Favoritos';

  @override
  String get trivia => 'Trivia';

  @override
  String get settings => 'Ajustes';

  @override
  String get done => 'Listo';

  @override
  String get failureNetwork => 'Revisa tu conexión a internet.';

  @override
  String get failureServer => 'PokeAPI no responde ahora mismo.';

  @override
  String get failureParsing => 'Llegaron datos con un formato inesperado.';

  @override
  String get failureStorage =>
      'No se pudo acceder a la base de datos del teléfono.';

  @override
  String get failureNotFound => 'No se encontró lo que buscabas.';

  @override
  String get failureUnexpected => 'Ocurrió un error inesperado.';

  @override
  String get catalogDownloading => 'Descargando el catálogo…';

  @override
  String get catalogRefreshOffline =>
      'No hay conexión con PokeAPI. El catálogo se actualizará al volver.';

  @override
  String get catalogEmptyTitle => 'Aún no hay Pokémon';

  @override
  String get catalogEmptyMessage => 'PokeAPI no devolvió ningún Pokémon.';

  @override
  String get catalogErrorTitle => 'No se pudo cargar el catálogo';

  @override
  String get catalogIncomplete => 'Catálogo incompleto.';

  @override
  String get catalogUpdateFailed => 'No se pudo actualizar el catálogo.';

  @override
  String get noResultsTitle => 'Sin resultados';

  @override
  String get noResultsPartial =>
      'Ningún Pokémon guardado coincide. El catálogo aún se está descargando, así que puede aparecer más tarde.';

  @override
  String get noResults =>
      'Ningún Pokémon coincide con la búsqueda y los filtros.';

  @override
  String get clearFilters => 'Limpiar filtros';

  @override
  String partialMissingFiltering(int count) {
    return 'Faltan $count Pokémon por descargar: puede que falten resultados.';
  }

  @override
  String partialMissingSorting(int count) {
    return 'Faltan $count Pokémon por descargar: el orden solo incluye los ya guardados.';
  }

  @override
  String get partialDownloadingFiltering =>
      'El catálogo aún se está descargando: puede que falten resultados.';

  @override
  String get partialDownloadingSorting =>
      'El catálogo aún se está descargando: el orden solo incluye los ya guardados.';

  @override
  String get searchHint => 'Buscar por nombre';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get filterType => 'Tipo';

  @override
  String get filterGeneration => 'Generación';

  @override
  String generationShort(String label) {
    return 'Gen $label';
  }

  @override
  String get sortNumber => 'Número';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortTotal => 'Total base';

  @override
  String get clear => 'Limpiar';

  @override
  String get typeSheetHelp =>
      'Elige hasta dos: se muestran los Pokémon que tienen todos los tipos elegidos.';

  @override
  String get removeTypeFilter => 'Quitar filtro de tipo';

  @override
  String get allGenerations => 'Todas';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortByDex => 'Número de Pokédex';

  @override
  String get sortByTotal => 'Total de estadísticas base';

  @override
  String get ascending => 'Ascendente';

  @override
  String get descending => 'Descendente';

  @override
  String addNamedToFavorites(String name) {
    return 'Agregar $name a favoritos';
  }

  @override
  String removeNamedFromFavorites(String name) {
    return 'Quitar $name de favoritos';
  }

  @override
  String addedToFavorites(String name) {
    return '$name agregado a favoritos';
  }

  @override
  String removedFromFavorites(String name) {
    return '$name quitado de favoritos';
  }

  @override
  String get addToFavorites => 'Agregar a favoritos';

  @override
  String get removeFromFavorites => 'Quitar de favoritos';

  @override
  String tileSemantics(String name, int number, String types) {
    return '$name, número $number, tipo $types';
  }

  @override
  String get typesJoiner => ' y ';

  @override
  String get favoritesEmptyTitle => 'Aún no tienes favoritos';

  @override
  String get favoritesEmptyMessage =>
      'Toca la estrella de un Pokémon en el catálogo o en su ficha para guardarlo aquí.';

  @override
  String get detailDownloading => 'Descargando la ficha…';

  @override
  String get detailDownloadingFull => 'Descargando la ficha completa…';

  @override
  String get pokemonNotFound => 'Ese Pokémon no existe.';

  @override
  String get detailErrorTitle => 'No se pudo cargar la ficha';

  @override
  String get detailOffline =>
      'Estás sin conexión: la ficha completa se descargará cuando vuelva la red. Mientras, ves los datos guardados del catálogo.';

  @override
  String detailDownloadFailed(String reason) {
    return 'No se pudo descargar la ficha completa. $reason';
  }

  @override
  String get sectionData => 'Datos';

  @override
  String get height => 'Altura';

  @override
  String get weight => 'Peso';

  @override
  String get eggGroups => 'Grupos huevo';

  @override
  String get sectionStats => 'Estadísticas base';

  @override
  String get sectionDamage => 'Daño recibido';

  @override
  String get sectionAbilities => 'Habilidades';

  @override
  String get sectionEvolution => 'Evolución';

  @override
  String get noEvolution => 'No evoluciona';

  @override
  String get sectionVarieties => 'Variantes';

  @override
  String get sectionForms => 'Formas';

  @override
  String get sectionRegionsGames => 'Regiones y juegos';

  @override
  String get sectionMoves => 'Movimientos';

  @override
  String moveLevelSlider(int level) {
    return 'Nivel de tu Pokémon: $level';
  }

  @override
  String moveNextUnlock(String name, int levels) {
    String _temp0 = intl.Intl.pluralLogic(
      levels,
      locale: localeName,
      other: '¡a $levels niveles!',
      one: '¡a 1 nivel!',
    );
    return 'Próximo: $name · $_temp0';
  }

  @override
  String get moveAllUnlocked => '¡Todos desbloqueados!';

  @override
  String moveUnlockedCount(int unlocked, int total) {
    return '$unlocked de $total desbloqueados';
  }

  @override
  String moveLocked(int level) {
    return 'Se desbloquea al nivel $level';
  }

  @override
  String get moveUnlocked => 'Desbloqueado';

  @override
  String get movePower => 'Poder';

  @override
  String get moveAccuracy => 'Precisión';

  @override
  String get movePP => 'PP';

  @override
  String get movePriority => 'Prioridad';

  @override
  String get moveType => 'Tipo';

  @override
  String get moveCategory => 'Clase';

  @override
  String get moveNeverMisses => 'No falla';

  @override
  String get moveLearnedBy => 'Cómo lo aprende';

  @override
  String get damagePhysical => 'Físico';

  @override
  String get damageSpecial => 'Especial';

  @override
  String get damageStatus => 'Estado';

  @override
  String get moveNoBattleData =>
      'Sin datos de batalla todavía. Se descargan la próxima vez que se actualice la ficha con conexión.';

  @override
  String get noMovesForFilter => 'Sin movimientos con este filtro.';

  @override
  String get noWeaknesses => 'Sin debilidades ni resistencias.';

  @override
  String damageGroupSemantics(String multiplier, String types) {
    return 'Daño $multiplier: $types';
  }

  @override
  String get evoLevelUp => 'Subir nivel';

  @override
  String evoLevel(int level) {
    return 'Nv. $level';
  }

  @override
  String get evoUseItem => 'Usar objeto';

  @override
  String get evoTrade => 'Intercambio';

  @override
  String evoHolding(String item) {
    return 'con $item';
  }

  @override
  String evoKnowing(String move) {
    return 'sabiendo $move';
  }

  @override
  String evoMoveType(String type) {
    return 'mov. tipo $type';
  }

  @override
  String get evoLocation => 'en un lugar concreto';

  @override
  String get evoFriendship => 'amistad';

  @override
  String get evoAffection => 'afecto';

  @override
  String get evoBeauty => 'belleza';

  @override
  String get evoDay => 'de día';

  @override
  String get evoNight => 'de noche';

  @override
  String get evoFemale => 'hembra';

  @override
  String get evoMale => 'macho';

  @override
  String get evoRain => 'con lluvia';

  @override
  String get evoUpsideDown => 'consola boca abajo';

  @override
  String get evoAtkGreater => 'Atq > Def';

  @override
  String get evoAtkLess => 'Atq < Def';

  @override
  String get evoAtkEqual => 'Atq = Def';

  @override
  String get evoOr => ' o ';

  @override
  String evolutionOpen(String name) {
    return 'Abrir la ficha de $name';
  }

  @override
  String currentPokemon(String name) {
    return '$name, el que estás viendo';
  }

  @override
  String get statHp => 'PS';

  @override
  String get statAttack => 'Ataque';

  @override
  String get statDefense => 'Defensa';

  @override
  String get statSpAttack => 'At. Esp.';

  @override
  String get statSpDefense => 'Def. Esp.';

  @override
  String get statSpeed => 'Velocidad';

  @override
  String get statTotal => 'Total';

  @override
  String statTotalSemantics(int total) {
    return 'Total base $total';
  }

  @override
  String percent(int value) {
    return '$value %';
  }

  @override
  String statSemantics(String label, int value, int percent) {
    return '$label $value, $percent % del máximo';
  }

  @override
  String get abilityHidden => 'Oculta';

  @override
  String get abilityNoDescription => 'Sin descripción disponible.';

  @override
  String get descriptionInEnglish => 'Descripción en inglés';

  @override
  String get descriptionInSpanish => 'Descripción en español';

  @override
  String get gameVersion => 'Versión del juego';

  @override
  String get allMethods => 'Todos';

  @override
  String get methodLevel => 'Nivel';

  @override
  String get methodMachine => 'MT';

  @override
  String get methodEgg => 'Huevo';

  @override
  String get methodTutor => 'Tutor';

  @override
  String movesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimientos',
      one: '1 movimiento',
    );
    return '$_temp0';
  }

  @override
  String get share => 'Compartir';

  @override
  String shareBaseTotal(int total) {
    return 'Total base: $total';
  }

  @override
  String shareRegion(String region) {
    return 'Región: $region';
  }

  @override
  String generationLong(String label) {
    return 'Generación $label';
  }

  @override
  String debutedIn(String region, String label) {
    return 'Debutó en $region · Generación $label';
  }

  @override
  String get noGames => 'Sin juegos registrados.';

  @override
  String imageOf(String name) {
    return 'Imagen de $name';
  }

  @override
  String shinyImageOf(String name) {
    return 'Imagen shiny de $name';
  }

  @override
  String get showNormal => 'Ver normal';

  @override
  String get showShiny => 'Ver shiny';

  @override
  String get noImage => 'Sin imagen';

  @override
  String get pokemonCard => 'Pokémon Card';

  @override
  String get cardShareImage => 'Compartir imagen';

  @override
  String get cardCreating => 'Creando la imagen…';

  @override
  String get cardShareFailed => 'No se pudo crear la imagen.';

  @override
  String cardShareText(String name) {
    return '$name en mi Pokédex';
  }

  @override
  String cardSemantics(String name, String number, String types, int total) {
    return 'Pokémon Card de $name, $number, tipo $types. Total base $total.';
  }

  @override
  String get cardFooter => 'Pokédex · datos de PokeAPI';

  @override
  String get cardHelp => 'Así se verá la imagen que compartes.';

  @override
  String get statusChecking => 'Comprobando conexión…';

  @override
  String get statusSyncing => 'Sincronizando';

  @override
  String get statusOnline => 'En línea';

  @override
  String get statusOffline => 'Sin conexión';

  @override
  String get statusServiceUnavailable => 'Servicio no disponible';

  @override
  String get statusDownloadingCatalog => 'Descargando el catálogo de PokeAPI';

  @override
  String statusDownloadingProgress(int saved, int total) {
    return 'Descargando de PokeAPI · $saved de $total guardados';
  }

  @override
  String get statusApiDown => 'PokeAPI no responde';

  @override
  String get statusNoSavedData => 'Sin datos guardados todavía';

  @override
  String get statusNotDownloaded => 'El catálogo aún no se ha descargado';

  @override
  String statusPhoneData(String validity) {
    return 'Datos del teléfono · $validity';
  }

  @override
  String statusUpdated(String when) {
    return 'actualizados $when';
  }

  @override
  String get statusIncompleteCatalog => 'catálogo incompleto';

  @override
  String get timeJustNow => 'hace un momento';

  @override
  String timeMinutesAgo(int minutes) {
    return 'hace $minutes min';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'hace $hours h';
  }

  @override
  String get timeYesterday => 'ayer';

  @override
  String timeDaysAgo(int days) {
    return 'hace $days días';
  }

  @override
  String get checkConnectionNow => 'Comprobar conexión ahora';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsSystemHelp =>
      '«Sistema» sigue la configuración del teléfono.';

  @override
  String get settingsDebug => 'Depuración';

  @override
  String get simulateOutage => 'Simular API caída';

  @override
  String get simulateOutageHelp =>
      'Hace que toda petición a PokeAPI falle, sin tocar la red. El indicador pasa a «Servicio no disponible».';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsMadeBy => 'Hecho por';

  @override
  String get onboardingReplay => 'Ver la introducción';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingStart => 'Empezar';

  @override
  String onboardingStep(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get onboardingOfflineTitle => 'Tu Pokédex, también sin conexión';

  @override
  String get onboardingOfflineBody =>
      'La app descarga una vez el catálogo completo de PokeAPI y lo guarda en el teléfono. Después puedes buscar, filtrar y abrir fichas aunque no tengas red.';

  @override
  String get onboardingOfflinePoint1 =>
      'La primera descarga sigue mientras usas la app.';

  @override
  String get onboardingOfflinePoint2 =>
      'Las fichas completas se guardan al abrirlas por primera vez.';

  @override
  String get onboardingStatusTitle => 'Siempre sabes de dónde salen los datos';

  @override
  String get onboardingStatusBody =>
      'El icono junto al título del catálogo dice cómo está la conexión. Tócalo para ver el detalle y desde cuándo están guardados los datos.';

  @override
  String get onboardingStatusOnline => 'Hay red y PokeAPI responde.';

  @override
  String get onboardingStatusSyncing => 'Se está descargando el catálogo.';

  @override
  String get onboardingStatusOffline =>
      'El teléfono no tiene red: ves lo guardado.';

  @override
  String get onboardingStatusUnavailable =>
      'Hay red, pero PokeAPI no responde.';

  @override
  String get onboardingExtrasTitle => 'Favoritos, Pokémon Card y trivia';

  @override
  String get onboardingExtrasFavorites =>
      'Marca tus Pokémon con la estrella: los favoritos se guardan en el teléfono.';

  @override
  String get onboardingExtrasCard =>
      'Comparte cualquier Pokémon como una Pokémon Card.';

  @override
  String get onboardingExtrasTrivia =>
      'Adivina siluetas en la trivia, en español o en inglés, y sube en el ranking.';

  @override
  String get onboardingSetupTitle => 'Hazla tuya';

  @override
  String get onboardingSetupBody =>
      'Elige el idioma y el tema. Puedes cambiarlos cuando quieras en Ajustes.';
}
