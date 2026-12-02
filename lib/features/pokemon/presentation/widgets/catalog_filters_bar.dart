import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/catalog_query.dart';
import '../providers/catalog_query_provider.dart';
import 'type_style.dart';

/// Búsqueda, filtros de tipo y generación, y orden del catálogo
/// (RF-CAT-03 · RF-FIL-01 · RF-FIL-03 · RF-FIL-04 · RF-FIL-05).
///
/// Todo se lee y se escribe en [catalogQueryProvider], que ya guarda la
/// consulta entre sesiones; este widget solo la presenta.
class CatalogFiltersBar extends ConsumerStatefulWidget {
  const CatalogFiltersBar({super.key});

  /// Espera tras la última tecla antes de consultar la base (RF-CAT-03 pide
  /// entre 300 y 500 ms): escribir «pikachu» de corrido lanza una sola
  /// consulta, no siete. «Buscar» en el teclado no espera.
  static const searchDebounce = Duration(milliseconds: 300);

  @override
  ConsumerState<CatalogFiltersBar> createState() => _CatalogFiltersBarState();
}

class _CatalogFiltersBarState extends ConsumerState<CatalogFiltersBar> {
  final _search = TextEditingController();
  Timer? _debounce;
  var _loadedSaved = false;

  /// Último texto que este campo mandó a [catalogQueryProvider]. Si la
  /// consulta cambia a otro texto, lo cambió otro botón (por ejemplo
  /// «Limpiar filtros» de la lista vacía) y el campo se pone al día.
  String? _sentText;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  CatalogQueryNotifier get _notifier => ref.read(catalogQueryProvider.notifier);

