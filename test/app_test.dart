import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/app.dart';
import 'package:pokedex/core/settings/app_settings.dart';
import 'package:pokedex/core/widgets/app_shell.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/presentation/pages/catalog_page.dart';

import 'features/pokemon/presentation/catalog_page_test.dart';

void main() {
  testWidgets('arranca en el catálogo dentro del shell', (tester) async {
    final repository = FakePokemonRepository();
    addTearDown(repository.controller.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pokemonRepositoryProvider.overrideWithValue(repository),
          appSettingsStoreProvider.overrideWithValue(
            InMemoryAppSettingsStore(const AppSettings(onboardingSeen: true)),
          ),
        ],
        child: const PokedexApp(),
      ),
    );

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(CatalogPage), findsOneWidget);
  });
}
