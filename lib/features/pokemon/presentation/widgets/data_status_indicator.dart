import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_providers.dart';
import '../providers/data_status_provider.dart';

/// Indicador global (IND-01): vive en el `AppShell`, encima de todas las
/// pantallas, y dice con icono y texto si hay conexión con PokeAPI.
///
/// Debajo, una línea de origen y vigencia (IND-05) dice de dónde salen los
/// datos que se ven y desde cuándo. Para lectores de pantalla todo se lee
/// como una sola etiqueta [Semantics], y como región viva: TalkBack y
/// VoiceOver anuncian el cambio cuando se corta o vuelve la red.
class DataStatusIndicator extends ConsumerWidget {
  const DataStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(dataStatusProvider);
    final now = DateTime.now();
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final (icon, title, background, foreground) = indicatorVisuals(
      status.state,
      colors,
    );
    final detail = originAndValidity(status, now);

    return Semantics(
      container: true,
      liveRegion: true,
      label: '$title. $detail',
      excludeSemantics: true,
      // El color cambia con un fundido corto en vez de saltar (IND-07).
      child: AnimatedContainer(
        duration: stateTransition,
        color: background,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                _AnimatedStateIcon(
                  state: status.state,
                  icon: icon,
                  size: 20,
                  color: foreground,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: text.labelLarge?.copyWith(color: foreground),
                      ),
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: foreground),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Icono compacto del indicador (IND-01) para la AppBar: el mismo estado que
/// [DataStatusIndicator] en un solo icono. Al tocarlo muestra el texto y la
/// línea de origen y vigencia (IND-05) y permite comprobar la conexión ya.
///
/// Para lectores de pantalla sigue siendo una región viva con la etiqueta
/// completa, así el cambio de red se anuncia igual que con el banner.
class DataStatusIcon extends ConsumerWidget {
  const DataStatusIcon({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(dataStatusProvider);
    final colors = Theme.of(context).colorScheme;
    final (icon, title, _, _) = indicatorVisuals(status.state, colors);
    final detail = originAndValidity(status, DateTime.now());
    final color = switch (status.state) {
      IndicatorState.offline ||
      IndicatorState.serviceUnavailable => colors.error,
      IndicatorState.syncing => colors.tertiary,
      _ => colors.onSurfaceVariant,
    };

    return Semantics(
      container: true,
      liveRegion: true,
      button: true,
      label: '$title. $detail',
      excludeSemantics: true,
      child: IconButton(
        tooltip: title,
        icon: _AnimatedStateIcon(state: status.state, icon: icon, color: color),
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => const _DataStatusSheet(),
        ),
      ),
    );
  }
}

class _DataStatusSheet extends ConsumerWidget {
  const _DataStatusSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(dataStatusProvider);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (icon, title, background, foreground) = indicatorVisuals(
      status.state,
      colors,
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(icon, color: foreground),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: text.titleMedium?.copyWith(
                              color: foreground,
                            ),
                          ),
                          Text(
                            originAndValidity(status, DateTime.now()),
                            style: text.bodyMedium?.copyWith(color: foreground),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () =>
                  unawaited(ref.read(connectivityMonitorProvider).refresh()),
              icon: const Icon(Icons.refresh),
              label: const Text('Comprobar conexión ahora'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Duración del fundido entre estados del indicador (IND-07).
const stateTransition = Duration(milliseconds: 250);

/// Icono del estado con un fundido al cambiar, en vez de un salto (IND-07).
class _AnimatedStateIcon extends StatelessWidget {
  const _AnimatedStateIcon({
    required this.state,
    required this.icon,
    required this.color,
    this.size,
  });

  final IndicatorState state;
  final IconData icon;
  final Color color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: stateTransition,
      child: Icon(icon, key: ValueKey(state), size: size, color: color),
    );
  }
}

/// Icono, texto y colores de cada estado, compartidos por el banner y el
/// icono de la AppBar.
(IconData, String, Color, Color) indicatorVisuals(
  IndicatorState state,
  ColorScheme colors,
) => switch (state) {
  IndicatorState.checking => (
    Icons.cloud_queue,
    'Comprobando conexión…',
    colors.surfaceContainerHigh,
    colors.onSurfaceVariant,
  ),
  IndicatorState.syncing => (
    Icons.cloud_sync,
    'Sincronizando',
    colors.tertiaryContainer,
    colors.onTertiaryContainer,
  ),
  IndicatorState.online => (
    Icons.cloud_done,
    'En línea',
    // Neutro: cuando todo va bien el indicador no debe llamar la
    // atención; el color fuerte queda para «Sin conexión».
    colors.surfaceContainerHigh,
    colors.onSurfaceVariant,
  ),
  IndicatorState.offline => (
    Icons.cloud_off,
    'Sin conexión',
    colors.errorContainer,
    colors.onErrorContainer,
  ),
  // Distinto de «Sin conexión» (IND-03): aquí la red del teléfono va
  // bien y lo que falla es PokeAPI, así que no se usa la nube tachada.
  IndicatorState.serviceUnavailable => (
    Icons.dns_outlined,
    'Servicio no disponible',
    colors.errorContainer,
    colors.onErrorContainer,
  ),
};

/// Línea de origen y vigencia (IND-05), por ejemplo
/// «Datos del teléfono · actualizados hace 5 min».
String originAndValidity(DataStatus status, DateTime now) {
  final sync = status.sync;
  final hasData = sync.lastCompletedAt != null || sync.savedCount > 0;

  if (status.state == IndicatorState.syncing) {
    final total = sync.totalCount;
    return total == null
        ? 'Descargando el catálogo de PokeAPI'
        : 'Descargando de PokeAPI · ${sync.savedCount} de $total guardados';
  }
  // Con «Servicio no disponible» se dice qué falla, que el título solo no
  // lo aclara: hay red, pero PokeAPI no contesta.
  final cause = status.state == IndicatorState.serviceUnavailable
      ? 'PokeAPI no responde · '
      : '';
  if (!hasData) {
    return status.state == IndicatorState.offline ||
            status.state == IndicatorState.serviceUnavailable
        ? '${cause}Sin datos guardados todavía'
        : 'El catálogo aún no se ha descargado';
  }

  final validity = switch (sync.lastCompletedAt) {
    final at? => 'actualizados ${relativeTime(at, now)}',
    null => 'catálogo incompleto',
  };
  return '${cause}Datos del teléfono · $validity';
}

/// «hace un momento», «hace 5 min», «hace 3 h», «hace 2 días»…
String relativeTime(DateTime at, DateTime now) {
  final diff = now.difference(at);
  if (diff.inMinutes < 1) return 'hace un momento';
  if (diff.inHours < 1) return 'hace ${diff.inMinutes} min';
  if (diff.inDays < 1) return 'hace ${diff.inHours} h';
  if (diff.inDays == 1) return 'ayer';
  return 'hace ${diff.inDays} días';
}
