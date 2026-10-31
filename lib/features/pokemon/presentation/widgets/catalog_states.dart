import 'package:flutter/material.dart';

import '../../domain/failures/failure.dart';

/// Mientras llega la primera emisión del catálogo.
class CatalogLoading extends StatelessWidget {
  const CatalogLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// La base local todavía no tiene Pokémon (aún no se ha sincronizado).
class CatalogEmpty extends StatelessWidget {
  const CatalogEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return const _CatalogMessage(
      icon: Icons.catching_pokemon,
      title: 'Aún no hay Pokémon',
      message: 'El catálogo aparecerá aquí cuando termine de descargarse.',
    );
  }
}

/// Algo falló al leer el catálogo; [onRetry] vuelve a intentarlo.
class CatalogError extends StatelessWidget {
  const CatalogError({required this.error, required this.onRetry, super.key});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _CatalogMessage(
      icon: Icons.error_outline,
      title: 'No se pudo cargar el catálogo',
      message: _messageFor(error),
      action: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: const Text('Reintentar'),
      ),
    );
  }

  /// Texto para el usuario según el tipo de [Failure]; nunca el mensaje
  /// técnico, que solo sirve para los logs.
  static String _messageFor(Object error) => switch (error) {
    NetworkFailure() => 'Revisa tu conexión a internet.',
    ServerFailure() => 'PokeAPI no responde ahora mismo.',
    ParsingFailure() => 'Llegaron datos con un formato inesperado.',
    StorageFailure() => 'No se pudo leer la base de datos del teléfono.',
    NotFoundFailure() => 'No se encontró lo que buscabas.',
    UnexpectedFailure() || _ => 'Ocurrió un error inesperado.',
  };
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
