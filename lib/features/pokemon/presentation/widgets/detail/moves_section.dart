import 'package:flutter/material.dart';

import '../../../../../l10n/l10n.dart';
import '../../../domain/entities/pokemon_detail.dart';
import '../../../domain/entities/pokemon_type.dart';
import '../motion.dart';
import '../type_style.dart';
import 'detail_labels.dart';
import 'detail_layout.dart';

/// Orden de la lista de movimientos (RF-DET-05).
enum MoveSort { level, name }

/// Métodos de aprendizaje en el orden en que se ofrecen como filtro; el
/// resto (`form-change`, `stadium-surfing-pikachu`…) va después.
const _methodOrder = ['level-up', 'machine', 'egg', 'tutor'];

int _methodRank(String method) {
  final index = _methodOrder.indexOf(method);
  return index >= 0 ? index : _methodOrder.length;
}

/// `level-up` → `Nivel` (o `Level`).
String moveMethodName(String method, [AppLocalizations? l10n]) {
  final l = l10n ?? spanishStrings;
  return switch (method) {
    'level-up' => l.methodLevel,
    'machine' => l.methodMachine,
    'egg' => l.methodEgg,
    'tutor' => l.methodTutor,
    _ => prettyApiName(method),
  };
}

/// Métodos presentes en [moves], en el orden de [_methodOrder].
List<String> learnMethodsOf(Iterable<PokemonMove> moves) =>
    moves.map((m) => m.learnMethod).toSet().toList()..sort((a, b) {
      final byRank = _methodRank(a).compareTo(_methodRank(b));
      return byRank != 0 ? byRank : a.compareTo(b);
    });

/// Movimientos de [moves] que se aprenden por [method] (todos si es nulo),
/// ordenados según [sort]:
/// - [MoveSort.level]: por método (nivel, MT, huevo, tutor…), luego por
///   nivel y luego por nombre.
/// - [MoveSort.name]: por nombre y, si se repite con otro método, por método
///   y nivel.
List<PokemonMove> filterAndSortMoves(
  Iterable<PokemonMove> moves, {
  String? method,
  MoveSort sort = MoveSort.level,
}) {
  int byMethodAndLevel(PokemonMove a, PokemonMove b) {
    final byMethod = _methodRank(a.learnMethod)
        .compareTo(_methodRank(b.learnMethod));
    if (byMethod != 0) return byMethod;
    return a.level.compareTo(b.level);
  }

  return [
    for (final m in moves)
      if (method == null || m.learnMethod == method) m,
  ]..sort((a, b) {
    switch (sort) {
      case MoveSort.level:
        final first = byMethodAndLevel(a, b);
        return first != 0 ? first : a.name.compareTo(b.name);
      case MoveSort.name:
        final first = a.name.compareTo(b.name);
        return first != 0 ? first : byMethodAndLevel(a, b);
    }
  });
}

/// Controles de la sección de movimientos: juego, método y orden.
class MovesControls extends StatelessWidget {
  const MovesControls({
    required this.versionGroups,
    required this.selectedVersionGroup,
    required this.onVersionGroupChanged,
    required this.methods,
    required this.selectedMethod,
    required this.onMethodChanged,
    required this.sort,
    required this.onSortChanged,
    required this.count,
    super.key,
  });

  /// Id → nombre interno, del más nuevo al más viejo.
  final List<(int, String)> versionGroups;
  final int? selectedVersionGroup;
  final ValueChanged<int> onVersionGroupChanged;

  final List<String> methods;

  /// `null` = todos los métodos.
  final String? selectedMethod;
  final ValueChanged<String?> onMethodChanged;

  final MoveSort sort;
  final ValueChanged<MoveSort> onSortChanged;

