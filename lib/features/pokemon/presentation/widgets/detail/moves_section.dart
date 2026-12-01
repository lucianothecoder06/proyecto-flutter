import 'package:flutter/material.dart';

import '../../../../../l10n/l10n.dart';
import '../../../domain/entities/pokemon_detail.dart';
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

/// Una fila de la lista de movimientos. Una sola línea de título: la lista
/// usa la primera fila como prototipo de alto para todas.
class MoveTile extends StatelessWidget {
  const MoveTile({required this.move, super.key});

  final PokemonMove move;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final method = move.learnMethod == 'level-up'
        ? l10n.evoLevel(move.level)
        : moveMethodName(move.learnMethod, l10n);
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: SizedBox(
        width: scaledWidth(MediaQuery.textScalerOf(context), 56),
        child: Text(
          method,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      title: Text(
        prettyApiName(move.name),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
