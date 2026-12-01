import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/failures/failure.dart';

/// Texto para el usuario según el tipo de [Failure]; nunca el mensaje
/// técnico, que solo sirve para los logs. Sin [l10n], en español.
String failureMessage(Object error, [AppLocalizations? l10n]) {
  final l = l10n ?? spanishStrings;
  return switch (error) {
    NetworkFailure() => l.failureNetwork,
    ServerFailure() => l.failureServer,
    ParsingFailure() => l.failureParsing,
    StorageFailure() => l.failureStorage,
    NotFoundFailure() => l.failureNotFound,
    UnexpectedFailure() || _ => l.failureUnexpected,
  };
}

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
    final l10n = context.l10n;
    return _CatalogMessage(
      icon: Icons.catching_pokemon,
      title: l10n.catalogEmptyTitle,
      message: l10n.catalogEmptyMessage,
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
    final l10n = context.l10n;
    return _CatalogMessage(
      icon: Icons.error_outline,
      title: l10n.catalogErrorTitle,
      message: failureMessage(error, l10n),
      action: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: Text(l10n.retry),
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
    final l10n = context.l10n;
    return Material(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: NoticeWithAction(
          icon: Icons.cloud_off,
          color: colors.onErrorContainer,
          text:
              '${isIncomplete ? l10n.catalogIncomplete : l10n.catalogUpdateFailed} '
              '${failureMessage(error, l10n)}',
          action: TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ),
      ),
    );
  }
}

/// Icono, texto y un botón en una fila. Con la letra grande (RNF-ACC, texto
/// al 200 %) el botón baja debajo del texto: en la misma fila le dejaba una
/// columna tan estrecha que el aviso crecía más que la pantalla.
class NoticeWithAction extends StatelessWidget {
  const NoticeWithAction({
    required this.icon,
    required this.text,
    required this.action,
    this.color,
    super.key,
  });

  final IconData icon;
  final String text;
  final Widget action;

  /// Color del icono y del texto.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final message = Row(
      children: [
        ExcludeSemantics(child: Icon(icon, color: color)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    );
    if (MediaQuery.textScalerOf(context).scale(1) <= 1.3) {
      return Row(
        children: [
          Expanded(child: message),
          action,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [message, action],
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
            ExcludeSemantics(
              child: Icon(icon, size: 64, color: theme.colorScheme.outline),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                title,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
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
