import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/app.dart';

void main() {
  testWidgets('arranca en la lista de Pokémon dentro del shell', (
    tester,
  ) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pumpAndSettle();

    expect(find.text('Lista de Pokémon'), findsOneWidget);
  });
}
