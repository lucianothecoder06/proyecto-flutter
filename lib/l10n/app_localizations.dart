import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Pokédex'**
  String get appTitle;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @favorites.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get favorites;

  /// No description provided for @trivia.
  ///
  /// In es, this message translates to:
  /// **'Trivia'**
  String get trivia;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get done;

  /// No description provided for @failureNetwork.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu conexión a internet.'**
  String get failureNetwork;

  /// No description provided for @failureServer.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI no responde ahora mismo.'**
  String get failureServer;

  /// No description provided for @failureParsing.
  ///
  /// In es, this message translates to:
  /// **'Llegaron datos con un formato inesperado.'**
  String get failureParsing;

  /// No description provided for @failureStorage.
  ///
  /// In es, this message translates to:
  /// **'No se pudo acceder a la base de datos del teléfono.'**
  String get failureStorage;

  /// No description provided for @failureNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró lo que buscabas.'**
  String get failureNotFound;

  /// No description provided for @failureUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado.'**
  String get failureUnexpected;

  /// No description provided for @catalogDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando el catálogo…'**
  String get catalogDownloading;

  /// No description provided for @catalogRefreshOffline.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión con PokeAPI. El catálogo se actualizará al volver.'**
  String get catalogRefreshOffline;

  /// No description provided for @catalogEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay Pokémon'**
  String get catalogEmptyTitle;

  /// No description provided for @catalogEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI no devolvió ningún Pokémon.'**
  String get catalogEmptyMessage;

  /// No description provided for @catalogErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el catálogo'**
  String get catalogErrorTitle;

  /// No description provided for @catalogIncomplete.
  ///
  /// In es, this message translates to:
  /// **'Catálogo incompleto.'**
  String get catalogIncomplete;

  /// No description provided for @catalogUpdateFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el catálogo.'**
  String get catalogUpdateFailed;

  /// No description provided for @noResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get noResultsTitle;

  /// No description provided for @noResultsPartial.
  ///
  /// In es, this message translates to:
  /// **'Ningún Pokémon guardado coincide. El catálogo aún se está descargando, así que puede aparecer más tarde.'**
  String get noResultsPartial;

  /// No description provided for @noResults.
  ///
  /// In es, this message translates to:
  /// **'Ningún Pokémon coincide con la búsqueda y los filtros.'**
  String get noResults;

  /// No description provided for @clearFilters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get clearFilters;

  /// No description provided for @partialMissingFiltering.
  ///
  /// In es, this message translates to:
  /// **'Faltan {count} Pokémon por descargar: puede que falten resultados.'**
  String partialMissingFiltering(int count);

  /// No description provided for @partialMissingSorting.
  ///
  /// In es, this message translates to:
  /// **'Faltan {count} Pokémon por descargar: el orden solo incluye los ya guardados.'**
  String partialMissingSorting(int count);

  /// No description provided for @partialDownloadingFiltering.
  ///
  /// In es, this message translates to:
  /// **'El catálogo aún se está descargando: puede que falten resultados.'**
  String get partialDownloadingFiltering;

  /// No description provided for @partialDownloadingSorting.
  ///
  /// In es, this message translates to:
  /// **'El catálogo aún se está descargando: el orden solo incluye los ya guardados.'**
  String get partialDownloadingSorting;

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get clearSearch;

  /// No description provided for @filterType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get filterType;

  /// No description provided for @filterGeneration.
  ///
  /// In es, this message translates to:
  /// **'Generación'**
  String get filterGeneration;

  /// No description provided for @generationShort.
  ///
  /// In es, this message translates to:
  /// **'Gen {label}'**
  String generationShort(String label);

  /// No description provided for @sortNumber.
  ///
  /// In es, this message translates to:
  /// **'Número'**
  String get sortNumber;

  /// No description provided for @sortName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get sortName;

  /// No description provided for @sortTotal.
  ///
  /// In es, this message translates to:
  /// **'Total base'**
  String get sortTotal;

  /// No description provided for @clear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get clear;

  /// No description provided for @typeSheetHelp.
  ///
  /// In es, this message translates to:
  /// **'Elige hasta dos: se muestran los Pokémon que tienen todos los tipos elegidos.'**
  String get typeSheetHelp;

  /// No description provided for @removeTypeFilter.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtro de tipo'**
  String get removeTypeFilter;

  /// No description provided for @allGenerations.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get allGenerations;

  /// No description provided for @sortBy.
  ///
  /// In es, this message translates to:
  /// **'Ordenar por'**
  String get sortBy;

  /// No description provided for @sortByDex.
  ///
  /// In es, this message translates to:
  /// **'Número de Pokédex'**
  String get sortByDex;

  /// No description provided for @sortByTotal.
  ///
  /// In es, this message translates to:
  /// **'Total de estadísticas base'**
  String get sortByTotal;

  /// No description provided for @ascending.
  ///
  /// In es, this message translates to:
  /// **'Ascendente'**
  String get ascending;

  /// No description provided for @descending.
  ///
  /// In es, this message translates to:
  /// **'Descendente'**
  String get descending;

  /// No description provided for @addNamedToFavorites.
  ///
  /// In es, this message translates to:
  /// **'Agregar {name} a favoritos'**
  String addNamedToFavorites(String name);

  /// No description provided for @removeNamedFromFavorites.
  ///
  /// In es, this message translates to:
  /// **'Quitar {name} de favoritos'**
  String removeNamedFromFavorites(String name);

  /// No description provided for @addedToFavorites.
  ///
  /// In es, this message translates to:
  /// **'{name} agregado a favoritos'**
  String addedToFavorites(String name);

  /// No description provided for @removedFromFavorites.
  ///
  /// In es, this message translates to:
  /// **'{name} quitado de favoritos'**
  String removedFromFavorites(String name);

  /// No description provided for @addToFavorites.
  ///
  /// In es, this message translates to:
  /// **'Agregar a favoritos'**
  String get addToFavorites;

  /// No description provided for @removeFromFavorites.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get removeFromFavorites;

  /// No description provided for @tileSemantics.
  ///
  /// In es, this message translates to:
  /// **'{name}, número {number}, tipo {types}'**
  String tileSemantics(String name, int number, String types);

  /// Une dos tipos al leerlos en voz alta.
  ///
  /// In es, this message translates to:
  /// **' y '**
  String get typesJoiner;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritos'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Toca la estrella de un Pokémon en el catálogo o en su ficha para guardarlo aquí.'**
  String get favoritesEmptyMessage;

  /// No description provided for @detailDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando la ficha…'**
  String get detailDownloading;

  /// No description provided for @detailDownloadingFull.
  ///
  /// In es, this message translates to:
  /// **'Descargando la ficha completa…'**
  String get detailDownloadingFull;

  /// No description provided for @pokemonNotFound.
  ///
  /// In es, this message translates to:
  /// **'Ese Pokémon no existe.'**
  String get pokemonNotFound;

  /// No description provided for @detailErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la ficha'**
  String get detailErrorTitle;

  /// No description provided for @detailOffline.
  ///
  /// In es, this message translates to:
  /// **'Estás sin conexión: la ficha completa se descargará cuando vuelva la red. Mientras, ves los datos guardados del catálogo.'**
  String get detailOffline;

  /// No description provided for @detailDownloadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar la ficha completa. {reason}'**
  String detailDownloadFailed(String reason);

  /// No description provided for @sectionData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get sectionData;

  /// No description provided for @height.
  ///
  /// In es, this message translates to:
  /// **'Altura'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get weight;

  /// No description provided for @eggGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos huevo'**
  String get eggGroups;

  /// No description provided for @sectionStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas base'**
  String get sectionStats;

  /// No description provided for @sectionDamage.
  ///
  /// In es, this message translates to:
  /// **'Daño recibido'**
  String get sectionDamage;

  /// No description provided for @sectionAbilities.
  ///
  /// In es, this message translates to:
  /// **'Habilidades'**
  String get sectionAbilities;

  /// No description provided for @sectionEvolution.
  ///
  /// In es, this message translates to:
  /// **'Evolución'**
  String get sectionEvolution;

  /// No description provided for @noEvolution.
  ///
  /// In es, this message translates to:
  /// **'No evoluciona'**
  String get noEvolution;

  /// No description provided for @sectionVarieties.
  ///
  /// In es, this message translates to:
  /// **'Variantes'**
  String get sectionVarieties;

  /// No description provided for @sectionForms.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get sectionForms;

  /// No description provided for @sectionRegionsGames.
  ///
  /// In es, this message translates to:
  /// **'Regiones y juegos'**
  String get sectionRegionsGames;

  /// No description provided for @sectionMoves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get sectionMoves;

  /// No description provided for @moveLevelSlider.
  ///
  /// In es, this message translates to:
  /// **'Nivel de tu Pokémon: {level}'**
  String moveLevelSlider(int level);

  /// No description provided for @moveNextUnlock.
  ///
  /// In es, this message translates to:
  /// **'Próximo: {name} · {levels, plural, =1{¡a 1 nivel!} other{¡a {levels} niveles!}}'**
  String moveNextUnlock(String name, int levels);

  /// No description provided for @moveAllUnlocked.
  ///
  /// In es, this message translates to:
  /// **'¡Todos desbloqueados!'**
  String get moveAllUnlocked;

  /// No description provided for @moveUnlockedCount.
  ///
  /// In es, this message translates to:
  /// **'{unlocked} de {total} desbloqueados'**
  String moveUnlockedCount(int unlocked, int total);

  /// No description provided for @moveLocked.
  ///
  /// In es, this message translates to:
  /// **'Se desbloquea al nivel {level}'**
  String moveLocked(int level);

  /// No description provided for @moveUnlocked.
  ///
  /// In es, this message translates to:
  /// **'Desbloqueado'**
  String get moveUnlocked;

  /// No description provided for @movePower.
  ///
  /// In es, this message translates to:
  /// **'Poder'**
  String get movePower;

  /// No description provided for @moveAccuracy.
  ///
  /// In es, this message translates to:
  /// **'Precisión'**
  String get moveAccuracy;

  /// No description provided for @movePP.
  ///
  /// In es, this message translates to:
  /// **'PP'**
  String get movePP;

  /// No description provided for @movePriority.
  ///
  /// In es, this message translates to:
  /// **'Prioridad'**
  String get movePriority;

  /// No description provided for @moveType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get moveType;

  /// No description provided for @moveCategory.
  ///
  /// In es, this message translates to:
  /// **'Clase'**
  String get moveCategory;

  /// No description provided for @moveNeverMisses.
  ///
  /// In es, this message translates to:
  /// **'No falla'**
  String get moveNeverMisses;

  /// No description provided for @moveLearnedBy.
  ///
  /// In es, this message translates to:
  /// **'Cómo lo aprende'**
  String get moveLearnedBy;

  /// No description provided for @damagePhysical.
  ///
  /// In es, this message translates to:
  /// **'Físico'**
  String get damagePhysical;

  /// No description provided for @damageSpecial.
  ///
  /// In es, this message translates to:
  /// **'Especial'**
  String get damageSpecial;

  /// No description provided for @damageStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get damageStatus;

  /// No description provided for @moveNoBattleData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos de batalla todavía. Se descargan la próxima vez que se actualice la ficha con conexión.'**
  String get moveNoBattleData;

  /// No description provided for @noMovesForFilter.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos con este filtro.'**
  String get noMovesForFilter;

  /// No description provided for @noWeaknesses.
  ///
  /// In es, this message translates to:
  /// **'Sin debilidades ni resistencias.'**
  String get noWeaknesses;

  /// No description provided for @damageGroupSemantics.
  ///
  /// In es, this message translates to:
  /// **'Daño {multiplier}: {types}'**
  String damageGroupSemantics(String multiplier, String types);

  /// No description provided for @evoLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Subir nivel'**
  String get evoLevelUp;

  /// No description provided for @evoLevel.
  ///
  /// In es, this message translates to:
  /// **'Nv. {level}'**
  String evoLevel(int level);

  /// No description provided for @evoUseItem.
  ///
  /// In es, this message translates to:
  /// **'Usar objeto'**
  String get evoUseItem;

  /// No description provided for @evoTrade.
  ///
  /// In es, this message translates to:
  /// **'Intercambio'**
  String get evoTrade;

  /// No description provided for @evoHolding.
  ///
  /// In es, this message translates to:
  /// **'con {item}'**
  String evoHolding(String item);

  /// No description provided for @evoKnowing.
  ///
  /// In es, this message translates to:
  /// **'sabiendo {move}'**
  String evoKnowing(String move);

  /// No description provided for @evoMoveType.
  ///
  /// In es, this message translates to:
  /// **'mov. tipo {type}'**
  String evoMoveType(String type);

  /// No description provided for @evoLocation.
  ///
  /// In es, this message translates to:
  /// **'en un lugar concreto'**
  String get evoLocation;

  /// No description provided for @evoFriendship.
  ///
  /// In es, this message translates to:
  /// **'amistad'**
  String get evoFriendship;

  /// No description provided for @evoAffection.
  ///
  /// In es, this message translates to:
  /// **'afecto'**
  String get evoAffection;

  /// No description provided for @evoBeauty.
  ///
  /// In es, this message translates to:
  /// **'belleza'**
  String get evoBeauty;

  /// No description provided for @evoDay.
  ///
  /// In es, this message translates to:
  /// **'de día'**
  String get evoDay;

  /// No description provided for @evoNight.
  ///
  /// In es, this message translates to:
  /// **'de noche'**
  String get evoNight;

  /// No description provided for @evoFemale.
  ///
  /// In es, this message translates to:
  /// **'hembra'**
  String get evoFemale;

  /// No description provided for @evoMale.
  ///
  /// In es, this message translates to:
  /// **'macho'**
  String get evoMale;

  /// No description provided for @evoRain.
  ///
  /// In es, this message translates to:
  /// **'con lluvia'**
  String get evoRain;

  /// No description provided for @evoUpsideDown.
  ///
  /// In es, this message translates to:
  /// **'consola boca abajo'**
  String get evoUpsideDown;

  /// No description provided for @evoAtkGreater.
  ///
  /// In es, this message translates to:
  /// **'Atq > Def'**
  String get evoAtkGreater;

  /// No description provided for @evoAtkLess.
  ///
  /// In es, this message translates to:
  /// **'Atq < Def'**
  String get evoAtkLess;

  /// No description provided for @evoAtkEqual.
  ///
  /// In es, this message translates to:
  /// **'Atq = Def'**
  String get evoAtkEqual;

  /// No description provided for @evoOr.
  ///
  /// In es, this message translates to:
  /// **' o '**
  String get evoOr;

  /// No description provided for @evolutionOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir la ficha de {name}'**
  String evolutionOpen(String name);

  /// No description provided for @currentPokemon.
  ///
  /// In es, this message translates to:
  /// **'{name}, el que estás viendo'**
  String currentPokemon(String name);

  /// No description provided for @statHp.
  ///
  /// In es, this message translates to:
  /// **'PS'**
  String get statHp;

  /// No description provided for @statAttack.
  ///
  /// In es, this message translates to:
  /// **'Ataque'**
  String get statAttack;

  /// No description provided for @statDefense.
  ///
  /// In es, this message translates to:
  /// **'Defensa'**
  String get statDefense;

  /// No description provided for @statSpAttack.
  ///
  /// In es, this message translates to:
  /// **'At. Esp.'**
  String get statSpAttack;

  /// No description provided for @statSpDefense.
  ///
  /// In es, this message translates to:
  /// **'Def. Esp.'**
  String get statSpDefense;

  /// No description provided for @statSpeed.
  ///
  /// In es, this message translates to:
  /// **'Velocidad'**
  String get statSpeed;

  /// No description provided for @statTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get statTotal;

  /// No description provided for @statTotalSemantics.
  ///
  /// In es, this message translates to:
  /// **'Total base {total}'**
  String statTotalSemantics(int total);

  /// No description provided for @percent.
  ///
  /// In es, this message translates to:
  /// **'{value} %'**
  String percent(int value);

  /// No description provided for @statSemantics.
  ///
  /// In es, this message translates to:
  /// **'{label} {value}, {percent} % del máximo'**
  String statSemantics(String label, int value, int percent);

  /// No description provided for @abilityHidden.
  ///
  /// In es, this message translates to:
  /// **'Oculta'**
  String get abilityHidden;

  /// No description provided for @abilityNoDescription.
  ///
  /// In es, this message translates to:
  /// **'Sin descripción disponible.'**
  String get abilityNoDescription;

  /// No description provided for @descriptionInEnglish.
  ///
  /// In es, this message translates to:
  /// **'Descripción en inglés'**
  String get descriptionInEnglish;

  /// No description provided for @descriptionInSpanish.
  ///
  /// In es, this message translates to:
  /// **'Descripción en español'**
  String get descriptionInSpanish;

  /// No description provided for @gameVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión del juego'**
  String get gameVersion;

  /// No description provided for @allMethods.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get allMethods;

  /// No description provided for @methodLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get methodLevel;

  /// No description provided for @methodMachine.
  ///
  /// In es, this message translates to:
  /// **'MT'**
  String get methodMachine;

  /// No description provided for @methodEgg.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get methodEgg;

  /// No description provided for @methodTutor.
  ///
  /// In es, this message translates to:
  /// **'Tutor'**
  String get methodTutor;

  /// No description provided for @movesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 movimiento} other{{count} movimientos}}'**
  String movesCount(int count);

  /// No description provided for @share.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get share;

  /// No description provided for @shareBaseTotal.
  ///
  /// In es, this message translates to:
  /// **'Total base: {total}'**
  String shareBaseTotal(int total);

  /// No description provided for @shareRegion.
  ///
  /// In es, this message translates to:
  /// **'Región: {region}'**
  String shareRegion(String region);

  /// No description provided for @generationLong.
  ///
  /// In es, this message translates to:
  /// **'Generación {label}'**
  String generationLong(String label);

  /// No description provided for @debutedIn.
  ///
  /// In es, this message translates to:
  /// **'Debutó en {region} · Generación {label}'**
  String debutedIn(String region, String label);

  /// No description provided for @noGames.
  ///
  /// In es, this message translates to:
  /// **'Sin juegos registrados.'**
  String get noGames;

  /// No description provided for @imageOf.
  ///
  /// In es, this message translates to:
  /// **'Imagen de {name}'**
  String imageOf(String name);

  /// No description provided for @shinyImageOf.
  ///
  /// In es, this message translates to:
  /// **'Imagen shiny de {name}'**
  String shinyImageOf(String name);

  /// No description provided for @showNormal.
  ///
  /// In es, this message translates to:
  /// **'Ver normal'**
  String get showNormal;

  /// No description provided for @showShiny.
  ///
  /// In es, this message translates to:
  /// **'Ver shiny'**
  String get showShiny;

  /// No description provided for @noImage.
  ///
  /// In es, this message translates to:
  /// **'Sin imagen'**
  String get noImage;

  /// No description provided for @pokemonCard.
  ///
  /// In es, this message translates to:
  /// **'Pokémon Card'**
  String get pokemonCard;

  /// No description provided for @cardShareImage.
  ///
  /// In es, this message translates to:
  /// **'Compartir imagen'**
  String get cardShareImage;

  /// No description provided for @cardCreating.
  ///
  /// In es, this message translates to:
  /// **'Creando la imagen…'**
  String get cardCreating;

  /// No description provided for @cardShareFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear la imagen.'**
  String get cardShareFailed;

  /// No description provided for @cardShareText.
  ///
  /// In es, this message translates to:
  /// **'{name} en mi Pokédex'**
  String cardShareText(String name);

  /// No description provided for @cardSemantics.
  ///
  /// In es, this message translates to:
  /// **'Pokémon Card de {name}, {number}, tipo {types}. Total base {total}.'**
  String cardSemantics(String name, String number, String types, int total);

  /// No description provided for @cardFooter.
  ///
  /// In es, this message translates to:
  /// **'Pokédex · datos de PokeAPI'**
  String get cardFooter;

  /// No description provided for @cardHelp.
  ///
  /// In es, this message translates to:
  /// **'Así se verá la imagen que compartes.'**
  String get cardHelp;

  /// No description provided for @statusChecking.
  ///
  /// In es, this message translates to:
  /// **'Comprobando conexión…'**
  String get statusChecking;

  /// No description provided for @statusSyncing.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando'**
  String get statusSyncing;

  /// No description provided for @statusOnline.
  ///
  /// In es, this message translates to:
  /// **'En línea'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get statusOffline;

  /// No description provided for @statusServiceUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Servicio no disponible'**
  String get statusServiceUnavailable;

  /// No description provided for @statusDownloadingCatalog.
  ///
  /// In es, this message translates to:
  /// **'Descargando el catálogo de PokeAPI'**
  String get statusDownloadingCatalog;

  /// No description provided for @statusDownloadingProgress.
  ///
  /// In es, this message translates to:
  /// **'Descargando de PokeAPI · {saved} de {total} guardados'**
  String statusDownloadingProgress(int saved, int total);

  /// No description provided for @statusApiDown.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI no responde'**
  String get statusApiDown;

  /// No description provided for @statusNoSavedData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos guardados todavía'**
  String get statusNoSavedData;

  /// No description provided for @statusNotDownloaded.
  ///
  /// In es, this message translates to:
  /// **'El catálogo aún no se ha descargado'**
  String get statusNotDownloaded;

  /// No description provided for @statusPhoneData.
  ///
  /// In es, this message translates to:
  /// **'Datos del teléfono · {validity}'**
  String statusPhoneData(String validity);

  /// No description provided for @statusUpdated.
  ///
  /// In es, this message translates to:
  /// **'actualizados {when}'**
  String statusUpdated(String when);

  /// No description provided for @statusIncompleteCatalog.
  ///
  /// In es, this message translates to:
  /// **'catálogo incompleto'**
  String get statusIncompleteCatalog;

  /// No description provided for @timeJustNow.
  ///
  /// In es, this message translates to:
  /// **'hace un momento'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In es, this message translates to:
  /// **'hace {minutes} min'**
  String timeMinutesAgo(int minutes);

  /// No description provided for @timeHoursAgo.
  ///
  /// In es, this message translates to:
  /// **'hace {hours} h'**
  String timeHoursAgo(int hours);

  /// No description provided for @timeYesterday.
  ///
  /// In es, this message translates to:
  /// **'ayer'**
  String get timeYesterday;

  /// No description provided for @timeDaysAgo.
  ///
  /// In es, this message translates to:
  /// **'hace {days} días'**
  String timeDaysAgo(int days);

  /// No description provided for @checkConnectionNow.
  ///
  /// In es, this message translates to:
  /// **'Comprobar conexión ahora'**
  String get checkConnectionNow;

  /// No description provided for @settingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get languageSystem;

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsSystemHelp.
  ///
  /// In es, this message translates to:
  /// **'«Sistema» sigue la configuración del teléfono.'**
  String get settingsSystemHelp;

  /// No description provided for @settingsDebug.
  ///
  /// In es, this message translates to:
  /// **'Depuración'**
  String get settingsDebug;

  /// No description provided for @simulateOutage.
  ///
  /// In es, this message translates to:
  /// **'Simular API caída'**
  String get simulateOutage;

  /// No description provided for @simulateOutageHelp.
  ///
  /// In es, this message translates to:
  /// **'Hace que toda petición a PokeAPI falle, sin tocar la red. El indicador pasa a «Servicio no disponible».'**
  String get simulateOutageHelp;

  /// No description provided for @settingsAbout.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get settingsAbout;

  /// No description provided for @settingsMadeBy.
  ///
  /// In es, this message translates to:
  /// **'Hecho por'**
  String get settingsMadeBy;

  /// No description provided for @onboardingReplay.
  ///
  /// In es, this message translates to:
  /// **'Ver la introducción'**
  String get onboardingReplay;

  /// No description provided for @onboardingSkip.
  ///
  /// In es, this message translates to:
  /// **'Omitir'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get onboardingBack;

  /// No description provided for @onboardingStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get onboardingStart;

  /// No description provided for @onboardingStep.
  ///
  /// In es, this message translates to:
  /// **'Paso {current} de {total}'**
  String onboardingStep(int current, int total);

  /// No description provided for @onboardingOfflineTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu Pokédex, también sin conexión'**
  String get onboardingOfflineTitle;

  /// No description provided for @onboardingOfflineBody.
  ///
  /// In es, this message translates to:
  /// **'La app descarga una vez el catálogo completo de PokeAPI y lo guarda en el teléfono. Después puedes buscar, filtrar y abrir fichas aunque no tengas red.'**
  String get onboardingOfflineBody;

  /// No description provided for @onboardingOfflinePoint1.
  ///
  /// In es, this message translates to:
  /// **'La primera descarga sigue mientras usas la app.'**
  String get onboardingOfflinePoint1;

  /// No description provided for @onboardingOfflinePoint2.
  ///
  /// In es, this message translates to:
  /// **'Las fichas completas se guardan al abrirlas por primera vez.'**
  String get onboardingOfflinePoint2;

  /// No description provided for @onboardingStatusTitle.
  ///
  /// In es, this message translates to:
  /// **'Siempre sabes de dónde salen los datos'**
  String get onboardingStatusTitle;

  /// No description provided for @onboardingStatusBody.
  ///
  /// In es, this message translates to:
  /// **'El icono junto al título del catálogo dice cómo está la conexión. Tócalo para ver el detalle y desde cuándo están guardados los datos.'**
  String get onboardingStatusBody;

  /// No description provided for @onboardingStatusOnline.
  ///
  /// In es, this message translates to:
  /// **'Hay red y PokeAPI responde.'**
  String get onboardingStatusOnline;

  /// No description provided for @onboardingStatusSyncing.
  ///
  /// In es, this message translates to:
  /// **'Se está descargando el catálogo.'**
  String get onboardingStatusSyncing;

  /// No description provided for @onboardingStatusOffline.
  ///
  /// In es, this message translates to:
  /// **'El teléfono no tiene red: ves lo guardado.'**
  String get onboardingStatusOffline;

  /// No description provided for @onboardingStatusUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Hay red, pero PokeAPI no responde.'**
  String get onboardingStatusUnavailable;

  /// No description provided for @onboardingExtrasTitle.
  ///
  /// In es, this message translates to:
  /// **'Favoritos, Pokémon Card y trivia'**
  String get onboardingExtrasTitle;

  /// No description provided for @onboardingExtrasFavorites.
  ///
  /// In es, this message translates to:
  /// **'Marca tus Pokémon con la estrella: los favoritos se guardan en el teléfono.'**
  String get onboardingExtrasFavorites;

  /// No description provided for @onboardingExtrasCard.
  ///
  /// In es, this message translates to:
  /// **'Comparte cualquier Pokémon como una Pokémon Card.'**
  String get onboardingExtrasCard;

  /// No description provided for @onboardingExtrasTrivia.
  ///
  /// In es, this message translates to:
  /// **'Adivina siluetas en la trivia, en español o en inglés, y sube en el ranking.'**
  String get onboardingExtrasTrivia;

  /// No description provided for @onboardingSetupTitle.
  ///
  /// In es, this message translates to:
  /// **'Hazla tuya'**
  String get onboardingSetupTitle;

  /// No description provided for @onboardingSetupBody.
  ///
  /// In es, this message translates to:
  /// **'Elige el idioma y el tema. Puedes cambiarlos cuando quieras en Ajustes.'**
  String get onboardingSetupBody;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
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
