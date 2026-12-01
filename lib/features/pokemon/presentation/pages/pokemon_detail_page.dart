import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/pokemon.dart';
import '../../domain/entities/pokemon_detail.dart';
import '../../domain/entities/pokemon_type.dart';
import '../../domain/type_chart.dart';
import '../pokemon_routes.dart';
import '../providers/favorites_provider.dart';
import '../providers/pokemon_detail_provider.dart';
import '../providers/pokemon_lookup_provider.dart';
import '../widgets/catalog_states.dart';
import '../widgets/data_status_indicator.dart';
import '../widgets/favorite_actions.dart';
import '../widgets/pokemon_sprite.dart';
import '../widgets/type_style.dart';

/// Ficha de un Pokémon (RF-DET).
///
/// Se pinta siempre desde la base local: primero con los datos del catálogo
/// (nombre, tipos, imagen) y, cuando termina la descarga bajo demanda, con
/// estadísticas, habilidades, evolución, variantes y movimientos. Si no hay
/// red pero la ficha ya estaba guardada, se ve igual (offline-first).
class PokemonDetailPage extends ConsumerStatefulWidget {
  const PokemonDetailPage({required this.pokemonId, super.key});

  final int pokemonId;

  @override
  ConsumerState<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends ConsumerState<PokemonDetailPage> {
  /// Variante elegida en el selector de la ficha; `null` muestra la de la
  /// ruta. Elegirla no navega: sprite, tipos y movimientos cambian aquí.
  int? _varietyId;

  @override
  void didUpdateWidget(covariant PokemonDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pokemonId != widget.pokemonId) _varietyId = null;
  }

  @override
  Widget build(BuildContext context) {
    final pokemonId = _varietyId ?? widget.pokemonId;
    final detail = ref.watch(pokemonDetailProvider(pokemonId));
    final isFavorite = ref.watch(isFavoriteProvider(pokemonId)).value ?? false;
    final name = detail.value?.pokemon.name;

    return Scaffold(
      appBar: AppBar(
        title: Text(name == null ? '' : displayPokemonName(name)),
        actions: [
          const DataStatusIcon(),
          if (name != null)
            IconButton(
              tooltip: isFavorite
                  ? 'Quitar de favoritos'
                  : 'Agregar a favoritos',
              icon: Icon(
                isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                color: isFavorite ? const Color(0xFFF2B01E) : null,
              ),
              onPressed: () => unawaited(
                toggleFavorite(context, ref, pokemonId: pokemonId, name: name),
              ),
            ),
        ],
      ),
      body: switch (detail) {
        AsyncValue(:final value?) => _DetailView(
          // Clave por Pokémon: cambiar de variante reinicia la versión de
          // movimientos elegida en la ficha anterior.
          key: ValueKey(value.pokemon.id),
          detail: value,
          onSelectVariety: (id) => setState(() => _varietyId = id),
        ),
        AsyncError(:final error) => _DetailError(
          error: error,
          onRetry: () => ref.invalidate(pokemonDetailProvider(pokemonId)),
        ),
        // `null`: el Pokémon aún no está en la base; llega con la descarga.
        _ => const _Loading(message: 'Descargando la ficha…'),
      },
    );
  }
}

/// Para una ruta `/pokemon/<algo>` que no es un número.
class PokemonNotFoundPage extends StatelessWidget {
  const PokemonNotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const Center(child: Text('Ese Pokémon no existe.')),
  );
}

