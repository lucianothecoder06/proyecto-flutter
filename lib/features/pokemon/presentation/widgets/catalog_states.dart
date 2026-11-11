import 'package:flutter/material.dart';

import '../../domain/failures/failure.dart';

/// Texto para el usuario según el tipo de [Failure]; nunca el mensaje
/// técnico, que solo sirve para los logs.
String failureMessage(Object error) => switch (error) {
  NetworkFailure() => 'Revisa tu conexión a internet.',
  ServerFailure() => 'PokeAPI no responde ahora mismo.',
  ParsingFailure() => 'Llegaron datos con un formato inesperado.',
  StorageFailure() => 'No se pudo acceder a la base de datos del teléfono.',
  NotFoundFailure() => 'No se encontró lo que buscabas.',
  UnexpectedFailure() || _ => 'Ocurrió un error inesperado.',
};

/// Mientras llega la primera emisión del catálogo, o mientras se descarga
/// la primera página con la base vacía.
class CatalogLoading extends StatelessWidget {
  const CatalogLoading({this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[const SizedBox(height: 16), Text(message)],
        ],
      ),
    );
  }
}

/// La sincronización terminó y aun así no hay Pokémon en la base.
class CatalogEmpty extends StatelessWidget {
  const CatalogEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return const _CatalogMessage(
      icon: Icons.catching_pokemon,
      title: 'Aún no hay Pokémon',
      message: 'PokeAPI no devolvió ningún Pokémon.',
    );
  }
}

/// No hay nada que mostrar porque falló la lectura o la descarga del
/// catálogo; [onRetry] vuelve a intentarlo.
class CatalogError extends StatelessWidget {
  const CatalogError({required this.error, required this.onRetry, super.key});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _CatalogMessage(
      icon: Icons.error_outline,
      title: 'No se pudo cargar el catálogo',
      message: failureMessage(error),
      action: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: const Text('Reintentar'),
      ),
    );
  }
}

/// La descarga se cortó pero ya hay Pokémon guardados: se avisa encima de la
/// lista sin taparla, y [onRetry] retoma desde el último offset (PS-07).
///
/// [isIncomplete] distingue los dos casos: faltan Pokémon porque nunca
/// terminó una descarga completa, o están todos y solo falló la
/// actualización.
class CatalogSyncErrorBanner extends StatelessWidget {
  const CatalogSyncErrorBanner({
    required this.error,
    required this.onRetry,
    this.isIncomplete = true,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;
  final bool isIncomplete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: Row(
          children: [
            Icon(Icons.cloud_off, color: colors.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${isIncomplete ? 'Catálogo incompleto.' : 'No se pudo actualizar el catálogo.'} '
                '${failureMessage(error)}',
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}

class _CatalogMessage extends StatelessWidget {
  const _CatalogMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}
