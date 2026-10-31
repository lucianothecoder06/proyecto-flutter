/// Consultas GraphQL contra PokeAPI (https://graphql.pokeapi.co/v1beta2).
///
/// Probadas a mano en la consola de PokeAPI (RF-CAT-02). Las respuestas
/// reales que devuelven están guardadas en `test/fixtures/` (ADR-0002).
abstract final class PokemonQueries {
  static const endpoint = 'https://graphql.pokeapi.co/v1beta2';

  /// Una página del catálogo, ordenada por `id` para que `offset` sea estable
  /// entre llamadas y la sincronización pueda reanudarse (PS-07).
  ///
  /// - `pokemon_species_id` es el número de la Pokédex nacional.
  /// - `pokemonspecy` (sic, así lo llama PokeAPI) trae la generación.
  /// - `sprites` es un JSON; `path` extrae solo la URL que nos interesa.
  ///   Algunas formas no tienen imagen y llega `null` (PS-08).
  /// - `pokemon_aggregate.count` es el total, para saber cuándo terminar.
  static const catalogPage = r'''
query CatalogPage($limit: Int!, $offset: Int!) {
  pokemon(limit: $limit, offset: $offset, order_by: {id: asc}) {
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
  }
  pokemon_aggregate {
    aggregate {
      count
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