class _Loading extends StatelessWidget {
  const _Loading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(message),
      ],
    ),
  );
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No se pudo cargar la ficha',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(failureMessage(error), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailView extends StatefulWidget {
  const _DetailView({
    required this.detail,
    required this.onSelectVariety,
    super.key,
  });

  final PokemonDetail detail;

  /// Llamado al tocar una variante del selector, con su id.
  final ValueChanged<int> onSelectVariety;

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView> {
  /// Grupo de versiones elegido en la sección de movimientos; `null` usa el
  /// más reciente.
  int? _versionGroupId;

  /// Forma elegida en el selector; `null` es la forma por defecto.
  int? _formId;

  @override
  Widget build(BuildContext context) {
    final d = widget.detail;
    final p = d.pokemon;
    final theme = Theme.of(context);
    final accent = p.types.isEmpty
        ? theme.colorScheme.primary
        : TypeStyle.color(p.primaryType);

    final versions = <int, String>{
      for (final m in d.moves) m.versionGroupId: m.versionGroup,
    };
    // Del juego más viejo al más nuevo. El id de PokeAPI no sirve: los
    // juegos japoneses de la Gen I tienen ids 28 y 29, y salían por defecto.
    final versionIds = versions.keys.toList()
      ..sort(
        (a, b) => _releaseRank(
          versions[a]!,
          a,
        ).compareTo(_releaseRank(versions[b]!, b)),
      );
    final selectedVersion = versions.containsKey(_versionGroupId)
        ? _versionGroupId
        : versionIds.lastOrNull;
    final moves = _sortedMoves(
      d.moves.where((m) => m.versionGroupId == selectedVersion),
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _Header(
            pokemon: p,
            accent: accent,
            // Solo cambia la imagen: tipos y movimientos son los del Pokémon
            // base, igual que en PokeAPI.
            imageUrl: d.forms
                .where((f) => f.id == _formId)
                .firstOrNull
                ?.spriteUrl,
          ),
        ),
        if (!d.isDownloaded)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LinearProgressIndicator(),
                  SizedBox(height: 8),
                  Text('Descargando la ficha completa…'),
                ],
              ),
            ),
          ),
        if (d.isDownloaded) ...[
          _section(
            'Datos',
            Row(
              children: [
                _Fact(label: 'Altura', value: _meters(d.heightMeters)),
                _Fact(label: 'Peso', value: _kilograms(d.weightKilograms)),
                _Fact(
                  label: 'Total base',
                  value: d.baseStatTotal?.toString() ?? '—',
                ),
              ],
            ),
          ),
          if (d.stats.isNotEmpty)
            _section(
              'Estadísticas base',
              Column(children: [for (final s in d.stats) _StatBar(stat: s)]),
            ),
          if (p.types.isNotEmpty)
            _section('Daño recibido', _DamageTakenView(types: p.types)),
          if (d.abilities.isNotEmpty)
            _section(
              'Habilidades',
              Column(
                children: [
                  for (final a in d.abilities) _AbilityTile(ability: a),
                ],
              ),
            ),
          _section('Evolución', switch (d.evolutionChain) {
            final chain? when !chain.isSingleStage => _EvolutionView(
              chain: chain,
              currentSpeciesId: p.dexNumber,
            ),
            _ => Text('No evoluciona', style: theme.textTheme.bodyMedium),
          }),
          if (d.varieties.length > 1)
            _section(
              'Variantes',
              _Varieties(
                varieties: d.varieties,
                currentId: p.id,
                onSelect: widget.onSelectVariety,
              ),
            ),
          // Como en PokeAPI, una forma cambia la imagen; tipos y movimientos
          // siguen a la especie. Sin imagen propia, muestra la silueta.
          if (d.forms.length > 1)
            _section(
              'Formas',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in d.forms)
                    ChoiceChip(
                      avatar: PokemonSprite(url: f.spriteUrl, size: 28),
                      label: Text(_pretty(f.formName ?? f.name)),
                      selected:
                          f.id == _formId || (_formId == null && f.isDefault),
                      onSelected: (_) =>
                          setState(() => _formId = f.isDefault ? null : f.id),
                    ),
                ],
              ),
            ),
          if (d.eggGroups.isNotEmpty)
            _section(
              'Grupos huevo',
              Wrap(
                spacing: 6,
                children: [
                  for (final g in d.eggGroups)
                    Chip(label: Text(_pretty(g.name))),
                ],
              ),
            ),
          if (versionIds.isNotEmpty) ...[
            _section(
              'Movimientos',
              DropdownButtonFormField<int>(
                initialValue: selectedVersion,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Versión del juego',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  for (final id in versionIds.reversed)
                    DropdownMenuItem(
                      value: id,
                      child: Text(_pretty(versions[id]!)),
                    ),
                ],
                onChanged: (id) => setState(() => _versionGroupId = id),
              ),
            ),
            SliverList.builder(
              itemCount: moves.length,
              itemBuilder: (context, i) => _MoveTile(move: moves[i]),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ],
    );
  }

  Widget _section(String title, Widget child) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );

  /// Por nivel primero (ordenados por nivel), luego MT, huevo, tutor y el
  /// resto; dentro de cada grupo, por nombre.
  static List<PokemonMove> _sortedMoves(Iterable<PokemonMove> moves) {
    int rank(String method) => switch (method) {
      'level-up' => 0,
      'machine' => 1,
      'egg' => 2,
      'tutor' => 3,
      _ => 4,
    };
    return moves.toList()..sort((a, b) {
      final byMethod = rank(a.learnMethod).compareTo(rank(b.learnMethod));
      if (byMethod != 0) return byMethod;
      final byLevel = a.level.compareTo(b.level);
      if (byLevel != 0) return byLevel;
      return a.name.compareTo(b.name);
    });
  }

  static String _meters(double? v) =>
      v == null ? '—' : '${v.toStringAsFixed(1).replaceAll('.', ',')} m';

  static String _kilograms(double? v) =>
      v == null ? '—' : '${v.toStringAsFixed(1).replaceAll('.', ',')} kg';
}

