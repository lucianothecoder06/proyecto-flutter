// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pokemon_dao.dart';

// ignore_for_file: type=lint
mixin _$PokemonDaoMixin on DatabaseAccessor<AppDatabase> {
  $PokemonEntriesTable get pokemonEntries => attachedDatabase.pokemonEntries;
  $TypeEntriesTable get typeEntries => attachedDatabase.typeEntries;
  $PokemonTypeEntriesTable get pokemonTypeEntries =>
      attachedDatabase.pokemonTypeEntries;
  PokemonDaoManager get managers => PokemonDaoManager(this);
}

class PokemonDaoManager {
  final _$PokemonDaoMixin _db;
  PokemonDaoManager(this._db);
  $$PokemonEntriesTableTableManager get pokemonEntries =>
      $$PokemonEntriesTableTableManager(
        _db.attachedDatabase,
        _db.pokemonEntries,
      );
  $$TypeEntriesTableTableManager get typeEntries =>
      $$TypeEntriesTableTableManager(_db.attachedDatabase, _db.typeEntries);
  $$PokemonTypeEntriesTableTableManager get pokemonTypeEntries =>
      $$PokemonTypeEntriesTableTableManager(
        _db.attachedDatabase,
        _db.pokemonTypeEntries,
      );
}