  void _onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(CatalogFiltersBar.searchDebounce, () {
      _sentText = text;
      unawaited(_notifier.setSearchText(text));
    });
    setState(() {}); // Muestra u oculta la «x» del campo.
  }

  /// «Buscar» en el teclado: manda el texto ya, sin esperar el debounce.
  void _submitSearch(String text) {
    _debounce?.cancel();
    _sentText = text;
    unawaited(_notifier.setSearchText(text));
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    _sentText = '';
    unawaited(_notifier.setSearchText(''));
    setState(() {});
  }

  void _clearFilters() {
    _debounce?.cancel();
    _search.clear();
    _sentText = '';
    unawaited(_notifier.clearFilters());
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(catalogQueryProvider).value;

    // La primera vez que llega la consulta guardada, se copia su texto al
    // campo; después manda lo que escribe el usuario.
    if (!_loadedSaved && query != null) {
      _loadedSaved = true;
      _sentText = query.searchText;
      _search.text = query.searchText;
    }
    ref.listen(catalogQueryProvider, (_, next) {
      final text = next.value?.searchText;
      if (text == null || text == _sentText) return;
      _debounce?.cancel();
      _sentText = text;
      _search.text = text;
      setState(() {});
    });
    final q = query ?? CatalogQuery.initial;
    final l10n = context.l10n;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _search,
              onChanged: _onSearchChanged,
              onSubmitted: _submitSearch,
              textInputAction: TextInputAction.search,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clearSearch,
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
                isDense: true,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // «Limpiar» queda fijo a la derecha: dentro de la fila que se
            // desplaza se iba fuera de la pantalla en cuanto había dos tipos.
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipButton(
                          label: q.typeIds.isEmpty
                              ? l10n.filterType
                              : q.typeIds
                                    .map((id) => TypeStyle.nameForId(id, l10n))
                                    .join(' + '),
                          selected: q.typeIds.isNotEmpty,
                          onPressed: () => _showTypesSheet(context),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipButton(
                          label: q.generationId == null
                              ? l10n.filterGeneration
                              : l10n.generationShort(
                                  generationLabels[q.generationId] ??
                                      '${q.generationId}',
                                ),
                          selected: q.generationId != null,
                          onPressed: () => _showGenerationSheet(context),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipButton(
                          label: _sortLabel(q, l10n),
                          icon: q.sortDirection == SortDirection.ascending
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          selected:
                              q.sortField != CatalogSortField.dexNumber ||
                              q.sortDirection != SortDirection.ascending,
                          onPressed: () => _showSortSheet(context),
                        ),
                      ],
                    ),
                  ),
                ),
                if (q.hasFilters) ...[
                  const SizedBox(width: 4),
                  TextButton.icon(
                    onPressed: _clearFilters,
                    icon: const Icon(Icons.filter_alt_off, size: 18),
                    label: Text(l10n.clear),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _sortLabel(CatalogQuery q, AppLocalizations l10n) =>
      switch (q.sortField) {
        CatalogSortField.dexNumber => l10n.sortNumber,
        CatalogSortField.name => l10n.sortName,
        CatalogSortField.baseStatTotal => l10n.sortTotal,
      };

  Future<void> _showTypesSheet(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        // Con letra grande la hoja llega arriba: así no se mete bajo la
        // barra de estado y el asa sigue a la vista.
        useSafeArea: true,
        builder: (context) => Consumer(
          builder: (context, ref, _) {
            final selected =
                ref.watch(catalogQueryProvider).value?.typeIds ?? const {};
            final l10n = context.l10n;
            return SingleChildScrollView(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SheetTitle(l10n.filterType),
                      const SizedBox(height: 4),
                      Text(
                        l10n.typeSheetHelp,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final MapEntry(key: id, value: (_, _, color))
                              in TypeStyle.all.entries)
                            FilterChip(
                              label: Text(TypeStyle.nameForId(id, l10n)),
                              selected: selected.contains(id),
                              showCheckmark: false,
                              avatar: CircleAvatar(
                                backgroundColor: color,
                                radius: 6,
                              ),
                              selectedColor: color.withValues(alpha: 0.25),
                              onSelected:
                                  selected.contains(id) || selected.length < 2
                                  ? (_) => unawaited(_notifier.toggleType(id))
                                  : null,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (selected.isNotEmpty)
                            Flexible(
                              child: TextButton(
                                onPressed: () =>
                                    unawaited(_notifier.setTypes(const {})),
                                child: Text(l10n.removeTypeFilter),
                              ),
                            ),
                          const Spacer(),
                          const _DoneButton(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

  Future<void> _showGenerationSheet(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        // Con letra grande la hoja llega arriba: así no se mete bajo la
        // barra de estado y el asa sigue a la vista.
        useSafeArea: true,
        builder: (sheetContext) => Consumer(
          builder: (context, ref, _) {
            final current = ref.watch(catalogQueryProvider).value?.generationId;
            final l10n = context.l10n;
            void pick(int? id) {
              unawaited(_notifier.setGeneration(id));
              Navigator.of(sheetContext).pop();
            }

            return SingleChildScrollView(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SheetTitle(l10n.filterGeneration),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.allGenerations),
                            selected: current == null,
                            onSelected: (_) => pick(null),
                          ),
                          for (final MapEntry(key: id, value: label)
                              in generationLabels.entries)
                            ChoiceChip(
                              label: Text(l10n.generationShort(label)),
                              selected: current == id,
                              onSelected: (_) => pick(id),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

  Future<void> _showSortSheet(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        // Con letra grande la hoja llega arriba: así no se mete bajo la
        // barra de estado y el asa sigue a la vista.
        useSafeArea: true,
        builder: (context) => Consumer(
          builder: (context, ref, _) {
            final q =
                ref.watch(catalogQueryProvider).value ?? CatalogQuery.initial;
            final l10n = context.l10n;
            return SingleChildScrollView(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SheetTitle(l10n.sortBy),
                      RadioGroup<CatalogSortField>(
                        groupValue: q.sortField,
                        onChanged: (field) {
                          if (field != null) {
                            unawaited(_notifier.setSort(field));
                          }
                        },
                        child: Column(
                          children: [
                            RadioListTile(
                              value: CatalogSortField.dexNumber,
                              title: Text(l10n.sortByDex),
                            ),
                            RadioListTile(
                              value: CatalogSortField.name,
                              title: Text(l10n.sortName),
                            ),
                            RadioListTile(
                              value: CatalogSortField.baseStatTotal,
                              title: Text(l10n.sortByTotal),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<SortDirection>(
                        segments: [
                          ButtonSegment(
                            value: SortDirection.ascending,
                            icon: const Icon(Icons.arrow_upward),
                            label: Text(l10n.ascending),
                          ),
                          ButtonSegment(
                            value: SortDirection.descending,
                            icon: const Icon(Icons.arrow_downward),
                            label: Text(l10n.descending),
                          ),
                        ],
                        selected: {q.sortDirection},
                        onSelectionChanged: (s) => unawaited(
                          _notifier.setSort(q.sortField, direction: s.first),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: _DoneButton(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 2),
          Icon(icon ?? Icons.arrow_drop_down, size: 18),
        ],
      ),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onPressed(),
    );
  }
}

/// Cierra la hoja de filtros. Con letra grande la hoja ocupa toda la
/// pantalla y no queda zona de fuera que tocar para cerrarla.
class _DoneButton extends StatelessWidget {
  const _DoneButton();

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: () => Navigator.of(context).pop(),
    child: Text(context.l10n.done),
  );
}

/// Título de una hoja de filtros, marcado como encabezado para el lector de
/// pantalla (RNF-ACC).
class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}