/// Objetos de evolución más comunes en español; el resto queda con el nombre
/// de PokeAPI.
const _itemNames = {
  'fire-stone': 'Piedra Fuego',
  'water-stone': 'Piedra Agua',
  'thunder-stone': 'Piedra Trueno',
  'leaf-stone': 'Piedra Hoja',
  'moon-stone': 'Piedra Lunar',
  'sun-stone': 'Piedra Solar',
  'shiny-stone': 'Piedra Día',
  'dusk-stone': 'Piedra Noche',
  'dawn-stone': 'Piedra Alba',
  'ice-stone': 'Piedra Hielo',
  'oval-stone': 'Piedra Oval',
  'kings-rock': 'Roca del Rey',
  'metal-coat': 'Revestimiento Metálico',
  'dragon-scale': 'Escama Dragón',
  'up-grade': 'Mejora',
  'dubious-disc': 'Disco Extraño',
  'protector': 'Protector',
  'electirizer': 'Electrizador',
  'magmarizer': 'Magmatizador',
  'reaper-cloth': 'Tela Terrible',
  'razor-claw': 'Garra Afilada',
  'razor-fang': 'Colmillo Agudo',
  'prism-scale': 'Escama Bella',
  'deep-sea-tooth': 'Diente Marino',
  'deep-sea-scale': 'Escama Marina',
  'sachet': 'Saquito Fragante',
  'whipped-dream': 'Dulce de Nata',
};

String _itemName(String apiName) => _itemNames[apiName] ?? _pretty(apiName);

/// Nombre en español de un tipo dado por su nombre en PokeAPI (`fairy`).
String _typeName(String apiName) {
  for (final (name, spanish, _) in TypeStyle.all.values) {
    if (name == apiName) return spanish;
  }
  return _pretty(apiName);
}

/// Grupos de versiones en orden de lanzamiento, según el campo `order` de
/// `/version-group` en PokeAPI.
const _versionGroupOrder = [
  'red-green-japan',
  'blue-japan',
  'red-blue',
  'yellow',
  'gold-silver',
  'crystal',
  'ruby-sapphire',
  'emerald',
  'colosseum',
  'xd',
  'firered-leafgreen',
  'diamond-pearl',
  'platinum',
  'heartgold-soulsilver',
  'black-white',
  'black-2-white-2',
  'x-y',
  'omega-ruby-alpha-sapphire',
  'sun-moon',
  'ultra-sun-ultra-moon',
  'lets-go-pikachu-lets-go-eevee',
  'sword-shield',
  'the-isle-of-armor',
  'the-crown-tundra',
  'brilliant-diamond-shining-pearl',
  'legends-arceus',
  'scarlet-violet',
  'the-teal-mask',
  'the-indigo-disk',
  'legends-za',
  'mega-dimension',
  'champions',
];

/// Posición de un grupo de versiones en [_versionGroupOrder]. Uno que no
/// esté en la lista es de un juego posterior: va al final, por su id.
int _releaseRank(String versionGroup, int id) {
  final index = _versionGroupOrder.indexOf(versionGroup);
  return index >= 0 ? index : _versionGroupOrder.length + id;
}

/// [base] escalado con la letra del sistema, hasta 1,75 veces: con letra
/// grande los textos de ancho fijo se partían o se cortaban.
double _scaledWidth(TextScaler scaler, double base) =>
    scaler.scale(base).clamp(base, base * 1.75);

