# Modelo de datos local (ENT-07)

Base `pokedex` (SQLite con Drift), **esquema v6**. Las tablas son las de `lib/features/pokemon/data/local/` y las migraciones las de `lib/core/database/app_database.dart`, probadas en `test/drift/`.

Las claves foráneas se activan con `PRAGMA foreign_keys = ON` al abrir la base. Todo lo que cuelga de un Pokémon se borra en cascada con él.

## Diagrama entidad-relación

```mermaid
erDiagram
  pokemon {
    int id PK
    text name "índice"
    int dex_number "índice"
    int generation_id "índice"
    bool is_default
    text artwork_url "nullable"
    text sprite_url "nullable"
    int base_stat_total "nullable, índice (v2)"
    int height "nullable (v2)"
    int weight "nullable (v2)"
    text shiny_artwork_url "nullable (v2)"
    text shiny_sprite_url "nullable (v2)"
    datetime detail_fetched_at "nullable (v2)"
    text sha1 "nullable, huella del catálogo (v5)"
  }
  type {
    int id PK
    text name
  }
  pokemon_type {
    int pokemon_id PK,FK
    int slot PK
    int type_id FK "índice"
  }
  favorite {
    int pokemon_id PK,FK
    datetime created_at
  }
  sync_metadata {
    text resource PK "catalog"
    int cursor_offset
    int total_count "nullable"
    datetime started_at "nullable"
    datetime completed_at "nullable"
  }

  stat {
    int id PK
    text name
  }
  pokemon_stat {
    int pokemon_id PK,FK
    int stat_id PK,FK
    int base_stat
    int effort
  }
  ability {
    int id PK
    text name
    text spanish_name "nullable"
    text short_effect "nullable"
    text short_effect_language "nullable"
  }
  pokemon_ability {
    int pokemon_id PK,FK
    int slot PK
    int ability_id FK "índice"
    bool is_hidden
  }
  move {
    int id PK
    text name
    int power "nullable (v6)"
    int accuracy "nullable (v6)"
    int pp "nullable (v6)"
    int priority "nullable (v6)"
    int type_id "nullable (v6)"
    text damage_class "nullable (v6)"
    text spanish_name "nullable (v6)"
    text flavor_text_es "nullable (v6)"
    text flavor_text_en "nullable (v6)"
  }
  version_group {
    int id PK
    text name
  }
  move_learn_method {
    int id PK
    text name
  }
  pokemon_move {
    int pokemon_id PK,FK
    int version_group_id PK,FK
    int learn_method_id PK,FK
    int move_id PK,FK "índice"
    int level PK
  }
  pokemon_species {
    int id PK
    text name
    int evolution_chain_id "nullable, índice"
    int evolves_from_species_id "nullable"
    int sort_order "nullable"
  }
  evolution {
    int id PK
    int species_id FK "índice"
    text trigger
    int min_level "nullable"
    text item "nullable"
    text held_item "nullable"
    text known_move "nullable"
    text location "nullable"
    text time_of_day "nullable"
    int min_happiness "nullable"
  }
  egg_group {
    int id PK
    text name
  }
  species_egg_group {
    int species_id PK,FK
    int egg_group_id PK,FK
  }
  pokemon_form {
    int id PK
    int pokemon_id FK "índice"
    text name
    text form_name "nullable"
    bool is_default
    bool is_mega
    bool is_battle_only
    text sprite_url "nullable (v4)"
    int sort_order
  }

  trivia_result {
    int id PK "autoincrement"
    int correct_count
    int question_count
    int score
    text language "es | en"
    datetime played_at
  }
  trivia_answer {
    int id PK "autoincrement"
    int result_id FK "índice"
    int question_index "único con result_id"
    int question_pokemon_id
    int chosen_pokemon_id "nullable"
    bool correct
    int time_taken_milliseconds
  }
  achievement {
    text code PK
    int result_id FK "nullable"
    datetime unlocked_at
  }

  pokemon ||--o{ pokemon_type : "tiene (cascada)"
  type ||--o{ pokemon_type : "clasifica"
  pokemon ||--o| favorite : "marcado (cascada)"
  pokemon ||--o{ pokemon_stat : "cascada"
  stat ||--o{ pokemon_stat : "usa"
  pokemon ||--o{ pokemon_ability : "cascada"
  ability ||--o{ pokemon_ability : "usa"
  pokemon ||--o{ pokemon_move : "cascada"
  move ||--o{ pokemon_move : "usa"
  version_group ||--o{ pokemon_move : "usa"
  move_learn_method ||--o{ pokemon_move : "usa"
  pokemon ||--o{ pokemon_form : "cascada"
  pokemon_species ||--o{ evolution : "cascada"
  pokemon_species ||--o{ species_egg_group : "cascada"
  egg_group ||--o{ species_egg_group : "usa"
  trivia_result ||--|{ trivia_answer : "cascada"
  trivia_result |o--o{ achievement : "set null"
```