  /// Movimientos que quedan tras el filtro.
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int>(
          initialValue: selectedVersionGroup,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.gameVersion,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final (id, name) in versionGroups)
              DropdownMenuItem(
                value: id,
                child: Text(versionGroupName(name, l10n)),
              ),
          ],
          onChanged: (id) {
            if (id != null) onVersionGroupChanged(id);
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ChoiceChip(
              label: Text(l10n.allMethods),
              selected: selectedMethod == null,
              onSelected: (_) => onMethodChanged(null),
            ),
            for (final m in methods)
              ChoiceChip(
                label: Text(moveMethodName(m, l10n)),
                selected: selectedMethod == m,
                onSelected: (_) => onMethodChanged(m),
              ),
          ],
        ),
        const SizedBox(height: 12),
        // Con letra grande el contador y el orden no caben en una fila: el
        // orden baja a la siguiente en vez de desbordar.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Text(
              l10n.movesCount(count),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SegmentedButton<MoveSort>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: MoveSort.level,
                  label: Text(l10n.methodLevel),
                ),
                ButtonSegment(value: MoveSort.name, label: Text(l10n.sortName)),
              ],
              selected: {sort},
              onSelectionChanged: (s) => onSortChanged(s.single),
            ),
          ],
        ),
      ],
    );
  }
}

/// Nombre del movimiento en el idioma de la app: en español el de PokeAPI si
/// lo hay (`Lanzallamas`), en inglés el interno con mayúsculas
/// (`Flamethrower`).
String moveDisplayName(PokemonMove move, AppLocalizations l10n) =>
    l10n.isEnglish
    ? titleCaseApiName(move.name)
    : prettyApiName(move.spanishName ?? move.name);

/// `physical` → «Físico».
String damageClassName(String damageClass, AppLocalizations l10n) =>
    switch (damageClass) {
      'physical' => l10n.damagePhysical,
      'special' => l10n.damageSpecial,
      _ => l10n.damageStatus,
    };

IconData damageClassIcon(String damageClass) => switch (damageClass) {
  'physical' => Icons.sports_mma_outlined,
  'special' => Icons.auto_awesome_outlined,
  _ => Icons.shield_outlined,
};

/// `true` si [move] aún no se aprende con el nivel [trainerLevel]. Solo los
/// de nivel se bloquean: MT, huevo y tutor no dependen del nivel. Sin
/// [trainerLevel] (el deslizador no está a la vista) nada se bloquea.
bool isMoveLocked(PokemonMove move, int? trainerLevel) =>
    trainerLevel != null &&
    move.learnMethod == 'level-up' &&
    move.level > trainerLevel;

/// Poder más alto que se dibuja lleno en la barra.
const _maxPower = 150;

/// Una tarjeta de la lista de movimientos (RF-DET-05): nivel o método,
/// nombre, tipo, clase, poder y precisión. Al tocarla abre la hoja con el
/// detalle.
///
/// Siempre mide dos líneas, tenga o no datos de batalla: la lista usa la
/// primera como prototipo de alto para todas.
class MoveTile extends StatelessWidget {
  const MoveTile({required this.move, this.trainerLevel, super.key});

  final PokemonMove move;

