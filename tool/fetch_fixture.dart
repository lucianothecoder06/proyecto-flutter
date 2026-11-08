import 'dart:convert';
import 'dart:io';

import 'package:pokedex/features/pokemon/data/remote/pokemon_queries.dart';

// Regenera las fixtures de test/fixtures/ (ADR-0002) ejecutando contra PokeAPI
// las mismas consultas de `PokemonQueries` que usa la app, así una fixture
// nunca queda desfasada de su consulta:
//
//   dart run tool/fetch_fixture.dart catalog 20,0 test/fixtures/catalog_page_first.json
//   dart run tool/fetch_fixture.dart catalog 100,1280 test/fixtures/catalog_page_last.json
//   dart run tool/fetch_fixture.dart detail 133 test/fixtures/pokemon_detail_eevee.json
//   dart run tool/fetch_fixture.dart detail 128 test/fixtures/pokemon_detail_tauros.json
Future<void> main(List<String> args) async {
  final kind = args[0];
  final query = kind == 'detail'
      ? PokemonQueries.pokemonDetail
      : PokemonQueries.catalogPage;
  final variables = kind == 'detail'
      ? {'id': int.parse(args[1])}
      : {
          'limit': int.parse(args[1].split(',')[0]),
          'offset': int.parse(args[1].split(',')[1]),
        };
  final client = HttpClient();
  final req = await client.postUrl(Uri.parse(PokemonQueries.endpoint));
  req.headers.contentType = ContentType.json;
  req.write(jsonEncode({'query': query, 'variables': variables}));
  final res = await req.close();
  final body = jsonDecode(await res.transform(utf8.decoder).join());
  final out = const JsonEncoder.withIndent('  ').convert(body);
  File(args[2]).writeAsStringSync('$out\n');
  stdout.writeln(
    '${res.statusCode} ${out.length} '
    '${(body as Map)['errors'] ?? 'ok'}',
  );
  client.close();
}
