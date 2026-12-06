# Pokédex

App de Flutter que muestra el catálogo completo de Pokémon desde la API GraphQL de [PokeAPI](https://graphql.pokeapi.co/v1beta2). Funciona **offline-first**: todo lo que se ve sale de una base SQLite local, que se llena y se actualiza en segundo plano. La app abre al instante, se puede navegar mientras descarga y sigue funcionando sin conexión, también después de reiniciarla.

## Stack

| Para qué | Paquete |
|---|---|
| Estado e inyección de dependencias | `flutter_riverpod` 3 |
| Navegación | `go_router` |
| Base de datos local | `drift` (SQLite) + `drift_flutter` |
| Red | `dio` contra el endpoint GraphQL |
| Imágenes con caché en disco | `cached_network_image`, `flutter_cache_manager` |
| Filtros y orden guardados | `shared_preferences` |
| Detectar red | `connectivity_plus` |
| Compartir texto e imagen | `share_plus` |
| Español e inglés | `flutter_localizations` + `intl`, con archivos ARB |

## Arquitectura

Arquitectura limpia **por funcionalidad**: cada feature tiene sus capas `presentation`, `domain` y `data`. Lo que comparten todas las features vive en `core/`.

```
lib/
├── main.dart                 Punto de entrada: ProviderScope y caché de imágenes
├── app/                      MaterialApp, router (go_router) y bootstrap
├── core/                     Compartido, sin depender de ninguna feature
│   ├── connectivity/         ConnectivityMonitor: red + health check, con antirrebote
│   ├── database/             AppDatabase (Drift), esquema v6 y migraciones
│   ├── network/              Interceptor de logs y parser de Retry-After
│   ├── performance/          Límites de la caché de imágenes
│   ├── providers/            Providers de Dio y de la base
│   └── widgets/              AppShell (contenedor de todas las rutas)
└── features/pokemon/
    ├── domain/               Dart puro: sin Flutter, Dio ni Drift
    │   ├── entities/         Pokemon, PokemonType, PokemonDetail, CatalogQuery, SyncStatus…
    │   ├── failures/         Failure (sealed): Network, Server, RateLimit, Storage, NotFound…
    │   └── repositories/     Contratos: PokemonRepository, FavoritesRepository…
    ├── data/                 Implementa los contratos del dominio
    │   ├── remote/           PokemonRemoteDataSource, consultas GraphQL y DTOs
    │   ├── local/            Tablas y DAOs de Drift (catálogo, ficha, favoritos)
    │   ├── mappers/          DTO → filas de la base → entidades
    │   ├── sync/             SyncCoordinator y RetryPolicy
    │   ├── preferences/      Filtros guardados (shared_preferences)
    │   └── *_repository_impl.dart, *_providers.dart
    └── presentation/
        ├── pages/            Catálogo, favoritos y ficha
        ├── providers/        Providers que la UI observa
        └── widgets/          Tile, filtros, estados (cargando/vacío/error), indicador
```

### Reglas de dependencia

```
presentation ──▶ domain ◀── data
      │                       │
      └──────▶ core ◀─────────┘
```

- `domain` no importa nada de Flutter, Dio ni Drift. Solo define entidades, errores y contratos.
- `data` implementa esos contratos y es la única capa que conoce GraphQL y SQLite.
- `presentation` habla con el dominio a través de providers de Riverpod.
- `core` no importa ninguna feature. Lo que necesita de ellas (por ejemplo, el health check de la API) se le pasa con un override de provider en `main.dart`.

### La UI solo lee de la base local

Ningún widget consume respuestas de GraphQL. El flujo es siempre el mismo:

```
PokeAPI (GraphQL) ──▶ RemoteDataSource ──▶ SyncCoordinator ──▶ SQLite (Drift)
                                                                    │
                                     Widgets ◀── providers ◀── streams del DAO
```

Los providers observan streams de Drift. Cuando la sincronización guarda una página, la base emite y la lista se actualiza sola. Así, el mismo código sirve con conexión y sin ella.

### Modelo de datos local

Base `pokedex` (SQLite), esquema **v6**, con migraciones paso a paso generadas con `drift_dev make-migrations` y probadas en `test/drift/`.

| Tabla | Para qué |
|---|---|
| `pokemon` | Catálogo: nombre, número, generación, imágenes, total de stats y huella `sha1` para detectar alteraciones (v5) |
| `type`, `pokemon_type` | Tipos y su orden (`slot`) en cada Pokémon |
| `favorite` | Favoritos del usuario, con `created_at` para ordenarlos. Solo locales |
| `sync_metadata` | Estado de la sincronización: `cursor_offset`, `total_count`, `started_at`, `completed_at` |
| Tablas de la ficha | Stats, habilidades, movimientos por versión, especie, cadena evolutiva, grupos huevo, formas con su imagen (v4) y datos de batalla de cada movimiento (v6) (se descargan bajo demanda) |
| `trivia_result`, `trivia_answer`, `achievement` | Partidas, respuestas y logros de la trivia (v3). Solo locales |

### Pantallas y navegación

Todas las rutas viven dentro de un `ShellRoute`:

| Ruta | Pantalla |
|---|---|
| `/` | Catálogo con búsqueda (espera 300 ms tras la última tecla), filtros por tipo y generación, y orden |
| `/favoritos` | Favoritos en el orden en que se agregaron |
| `/pokemon/:id` | Ficha: datos, stats, habilidades, evolución, variantes y movimientos |
| `/trivia` | Trivia: inicio, partida (`/trivia/jugar`) y ranking (`/trivia/ranking`) |
| `/ajustes` | Tema, idioma, volver a ver la introducción y «Simular API caída» |
| `/bienvenida` | Introducción (sale sola la primera vez; después, desde Ajustes) |

El catálogo cubre los estados **cargando**, **vacío** y **error con «Reintentar»**. Si la descarga falla pero ya hay datos guardados, se sigue mostrando la lista con un aviso encima, en lugar de tapar la pantalla.

## Estrategia de sincronización

### Catálogo: paginado, reanudable y sin duplicados

`SyncCoordinator.syncCatalog()` descarga el catálogo en **páginas de 100** Pokémon ordenadas por id:

1. Lee `sync_metadata`. Si la última sincronización quedó a medias, **reanuda desde `cursor_offset`**. Si no, empieza de 0.
2. Pide la página a PokeAPI. Cada página trae los Pokémon con sus tipos en una sola consulta GraphQL.
3. Guarda la página y el nuevo cursor **en la misma transacción**. Si la app se cierra a mitad, nunca queda una página guardada sin su cursor, ni al revés.
4. Escribe con **upsert** (insertar o actualizar por id), así que repetir una página no crea duplicados.
5. Al terminar marca `completed_at`.

Si se llama dos veces a la vez, la segunda llamada recibe el mismo `Future` (*single-flight*): nunca hay dos descargas en paralelo.

### Reintentos con backoff

`RetryPolicy` reintenta solo los errores transitorios (tiempo agotado, 5xx, 429):

- Espera 2 s, 4 s, 8 s y 16 s entre intentos, hasta 5 intentos y con un tope de 60 s.
- Si la API responde **429 con `Retry-After`**, espera lo que indica la cabecera (hasta 5 min; si pide más, no reintenta). Un 503 se reintenta con el backoff normal.
- Los errores definitivos (por ejemplo, un 404 o una respuesta mal formada) no se reintentan.

### Ficha del Pokémon: bajo demanda

La ficha completa no se descarga con el catálogo. Se pide al abrirla y se guarda en la base:

- La pantalla muestra primero lo que ya hay (la cabecera sale del catálogo) y se completa cuando llega la ficha.
- Con red, la ficha se pide siempre al abrirla y lo que llega reemplaza lo guardado.
- Los datos de batalla de los movimientos (tipo, poder, precisión, PP, descripción) llegan en una segunda consulta, `MoveDetails`. Si falla, la ficha se guarda igual sin ellos.
- Sin red, se ve la ficha guardada. Si nunca se descargó, aparece el error con «Reintentar». Si la guardada tiene más de **7 días**, todavía se intenta pedirla (limitación, ver [ADR-0015](#adr-0015)).

### Favoritos y filtros

- Los favoritos son solo locales y la sincronización nunca los borra.
- Los filtros y el orden del catálogo se guardan en `shared_preferences` y se restauran al abrir la app.

### Trivia «¿Quién es ese Pokémon?»

Se juega solo con la base local, así que funciona sin red. Hace falta tener al menos **151 Pokémon** guardados; si no, «Jugar» queda deshabilitado y se explica por qué. Si la partida arranca con red y faltan Pokémon, primero completa el catálogo (ver [ADR-0014](#adr-0014)).

- **Partida:** 10 siluetas con 4 opciones cada una, solo de formas por defecto y sin repetir la respuesta. Bajo la silueta hay una pista con el tipo y la generación.
- **Tiempo límite:** 15 s por pregunta. Si se agota, cuenta como fallo.
- **Puntos:** 100 por acierto, más un bono de hasta 50 que baja de forma lineal con el tiempo (acertar a los 3 s da 140). El máximo por partida es 1500.
- **Idioma:** toda la trivia se juega en español o en inglés, según lo que se elija al empezar. Cada partida guarda su idioma.
- **Ranking local:** las 10 mejores partidas, ordenadas por puntos, luego por aciertos y luego por la más antigua.

Logros (los umbrales viven en `TriviaAchievementRules`):

| Logro | Umbral |
|---|---|
| Primera partida | Terminar 1 partida. |
| Ojo de halcón | 7 aciertos o más en una partida. |
| Ronda perfecta | 10 de 10 en una partida. |
| Relámpago | 5 aciertos en menos de 3 s cada uno, en una partida. |
| Maestro Pokémon | 1200 puntos o más en una partida. |
| Veterano | 10 partidas terminadas. |
| Bilingüe | Al menos una partida en cada idioma. |

Cada logro se desbloquea una sola vez y se anuncia al final de la partida que lo gana. Los bloqueados también se ven, con lo que falta para ganarlos.

### Indicador de conectividad

`ConnectivityMonitor` (en `core/`) combina dos señales:

- **Red del dispositivo**, con `connectivity_plus`.
- **Health check contra PokeAPI**, porque tener Wi-Fi no garantiza que la API responda.

El estado espera **1,5 s de antirrebote** antes de cambiar, para no parpadear, y se vuelve a comprobar cada 30 s. El indicador es global y muestra con ícono y texto uno de estos estados, junto con el origen y la antigüedad de los datos. Al tocarlo se puede forzar una comprobación.

| Estado | Cuándo |
|---|---|
| En línea | Hay red y PokeAPI responde al health check. |
| Sincronizando | Hay una descarga del catálogo en curso y hay red. |
| Sin conexión | El teléfono no tiene ninguna red. |
| Servicio no disponible | Hay red, pero PokeAPI no responde (o está activo «Simular API caída»). |

Sin red, «Sin conexión» y «Servicio no disponible» ganan a «Sincronizando»: la descarga solo está esperando entre reintentos. Para que «Sincronizando» no parpadee, solo aparece si la descarga dura más de 0,5 s y, una vez visible, se queda al menos 1 s. Los cambios de ícono y color son un fundido de 250 ms. Si la descarga falló por la red, al volver a «En línea» se retoma sola desde donde quedó.

## Pokémon Card, animaciones, accesibilidad e idiomas

### Pokémon Card (RF-COM-01)

El botón con forma de carta de la AppBar de la ficha abre una vista previa de la **Pokémon Card**: nombre, número, tipos, imagen oficial, estadísticas base, total, altura, peso y región, con el color del tipo principal. «Compartir imagen» pinta esa misma tarjeta a 3× (un PNG de 960 × 1344 px) y la manda a la hoja de compartir del sistema. Así, lo que se ve es exactamente lo que se comparte. La tarjeta tiene tamaño y colores propios, así que sale igual con tema claro u oscuro y con cualquier tamaño de letra. El botón «Compartir» de al lado sigue mandando la ficha como texto.

### Animación Hero y microinteracciones (RF-COM-02 · RF-COM-03)

- **Hero**: al tocar un Pokémon en el catálogo o en favoritos, su sprite vuela hasta la imagen grande de la cabecera de la ficha, y vuelve al regresar.
- **Estrella de favorito**: al marcarla da un salto corto y cambia con un fundido, tanto en la lista como en la ficha. El salto sale cuando la base confirma el cambio, así que si falla guardar no finge haberse marcado. Al marcar o quitar, el teléfono da un toque háptico corto.
- **Estadísticas**: las barras se llenan desde cero al abrir la ficha.
- **Pokémon Card**: aparece con un zoom corto.
- **Indicador**: cambia de estado con un fundido (IND-07).

Si el teléfono tiene activado «Reducir movimiento» (iOS) o «Quitar animaciones» (Android), todas estas animaciones pasan a durar cero.

### Accesibilidad (RF-COM-04 · RNF-ACC)

| Criterio | Cómo se cumple |
|---|---|
| **Semantics** | Cada fila del catálogo se lee de una vez («Bulbasaur, número 1, tipo Planta y Veneno») y la estrella queda como botón aparte, con su propia etiqueta. Los títulos de sección son encabezados, así el lector de pantalla puede saltar entre ellos. Las estadísticas, el daño recibido, las evoluciones y la Pokémon Card tienen una sola etiqueta cada una. Los iconos decorativos se excluyen y el indicador es una región viva. |
| **Contraste 4,5:1** | Los pares de color de Material 3 ya lo cumplen. Los textos secundarios pasaron de `outline` a `onSurfaceVariant`. El texto de cada tipo elige negro o blanco según su color: con el blanco fijo de antes, Eléctrico, Hielo o Volador no llegaban. La estrella llena usa un ámbar oscuro en tema claro, porque los iconos piden 3:1. |
| **Objetivos de 48 dp** | Todo lo tocable usa `MaterialTapTargetSize.padded`. El selector de versión de los movimientos dejó de ser compacto. |
| **Texto al 200 %** | Los anchos fijos crecen con la letra. Los avisos con botón pasan el botón debajo del texto, los controles de movimientos bajan a otra fila, Ajustes cambia los botones segmentados por una lista, y los estados vacíos o de error se desplazan. |

`test/accessibility_test.dart` lo comprueba con las guías de Flutter (`textContrastGuideline`, `androidTapTargetGuideline`, `iOSTapTargetGuideline` y `labeledTapTargetGuideline`). Revisa el catálogo, favoritos, la ficha, la Pokémon Card, Ajustes y la trivia, en tema claro y en oscuro. Además, recorre cada pantalla con el texto al 200 % en un teléfono de 360 × 740 y falla con cualquier desborde.

### Español e inglés, tema claro y oscuro (RF-COM-05 · RF-COM-06)

En **Ajustes** se eligen el tema (Sistema, Claro, Oscuro) y el idioma (Sistema, Español, English). Se guardan en `shared_preferences` y se leen antes del primer cuadro, así la app no arranca en claro para pasar a oscuro un instante después. Con «Sistema», la app sale en inglés si el teléfono está en inglés y en español con cualquier otro idioma.

- Los textos de la interfaz viven en `lib/l10n/app_es.arb` (la plantilla) y `app_en.arb`. `flutter gen-l10n` genera `AppLocalizations` a partir de ellos, y se leen con `context.l10n`. Una prueba revisa que los dos archivos tengan las mismas claves.
- Los nombres propios de los juegos (tipos, juegos, regiones, grupos huevo, objetos de evolución) están en tablas bilingües en `detail_labels.dart` y `type_style.dart`. Por ejemplo, Teselia pasa a Unova y «Escarlata y Púrpura» a «Scarlet and Violet».
- Los números siguen el idioma: «6,9 kg» en español y «6.9 kg» en inglés.
- Con `flutter_localizations`, también se traduce lo que trae Flutter: el «Atrás» de la AppBar y los anuncios del lector de pantalla.
- La trivia empieza en el idioma de la app, y en su pantalla de inicio se puede jugar en el otro (RF-TRV-06).

**Limitación:** los nombres de las habilidades en español y sus descripciones vienen de PokeAPI y se guardan en español, o en inglés si PokeAPI no tiene la traducción. En inglés, el nombre de la habilidad sale de su nombre interno («Overgrow»). La descripción, en cambio, se muestra en el idioma en que se guardó, con la nota «Description in Spanish» debajo. Los nombres de los movimientos ya vienen en inglés en los dos idiomas.

### Introducción (RF-COM-08, funcionalidad recomendada elegida)

Entre el mapa de regiones y el onboarding, elegimos el **onboarding**: explica justo lo que hace distinta a esta app (el modo sin conexión y el indicador), y no necesita dibujar un mapa sin copiar el arte oficial.

La primera vez que se abre la app sale una introducción de cuatro pasos antes del catálogo:

1. **Sin conexión**: el catálogo se descarga una vez y queda en el teléfono.
2. **El indicador**: los cuatro estados (En línea, Sincronizando, Sin conexión, Servicio no disponible) con el mismo icono y nombre que luego se ven en la AppBar.
3. **Favoritos, Pokémon Card y trivia**.
4. **Idioma y tema**, que se aplican al momento.

Se avanza con «Siguiente» o deslizando, se puede volver con «Atrás» y saltar con «Omitir». Al terminar o saltarla se guarda en `shared_preferences` y ya no vuelve a salir sola. Desde Ajustes, «Ver la introducción» la abre otra vez.

Es local y no espera a la red: mientras se lee, el catálogo ya se está descargando de fondo (OF-03), así que al llegar al catálogo ya hay Pokémon.

La introducción cumple lo mismo que el resto de la app:
- Los títulos son encabezados para el lector de pantalla y los puntos de avance se leen como «Paso 2 de 4».
- Con el texto al 200 %, cada paso se desplaza y los botones pasan a dos filas.
- Con «Quitar animaciones» del sistema, cambia de paso sin animar.

`test/app/onboarding_test.dart` lo comprueba: recorrido completo, «Omitir», el siguiente arranque, el cambio de idioma y tema, la vuelta desde Ajustes, y contraste, 48 dp y texto al 200 % en cada paso.

## Diagramas

- [Arquitectura](docs/arquitectura.md) (ENT-06): capas, flujo de datos, providers y navegación.
- [Modelo de datos](docs/modelo-de-datos.md) (ENT-07): diagrama entidad-relación del esquema v6, índices y migraciones.
- [Sincronización](docs/sincronizacion.md) (ENT-08): catálogo por páginas, vigencia, backoff, ficha bajo demanda, restauración de alteraciones e indicador.

## Cómo ejecutarlo

```bash
flutter pub get               # también genera los textos de lib/l10n
dart run build_runner build   # regenera el código de Drift si cambian las tablas
flutter run
```

Tests:

```bash
flutter test
```

## Decisiones de arquitectura (ADR)

Cada ADR cuenta una decisión técnica: el problema que había, lo que se eligió, qué se descartó y qué cuesta. Las fechas y los commits salen del historial de git.

- **Qué es:** un documento corto que explica una decisión y su porqué. El cómo ya está en el código.
- **Cómo se mantiene:** no se reescribe. Si la decisión cambia, se añade un ADR nuevo que la reemplaza y el viejo queda como historial.
- **Numeración:** el código ya cita `ADR-0002` en cuatro archivos; los números respetan esa cita.
- **Rutas:** relativas a `lib/features/pokemon/`, salvo las que empiezan por `core/`, `app/`, `test/` o `tool/`.

| ADR | Decisión | Fecha | Estado |
|---|---|---|---|
| [0001](#adr-0001) | La interfaz solo lee de SQLite (Drift) | 2026-10-31 | Aceptada |
| [0002](#adr-0002) | Pruebas contra respuestas reales de PokeAPI | 2026-10-31 | Aceptada |
| [0003](#adr-0003) | GraphQL de PokeAPI en lugar de REST | 2026-10-31 | Aceptada |
| [0004](#adr-0004) | Sincronización por páginas, reanudable y sin bloquear el arranque | 2026-11-02 | Aceptada |
| [0005](#adr-0005) | Reintentos con backoff exponencial solo para errores transitorios | 2026-11-08 | Aceptada |
| [0006](#adr-0006) | Riverpod para el estado y la inyección de dependencias | 2026-10-31 | Aceptada |
| [0007](#adr-0007) | Ficha de detalle bajo demanda, guardada para uso sin red | 2026-11-08 | Aceptada |
| [0008](#adr-0008) | Búsqueda y filtros guardados en `shared_preferences` | 2026-11-08 | Aceptada |
| [0009](#adr-0009) | Conectividad como red del sistema más health check de PokeAPI | 2026-11-08 | Aceptada |
| [0010](#adr-0010) | Con red se consulta PokeAPI y se guarda; la pantalla lee siempre de la base | 2026-12-01 | Aceptada |
| [0011](#adr-0011) | Huella sha1 por Pokémon del catálogo para detectar alteraciones locales | 2026-11-29 | Aceptada |
| [0012](#adr-0012) | Idioma de la interfaz: preferencia guardada, con «sistema» por defecto | 2026-11-29 | Aceptada |
| [0013](#adr-0013) | Trivia: 151 Pokémon locales para jugar sin red y puntuación con bono de tiempo | 2026-11-29 | Aceptada, con supuestos |
| [0014](#adr-0014) | Trivia: con red espera la sincronización si faltan Pokémon | 2026-12-02 | Aceptada, con limitación |
| [0015](#adr-0015) | Ficha: con red siempre se pide; sin red y vencida, aún se intenta | 2026-12-02 | Aceptada, con limitación |
| [0016](#adr-0016) | Datos de batalla de los movimientos en una consulta aparte y opcional (esquema v6) | 2026-12-01 | Aceptada |

<a id="adr-0001"></a>
### ADR-0001 · La interfaz solo lee de SQLite (offline-first con Drift)

**Estado:** Aceptada · **Fecha:** 2026-10-31 · **Commits:** `c324a34`, `019fa22`

**Contexto.** La app tiene que abrirse y servir sin conexión. PokeAPI es un servicio gratuito que puede caerse o limitar peticiones (HTTP 429). El catálogo tiene unos 1300 Pokémon contando formas alternativas, y hay que buscarlos, filtrarlos por tipo y generación y ordenarlos rápido en teléfonos modestos.

**Decisión.** La interfaz lee únicamente de la base local SQLite, a través de Drift. La red nunca alimenta una pantalla directamente: solo escribe en la base, mediante la sincronización del catálogo, la descarga de la ficha y la restauración por huella. Las pantallas observan `Stream`s de Drift que vuelven a emitir cuando cambia una tabla. En el código esta regla se llama **D6**.

**Alternativas descartadas.**
- *Leer de la API y cachear en memoria:* se pierde todo al cerrar la app y no funciona sin red.
- *sqflite con SQL a mano:* sin tipos ni streams reactivos, y las migraciones habría que escribirlas y probarlas a mano.
- *Hive o Isar (NoSQL):* filtrar por tipo y generación y ordenar por total base acabaría en memoria. Se quería resolver en SQL con índices (RNF-REN-02).

**Consecuencias.**
- ✅ Lo descargado se ve sin red, y la lista crece sola mientras se sincroniza.
- ✅ Búsqueda, filtros y orden en SQL con índices. Los tests usan una base en memoria.
- ⚠️ La primera apertura sin red no tiene nada que mostrar.
- ⚠️ Cada cambio de esquema exige una migración versionada (PS-10). El esquema está en **v6**: tablas de trivia (v3), imagen de las formas (v4), huella `sha1` (v5) y datos de batalla de los movimientos (v6).
- ⚠️ Hay código generado (`*.g.dart`) que mantener con `build_runner`.

**Código:** `core/database/app_database.dart` · `domain/repositories/pokemon_repository.dart` («Las lecturas salen siempre de la base local (D6)») · `data/local/pokemon_dao.dart`

<a id="adr-0002"></a>
### ADR-0002 · Pruebas contra respuestas reales de PokeAPI

**Estado:** Aceptada · **Fecha:** 2026-10-31, ampliada el 2026-11-08 y el 2026-12-01 · **Commits:** `c324a34`, `d40ac1b`, `aec71d1`, `cf1b505`

**Contexto.** El esquema GraphQL de PokeAPI está en beta (`v1beta2`) y tiene detalles fáciles de equivocar: la especie se llama `pokemonspecy`, los sprites llegan como un JSON del que se extrae una ruta, y algunas formas no tienen imagen. Un JSON escrito a mano para los tests puede pasar y aun así no parecerse a lo que manda el servidor.

**Decisión.** Las pruebas de DTOs, mappers y repositorio leen respuestas reales guardadas en `test/fixtures/`. `tool/fetch_fixture.dart` las regenera ejecutando las mismas consultas de `PokemonQueries`. Los tests nunca llaman a la red. Los casos se eligieron por lo que ponen a prueba: la primera y la última página del catálogo, **Eevee** (ocho ramas de evolución, y los datos de batalla de sus movimientos) y **Tauros** (no evoluciona).

**Alternativas descartadas.**
- *JSON escrito a mano:* rápido de hacer, pero se desvía de la forma real sin que nadie lo note.
- *Llamar a la API en los tests:* lento, depende de la red y del estado de PokeAPI, y puede provocar un 429.

**Consecuencias.**
- ✅ Un cambio real en la forma de la respuesta rompe un test. Las pruebas son deterministas y rápidas.
- ⚠️ Si cambia una consulta hay que regenerar los fixtures, y los de detalle pesan cientos de KB.

**Código:** `test/fixtures/` (`catalog_page_first.json`, `catalog_page_last.json`, `pokemon_detail_eevee.json`, `pokemon_detail_tauros.json`, `move_details_eevee.json`) · `tool/fetch_fixture.dart` · citado en `pokemon_queries.dart`, `pokemon_mapper_test.dart` y `pokemon_detail_dto_test.dart`

<a id="adr-0003"></a>
### ADR-0003 · GraphQL de PokeAPI en lugar de la API REST

**Estado:** Aceptada · **Fecha:** 2026-10-31, ampliada el 2026-11-29 y el 2026-12-01 · **Commits:** `c324a34`, `ef98f0d`, `cf1b505`

**Contexto.** La API REST de PokeAPI devuelve en `/pokemon?limit=100` solo el nombre y la URL de cada Pokémon. Para tener tipos, sprites y generación hay que pedir cada Pokémon y su especie por separado: más de 200 peticiones por página y miles para el catálogo entero, con riesgo de 429. La ficha completa necesita además la cadena de evolución, cada habilidad y más recursos.

**Decisión.** Se usa el endpoint GraphQL `https://graphql.pokeapi.co/v1beta2` con cinco consultas con nombre:
- `CatalogPage`: 100 Pokémon con tipos, sprites, generación y suma de estadísticas en una petición, más el total para saber cuándo parar.
- `CatalogById`: los mismos campos para un solo Pokémon, usada para restaurar una fila alterada ([ADR-0011](#adr-0011)).
- `PokemonDetail`: la ficha completa en una petición (unos 158 KB para Bulbasaur).
- `MoveDetails`: los datos de batalla de los movimientos de una ficha, por lista de ids ([ADR-0016](#adr-0016)).
- `Health`: un solo Pokémon, para saber si el servicio responde.

**Alternativas descartadas.**
- *REST con peticiones en paralelo:* miles de peticiones por sincronización y alta probabilidad de 429.
- *Un paquete cliente de PokeAPI para Dart:* usa la API REST por debajo, con el mismo problema.

**Consecuencias.**
- ✅ El catálogo completo se baja en unas 14 peticiones, y solo se piden los campos que se guardan.
- ⚠️ El endpoint es beta y puede cambiar.
- ⚠️ Los errores llegan con HTTP 200, por eso existen `GraphQLFailure` y `PartialResponseFailure`.
- ⚠️ Las respuestas son grandes y se decodifican en otro isolate a partir de 50 KB.

**Código:** `data/remote/pokemon_queries.dart` · `data/remote/pokemon_remote_data_source.dart` (`_unwrap`, `compute`) · `domain/failures/failure.dart`

<a id="adr-0004"></a>
### ADR-0004 · Sincronización por páginas, reanudable y sin bloquear el arranque

**Estado:** Aceptada · **Fecha:** 2026-11-02, ajustada el 2026-11-11 y el 2026-12-01 · **Commits:** `b76e1f6`, `d0ed18e`, `f0c4e53`, `7316c9a`, `7693cfb`, `ecde8b9`

**Contexto.** Descargar el catálogo lleva varios segundos y la red del teléfono se puede cortar en cualquier momento. Si un corte obliga a empezar de cero, en una red mala el catálogo no termina nunca. Además, la app no debe quedarse en una pantalla de carga esperando a la red.

**Decisión.**
- Páginas de 100 Pokémon ordenadas por id, para que el `offset` sea estable entre llamadas.
- Una transacción por página: los Pokémon, sus tipos y el cursor (`sync_metadata.cursor_offset`) se guardan juntos o no se guarda nada.
- Si `completed_at` es nulo, la sincronización quedó a medias y la siguiente sigue desde el cursor.
- Upsert por id: sincronizar varias veces no duplica filas, y como nunca se borra para reinsertar, los favoritos sobreviven al `ON DELETE CASCADE`.
- Single-flight: una segunda llamada mientras hay una en curso recibe el mismo `Future`.
- El arranque lanza la sincronización sin esperarla: la app abre al momento con lo que ya hay guardado.
- Con red, la sincronización se lanza también al volver la conexión y al jalar la lista. Sin red no hace peticiones ([ADR-0010](#adr-0010)).
- Al empezar una pasada nueva se conserva el `completed_at` anterior: la fecha de la última sincronización sigue visible aunque no haya red.

**Alternativas descartadas.**
- *Todo en una sola transacción:* un corte al final pierde toda la descarga y la lista sigue vacía hasta terminar.
- *Cargar páginas al hacer scroll:* la búsqueda y los filtros solo verían lo ya visitado, y sin red faltarían Pokémon.
- *Sincronización periódica en segundo plano:* requiere configuración específica de Android e iOS para un beneficio pequeño. Con la app abierta tampoco hay temporizador: la sincronización se dispara por eventos.

**Consecuencias.**
- ✅ Un corte en la página 7 conserva las 6 anteriores, y el usuario ve aparecer las páginas mientras se descargan.
- ✅ La app abre de inmediato.
- ⚠️ Hasta que termina, el catálogo está incompleto: hace falta el aviso de catálogo parcial (RF-FIL-05).
- ⚠️ Una página cortada a mitad se vuelve a pedir entera.
- ⚠️ Cada apertura con red baja una pasada completa (unas 14 peticiones): es el costo de priorizar la red.

**Código:** `data/sync/sync_coordinator.dart` (`_begin`, `_savePage`) · `presentation/providers/catalog_provider.dart` (`catalogSyncProvider`) · `app/bootstrap.dart` · tabla `sync_metadata`

<a id="adr-0005"></a>
### ADR-0005 · Reintentos con backoff exponencial solo para errores transitorios

**Estado:** Aceptada · **Fecha:** 2026-11-08 · **Commits:** `7013f94`, `94aaf7d`, `f1df5d6`, `51d6d60`

**Contexto.** En redes móviles los cortes de pocos segundos son frecuentes, y PokeAPI responde 429 si recibe demasiadas peticiones. Hay errores que se arreglan solos al repetir y otros que darían lo mismo por mucho que se repitan.

**Decisión.** `RetryPolicy` repite cada página hasta 5 veces, esperando 2, 4, 8 y 16 segundos (factor 2, tope 60 s). Los intentos vuelven a empezar en cada página.
- **Se reintenta:** sin conexión, tiempo agotado, HTTP 5xx y 429.
- **No se reintenta:** HTTP 4xx, errores GraphQL, JSON con otra forma, petición cancelada o certificado inválido.
- Si un 429 trae `Retry-After`, esa espera manda sobre el backoff. Si pide más de 5 minutos, no se espera: el error llega a la pantalla y el usuario decide cuándo reintentar.

**Alternativas descartadas.**
- *Reintento inmediato y fijo:* martillea un servidor que ya está con problemas.
- *Sin reintentos:* un corte de un segundo detendría la sincronización entera.
- *Reintentar para siempre:* la sincronización podría quedarse colgada sin que el usuario lo sepa.

**Consecuencias.**
- ✅ Los cortes breves no se notan, se respeta lo que pide el servidor y los errores de datos fallan rápido.
- ⚠️ Un fallo persistente tarda unos 30 s en llegar a la pantalla.
- ⚠️ Clasificar cada error obliga a mantener la jerarquía `Failure`.

**Código:** `data/sync/retry_policy.dart` · `core/network/retry_after.dart` · `domain/failures/failure.dart`

<a id="adr-0006"></a>
### ADR-0006 · Riverpod para el estado y la inyección de dependencias

**Estado:** Aceptada · **Fecha:** 2026-10-31, ajustada el 2026-12-01 · **Commit:** `019fa22`

**Contexto.** Las pantallas consumen streams de Drift y futuros de la red, necesitan estados de carga y error, y el código tiene que poder probarse cambiando la base, la red o el repositorio por versiones falsas. `core/` además no debe depender de ninguna funcionalidad concreta.

**Decisión.**
- `flutter_riverpod` 3. `Provider` para las instancias únicas: base de datos, Dio, DAOs y repositorios.
- `StreamProvider` sobre los streams de Drift (por ejemplo `catalogProvider`), `FutureProvider` para lanzar la sincronización del catálogo (`catalogSyncProvider`) y `family` con `autoDispose` para la ficha de cada Pokémon.
- El reintento automático de Riverpod 3 se desactiva en los providers de lectura, para que un error se vea con «Reintentar» en vez de quedarse cargando.
- `main.dart` sobrescribe `serviceHealthCheckProvider` para que `core/` use el health check de la feature sin importarla.

**Alternativas descartadas.**
- *Provider (InheritedWidget):* errores en tiempo de ejecución en vez de compilación, y sin `family`.
- *Bloc:* más código repetitivo para envolver streams que Drift ya da hechos.
- *get_it con setState:* no hay reactividad ni forma cómoda de sustituir dependencias en cada test.

**Consecuencias.**
- ✅ Cada test sustituye lo que necesita con `overrideWithValue`, y las pantallas reaccionan solas a la base.
- ✅ La ficha libera su suscripción al salir.
- ⚠️ Hay que recordar `retry: (_, _) => null` en cada provider de lectura.
- ⚠️ Un provider que nadie sobrescribe en un test abre la base real y deja timers pendientes.

**Código:** `core/providers/core_providers.dart` · `data/pokemon_providers.dart` · `presentation/providers/` · `main.dart`

<a id="adr-0007"></a>
### ADR-0007 · Ficha de detalle bajo demanda, guardada para uso sin red

**Estado:** Aceptada · **Fecha:** 2026-11-08, ajustada el 2026-12-01 · **Commits:** `5f8f3d3`, `9928207`, `e432b16`, `91e40a4`

**Contexto.** La ficha completa de un Pokémon pesa del orden de 158 KB, sobre todo por los movimientos. Bajar las fichas de todo el catálogo serían unos 200 MB y más de mil peticiones, para datos que el usuario en su mayoría nunca abre.

**Decisión.**
- La sincronización solo baja lo que muestra la lista.
- La ficha se descarga al abrirla (`PokemonDetail` y, después, `MoveDetails`, ver [ADR-0016](#adr-0016)) y se guarda en una transacción en las tablas de la ficha: estadísticas, habilidades, movimientos, especies, evoluciones, grupos huevo y formas.
- **Con red**, la ficha se consulta siempre que se abre, y lo que llega reemplaza lo guardado ([ADR-0010](#adr-0010)).
- **Sin red**, no se hace ninguna petición si ya hay una ficha guardada. Si no hay nada guardado, se intenta y el error llega a la pantalla con «Reintentar».
- La pantalla muestra al momento los datos del catálogo y completa el resto cuando llega. Si la descarga falla pero había una ficha guardada, se muestra sin error.

> **Pendiente de alinear con el código:** `detailMaxAge` (7 días) todavía decide en `_refreshDetail` si, sin red, se intenta pedir una ficha guardada pero vieja. Según esta decisión, sin red no debería haber peticiones. Ver [ADR-0015](#adr-0015).

**Alternativas descartadas.**
- *Bajar todas las fichas en la sincronización:* cientos de MB y miles de peticiones.
- *No guardar la ficha:* no se vería sin red y se descargaría cada vez.
- *Guardar el JSON crudo en una columna:* no se puede consultar y repite las mismas habilidades y movimientos en cada Pokémon.

**Consecuencias.**
- ✅ Las fichas visitadas se ven sin red, y abrir una guardada sin red no gasta peticiones (salvo la limitación de arriba).
- ⚠️ La primera vez que se abre una ficha hace falta red.
- ⚠️ Con red, cada apertura vuelve a bajar la ficha (unos 158 KB) y sus movimientos: dos peticiones.
- ⚠️ El esquema de la ficha creció a 18 tablas con la migración v1 → v2; hoy la base tiene 21.

**Código:** `data/local/detail_tables.dart` · `data/local/pokemon_detail_dao.dart` (`saveDetail`) · `data/pokemon_repository_impl.dart` (`watchPokemonDetail`, `refreshPokemonDetail`, `_refreshDetail`, `detailMaxAge`)

<a id="adr-0008"></a>
### ADR-0008 · Búsqueda y filtros guardados en `shared_preferences`

**Estado:** Aceptada · **Fecha:** 2026-11-08 · **Commits:** `2b93d0f`, `23cbb6c`, `cd8a96e`, `53fb190`

**Contexto.** Al volver a abrir la app, el catálogo debe verse con la misma búsqueda, filtros y orden que dejó el usuario (RF-FIL-04). Es un único valor pequeño, sin relaciones con el resto de datos.

**Decisión.** La consulta (`CatalogQuery`) se guarda entera como un JSON con versión (`"v": 1`) en la clave `catalog_query` de `shared_preferences`. La lectura es tolerante campo por campo: un valor ausente o desconocido vuelve a su valor por defecto sin descartar el resto, y un JSON ilegible da la consulta inicial.

**Alternativas descartadas.**
- *Una tabla en Drift:* obliga a una migración de esquema para guardar un solo valor.
- *No guardarla:* no cumple RF-FIL-04; el usuario pierde sus filtros cada vez.

**Consecuencias.**
- ✅ Se guarda o se lee completa, nunca a medias, y una versión futura con más campos no rompe a una anterior.
- ⚠️ Son dos almacenamientos distintos que respaldar y probar.

**Código:** `data/preferences/catalog_query_codec.dart` · `data/preferences/catalog_preferences_repository_impl.dart` · `presentation/providers/catalog_query_provider.dart`

<a id="adr-0009"></a>
### ADR-0009 · Conectividad como red del sistema más health check de PokeAPI

**Estado:** Aceptada · **Fecha:** 2026-11-08, indicador el 2026-11-11 · **Commits:** `f261c75`, `4ba0056`, `430e498`, `0e165e5`

**Contexto.** Que el teléfono tenga Wi-Fi no significa que PokeAPI responda: puede haber un portal cautivo o el servicio puede estar caído. El indicador tiene que decir la verdad sin parpadear con cada microcorte.

**Decisión.**
- `ConnectivityMonitor` combina los cambios de red de `connectivity_plus` con la consulta `Health` y publica tres estados: en línea, sin conexión y «PokeAPI no responde».
- El health check corre al arrancar, cuando vuelve la red, cada 30 segundos y a demanda. Es el único sondeo periódico: no dispara sincronizaciones ([ADR-0010](#adr-0010)).
- Un estado nuevo solo se publica si dura 1,5 segundos.
- Es Dart puro, sin Flutter, y se prueba con `fake_async`.

**Alternativas descartadas.**
- *Solo `connectivity_plus`:* mostraría «en línea» con Wi-Fi sin internet o con PokeAPI caída.
- *Ping a un servidor genérico:* dice si hay internet, no si PokeAPI responde.

**Consecuencias.**
- ✅ El indicador distingue «sin red» de «servicio caído», y un corte de un segundo no lo hace parpadear.
- ⚠️ Una caída de PokeAPI puede tardar hasta 30 s en verse.
- ⚠️ El health check es una petición extra cada 30 s mientras hay red.

**Código:** `core/connectivity/connectivity_monitor.dart` · `core/connectivity/connectivity_providers.dart` · `presentation/providers/data_status_provider.dart`

<a id="adr-0010"></a>
### ADR-0010 · Acceso a datos según la conexión: con red, la API; sin red, la base local

**Estado:** Aceptada · **Fecha:** 2026-12-01 · **Commits:** `7693cfb`, `ecde8b9`, `91e40a4`

**Contexto.** La pantalla lee siempre de SQLite ([ADR-0001](#adr-0001)), pero hacía falta decidir cuándo la capa de datos llama a PokeAPI. Un intento anterior (`7693cfb`) usaba una vigencia de 24 horas para el catálogo; se retiró porque con red el usuario debe ver lo más actual posible, y sin red lo que importa es saber qué tan viejo es lo guardado.

**Decisión.** La capa de datos decide según la conexión. Con red, consulta PokeAPI y **guarda** lo que llega; la pantalla lo lee de la base (P-01, OF-16, OF-17). Sin red, o con la API caída, no hace peticiones y usa lo guardado (P-02, OF-05).
- **Catálogo:** se consulta al abrir la app (con red), al volver la conexión y al jalar la lista hacia abajo. Sin red, al jalar avisa y no hace petición.
- **Ficha:** se consulta siempre que hay red; sin red, solo si no hay nada guardado ([ADR-0007](#adr-0007), con la limitación de [ADR-0015](#adr-0015)).
- **Sin sincronización periódica** con la app abierta.
- **Vigencia:** no hay umbral de días. Con red, cada apertura revisa la API; sin red, la base se muestra con la fecha de su última sincronización (IND-04), que es lo que el usuario ve para saber qué tan actual es lo que mira (PS-03).

**Alternativas descartadas.**
- *Vigencia de 24 h:* ocultaba cambios reales de PokeAPI durante un día entero aunque hubiera red. Se retiró en `ecde8b9`.
- *Sincronización periódica con la app abierta:* gasta peticiones sin que el usuario haya pedido nada; la descarga ya se dispara al abrir, al reconectar y al jalar.
- *La pantalla consulta la API directamente:* rompe la regla de lectura desde SQLite (P-01, [ADR-0001](#adr-0001)) y deja datos sin guardar.

**Consecuencias.**
- ✅ Con red, lo que se ve se revisa en cada apertura.
- ✅ Sin red, la app abre con lo guardado y dice cuándo se sincronizó por última vez.
- ✅ Una única ruta de escritura: la pantalla nunca ve una respuesta a medio guardar.
- ⚠️ Cada apertura con red baja una pasada completa de unas 14 peticiones. Puede reducirse después si hace falta.
- ⚠️ Sin red y sin nada guardado, la primera vez no hay nada que mostrar.

**Código:** `data/pokemon_repository_impl.dart` (`watchPokemonDetail`, `refreshPokemonDetail`) · `presentation/providers/catalog_provider.dart` (`catalogSyncProvider`) · [`docs/sincronizacion.md`](docs/sincronizacion.md)

<a id="adr-0011"></a>
### ADR-0011 · Huella sha1 por Pokémon del catálogo para detectar alteraciones locales

**Estado:** Aceptada · **Fecha:** 2026-11-29 · **Commit:** `ef98f0d`

**Contexto.** Los datos del catálogo viven en SQLite en el teléfono, y algo distinto a la app puede cambiarlos. La app tiene que notarlo y volver a pedir esos Pokémon a PokeAPI, que siempre gana (OF-19). Hace falta una forma barata de saber, sin pedir todo a la red, si un registro ya no coincide con lo que la app escribió.

**Decisión.**
- Cada Pokémon del catálogo tiene una huella `sha1` (columna `pokemon.sha1`). Cubre nombre, número, generación, si es el de por defecto, las dos imágenes y los tipos con su orden. No cubre los datos de la ficha (OF-19, PS-12).
- La huella se calcula al guardar —en la sincronización, al guardar la ficha y en la restauración—, dentro de la misma transacción.
- Se revisa al iniciar, al reconectar, al abrir una ficha y cada 15 minutos. Si una fila no coincide, se vuelve a pedir a PokeAPI con `CatalogById` y se reescriben sus datos del catálogo.
- La restauración solo toca `pokemon`, `type` y `pokemon_type`. Favoritos, trivia y logros no se modifican (OF-21).
- Las filas guardadas antes de la v5 reciben su huella y no cuentan como alteradas: no hay con qué compararlas.

**Alternativas descartadas.**
- *Firma:* no se usa. Una huella es integridad, no firma: no prueba quién hizo el cambio, solo que el dato ya no coincide con lo que la app escribió.
- *Comparar todo con la API en cada revisión:* pide el catálogo entero cada vez. La huella compara en local y solo pide los Pokémon alterados.

**Consecuencias.**
- ✅ Una edición externa de `pokemon`, `type` o `pokemon_type` se detecta y se repone desde PokeAPI.
- ✅ La revisión no bloquea la ficha ni muestra error (OF-14): si la API no responde, el dato local se queda como está.
- ⚠️ Solo cubre el catálogo; los datos de la ficha no tienen huella.
- ⚠️ Cada cambio en el cálculo de la huella exige pensar en las filas ya guardadas.

**Código:** `data/sync/catalog_fingerprint.dart` · `data/local/pokemon_fingerprints.dart` (`stampFingerprints`, `findAlteredIds`) · `data/sync/catalog_integrity.dart` (`check`, `_restore`) · `presentation/providers/catalog_integrity_watcher.dart`

<a id="adr-0012"></a>
### ADR-0012 · Idioma de la interfaz: preferencia guardada, con «sistema» por defecto

**Estado:** Aceptada · **Fecha:** 2026-11-29 · **Commit:** `73e55da`

**Contexto.** La app se usa en español e inglés (RF-COM-05). El usuario tiene que poder elegir en Ajustes, y si no elige, la app debe seguir el idioma del teléfono sin pedir nada al abrir.

**Decisión.**
- La preferencia es un enum `AppLanguage` con tres valores: `system`, `es` y `en`. Se guarda en `shared_preferences` con la clave `app.language`, junto con el tema y la introducción vista.
- `system` sigue al teléfono: inglés solo si el teléfono está en inglés, y español en cualquier otro caso. El idioma de respaldo es el español.
- Los textos están en ARB (`lib/l10n`), generados con `flutter gen-l10n` y usados con `context.l10n`.
- Las tablas de nombres de juegos, objetos y regiones viven en Dart y se eligen con `isEnglish`. Sin `AppLocalizations` en el árbol (pruebas de un widget suelto), se usan los textos en español.
- El ajuste se lee antes del primer cuadro, así la app no parpadea con el idioma del sistema.

**Alternativas descartadas.**
- *Solo el idioma del teléfono:* no permite elegir un idioma distinto en Ajustes.
- *Textos en código:* sin ARB no hay clases tipadas generadas ni forma estándar de añadir un idioma.

**Consecuencias.**
- ✅ Un idioma nuevo se añade con un ARB más, y el cambio en Ajustes se aplica al momento.
- ⚠️ Hay dos sitios de textos: los ARB y las tablas de Dart.
- ⚠️ Si el teléfono está en un idioma distinto de español o inglés, la app usa español.

**Código:** `core/settings/app_settings.dart` (`AppLanguage`, `resolveAppLocale`, `SharedPreferencesAppSettingsStore`) · `lib/l10n/l10n.dart` (`context.l10n`, `isEnglish`) · `lib/l10n/*.arb`

<a id="adr-0013"></a>
### ADR-0013 · Trivia: 151 Pokémon locales para jugar sin red y puntuación con bono de tiempo

**Estado:** Aceptada, con supuestos · **Fecha:** 2026-11-29 · **Commits:** `861d28b`, `b22f79a`

**Contexto.** La trivia de siluetas (RF-TRV) necesita Pokémon con los que armar las preguntas. Sin red solo puede usar lo que ya está guardado, y no conviene esperar a sincronizar todo el catálogo para jugar.

**Decisión.**
- Una partida tiene 10 preguntas de 4 opciones cada una (RF-TRV-01). Cada silueta tiene 15 segundos; al agotarse, la pregunta cuenta como fallada (RF-TRV-02).
- Cada acierto da 100 puntos, más un bono de hasta 50 que baja linealmente con el tiempo de respuesta (RF-TRV-03). Puntuación máxima por partida: 1500.
- Para jugar sin red hacen falta al menos 151 Pokémon guardados (`TriviaRules.minimumLocalPokemon`, RF-TRV-05): la primera generación completa, para que haya variedad sin esperar al catálogo entero.

Los números son supuestos del equipo, pendientes de confirmar con el enunciado (RF-TRV).

**Alternativas descartadas.** No se documentaron alternativas concretas. Los valores se tomaron como supuestos y están marcados así en `trivia_rules.dart`.

**Consecuencias.**
- ✅ La trivia funciona sin red con la primera generación ya guardada.
- ✅ Las reglas están en Dart puro, sin Flutter ni base, y se prueban sin dispositivo.
- ⚠️ Si el enunciado fija otros valores, habrá que cambiar las constantes y sus pruebas.

**Código:** `domain/trivia_rules.dart` (`scoreFor`, `hasEnoughLocalData`)

<a id="adr-0014"></a>
### ADR-0014 · Trivia: con red espera la sincronización si faltan Pokémon

**Estado:** Aceptada, con limitación · **Fecha:** 2026-12-02 · **Commit:** `89e10cd` (PR #12)

**Contexto.** El umbral de 151 Pokémon ([ADR-0013](#adr-0013)) bloqueaba la trivia también con internet. Con red, la app puede completar el catálogo en ese momento, así que el bloqueo era innecesario y contradecía el modelo online-preferred (P-02).

**Decisión.**
- Si faltan Pokémon guardados y hay conexión (`connectivityStatusProvider` en `online`), la partida llama a la sincronización del catálogo y vuelve a contar.
- Sin conexión, o si la sincronización falla, se queda el mensaje de datos insuficientes (RF-TRV-05).

**Alternativas descartadas.**
- *Bajar el umbral:* cambia la regla de variedad de las siluetas sin resolver el caso con red.
- *Mostrar la trivia con menos datos:* las preguntas se repetirían demasiado.

**Consecuencias.**
- ✅ Una partida que arranca con red funciona aunque la base esté vacía.
- ⚠️ La primera partida con red puede esperar varios segundos mientras se descarga el catálogo; la pantalla sigue en «cargando».
- ⚠️ **Limitación:** la pantalla de inicio de la trivia (`trivia_home_page.dart`) todavía deshabilita «Jugar» con menos de 151 Pokémon sin mirar la conexión (`triviaReadyProvider`). Desde la interfaz, la espera con red de esta decisión no se alcanza hasta corregir ese botón.
- ⚠️ No hay prueba automática para este caso todavía.

**Código:** `presentation/trivia/trivia_game_controller.dart` (`_load`, `_isOnline`, `triviaReadyProvider`) · `presentation/trivia/trivia_home_page.dart`

<a id="adr-0015"></a>
### ADR-0015 · Ficha: con red siempre se pide; sin red y vencida, aún se intenta

**Estado:** Aceptada, con limitación conocida · **Fecha:** 2026-12-02 · **Commits:** PR #11, `91e40a4`

**Contexto.** La regla de 7 días de la ficha ([ADR-0007](#adr-0007)) no miraba la conexión: con red podía no pedir nada. P-02 pide priorizar la actualización cuando el servicio está disponible.

**Decisión.**
- Con servicio, la ficha se pide siempre al abrirla (`refreshPokemonDetail(id, force: _isOnline())`).
- Sin servicio, si hay ficha guardada de menos de 7 días, no se pide nada.

**Alternativas descartadas.**
- *Mantener solo la regla de 7 días:* no cumple P-02.
- *Pedir siempre, con red o sin red:* contradice OF-05.

**Consecuencias.**
- ✅ Con red, la ficha siempre está al día.
- ⚠️ **Limitación:** sin red y con ficha de más de 7 días, la app intenta la petición, que falla rápido. Eso no cumple OF-05 («la navegación no depende de solicitudes remotas»). Queda pendiente hasta corregir `_refreshDetail`.

**Código:** `data/pokemon_repository_impl.dart` (`_downloadOnOpen`, `_refreshDetail`) · `data/pokemon_providers.dart`

<a id="adr-0016"></a>
### ADR-0016 · Datos de batalla de los movimientos en una consulta aparte y opcional (esquema v6)

**Estado:** Aceptada · **Fecha:** 2026-12-01 · **Commit:** `cf1b505`

**Contexto.** La ficha mostraba de cada movimiento solo el nombre y el nivel. RF-DET-05 pide tarjetas con tipo, poder, precisión, PP, clase de daño y descripción. Meter esos campos en `PokemonDetail` haría crecer una respuesta que ya ronda los 158 KB, porque cada movimiento se repite en todas las versiones de juego.

**Decisión.**
- Una consulta GraphQL aparte, `MoveDetails($ids)`, pide los datos de batalla de los movimientos distintos de la ficha, por lista de ids, justo después de `PokemonDetail`.
- Se guardan en columnas nuevas de la tabla de movimientos (`power`, `accuracy`, `pp`, `priority`, `type_id`, `damage_class`, nombre en español y descripción por idioma). Es la migración v5 → v6.
- Son **opcionales**: si `MoveDetails` falla, la ficha se guarda igual y las tarjetas muestran solo nombre y nivel, como antes de la v6.

**Alternativas descartadas.**
- *Ampliar `PokemonDetail`:* repetiría los datos de cada movimiento en cada versión de juego y engordaría la respuesta principal.
- *Una petición por movimiento:* decenas de peticiones por ficha y riesgo de 429.

**Consecuencias.**
- ✅ Las tarjetas de movimientos tienen todos sus datos, y se guardan para verse sin red.
- ✅ Un fallo de la segunda consulta no rompe la ficha.
- ⚠️ Abrir una ficha con red cuesta dos peticiones en lugar de una.
- ⚠️ Un nuevo fixture (`move_details_eevee.json`) y una migración más que mantener.

**Código:** `data/remote/pokemon_queries.dart` (`moveDetails`) · `data/remote/pokemon_remote_data_source.dart` (`fetchMoveDetails`) · `data/pokemon_repository_impl.dart` (`_moveDetails`) · `data/local/detail_tables.dart` (`MoveEntries`) · `test/drift/default/migration_v6_test.dart`