`evolution` tiene además `known_move_type`, `min_affection`, `min_beauty`, `gender_id`, `needs_overworld_rain`, `turn_upside_down` y `relative_physical_stats`, todos opcionales. No se dibujan para que el diagrama se lea.

Sin clave foránea, y por eso sin línea en el diagrama:

- `pokemon_species` no tiene clave foránea hacia `pokemon`.
- `pokemon_species.evolves_from_species_id` apunta a otra especie. Varias especies con el mismo valor son ramas, como en Eevee.
- `trivia_answer.question_pokemon_id` y `chosen_pokemon_id` son ids de Pokémon sin clave foránea. `chosen_pokemon_id` es nulo si se acabó el tiempo.

## Qué escribe cada parte

| Grupo | Tablas | Quién las escribe | ¿La sincronización las borra? |
|---|---|---|---|
| Catálogo (v1) | `pokemon`, `type`, `pokemon_type` | `SyncCoordinator`, una transacción por página de 100 con upsert por id | No: actualiza por upsert. Solo reemplaza los tipos de los Pokémon de la página |
| Restauración | `pokemon`, `type`, `pokemon_type` de los Pokémon alterados | `CatalogIntegrity`, una transacción por Pokémon con lo que devuelve PokeAPI | No: upsert, así el favorito sigue |
| Huella (v5) | `pokemon.sha1` | `stampFingerprints`, dentro de la transacción de quien escribió la fila: `SyncCoordinator`, `PokemonDetailDao.saveDetail` o `CatalogIntegrity` | Se recalcula, nunca se borra |
| Estado de la descarga (v1) | `sync_metadata` | `SyncCoordinator`, en la misma transacción que cada página | No |
| Favoritos (v1) | `favorite` | `FavoritesDao`, solo local | Nunca |
| Ficha (v2) | `stat`, `pokemon_stat`, `ability`, `pokemon_ability`, `move`, `version_group`, `move_learn_method`, `pokemon_move`, `pokemon_species`, `evolution`, `egg_group`, `species_egg_group`, `pokemon_form` (con `sprite_url` desde v4) y las columnas v2 de `pokemon` | `PokemonDetailDao.saveDetail`, bajo demanda al abrir la ficha | No |
| Datos de batalla (v6) | Columnas v6 de `move` | `PokemonDetailDao.saveDetail`, con lo que trae la consulta aparte `MoveDetails`. Si esa falla, la ficha se guarda sin ellos y el upsert no borra los que ya había | No |
| Trivia (v3) | `trivia_result`, `trivia_answer`, `achievement` | `TriviaDao`, solo local | Nunca |

## Índices

| Índice | Para qué |
|---|---|
| `idx_pokemon_name` | Búsqueda por nombre |
| `idx_pokemon_generation_id` | Filtro por generación |
| `idx_pokemon_dex_number` | Orden por número |
| `idx_pokemon_base_stat_total` | Orden por total base |
| `idx_pokemon_type_type_id` | Filtro por tipo |
| `idx_pokemon_ability_ability_id`, `idx_pokemon_move_move_id` | Unir la ficha con sus catálogos |
| `idx_pokemon_species_evolution_chain_id`, `idx_evolution_species_id` | Armar la cadena evolutiva |
| `idx_pokemon_form_pokemon_id` | Formas de un Pokémon |
| `idx_trivia_answer_result_id` | Respuestas de una partida |

## Versiones del esquema

```mermaid
flowchart LR
  v1["v1<br/>Catálogo, favoritos<br/>y sync_metadata"]
  v2["v2<br/>Ficha: 13 tablas nuevas,<br/>6 columnas opcionales en pokemon<br/>y 6 índices"]
  v3["v3<br/>Trivia: trivia_result,<br/>trivia_answer, achievement<br/>y 1 índice"]
  v4["v4<br/>Formas: sprite_url<br/>opcional en pokemon_form"]
  v5["v5<br/>Huella: sha1<br/>opcional en pokemon"]
  v6["v6<br/>Movimientos: tipo, poder,<br/>precisión, PP, clase y textos<br/>opcionales en move"]
  v1 -- "from1To2" --> v2 -- "from2To3" --> v3 -- "from3To4" --> v4 -- "from4To5" --> v5 -- "from5To6" --> v6
```

Las cinco migraciones solo agregan tablas, columnas opcionales e índices: el catálogo, los favoritos y lo ya guardado no se tocan. La v6, además, pone `detail_fetched_at` en nulo para que cada ficha se vuelva a descargar con los datos de batalla la próxima vez que se abra. Las formas guardadas antes de v4 quedan sin imagen hasta la siguiente descarga de su ficha (la UI usa la del Pokémon base), y las filas de antes de v5 reciben su huella en la primera revisión sin contar como alteradas. Se generan con `drift_dev make-migrations` y hay una prueba por paso.