String _pretty(String apiName) {
  final text = apiName.replaceAll('-', ' ');
  return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

class _Header extends StatelessWidget {
  const _Header({required this.pokemon, required this.accent, this.imageUrl});

  final Pokemon pokemon;
  final Color accent;

  /// Imagen de la forma elegida; nula para la del Pokémon.
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.28),
            accent.withValues(alpha: 0.04),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          children: [
            PokemonSprite(
              url: imageUrl ?? pokemon.artworkUrl ?? pokemon.spriteUrl,
              size: 200,
            ),
            const SizedBox(height: 8),
            Text(
              dexLabel(pokemon.dexNumber),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            Text(
              displayPokemonName(pokemon.name),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [for (final t in pokemon.types) TypeBadge(type: t)],
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          // Se encoge antes que partirse: «90,5 kg» en dos líneas.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({required this.stat});

  final PokemonStat stat;

  static const _labels = {
    'hp': 'PS',
    'attack': 'Ataque',
    'defense': 'Defensa',
    'special-attack': 'At. Esp.',
    'special-defense': 'Def. Esp.',
    'speed': 'Velocidad',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final value = stat.baseStat;
    final color = value < 50
        ? const Color(0xFFE5533D)
        : value < 80
        ? const Color(0xFFF2A51E)
        : value < 110
        ? const Color(0xFF6CB33E)
        : const Color(0xFF2E9E6B);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          // Los anchos crecen con la letra: fijos, con letra grande partían
          // «Defensa» en dos y apilaban las cifras del valor.
          SizedBox(
            width: _scaledWidth(scaler, 84),
            child: Text(
              _labels[stat.name] ?? _pretty(stat.name),
              style: theme.textTheme.bodyMedium,
            ),
          ),
          SizedBox(
            width: _scaledWidth(scaler, 36),
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                // 255 es el máximo posible de una estadística base.
                value: (value / 255).clamp(0, 1),
                minHeight: 8,
                color: color,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AbilityTile extends StatelessWidget {
  const _AbilityTile({required this.ability});

  final PokemonAbility ability;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  _pretty(ability.displayName),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (ability.isHidden) ...[
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    child: Text(
                      'Oculta',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (ability.shortEffect case final effect?)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                effect,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Cadena de evolución por etapas: la raíz arriba y, debajo, lo que
/// evoluciona de cada etapa. Las ramas (Eevee) salen como varias tarjetas en
/// la misma fila.
class _EvolutionView extends StatelessWidget {
  const _EvolutionView({required this.chain, required this.currentSpeciesId});

  final EvolutionChain chain;
  final int currentSpeciesId;

  @override
  Widget build(BuildContext context) {
    final stages = <List<EvolutionSpecies>>[];
    var level = [chain.root];
    while (level.isNotEmpty) {
      stages.add(level);
      level = [for (final s in level) ...chain.evolutionsOf(s.speciesId)];
    }

    return Column(
      children: [
        for (var i = 0; i < stages.length; i++) ...[
          if (i > 0)
            Icon(
              Icons.arrow_downward_rounded,
              color: Theme.of(context).colorScheme.outline,
            ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in stages[i])
                _EvolutionCard(
                  species: s,
                  isCurrent: s.speciesId == currentSpeciesId,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _EvolutionCard extends ConsumerWidget {
  const _EvolutionCard({required this.species, required this.isCurrent});

  final EvolutionSpecies species;
  final bool isCurrent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // El Pokémon por defecto de una especie suele tener su mismo id.
    final pokemon = ref.watch(pokemonByIdProvider(species.speciesId)).value;
    // Sin repetir: Leafeon o Glaceon traen una condición por cada lugar
    // donde evolucionan, y todas quedan en «en un lugar concreto».
    final conditions = species.conditions
        .map(_conditionText)
        .toSet()
        .join(' o ');

    return SizedBox(
      width: _scaledWidth(MediaQuery.textScalerOf(context), 104),
      child: Card(
        elevation: 0,
        color: isCurrent
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isCurrent
              ? null
              : () => context.push(PokemonRoutes.detail(species.speciesId)),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                PokemonSprite(url: pokemon?.spriteUrl, size: 56),
                Text(
                  displayPokemonName(species.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge,
                ),
                if (conditions.isNotEmpty)
                  Text(
                    conditions,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _conditionText(EvolutionCondition c) {
    final parts = <String>[
      switch (c.trigger) {
        'level-up' => c.minLevel == null ? 'Subir nivel' : 'Nv. ${c.minLevel}',
        'use-item' => c.item == null ? 'Usar objeto' : _itemName(c.item!),
        'trade' => 'Intercambio',
        _ => _pretty(c.trigger),
      },
      if (c.trigger == 'level-up' && c.item != null) _itemName(c.item!),
      if (c.heldItem != null) 'con ${_itemName(c.heldItem!)}',
      if (c.knownMove != null) 'sabiendo ${_pretty(c.knownMove!)}',
      if (c.knownMoveType != null) 'mov. tipo ${_typeName(c.knownMoveType!)}',
      // PokeAPI da cada lugar por separado y en inglés («Eterna forest»,
      // «Pinwheel forest»…); listados, la tarjeta se volvía larguísima.
      if (c.location != null) 'en un lugar concreto',
      if (c.minHappiness != null) 'amistad',
      if (c.minAffection != null) 'afecto',
      if (c.minBeauty != null) 'belleza',
      if (c.timeOfDay == 'day') 'de día',
      if (c.timeOfDay == 'night') 'de noche',
      if (c.genderId == 1) 'hembra',
      if (c.genderId == 2) 'macho',
      if (c.needsOverworldRain) 'con lluvia',
      if (c.turnUpsideDown) 'consola boca abajo',
      if (c.relativePhysicalStats == 1) 'Atq > Def',
      if (c.relativePhysicalStats == -1) 'Atq < Def',
      if (c.relativePhysicalStats == 0) 'Atq = Def',
    ];
    return parts.join(' · ');
  }
}

class _Varieties extends StatelessWidget {
  const _Varieties({
    required this.varieties,
    required this.currentId,
    required this.onSelect,
  });

  final List<Pokemon> varieties;
  final int currentId;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Sin alto fijo: la fila mide lo que pida la tarjeta más alta. Con 112 px
    // los nombres de dos líneas («Charizard-mega-x») desbordaban, y con letra
    // grande mucho más. Son pocas variantes, así que se construyen todas.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, v) in varieties.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              _variety(context, theme, v),
            ],
          ],
        ),
      ),
    );
  }

  Widget _variety(BuildContext context, ThemeData theme, Pokemon v) {
    final isCurrent = v.id == currentId;
    return SizedBox(
      width: _scaledWidth(MediaQuery.textScalerOf(context), 112),
      child: Card(
        elevation: 0,
        color: isCurrent
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isCurrent ? null : () => onSelect(v.id),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                PokemonSprite(url: v.spriteUrl, size: 56),
                const SizedBox(height: 4),
                Text(
                  displayPokemonName(v.name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tipos que hacen daño extra, resistido o nulo a este Pokémon (RF-DET-06),
/// agrupados por multiplicador. Sale de [TypeChart], sin red.
class _DamageTakenView extends StatelessWidget {
  const _DamageTakenView({required this.types});

  final List<PokemonType> types;

  static String _label(int percent) => switch (percent) {
    400 => '×4',
    200 => '×2',
    50 => '×0.5',
    25 => '×0.25',
    _ => '×0',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = TypeChart.damageTaken([for (final t in types) t.id]);
    if (groups.isEmpty) {
      return Text(
        'Sin debilidades ni resistencias.',
        style: theme.textTheme.bodyMedium,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in groups.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 56,
                  child: Text(
                    _label(entry.key),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final id in entry.value)
                        TypeBadge(
                          type: PokemonType(
                            id: id,
                            name: TypeStyle.all[id]!.$1,
                          ),
                          dense: true,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _MoveTile extends StatelessWidget {
  const _MoveTile({required this.move});

  final PokemonMove move;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final method = switch (move.learnMethod) {
      'level-up' => 'Nv. ${move.level}',
      'machine' => 'MT',
      'egg' => 'Huevo',
      'tutor' => 'Tutor',
      _ => _pretty(move.learnMethod),
    };
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: SizedBox(
        width: _scaledWidth(MediaQuery.textScalerOf(context), 56),
        child: Text(
          method,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.outline,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      title: Text(_pretty(move.name)),
    );
  }
}
