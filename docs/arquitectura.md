# Arquitectura (ENT-06)

Arquitectura limpia por funcionalidad. Las clases y los providers de los diagramas son los de `lib/` tal como están en `main`.

## Capas y dependencias

Las flechas apuntan hacia lo que se importa. `domain` es Dart puro y nadie de `core/` importa una feature: el health check del repositorio entra al monitor de conectividad con un override en `main.dart`.

```mermaid
flowchart TB
  subgraph app["app/"]
    main["main.dart<br/>createAppContainer · overrides<br/>lee catalogIntegrityWatcherProvider"]
    pokedexApp["PokedexApp<br/>tema · idioma · OnboardingPage"]
    router["appRouter (go_router)<br/>ShellRoute → AppShell"]
  end

  subgraph feature["features/pokemon/"]
    subgraph presentation["presentation"]
      pages["Páginas<br/>Catálogo · Favoritos · Ficha · Trivia"]
      uiProviders["Providers de la UI<br/>catalogProvider · catalogSyncProvider<br/>dataStatusProvider · catalogIntegrityWatcher…"]
      widgets["Widgets<br/>PokemonTile · DataStatusIndicator · PokemonCard…"]
    end
    subgraph domain["domain (Dart puro)"]
      entities["Entidades<br/>Pokemon · PokemonDetail · CatalogQuery<br/>SyncStatus · TriviaRound…"]
      contracts["Contratos<br/>PokemonRepository · FavoritesRepository<br/>TriviaRepository · CatalogPreferencesRepository"]
      failures["Failure (sealed)"]
    end
    subgraph data["data"]
      repos["*RepositoryImpl"]
      sync["SyncCoordinator · RetryPolicy"]
      integrity["CatalogIntegrity<br/>huellas sha1 · restauración"]
      remote["PokemonRemoteDataSource<br/>consultas GraphQL · DTOs"]
      local["DAOs de Drift<br/>PokemonDao · PokemonDetailDao<br/>FavoritesDao · TriviaDao"]
      mappers["Mappers DTO → filas → entidades"]
      prefs["Preferencias del catálogo"]
    end
  end

  subgraph core["core/"]
    db["AppDatabase (Drift, esquema v5)"]
    net["dioProvider<br/>SimulatedOutageInterceptor · RequestLogInterceptor"]
    conn["ConnectivityMonitor<br/>connectivity_plus + health check"]
    settings["AppSettings · AjustesPage"]
    shell["AppShell"]
  end

  main --> pokedexApp --> router
  router --> pages
  router --> shell
  pages --> uiProviders
  pages --> widgets
  uiProviders --> contracts
  uiProviders --> conn
  repos -. implementa .-> contracts
  repos --> sync
  repos --> remote
  repos --> local
  sync --> remote
  sync --> db
  repos --> integrity
  uiProviders --> integrity
  integrity --> remote
  integrity --> db
  repos --> mappers
  local --> db
  remote --> net
  contracts --> entities
  contracts --> failures
  main -. "override: serviceHealthCheckProvider<br/>= PokemonRepository.isServiceAvailable" .-> conn
```

| Regla | Dónde se ve |
|---|---|
| `domain` no importa Flutter, Dio ni Drift | `lib/features/pokemon/domain/` |
| Solo `data` conoce GraphQL y SQLite | `remote/`, `local/`, `sync/` |
| La UI habla con el dominio a través de providers | `presentation/providers/` |
| `core/` no importa ninguna feature | El health check llega por `serviceHealthCheckProvider` |

## Flujo de datos: la UI solo lee de la base

Ningún widget recibe una respuesta de la red. La red solo escribe en SQLite, y la UI observa streams de Drift: cuando se guarda una página, la lista se redibuja sola. Por eso el mismo código funciona con y sin conexión.

```mermaid
flowchart LR
  api[("PokeAPI<br/>GraphQL")]
  remote["PokemonRemoteDataSource<br/>(Dio)"]
  sync["SyncCoordinator<br/>refreshPokemonDetail"]
  sqlite[("SQLite<br/>Drift")]
  dao["DAOs<br/>watch…() → Stream"]
  repo["PokemonRepositoryImpl<br/>mappers → entidades"]
  prov["Providers<br/>StreamProvider"]
  ui["Widgets"]

  integ["CatalogIntegrity<br/>restaura alterados"]
  api -- "respuesta JSON" --> remote -- "DTOs" --> sync -- "upsert en transacción" --> sqlite
  remote -- "DTO por id" --> integ -- "upsert + sha1" --> sqlite
  sqlite -- "emite al cambiar" --> dao --> repo --> prov --> ui
  ui -. "acciones: favorito, reintentar, filtros" .-> prov
```

