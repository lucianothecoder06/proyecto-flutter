import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/l10n.dart';
import '../../../domain/entities/pokemon_detail.dart';
import '../../providers/share_provider.dart';
import '../motion.dart';
import '../pokemon_sprite.dart';
import '../type_style.dart';
import 'detail_labels.dart';
import 'stats_view.dart';

/// Botón de la ficha que abre la Pokémon Card (RF-COM-01).
class PokemonCardButton extends StatelessWidget {
  const PokemonCardButton({required this.detail, super.key});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.pokemonCard,
    icon: const Icon(Icons.style_outlined),
    onPressed: () => unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => PokemonCardSheet(detail: detail),
      ),
    ),
  );
}

/// Vista previa de la Pokémon Card y el botón para compartirla como imagen
/// PNG (RF-COM-01). Lo que se ve es exactamente lo que se comparte: la
/// imagen sale de la misma tarjeta, pintada a 3× para que se vea nítida.
class PokemonCardSheet extends ConsumerStatefulWidget {
  const PokemonCardSheet({required this.detail, super.key});

  final PokemonDetail detail;

  /// Escala de la imagen: 3× sobre 320 × 448 da 960 × 1344 px.
  static const pixelRatio = 3.0;

  @override
  ConsumerState<PokemonCardSheet> createState() => _PokemonCardSheetState();
}

class _PokemonCardSheetState extends ConsumerState<PokemonCardSheet> {
  final _cardKey = GlobalKey();
  final _buttonKey = GlobalKey();
  var _sharing = false;

  Future<void> _share() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final pokemon = widget.detail.pokemon;
    setState(() => _sharing = true);
    try {
      final png = await capturePng(
        _cardKey,
        pixelRatio: PokemonCardSheet.pixelRatio,
      );
      final box = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
      await ref.read(shareImageProvider)((
        png: png,
        fileName:
            'pokemon-card-${pokemon.dexNumber.toString().padLeft(4, '0')}.png',
        text: l10n.cardShareText(displayPokemonName(pokemon.name)),
        origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ));
    } on Object {
      messenger?.showSnackBar(SnackBar(content: Text(l10n.cardShareFailed)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.pokemonCard,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.cardHelp,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          // Aparece con un zoom corto desde 92 % (RF-COM-03).
          TweenAnimationBuilder<double>(
            tween: Tween(begin: Motion.reduced(context) ? 1 : 0.92, end: 1),
            duration: Motion.of(context, const Duration(milliseconds: 320)),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: PokemonCard.width),
                child: FittedBox(
                  child: RepaintBoundary(
                    key: _cardKey,
                    child: PokemonCard(detail: widget.detail),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: _buttonKey,
            onPressed: _sharing ? null : () => unawaited(_share()),
            icon: _sharing
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share),
            label: Text(_sharing ? l10n.cardCreating : l10n.cardShareImage),
          ),
        ],
      ),
    );
  }
}

/// Pinta el [RepaintBoundary] de [key] como PNG. Espera a que termine el
/// cuadro en curso para no capturar la tarjeta a medio pintar.
Future<Uint8List> capturePng(GlobalKey key, {double pixelRatio = 3}) async {
  await WidgetsBinding.instance.endOfFrame;
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// La Pokémon Card (RF-COM-01): nombre, número, tipos, imagen oficial,
/// estadísticas base y datos, con el color de su tipo principal.
///
/// Tiene tamaño y colores propios, fijos: es una imagen para compartir y
/// debe verse igual con tema claro u oscuro y con cualquier tamaño de letra.
/// Los textos son casi negros sobre fondos claros, por encima de 4,5:1
/// (RNF-ACC). Para el lector de pantalla es una sola imagen con etiqueta.
class PokemonCard extends StatelessWidget {
  const PokemonCard({required this.detail, super.key});

  static const width = 320.0;
  static const height = 448.0;

  static const _ink = Color(0xFF1D1B1B);
  static const _inkSoft = Color(0xFF4A4545);

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = detail.pokemon;
    final name = displayPokemonName(p.name);
    final accent = p.types.isEmpty
        ? const Color(0xFFE53935)
        : TypeStyle.color(p.primaryType);
    final total =
        detail.baseStatTotal ??
        (detail.stats.isEmpty
            ? null
            : detail.stats.fold<int>(0, (sum, s) => sum + s.baseStat));
    final types = p.types.map((t) => TypeStyle.localizedName(t, l10n));
    final region = regionName(p.generationId, l10n);

    return Semantics(
      image: true,
      label: l10n.cardSemantics(
        name,
        dexLabel(p.dexNumber),
        types.join(l10n.typesJoiner),
        total ?? 0,
      ),
      excludeSemantics: true,
      child: MediaQuery.withNoTextScaling(
        child: SizedBox(
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(accent, Colors.white, 0.45)!,
                  Color.lerp(accent, Colors.white, 0.8)!,
                ],
              ),
              border: Border.all(
                color: Color.lerp(accent, Colors.black, 0.25)!,
                width: 6,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: DefaultTextStyle(
                style: const TextStyle(color: _ink, fontSize: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Wrap(
                                spacing: 4,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    dexLabel(p.dexNumber),
                                    style: const TextStyle(
                                      color: _inkSoft,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  for (final t in p.types)
                                    TypeBadge(type: t, dense: true),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (total != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$total',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              Text(
                                l10n.statTotal,
                                style: const TextStyle(color: _inkSoft),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: RadialGradient(
                            colors: [
                              Colors.white,
                              Color.lerp(accent, Colors.white, 0.6)!,
                            ],
                          ),
                          border: Border.all(
                            color: Color.lerp(accent, Colors.black, 0.15)!,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: PokemonSprite(
                            url: p.artworkUrl ?? p.spriteUrl,
                            fallbackUrl: p.spriteUrl,
                            size: 170,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (detail.stats.isNotEmpty)
                      for (final s in detail.stats) _CardStat(stat: s),
                    const SizedBox(height: 6),
                    Text(
                      [
                        if (detail.heightMeters != null)
                          '${l10n.height} '
                              '${formatMeasure(detail.heightMeters, 'm', l10n)}',
                        if (detail.weightKilograms != null)
                          '${l10n.weight} '
                              '${formatMeasure(detail.weightKilograms, 'kg', l10n)}',
                        ?region,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _inkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.cardFooter,
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: _inkSoft, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardStat extends StatelessWidget {
  const _CardStat({required this.stat});

  final PokemonStat stat;

  @override
  Widget build(BuildContext context) {
    final fill = (stat.baseStat / StatsView.maxStat).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              StatsView.label(stat.name, context.l10n),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '${stat.baseStat}',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: fill,
                minHeight: 6,
                color: const Color(0xFF3A3535),
                backgroundColor: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