  /// Nivel del deslizador; bloquea los movimientos de nivel mayor.
  final int? trainerLevel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final locked = isMoveLocked(move, trainerLevel);
    final method = move.learnMethod == 'level-up'
        ? l10n.evoLevel(move.level)
        : moveMethodName(move.learnMethod, l10n);
    final name = moveDisplayName(move, l10n);
    final duration = Motion.of(context, Motion.short);
    final typeId = move.typeId;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Semantics(
      button: true,
      label: locked ? '$name. ${l10n.moveLocked(move.level)}' : null,
      child: AnimatedOpacity(
        opacity: locked ? 0.45 : 1,
        duration: duration,
        child: ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          onTap: () => showMoveSheet(context, move),
          leading: SizedBox(
            width: scaledWidth(MediaQuery.textScalerOf(context), 56),
            child: Text(
              method,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: muted,
            ),
          ),
          title: Row(
            children: [
              Flexible(
                child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              if (typeId != null) ...[
                const SizedBox(width: 6),
                // Con letra grande en un teléfono angosto se achica en vez
                // de desbordar.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TypeBadge(
                      type: PokemonType(
                        id: typeId,
                        name: TypeStyle.all[typeId]?.$1 ?? '$typeId',
                      ),
                      dense: true,
                    ),
                  ),
                ),
              ],
            ],
          ),
          subtitle: _BattleLine(move: move, style: muted),
          trailing: trainerLevel == null || move.learnMethod != 'level-up'
              ? null
              : AnimatedSwitcher(
                  duration: duration,
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: CurvedAnimation(
                      parent: animation,
                      curve: Curves.elasticOut,
                    ),
                    child: child,
                  ),
                  child: Icon(
                    locked ? Icons.lock_outline : Icons.check_circle,
                    key: ValueKey(locked),
                    size: 20,
                    color: locked
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.primary,
                    semanticLabel: locked ? null : l10n.moveUnlocked,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Segunda línea de la tarjeta: clase, barra de poder y precisión. Sin datos
/// de batalla, un guion (y la tarjeta mide lo mismo).
class _BattleLine extends StatelessWidget {
  const _BattleLine({required this.move, required this.style});

  final PokemonMove move;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final damageClass = move.damageClass;
    if (!move.hasBattleData || damageClass == null) {
      return Text('—', style: style, maxLines: 1);
    }
    final power = move.power;
    final accuracy = move.accuracy;
    final color = TypeStyle.colorForId(move.typeId ?? 0);
    return Row(
      children: [
        Icon(
          damageClassIcon(damageClass),
          size: 14,
          color: style?.color,
          semanticLabel: damageClassName(damageClass, l10n),
        ),
        const SizedBox(width: 6),
        if (power != null) ...[
          // Se encoge si no cabe (texto grande en un teléfono angosto).
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 44),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: (power / _maxPower).clamp(0.0, 1.0),
                  minHeight: 4,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.18),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            [
              if (power != null) '${l10n.movePower} $power',
              if (accuracy != null) '$accuracy %' else l10n.moveNeverMisses,
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

/// Hoja con todo lo del movimiento: tipo, clase, poder, precisión, PP,
/// prioridad, descripción y cómo lo aprende en el juego elegido.
Future<void> showMoveSheet(BuildContext context, PokemonMove move) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => MoveSheet(move: move),
    );

class MoveSheet extends StatelessWidget {
  const MoveSheet({required this.move, super.key});

  final PokemonMove move;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final typeId = move.typeId;
    final damageClass = move.damageClass;
    final flavor = move.flavorText(l10n.isEnglish ? 'en' : 'es');
    final appLanguage = l10n.isEnglish ? 'en' : 'es';
    final learned = move.learnMethod == 'level-up'
        ? l10n.evoLevel(move.level)
        : moveMethodName(move.learnMethod, l10n);

    Widget stat(String label, String value) => Expanded(
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleMedium),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                moveDisplayName(move, l10n),
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (typeId != null)
                  TypeBadge(
                    type: PokemonType(
                      id: typeId,
                      name: TypeStyle.all[typeId]?.$1 ?? '$typeId',
                    ),
                  ),
                if (damageClass != null)
                  Chip(
                    avatar: Icon(damageClassIcon(damageClass), size: 18),
                    label: Text(damageClassName(damageClass, l10n)),
                    visualDensity: VisualDensity.compact,
                  ),
                Chip(
                  label: Text('${l10n.moveLearnedBy}: $learned'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (move.hasBattleData) ...[
              Row(
                children: [
                  stat(l10n.movePower, '${move.power ?? '—'}'),
                  stat(
                    l10n.moveAccuracy,
                    move.accuracy == null
                        ? l10n.moveNeverMisses
                        : '${move.accuracy} %',
                  ),
                  stat(l10n.movePP, '${move.pp ?? '—'}'),
                  stat(l10n.movePriority, _signed(move.priority ?? 0)),
                ],
              ),
              const SizedBox(height: 16),
              if (flavor != null) ...[
                Text(flavor.text, style: theme.textTheme.bodyMedium),
                if (flavor.language != appLanguage)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      flavor.language == 'en'
                          ? l10n.descriptionInEnglish
                          : l10n.descriptionInSpanish,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ] else
              Text(
                l10n.moveNoBattleData,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _signed(int value) => value > 0 ? '+$value' : '$value';
}
