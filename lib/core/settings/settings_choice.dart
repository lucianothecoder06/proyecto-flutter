import 'package:flutter/material.dart';

/// Una opción de ajustes con sus valores en un [SegmentedButton]. Si con
/// letra grande no caben en una fila, pasan a una lista de radios.
class SettingsChoice<T> extends StatelessWidget {
  const SettingsChoice({
    required this.label,
    required this.selected,
    required this.onChanged,
    required this.options,
    super.key,
  });

  final String label;
  final T selected;
  final ValueChanged<T> onChanged;
  final List<(T, String, IconData?)> options;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    if (large) {
      return RadioGroup<T>(
        groupValue: selected,
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
            ),
            for (final (value, text, _) in options)
              RadioListTile<T>(value: value, title: Text(text)),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          SegmentedButton<T>(
            // Sin la palomita: ocupa espacio y en pantallas angostas partía
            // la etiqueta en dos líneas («Syste» / «m»). El relleno ya marca
            // la opción elegida.
            showSelectedIcon: false,
            segments: [
              for (final (value, text, icon) in options)
                ButtonSegment(
                  value: value,
                  // Una sola línea: si no cabe, se achica en vez de partirse.
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(text, maxLines: 1, softWrap: false),
                  ),
                  icon: icon == null ? null : Icon(icon),
                ),
            ],
            selected: {selected},
            onSelectionChanged: (s) => onChanged(s.single),
          ),
        ],
      ),
    );
  }
}
