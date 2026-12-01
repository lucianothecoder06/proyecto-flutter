/// Consultas GraphQL contra PokeAPI (https://graphql.pokeapi.co/v1beta2).
///
/// Probadas a mano en la consola de PokeAPI (RF-CAT-02). Las respuestas
/// reales que devuelven están guardadas en `test/fixtures/` (ADR-0002).
abstract final class PokemonQueries {
  static const endpoint = 'https://graphql.pokeapi.co/v1beta2';

  /// Campos de un Pokémon que guarda el catálogo. Los comparten la página
  /// del catálogo y el detalle (que también trae las variantes de la
  /// especie), así ambos se leen con el mismo `PokemonDto`.
  ///
  /// - `pokemon_species_id` es el número de la Pokédex nacional.
  /// - `pokemonspecy` (sic, así lo llama PokeAPI) trae la generación.
  /// - `sprites` es un JSON; `path` extrae solo la URL que nos interesa.
  ///   Algunas formas no tienen imagen y llega `null` (PS-08).
  /// - `pokemonstats_aggregate.sum.base_stat` es el total base, calculado
  ///   por PokeAPI; se guarda para ordenar por él (RF-FIL-03) sin tener que
  ///   descargar las estadísticas de cada Pokémon.
  static const _catalogFields = r'''
fragment CatalogPokemon on pokemon {
  id
  name
  pokemon_species_id
  is_default
  pokemonspecy {
    generation_id
  }
  pokemontypes(order_by: {slot: asc}) {
    slot
    type {
      id
      name
    }
  }
  pokemonsprites {
    artwork: sprites(path: "other.official-artwork.front_default")
    sprite: sprites(path: "front_default")
  }
  pokemonstats_aggregate {
    aggregate {
      sum {
        base_stat
      }
    }
  }
}
''';

  /// Una página del catálogo, ordenada por `id` para que `offset` sea estable
  /// entre llamadas y la sincronización pueda reanudarse (PS-07).
  ///
  /// `pokemon_aggregate.count` es el total, para saber cuándo terminar.
  /// Datos del catálogo de un solo Pokémon, para restaurarlo (OF-19).
  static const catalogById =
      r'''
query CatalogById($id: Int!) {
  pokemon(where: {id: {_eq: $id}}) {
    ...CatalogPokemon
  }
}
''' +
      _catalogFields;

  static const catalogPage =
      r'''
query CatalogPage($limit: Int!, $offset: Int!) {
  pokemon(limit: $limit, offset: $offset, order_by: {id: asc}) {
    ...CatalogPokemon
  }
  pokemon_aggregate {
    aggregate {
      count
    }
  }
}
''' +
      _catalogFields;

  /// Detalle de un Pokémon (RF-DET). Llega una lista de 0 o 1 elementos:
  /// vacía si el id no existe.
  ///
  /// - Los campos del catálogo van también, por si se abre el detalle antes
  ///   de que la sincronización haya guardado ese Pokémon.
  /// - `pokemonspecy.pokemons` son las variantes de la especie (regionales,
  ///   megas…), cada una con los campos del catálogo.
  /// - La cadena de evolución trae todas las especies de la cadena; cada una
  ///   dice de cuál evoluciona (`evolves_from_species_id`), así se arman las
  ///   ramas (Eevee tiene ocho). `pokemonevolutions` son las condiciones de
  ///   llegar a esa especie: puede haber varias (Leafeon: piedra o lugar).
  /// - Habilidades: nombre en español y efecto corto en español o inglés;
  ///   PokeAPI casi nunca tiene el efecto en español y el mapper elige.
  /// - Movimientos de todas las versiones, ordenados por versión, método y
  ///   nivel; son la mayor parte de la respuesta (~900 filas en Eevee).
  static const pokemonDetail =
      r'''
query PokemonDetail($id: Int!) {
  pokemon(where: {id: {_eq: $id}}) {
    ...CatalogPokemon
    height
    weight
    pokemonspecy {
      name
      evolution_chain_id
      evolves_from_species_id
      pokemons(order_by: {id: asc}) {
        ...CatalogPokemon
      }
      pokemonegggroups(order_by: {egg_group_id: asc}) {
        egggroup {
          id
          name
        }
      }
      evolutionchain {
        pokemonspecies(order_by: {order: asc}) {
          id
          name
          evolves_from_species_id
          order
          pokemonevolutions(order_by: {id: asc}) {
            id
            evolutiontrigger {
              name
            }
            min_level
            item {
              name
            }
            held_item: ItemByHeldItemId {
              name
            }
            known_move: move {
              name
            }
            known_move_type: type {
              name
            }
            location {
              name
            }
            min_happiness
            min_affection
            min_beauty
            time_of_day
            gender_id
            needs_overworld_rain
            turn_upside_down
            relative_physical_stats
          }
        }
      }
    }
    shiny: pokemonsprites {
      artwork: sprites(path: "other.official-artwork.front_shiny")
      sprite: sprites(path: "front_shiny")
    }
    pokemonstats(order_by: {stat_id: asc}) {
      base_stat
      effort
      stat {
        id
        name
      }
    }
    pokemonabilities(order_by: {slot: asc}) {
      slot
      is_hidden
      ability {
        id
        name
        abilitynames(where: {language: {name: {_eq: "es"}}}) {
          name
        }
        abilityeffecttexts(where: {language: {name: {_in: ["es", "en"]}}}) {
          short_effect
          language {
            name
          }
        }
      }
    }
    pokemonforms(order_by: {form_order: asc}) {
      id
      name
      form_name
      is_default
      is_mega
      is_battle_only
      pokemonformsprites {
        sprites
      }
    }
    pokemonmoves(
      order_by: [
        {version_group_id: asc}
        {move_learn_method_id: asc}
        {level: asc}
        {move_id: asc}
      ]
    ) {
      level
      move {
        id
        name
      }
      versiongroup {
        id
        name
      }
      movelearnmethod {
        id
        name
      }
    }
  }
}
''' +
      _catalogFields;

  /// Datos de batalla de los movimientos de una ficha (v6). Va aparte de
  /// `PokemonDetail` porque ahí cada movimiento llega una vez por juego y
  /// método: con estos campos dentro, la respuesta se repetiría cientos de
  /// veces.
  ///
  /// - `move_damage_class_id`: 1 = estado, 2 = físico, 3 = especial.
  /// - `moveflavortexts` con `distinct_on`: solo la descripción del juego
  ///   más reciente en cada idioma.
  static const moveDetails = r'''
query MoveDetails($ids: [Int!]) {
  move(where: {id: {_in: $ids}}, order_by: {id: asc}) {
    id
    name
    power
    accuracy
    pp
    priority
    type_id
    move_damage_class_id
    movenames(where: {language: {name: {_eq: "es"}}}) {
      name
    }
    moveflavortexts(
      where: {language: {name: {_in: ["es", "en"]}}}
      order_by: [{language_id: asc}, {version_group_id: desc}]
      distinct_on: language_id
    ) {
      flavor_text
      language {
        name
      }
    }
  }
}
''';

  /// Consulta mínima para saber si el servicio responde (IND-02): pide un
  /// solo id, así que es barata y no depende de ningún dato en particular.
  static const health = r'''
query Health {
  pokemon(limit: 1) {
    id
  }
}
''';
}
