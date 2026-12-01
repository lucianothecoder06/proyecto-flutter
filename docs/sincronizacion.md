# Sincronización (ENT-08)

Cómo llegan los datos de PokeAPI a la base local, qué pasa cuando falla la red y cómo lo cuenta el indicador. Las clases son las de `lib/` en `main`: `SyncCoordinator`, `RetryPolicy`, `PokemonRepositoryImpl`, `CatalogIntegrity`, `ConnectivityMonitor` y `DataStatusNotifier`.

## Catálogo: arranque y descarga por páginas

`createAppContainer` lee `catalogSyncProvider` antes del primer cuadro, sin `await`: la app abre con lo que ya hay guardado y la lista se llena a medida que se guardan las páginas. Si el catálogo está vigente (ver más abajo), el provider termina sin pedir nada.

```mermaid
sequenceDiagram
  autonumber
  participant App as main / createAppContainer
  participant P as catalogSyncProvider
  participant S as SyncCoordinator
  participant R as RetryPolicy
  participant API as PokeAPI (GraphQL)
  participant DB as SQLite (Drift)
  participant UI as CatalogPage

  App->>P: read() sin await
  App-->>UI: runApp: primer cuadro con lo guardado
  P->>DB: watchSyncStatus().first
  opt vigente (< 24 h y completo) y sin «jalar para actualizar»
    P-->>App: listo, sin peticiones
  end
  P->>S: syncCatalog()
  Note over S: single-flight: otra llamada recibe<br/>el mismo Future en curso
  S->>DB: lee sync_metadata('catalog')
  alt quedó a medias (completed_at nulo o anterior a started_at)
    Note over S: reanuda desde cursor_offset<br/>y conserva started_at
  else terminó o nunca se sincronizó
    S->>DB: cursor_offset = 0, started_at = ahora
  end
  loop mientras offset < total_count
    S->>R: run(fetchCatalogPage(limit 100, offset))
    R->>API: consulta CatalogPage
    API-->>R: 100 Pokémon con sus tipos + total
    R-->>S: CatalogPageDto
    S->>DB: transacción: upsert type y pokemon,<br/>reemplaza pokemon_type, recalcula sha1,<br/>cursor_offset y total_count
    DB-->>UI: el stream de watchCatalog() emite
  end
  S->>DB: completed_at = ahora
  P-->>App: listo (o el Failure queda en el provider)
```

Por qué así:

- **Página, huella y cursor en la misma transacción.** Si la app se cierra a mitad, nunca queda una página guardada sin su cursor ni sin su huella `sha1`, ni al revés. Solo se repite la página que no terminó.
- **Upsert por id.** Sincronizar tres veces deja los mismos conteos (PA-13).
- **`completed_at` no se borra al empezar.** Es la vigencia que muestra el indicador, también al abrir sin red.

## Vigencia del catálogo y actualización (PS-03 · PS-04)

**Criterio de vigencia.** El catálogo está *vencido* si nunca terminó una pasada completa, si la última tiene más de **24 horas** (`catalogStaleAfter`), o si la última quedó a medias. Los datos vigentes se muestran sin volver a pedirlos (`isCatalogStale` en `domain/entities/sync_status.dart`).

**Cuándo se sincroniza.**
- **Al abrir la app:** solo si está vencido. Con datos recientes no hace peticiones.
- **Al volver la conexión:** solo si está vencido.
- **Al jalar la lista hacia abajo:** siempre, aunque esté vigente. Sin conexión no hace petición y avisa. Si la API no responde, el indicador muestra *Servicio no disponible* y los datos locales se conservan (PA-08).

No hay sincronización periódica del catálogo con la app abierta (la revisión de alteraciones de cada 15 minutos es otra cosa y solo pide los Pokémon alterados, ver más abajo). Se decidió así para no hacer peticiones mientras el usuario no mira el catálogo. Las únicas actualizaciones sin acción del usuario son las de arranque y reconexión.

**Qué se descarga.** Una pasada completa: unas 14 peticiones de 100 Pokémon, por upsert. Una pasada más barata (pedir solo el total) no detectaría cambios de datos sin cambio de total, así que se descartó.

## Reintentos con backoff

`RetryPolicy.run` envuelve cada página. Los intentos vuelven a empezar en la página siguiente.

