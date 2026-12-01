// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get retry => 'Retry';

  @override
  String get favorites => 'Favorites';

  @override
  String get trivia => 'Trivia';

  @override
  String get settings => 'Settings';

  @override
  String get done => 'Done';

  @override
  String get failureNetwork => 'Check your internet connection.';

  @override
  String get failureServer => 'PokeAPI isn\'t responding right now.';

  @override
  String get failureParsing => 'The data arrived in an unexpected format.';

  @override
  String get failureStorage => 'Couldn\'t access the database on this phone.';

  @override
  String get failureNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get failureUnexpected => 'Something unexpected went wrong.';

  @override
  String get catalogDownloading => 'Downloading the catalog…';

  @override
  String get catalogRefreshOffline =>
      'No connection to PokeAPI. The catalog will update when it\'s back.';

  @override
  String get catalogEmptyTitle => 'No Pokémon yet';

  @override
  String get catalogEmptyMessage => 'PokeAPI didn\'t return any Pokémon.';

  @override
  String get catalogErrorTitle => 'Couldn\'t load the catalog';

  @override
  String get catalogIncomplete => 'Incomplete catalog.';

  @override
  String get catalogUpdateFailed => 'Couldn\'t update the catalog.';

  @override
  String get noResultsTitle => 'No results';

  @override
  String get noResultsPartial =>
      'No saved Pokémon match. The catalog is still downloading, so it may show up later.';

  @override
  String get noResults => 'No Pokémon match the search and filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String partialMissingFiltering(int count) {
    return '$count Pokémon still to download: some results may be missing.';
  }

  @override
  String partialMissingSorting(int count) {
    return '$count Pokémon still to download: the order only includes the ones already saved.';
  }

  @override
  String get partialDownloadingFiltering =>
      'The catalog is still downloading: some results may be missing.';

  @override
  String get partialDownloadingSorting =>
      'The catalog is still downloading: the order only includes the ones already saved.';

  @override
  String get searchHint => 'Search by name';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterType => 'Type';

  @override
  String get filterGeneration => 'Generation';

  @override
  String generationShort(String label) {
    return 'Gen $label';
  }

  @override
  String get sortNumber => 'Number';

  @override
  String get sortName => 'Name';

  @override
  String get sortTotal => 'Base total';

  @override
  String get clear => 'Clear';

  @override
  String get typeSheetHelp =>
      'Pick up to two: shows the Pokémon that have every chosen type.';

  @override
  String get removeTypeFilter => 'Remove type filter';

  @override
  String get allGenerations => 'All';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortByDex => 'Pokédex number';

  @override
  String get sortByTotal => 'Base stat total';

  @override
  String get ascending => 'Ascending';

  @override
  String get descending => 'Descending';

  @override
  String addNamedToFavorites(String name) {
    return 'Add $name to favorites';
  }

  @override
  String removeNamedFromFavorites(String name) {
    return 'Remove $name from favorites';
  }

  @override
  String addedToFavorites(String name) {
    return '$name added to favorites';
  }

  @override
  String removedFromFavorites(String name) {
    return '$name removed from favorites';
  }

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String tileSemantics(String name, int number, String types) {
    return '$name, number $number, $types type';
  }

  @override
  String get typesJoiner => ' and ';

  @override
  String get favoritesEmptyTitle => 'No favorites yet';

  @override
  String get favoritesEmptyMessage =>
      'Tap a Pokémon\'s star in the catalog or on its page to keep it here.';

  @override
  String get detailDownloading => 'Downloading the Pokémon…';

  @override
  String get detailDownloadingFull => 'Downloading the full entry…';

  @override
  String get pokemonNotFound => 'That Pokémon doesn\'t exist.';

  @override
  String get detailErrorTitle => 'Couldn\'t load this Pokémon';

  @override
  String get detailOffline =>
      'You\'re offline: the full entry will download when the connection is back. Meanwhile you\'re seeing the catalog data saved on this phone.';

  @override
  String detailDownloadFailed(String reason) {
    return 'Couldn\'t download the full entry. $reason';
  }

  @override
  String get sectionData => 'Details';

  @override
  String get height => 'Height';

  @override
  String get weight => 'Weight';

  @override
  String get eggGroups => 'Egg groups';

  @override
  String get sectionStats => 'Base stats';

  @override
  String get sectionDamage => 'Damage taken';

  @override
  String get sectionAbilities => 'Abilities';

  @override
  String get sectionEvolution => 'Evolution';

  @override
  String get noEvolution => 'Doesn\'t evolve';

  @override
  String get sectionVarieties => 'Varieties';

  @override
  String get sectionForms => 'Forms';

  @override
  String get sectionRegionsGames => 'Regions and games';

  @override
  String get sectionMoves => 'Moves';

  @override
  String moveLevelSlider(int level) {
    return 'Your Pokémon\'s level: $level';
  }

  @override
  String moveNextUnlock(String name, int levels) {
    String _temp0 = intl.Intl.pluralLogic(
      levels,
      locale: localeName,
      other: '$levels levels to go!',
      one: '1 level to go!',
    );
    return 'Next: $name · $_temp0';
  }

  @override
  String get moveAllUnlocked => 'All unlocked!';

  @override
  String moveUnlockedCount(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String moveLocked(int level) {
    return 'Unlocks at level $level';
  }

  @override
  String get moveUnlocked => 'Unlocked';

  @override
  String get movePower => 'Power';

  @override
  String get moveAccuracy => 'Accuracy';

  @override
  String get movePP => 'PP';

  @override
  String get movePriority => 'Priority';

  @override
  String get moveType => 'Type';

  @override
  String get moveCategory => 'Category';

  @override
  String get moveNeverMisses => 'Never misses';

  @override
  String get moveLearnedBy => 'How it\'s learned';

  @override
  String get damagePhysical => 'Physical';

  @override
  String get damageSpecial => 'Special';

  @override
  String get damageStatus => 'Status';

  @override
  String get moveNoBattleData =>
      'No battle data yet. It downloads the next time the page refreshes online.';

  @override
  String get noMovesForFilter => 'No moves match this filter.';

  @override
  String get noWeaknesses => 'No weaknesses or resistances.';

  @override
  String damageGroupSemantics(String multiplier, String types) {
    return 'Damage $multiplier: $types';
  }

  @override
  String get evoLevelUp => 'Level up';

  @override
  String evoLevel(int level) {
    return 'Lv. $level';
  }

  @override
  String get evoUseItem => 'Use item';

  @override
  String get evoTrade => 'Trade';

  @override
  String evoHolding(String item) {
    return 'holding $item';
  }

  @override
  String evoKnowing(String move) {
    return 'knowing $move';
  }

  @override
  String evoMoveType(String type) {
    return '$type-type move';
  }

  @override
  String get evoLocation => 'at a specific place';

  @override
  String get evoFriendship => 'friendship';

  @override
  String get evoAffection => 'affection';

  @override
  String get evoBeauty => 'beauty';

  @override
  String get evoDay => 'during the day';

  @override
  String get evoNight => 'at night';

  @override
  String get evoFemale => 'female';

  @override
  String get evoMale => 'male';

  @override
  String get evoRain => 'while raining';

  @override
  String get evoUpsideDown => 'console upside down';

  @override
  String get evoAtkGreater => 'Atk > Def';

  @override
  String get evoAtkLess => 'Atk < Def';

  @override
  String get evoAtkEqual => 'Atk = Def';

  @override
  String get evoOr => ' or ';

  @override
  String evolutionOpen(String name) {
    return 'Open $name\'s page';
  }

  @override
  String currentPokemon(String name) {
    return '$name, the one you\'re viewing';
  }

  @override
  String get statHp => 'HP';

  @override
  String get statAttack => 'Attack';

  @override
  String get statDefense => 'Defense';

  @override
  String get statSpAttack => 'Sp. Atk';

  @override
  String get statSpDefense => 'Sp. Def';

  @override
  String get statSpeed => 'Speed';

  @override
  String get statTotal => 'Total';

  @override
  String statTotalSemantics(int total) {
    return 'Base total $total';
  }

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String statSemantics(String label, int value, int percent) {
    return '$label $value, $percent% of the maximum';
  }

  @override
  String get abilityHidden => 'Hidden';

  @override
  String get abilityNoDescription => 'No description available.';

  @override
  String get descriptionInEnglish => 'Description in English';

  @override
  String get descriptionInSpanish => 'Description in Spanish';

  @override
  String get gameVersion => 'Game version';

  @override
  String get allMethods => 'All';

  @override
  String get methodLevel => 'Level';

  @override
  String get methodMachine => 'TM';

  @override
  String get methodEgg => 'Egg';

  @override
  String get methodTutor => 'Tutor';

  @override
  String movesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String get share => 'Share';

  @override
  String shareBaseTotal(int total) {
    return 'Base total: $total';
  }

  @override
  String shareRegion(String region) {
    return 'Region: $region';
  }

  @override
  String generationLong(String label) {
    return 'Generation $label';
  }

  @override
  String debutedIn(String region, String label) {
    return 'Debuted in $region · Generation $label';
  }

  @override
  String get noGames => 'No games recorded.';

  @override
  String imageOf(String name) {
    return 'Picture of $name';
  }

  @override
  String shinyImageOf(String name) {
    return 'Shiny picture of $name';
  }

  @override
  String get showNormal => 'Show normal';

  @override
  String get showShiny => 'Show shiny';

  @override
  String get noImage => 'No picture';

  @override
  String get pokemonCard => 'Pokémon Card';

  @override
  String get cardShareImage => 'Share image';

  @override
  String get cardCreating => 'Creating the image…';

  @override
  String get cardShareFailed => 'Couldn\'t create the image.';

  @override
  String cardShareText(String name) {
    return '$name in my Pokédex';
  }

  @override
  String cardSemantics(String name, String number, String types, int total) {
    return '$name Pokémon Card, $number, $types type. Base total $total.';
  }

  @override
  String get cardFooter => 'Pokédex · data from PokeAPI';

  @override
  String get cardHelp => 'This is how the image you share will look.';

  @override
  String get statusChecking => 'Checking connection…';

  @override
  String get statusSyncing => 'Syncing';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusServiceUnavailable => 'Service unavailable';

  @override
  String get statusDownloadingCatalog => 'Downloading the catalog from PokeAPI';

  @override
  String statusDownloadingProgress(int saved, int total) {
    return 'Downloading from PokeAPI · $saved of $total saved';
  }

  @override
  String get statusApiDown => 'PokeAPI isn\'t responding';

  @override
  String get statusNoSavedData => 'No saved data yet';

  @override
  String get statusNotDownloaded => 'The catalog hasn\'t been downloaded yet';

  @override
  String statusPhoneData(String validity) {
    return 'Data on this phone · $validity';
  }

  @override
  String statusUpdated(String when) {
    return 'updated $when';
  }

  @override
  String get statusIncompleteCatalog => 'incomplete catalog';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours h ago';
  }

  @override
  String get timeYesterday => 'yesterday';

  @override
  String timeDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get checkConnectionNow => 'Check connection now';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsSystemHelp => '“System” follows your phone settings.';

  @override
  String get settingsDebug => 'Debugging';

  @override
  String get simulateOutage => 'Simulate API outage';

  @override
  String get simulateOutageHelp =>
      'Makes every PokeAPI request fail without touching the network. The indicator switches to “Service unavailable”.';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsMadeBy => 'Made by';

  @override
  String get onboardingReplay => 'Show the introduction';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingStart => 'Get started';

  @override
  String onboardingStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingOfflineTitle => 'Your Pokédex, even offline';

  @override
  String get onboardingOfflineBody =>
      'The app downloads the full PokeAPI catalog once and keeps it on your phone. After that you can search, filter and open any Pokémon even without a connection.';

  @override
  String get onboardingOfflinePoint1 =>
      'The first download keeps going while you use the app.';

  @override
  String get onboardingOfflinePoint2 =>
      'Full entries are saved the first time you open them.';

  @override
  String get onboardingStatusTitle =>
      'You always know where the data comes from';

  @override
  String get onboardingStatusBody =>
      'The icon next to the catalog title shows the connection status. Tap it to see the details and how old the saved data is.';

  @override
  String get onboardingStatusOnline =>
      'You have a connection and PokeAPI responds.';

  @override
  String get onboardingStatusSyncing => 'The catalog is downloading.';

  @override
  String get onboardingStatusOffline =>
      'Your phone has no connection: you see what\'s saved.';

  @override
  String get onboardingStatusUnavailable =>
      'You have a connection, but PokeAPI isn\'t responding.';

  @override
  String get onboardingExtrasTitle => 'Favorites, Pokémon Card and trivia';

  @override
  String get onboardingExtrasFavorites =>
      'Mark Pokémon with the star: favorites are kept on your phone.';

  @override
  String get onboardingExtrasCard => 'Share any Pokémon as a Pokémon Card.';

  @override
  String get onboardingExtrasTrivia =>
      'Guess silhouettes in the trivia, in Spanish or English, and climb the ranking.';

  @override
  String get onboardingSetupTitle => 'Make it yours';

  @override
  String get onboardingSetupBody =>
      'Pick the language and theme. You can change them anytime in Settings.';
}
