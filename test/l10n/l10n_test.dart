import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/theme.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/catalog_states.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/detail_labels.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/moves_section.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/stats_view.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/favorite_star.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/type_style.dart';
import 'package:pokedex/l10n/l10n.dart';

/// Contraste WCAG entre dos colores (1 a 21).
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final english = lookupAppLocalizations(const Locale('en'));
  final spanish = lookupAppLocalizations(const Locale('es'));

  group('RF-COM-05: archivos de idioma', () {
    Map<String, dynamic> arb(String name) =>
        jsonDecode(File('lib/l10n/$name').readAsStringSync())
            as Map<String, dynamic>;

    Set<String> keys(Map<String, dynamic> m) =>
        m.keys.where((k) => !k.startsWith('@')).toSet();

    test('español e inglés tienen las mismas claves, ninguna vacía', () {
      final es = arb('app_es.arb');
      final en = arb('app_en.arb');
      expect(keys(en), keys(es));
      for (final k in keys(es)) {
        expect((es[k] as String).trim(), isNotEmpty, reason: 'es: $k');
        expect((en[k] as String).trim(), isNotEmpty, reason: 'en: $k');
      }
    });

    test('los textos de cada idioma salen en su idioma', () {
      expect(spanish.retry, 'Reintentar');
      expect(english.retry, 'Retry');
      expect(english.movesCount(1), '1 move');
      expect(english.movesCount(3), '3 moves');
      expect(spanish.movesCount(3), '3 movimientos');
      expect(english.percent(19), '19%');
      expect(spanish.percent(19), '19 %');
    });

    test('sin AppLocalizations en el árbol, los textos salen en español', () {
      expect(spanishStrings.localeName, 'es');
      expect(failureMessage(const NetworkFailure('x')), spanish.failureNetwork);
      expect(
        failureMessage(const NetworkFailure('x'), english),
        'Check your internet connection.',
      );
    });
  });

  group('RF-COM-05: nombres de los juegos en inglés', () {
    const fire = PokemonType(id: 10, name: 'fire');

    test('tipos', () {
      expect(TypeStyle.localizedName(fire), 'Fuego');
      expect(TypeStyle.localizedName(fire, english), 'Fire');
      expect(TypeStyle.nameForId(18, english), 'Fairy');
    });

    test('juegos, regiones, grupos huevo y objetos', () {
      expect(versionGroupName('scarlet-violet'), 'Escarlata y Púrpura');
      expect(versionGroupName('scarlet-violet', english), 'Scarlet and Violet');
      expect(versionGroupName('some-new-game', english), 'Some New Game');
      expect(regionName(5), 'Teselia');
      expect(regionName(5, english), 'Unova');
      expect(regionName(1, english), 'Kanto');
      expect(eggGroupName('humanshape', english), 'Human-Like');
      expect(itemName('fire-stone'), 'Piedra Fuego');
      expect(itemName('fire-stone', english), 'Fire Stone');
      expect(itemName('kings-rock', english), "King's Rock");
    });

    test('estadísticas, métodos y medidas', () {
      expect(StatsView.label('special-attack'), 'At. Esp.');
      expect(StatsView.label('special-attack', english), 'Sp. Atk');
      expect(moveMethodName('machine', english), 'TM');
      expect(formatMeasure(6.9, 'kg'), '6,9 kg');
      expect(formatMeasure(6.9, 'kg', english), '6.9 kg');
      expect(formatMeasure(null, 'kg', english), '—');
    });
  });

  group('RNF-ACC: contraste de los colores propios', () {
    test('el texto de cada tipo llega a 4,5:1 sobre su color', () {
      for (final MapEntry(key: id, value: (name, _, color))
          in TypeStyle.all.entries) {
        final ratio = contrast(TypeStyle.onColor(color), color);
        expect(ratio, greaterThanOrEqualTo(4.5), reason: '$id $name: $ratio');
      }
    });

    test('la estrella llena llega a 3:1 sobre el fondo en los dos temas', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        final colors = theme.colorScheme;
        final ratio = contrast(favoriteStarColor(colors), colors.surface);
        expect(
          ratio,
          greaterThanOrEqualTo(3),
          reason: '${colors.brightness}: $ratio',
        );
      }
    });
  });
}