```mermaid
flowchart TB
  start(["Pedir la página"]) --> ok{"¿Respondió?"}
  ok -- sí --> save["Guardar la página"]
  ok -- "Failure" --> transient{"¿Transitorio?<br/>tiempo agotado · sin conexión · 5xx · 429"}
  transient -- "no<br/>(error GraphQL, otro 4xx, respuesta mal formada,<br/>petición cancelada o certificado inválido)" --> fail(["Termina con el Failure<br/>cursor en la página que falló"])
  transient -- sí --> attempts{"¿Intento < 5?"}
  attempts -- no --> fail
  attempts -- sí --> ra{"¿429 con Retry-After?"}
  ra -- "sí, ≤ 5 min" --> waitRa["Espera Retry-After"]
  ra -- "sí, > 5 min" --> fail
  ra -- no --> waitBo["Espera 2 s · 4 s · 8 s · 16 s<br/>(base 2 s, factor 2, tope 60 s)"]
  waitRa --> start
  waitBo --> start
```

Las esperas ocurren dentro del mismo `Future` compartido, así que el single-flight también las cubre. Si se agotan los intentos, la próxima sincronización retoma desde la página que falló.

## Ficha del Pokémon: bajo demanda

La ficha no se descarga con el catálogo. Se pide al abrirla y llega a la pantalla por el stream de la base, igual que el catálogo.

```mermaid
sequenceDiagram
  autonumber
  participant UI as PokemonDetailPage
  participant Repo as PokemonRepositoryImpl
  participant DB as SQLite (Drift)
  participant API as PokeAPI (GraphQL)

  UI->>Repo: watchPokemonDetail(id)
  Repo->>DB: watchDetail(id)
  DB-->>UI: lo guardado (o null: la cabecera sale del catálogo)
  Repo->>Repo: refreshPokemonDetail(id)<br/>(una descarga por id a la vez)
  Repo->>DB: detail_fetched_at
  alt guardada hace menos de 7 días
    Note over Repo: no se pide nada
  else vieja o nunca descargada
    Repo->>API: fetchPokemonDetail(id)
    alt respondió
      API-->>Repo: PokemonDetailDto
      Repo->>API: fetchMoveDetails(ids de sus movimientos)
      Note over Repo: datos de batalla (v6); si fallan,<br/>se guarda la ficha sin ellos
      Repo->>DB: saveDetail en transacción
      DB-->>UI: el stream emite la ficha completa
    else Failure
      alt había ficha guardada
        Note over UI: se sigue mostrando la guardada
      else nunca se descargó
        Repo-->>UI: error con «Reintentar»
      end
    end
  end
```

## Indicador: de dos señales a cuatro estados

`ConnectivityMonitor` (en `core/`) junta la red del teléfono y un health check contra PokeAPI. Un cambio solo se publica si dura 1,5 s, y con red se vuelve a comprobar cada 30 s. Tocar el indicador fuerza una comprobación.

```mermaid
stateDiagram-v2
  [*] --> Comprobando
  Comprobando --> EnLinea: hay red y el health check responde
  Comprobando --> SinConexion: no hay red
  Comprobando --> NoDisponible: hay red y el health check falla

  EnLinea --> SinConexion: se va la red (1,5 s)
  EnLinea --> NoDisponible: health check falla (1,5 s)<br/>o «Simular API caída»
  NoDisponible --> EnLinea: health check responde (1,5 s)
  NoDisponible --> SinConexion: se va la red (1,5 s)
  SinConexion --> EnLinea: vuelve la red y responde (1,5 s)
  SinConexion --> NoDisponible: vuelve la red y no responde (1,5 s)

  EnLinea: En línea
  SinConexion: Sin conexión
  NoDisponible: Servicio no disponible
  Comprobando: Comprobando (solo al abrir)
```

`DataStatusNotifier` combina ese estado con la descarga del catálogo y decide qué muestra el indicador:

```mermaid
flowchart TB
  conn{"Estado del monitor"}
  conn -- "Sin conexión" --> off["Sin conexión"]
  conn -- "Servicio no disponible" --> su["Servicio no disponible"]
  conn -- "En línea o todavía sin dato" --> sy{"¿Descarga visible?<br/>dura más de 0,5 s · se queda al menos 1 s"}
  sy -- sí --> syncing["Sincronizando"]
  sy -- "no, sin dato" --> checking["Comprobando"]
  sy -- "no, en línea" --> on["En línea"]
```