## Grafo de providers (Riverpod)

Quién crea a quién. `createAppContainer` lee `catalogSyncProvider` antes del primer cuadro, así la descarga arranca sin `await` y la app abre al instante (OF-03 · PA-01); si el catálogo está vigente, termina sin peticiones. `main.dart` lee además `catalogIntegrityWatcherProvider`, que dispara la revisión de alteraciones al iniciar, al reconectar y cada 15 minutos.

```mermaid
flowchart TB
  appDatabaseProvider --> pokemonDaoProvider
  appDatabaseProvider --> pokemonDetailDaoProvider
  appDatabaseProvider --> favoritesDaoProvider
  appDatabaseProvider --> triviaRepositoryProvider
  appDatabaseProvider --> syncCoordinatorProvider
  simulatedApiOutageProvider --> dioProvider
  dioProvider --> pokemonRemoteDataSourceProvider
  pokemonRemoteDataSourceProvider --> syncCoordinatorProvider
  pokemonRemoteDataSourceProvider --> pokemonRepositoryProvider
  pokemonDaoProvider --> pokemonRepositoryProvider
  pokemonDetailDaoProvider --> pokemonRepositoryProvider
  syncCoordinatorProvider --> pokemonRepositoryProvider
  appDatabaseProvider --> catalogIntegrityProvider
  pokemonRemoteDataSourceProvider --> catalogIntegrityProvider
  catalogIntegrityProvider --> pokemonRepositoryProvider
  catalogIntegrityProvider --> catalogIntegrityWatcherProvider
  connectivityStatusProvider --> catalogIntegrityWatcherProvider
  catalogForceRefreshProvider -. "jalar para actualizar" .-> catalogSyncProvider
  favoritesDaoProvider --> favoritesRepositoryProvider
  pokemonRepositoryProvider --> triviaRepositoryProvider

  pokemonRepositoryProvider --> catalogProvider
  pokemonRepositoryProvider --> filteredCatalogProvider
  pokemonRepositoryProvider --> catalogSyncProvider
  pokemonRepositoryProvider --> syncStatusProvider
  pokemonRepositoryProvider -. "override en main.dart" .-> serviceHealthCheckProvider
  connectivityProvider --> connectivityMonitorProvider
  serviceHealthCheckProvider --> connectivityMonitorProvider
  connectivityMonitorProvider --> connectivityStatusProvider

  catalogSyncProvider --> dataStatusProvider
  connectivityStatusProvider --> dataStatusProvider
  syncStatusProvider --> dataStatusProvider

  appSettingsStoreProvider --> appSettingsProvider
```

## Navegación

Todas las rutas viven dentro de un `ShellRoute`, así el indicador sigue visible al navegar. La primera vez, `PokedexApp` muestra la introducción en lugar del router, y la descarga del catálogo ya va corriendo de fondo.

```mermaid
flowchart LR
  start(["Abrir la app"]) --> seen{"¿onboardingSeen?"}
  seen -- no --> intro["OnboardingPage<br/>4 pasos"]
  intro -- "Empezar / Omitir" --> catalog
  seen -- sí --> catalog

  subgraph shell["ShellRoute · AppShell (indicador en cada AppBar)"]
    catalog["/<br/>Catálogo"]
    favs["/favoritos"]
    detail["/pokemon/:id<br/>Ficha"]
    trivia["/trivia"]
    play["/trivia/jugar"]
    ranking["/trivia/ranking"]
    ajustes["/ajustes"]
    bienvenida["/bienvenida"]
  end

  catalog --> detail
  favs --> detail
  detail -- "evolución" --> detail
  catalog --> favs
  catalog --> trivia
  catalog --> ajustes
  trivia --> play --> ranking
  trivia --> ranking
  ajustes -- "Ver la introducción" --> bienvenida
```
