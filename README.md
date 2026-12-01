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
| `/` | Catálogo con búsqueda, filtros por tipo y generación, y orden |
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
- Si la ficha guardada tiene menos de **7 días**, no se vuelve a pedir.
- Sin conexión, se ve la ficha guardada. Si nunca se descargó, aparece el error con «Reintentar».

### Favoritos y filtros

- Los favoritos son solo locales y la sincronización nunca los borra.
- Los filtros y el orden del catálogo se guardan en `shared_preferences` y se restauran al abrir la app.

### Trivia «¿Quién es ese Pokémon?»

Se juega solo con la base local, así que funciona sin red. Hace falta tener al menos **151 Pokémon** guardados; si no, «Jugar» queda deshabilitado y se explica por qué.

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

Las decisiones técnicas están documentadas como ADR: offline-first con Drift, GraphQL frente a REST, sincronización paginada y reanudable, backoff, Riverpod, ficha bajo demanda, preferencias y health check de conectividad.