Sin red, «Sin conexión» y «Servicio no disponible» ganan a «Sincronizando»: la descarga solo está esperando entre reintentos.

Dos reacciones más:

- **Al terminar una descarga**, el indicador vuelve a comprobar la conexión.
- **Cuando la conexión vuelve a «En línea»** y no hay una descarga en curso, se invalida `catalogSyncProvider`. El provider decide: si el catálogo está vencido o a medias, la descarga se retoma sola desde `cursor_offset`; si está vigente, no pide nada (PS-04).

```mermaid
sequenceDiagram
  participant M as ConnectivityMonitor
  participant N as DataStatusNotifier
  participant P as catalogSyncProvider
  participant S as SyncCoordinator

  P-->>N: terminó con NetworkFailure
  M-->>N: Sin conexión
  Note over M: vuelve la red
  M-->>N: En línea (tras 1,5 s)
  N->>P: invalidate()
  alt catálogo vencido o a medias
    P->>S: syncCatalog()
    Note over S: reanuda desde cursor_offset
  else vigente
    Note over P: termina sin peticiones
  end
```

## Revisión de alteraciones y restauración (OF-19 · OF-20 · OF-21)

Cada Pokémon del catálogo guarda una huella `sha1` (columna `pokemon.sha1`, esquema v5) de los campos que llegan de PokeAPI: nombre, número, generación, si es el de por defecto, imágenes y tipos con su orden (`catalogFingerprint`). Quien escribe esas filas la recalcula en la misma transacción: `SyncCoordinator` por página, `PokemonDetailDao.saveDetail` al guardar una ficha y la propia restauración. Así, solo un cambio hecho fuera de la app deja la huella distinta de los datos.

`CatalogIntegrity.check()` compara cada fila con su huella, vuelve a pedir a PokeAPI los Pokémon alterados (`fetchCatalogPokemon(id)`) y los reescribe. PokeAPI gana siempre.

```mermaid
sequenceDiagram
  autonumber
  participant T as Disparadores
  participant C as CatalogIntegrity
  participant D as PokemonDao (huellas)
  participant API as PokeAPI (GraphQL)
  participant DB as SQLite (Drift)

  T->>C: check()
  Note over C: single-flight: otra llamada recibe<br/>el mismo Future en curso
  C->>D: findAlteredIds()
  D->>DB: lee pokemon y pokemon_type
  Note over D: filas sin huella (de antes de v5):<br/>la recibe y no cuentan como alteradas
  D-->>C: ids cuya huella no coincide
  loop cada id alterado
    C->>API: fetchCatalogPokemon(id)
    alt PokeAPI lo tiene
      API-->>C: PokemonDto
      C->>DB: transacción: upsert type y pokemon,<br/>reemplaza pokemon_type, recalcula sha1
    else ya no existe
      Note over C: no se toca
    end
  end
  C-->>T: cuántos restauró
```

| Disparador | Dónde |
|---|---|
| Al iniciar la app | `catalogIntegrityWatcherProvider`, leído en `main.dart` (no en `createAppContainer`, para que las pruebas no abran temporizadores) |
| Al volver a «En línea» | El mismo watcher, escuchando `connectivityStatusProvider` |
| Cada 15 minutos con la API disponible | El mismo watcher (`catalogIntegrityInterval`) |
| Al abrir una ficha | `PokemonRepositoryImpl.watchPokemonDetail`, sin bloquear la ficha |

Por qué así:

- **Upsert, no borrar y volver a insertar.** La fila de `pokemon` no desaparece, así que la cascada no se lleva su favorito. Favoritos, trivia y logros no se tocan (OF-21).
- **Los fallos no se muestran.** Si la API no responde, los datos locales se quedan como están y la siguiente revisión lo vuelve a intentar.
- **La ficha no entra en la huella.** Estadísticas, altura o movimientos se descargan aparte; la huella cubre solo el catálogo.

## «Simular API caída» (PA-08)

El interruptor de Ajustes → Depuración activa `SimulatedOutageInterceptor` en Dio. Todas las peticiones fallan como si PokeAPI no respondiera, incluido el health check, y el indicador pasa a «Servicio no disponible» sin tocar la red del teléfono.
