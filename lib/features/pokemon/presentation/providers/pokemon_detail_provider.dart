import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pokemon_providers.dart';
import '../../domain/entities/pokemon_detail.dart';

/// Ficha de un Pokémon por su id, para la pantalla de detalle (RF-DET).
///
/// Sale de `watchPokemonDetail`: emite `null` si el Pokémon no está en la
/// base, la ficha parcial del catálogo mientras baja la completa, y la
/// completa al guardarse. Si la descarga falla sin ficha guardada, queda en
/// error con el `Failure`; «Reintentar» hace
/// `ref.invalidate(pokemonDetailProvider(id))`, que vuelve a escuchar y por
/// tanto a intentar la descarga.
///
/// `autoDispose`: al salir de la ficha se cancela la suscripción a la base,
/// para no dejar abierta una por cada Pokémon visitado. Volver a entrar no
/// repite la descarga si la ficha guardada es reciente.
///
/// Sin reintento automático, como el resto de providers de lectura.
final pokemonDetailProvider = StreamProvider.autoDispose
    .family<PokemonDetail?, int>(
      (ref, id) => ref.watch(pokemonRepositoryProvider).watchPokemonDetail(id),
      retry: (_, _) => null,
    );

/// Cómo terminó la descarga de la ficha al abrirla: error si no se pudo
/// bajar (por ejemplo, sin red).
///
/// Va aparte de [pokemonDetailProvider] porque ahí el error no dura: la
/// siguiente lectura de la base (los datos del catálogo) lo reemplaza. El
/// repositorio comparte la descarga en curso, así que esto no la repite; si
/// la ficha guardada es reciente, termina enseguida sin pedir nada.
final pokemonDetailDownloadProvider = FutureProvider.autoDispose
    .family<void, int>(
      (ref, id) =>
          ref.watch(pokemonRepositoryProvider).refreshPokemonDetail(id),
      retry: (_, _) => null,
    );
