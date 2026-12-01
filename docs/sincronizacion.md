# Sincronización (ENT-08)

Cómo llegan los datos de PokeAPI a la base local, qué pasa cuando falla la red y cómo lo cuenta el indicador. Las clases son las de `lib/` en `main`: `SyncCoordinator`, `RetryPolicy`, `PokemonRepositoryImpl`, `ConnectivityMonitor` y `DataStatusNotifier`.

## Catálogo: arranque y descarga por páginas

`createAppContainer` lee `catalogSyncProvider` antes del primer cuadro, sin `await`: la app abre con lo que ya hay guardado y la lista se llena a medida que se guardan las páginas.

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
    S->>DB: transacción: upsert type y pokemon,<br/>reemplaza pokemon_type,<br/>cursor_offset y total_count
    DB-->>UI: el stream de watchCatalog() emite
  end
  S->>DB: completed_at = ahora
  P-->>App: listo (o el Failure queda en el provider)
```

Por qué así:

- **Página y cursor en la misma transacción.** Si la app se cierra a mitad, nunca queda una página guardada sin su cursor, ni al revés. Solo se repite la página que no terminó.
- **Upsert por id.** Sincronizar tres veces deja los mismos conteos (PA-13).
- **`completed_at` no se borra al empezar.** Es la vigencia que muestra el indicador, también al abrir sin red.

## Acceso a los datos: con red, la API; sin red, la base local (P-02 · OF-05)

La decisión la toma la capa de datos, no la pantalla. Con red, la app consulta PokeAPI y **guarda** lo que llega; la pantalla lee siempre de SQLite (P-01, OF-16, OF-17), así que nunca consume una respuesta de la API directamente. Sin red, o con la API caída, no hace peticiones y usa lo guardado.

**Cuándo se consulta la API con red.**
- **Al abrir la app** (el catálogo), salvo que aún no se conozca la conexión.
- **Al volver la conexión**, aunque los datos estén al día.
- **Al jalar la lista hacia abajo**, como en Instagram. Sin red avisa y no hace petición.
- **Al abrir una ficha**: se descarga siempre que hay red, y sin red solo si no hay nada guardado.

No hay sincronización periódica con la app abierta.

**Vigencia (PS-03).** No hay un umbral de días: con red, cada apertura revisa la API; sin red, la base local se muestra con la fecha de su última sincronización (IND-04). Esa fecha es lo que el usuario ve para saber qué tan actual es lo que mira.

**Qué se descarga.** Una pasada completa: unas 14 peticiones de 100 Pokémon, por upsert. Cada apertura con red hace esa pasada; es el costo de priorizar la red, y puede reducirse después si hace falta.

**Proceso aparte.** La persistencia corre fuera de los cuadros de la interfaz (asíncrona, con las páginas procesadas en un isolate), pero en el mismo isolate que la UI. Un isolate propio con su propia conexión a SQLite sería el paso siguiente.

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
- **Si la descarga falló y la conexión vuelve a «En línea»**, se invalida `catalogSyncProvider` y la descarga se retoma sola desde `cursor_offset`.

```mermaid
sequenceDiagram
  participant M as ConnectivityMonitor
  participant N as DataStatusNotifier
  participant P as catalogSyncProvider
  participant S as SyncCoordinator

  P-->>N: terminó con NetworkFailure
  N->>N: syncFailed = true
  M-->>N: Sin conexión
  Note over M: vuelve la red
  M-->>N: En línea (tras 1,5 s)
  N->>P: invalidate()
  P->>S: syncCatalog()
  Note over S: reanuda desde cursor_offset
```

## «Simular API caída» (PA-08)

El interruptor de Ajustes → Depuración activa `SimulatedOutageInterceptor` en Dio. Todas las peticiones fallan como si PokeAPI no respondiera, incluido el health check, y el indicador pasa a «Servicio no disponible» sin tocar la red del teléfono.
