// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_dao.dart';

// ignore_for_file: type=lint
mixin _$FavoritesDaoMixin on DatabaseAccessor<AppDatabase> {
  $PokemonEntriesTable get pokemonEntries => attachedDatabase.pokemonEntries;
  $FavoriteEntriesTable get favoriteEntries => attachedDatabase.favoriteEntries;
  $TypeEntriesTable get typeEntries => attachedDatabase.typeEntries;
  $PokemonTypeEntriesTable get pokemonTypeEntries =>
      attachedDatabase.pokemonTypeEntries;
  FavoritesDaoManager get managers => FavoritesDaoManager(this);
}

class FavoritesDaoManager {
  final _$FavoritesDaoMixin _db;
  FavoritesDaoManager(this._db);
  $$PokemonEntriesTableTableManager get pokemonEntries =>
      $$PokemonEntriesTableTableManager(
        _db.attachedDatabase,
        _db.pokemonEntries,
      );
  $$FavoriteEntriesTableTableManager get favoriteEntries =>
      $$FavoriteEntriesTableTableManager(
        _db.attachedDatabase,
        _db.favoriteEntries,
      );
  $$TypeEntriesTableTableManager get typeEntries =>
      $$TypeEntriesTableTableManager(_db.attachedDatabase, _db.typeEntries);
  $$PokemonTypeEntriesTableTableManager get pokemonTypeEntries =>
      $$PokemonTypeEntriesTableTableManager(
        _db.attachedDatabase,
        _db.pokemonTypeEntries,
      );
}
