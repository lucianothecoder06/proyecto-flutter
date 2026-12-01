// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PokemonEntriesTable extends PokemonEntries
    with TableInfo<$PokemonEntriesTable, PokemonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dexNumberMeta = const VerificationMeta(
    'dexNumber',
  );
  @override
  late final GeneratedColumn<int> dexNumber = GeneratedColumn<int>(
    'dex_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generationIdMeta = const VerificationMeta(
    'generationId',
  );
  @override
  late final GeneratedColumn<int> generationId = GeneratedColumn<int>(
    'generation_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _artworkUrlMeta = const VerificationMeta(
    'artworkUrl',
  );
  @override
  late final GeneratedColumn<String> artworkUrl = GeneratedColumn<String>(
    'artwork_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _spriteUrlMeta = const VerificationMeta(
    'spriteUrl',
  );
  @override
  late final GeneratedColumn<String> spriteUrl = GeneratedColumn<String>(
    'sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baseStatTotalMeta = const VerificationMeta(
    'baseStatTotal',
  );
  @override
  late final GeneratedColumn<int> baseStatTotal = GeneratedColumn<int>(
    'base_stat_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<int> weight = GeneratedColumn<int>(
    'weight',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shinyArtworkUrlMeta = const VerificationMeta(
    'shinyArtworkUrl',
  );
  @override
  late final GeneratedColumn<String> shinyArtworkUrl = GeneratedColumn<String>(
    'shiny_artwork_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shinySpriteUrlMeta = const VerificationMeta(
    'shinySpriteUrl',
  );
  @override
  late final GeneratedColumn<String> shinySpriteUrl = GeneratedColumn<String>(
    'shiny_sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailFetchedAtMeta = const VerificationMeta(
    'detailFetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> detailFetchedAt =
      GeneratedColumn<DateTime>(
        'detail_fetched_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sha1Meta = const VerificationMeta('sha1');
  @override
  late final GeneratedColumn<String> sha1 = GeneratedColumn<String>(
    'sha1',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    dexNumber,
    generationId,
    isDefault,
    artworkUrl,
    spriteUrl,
    baseStatTotal,
    height,
    weight,
    shinyArtworkUrl,
    shinySpriteUrl,
    detailFetchedAt,
    sha1,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dex_number')) {
      context.handle(
        _dexNumberMeta,
        dexNumber.isAcceptableOrUnknown(data['dex_number']!, _dexNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_dexNumberMeta);
    }
    if (data.containsKey('generation_id')) {
      context.handle(
        _generationIdMeta,
        generationId.isAcceptableOrUnknown(
          data['generation_id']!,
          _generationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_generationIdMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('artwork_url')) {
      context.handle(
        _artworkUrlMeta,
        artworkUrl.isAcceptableOrUnknown(data['artwork_url']!, _artworkUrlMeta),
      );
    }
    if (data.containsKey('sprite_url')) {
      context.handle(
        _spriteUrlMeta,
        spriteUrl.isAcceptableOrUnknown(data['sprite_url']!, _spriteUrlMeta),
      );
    }
    if (data.containsKey('base_stat_total')) {
      context.handle(
        _baseStatTotalMeta,
        baseStatTotal.isAcceptableOrUnknown(
          data['base_stat_total']!,
          _baseStatTotalMeta,
        ),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('shiny_artwork_url')) {
      context.handle(
        _shinyArtworkUrlMeta,
        shinyArtworkUrl.isAcceptableOrUnknown(
          data['shiny_artwork_url']!,
          _shinyArtworkUrlMeta,
        ),
      );
    }
    if (data.containsKey('shiny_sprite_url')) {
      context.handle(
        _shinySpriteUrlMeta,
        shinySpriteUrl.isAcceptableOrUnknown(
          data['shiny_sprite_url']!,
          _shinySpriteUrlMeta,
        ),
      );
    }
    if (data.containsKey('detail_fetched_at')) {
      context.handle(
        _detailFetchedAtMeta,
        detailFetchedAt.isAcceptableOrUnknown(
          data['detail_fetched_at']!,
          _detailFetchedAtMeta,
        ),
      );
    }
    if (data.containsKey('sha1')) {
      context.handle(
        _sha1Meta,
        sha1.isAcceptableOrUnknown(data['sha1']!, _sha1Meta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PokemonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dexNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dex_number'],
      )!,
      generationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation_id'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      artworkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_url'],
      ),
      spriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sprite_url'],
      ),
      baseStatTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_stat_total'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight'],
      ),
      shinyArtworkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shiny_artwork_url'],
      ),
      shinySpriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shiny_sprite_url'],
      ),
      detailFetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}detail_fetched_at'],
      ),
      sha1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha1'],
      ),
    );
  }

  @override
  $PokemonEntriesTable createAlias(String alias) {
    return $PokemonEntriesTable(attachedDatabase, alias);
  }
}

class PokemonRow extends DataClass implements Insertable<PokemonRow> {
  final int id;
  final String name;

  /// Número de la Pokédex nacional (`pokemon_species_id` en PokeAPI). Las
  /// formas alternativas comparten número con su especie.
  final int dexNumber;
  final int generationId;
  final bool isDefault;

  /// Pueden faltar en algunas formas (PS-08); la UI usa una silueta.
  final String? artworkUrl;
  final String? spriteUrl;

  /// Suma de las seis estadísticas base (v2). La rellena la sincronización
  /// del catálogo con el agregado de PokeAPI; nula en filas guardadas por la
  /// v1 hasta la siguiente sincronización.
  final int? baseStatTotal;

  /// Altura en decímetros y peso en hectogramos, como los da PokeAPI (v2).
  final int? height;
  final int? weight;
  final String? shinyArtworkUrl;
  final String? shinySpriteUrl;

  /// Cuándo se guardó el detalle por última vez (v2). Nulo si nunca se abrió
  /// la ficha: entonces solo están los campos del catálogo.
  final DateTime? detailFetchedAt;

  /// Huella sha1 de los datos del catálogo tal como los escribió la app (v5,
  /// OF-19). Nula en filas guardadas antes; la primera revisión la calcula.
  final String? sha1;
  const PokemonRow({
    required this.id,
    required this.name,
    required this.dexNumber,
    required this.generationId,
    required this.isDefault,
    this.artworkUrl,
    this.spriteUrl,
    this.baseStatTotal,
    this.height,
    this.weight,
    this.shinyArtworkUrl,
    this.shinySpriteUrl,
    this.detailFetchedAt,
    this.sha1,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['dex_number'] = Variable<int>(dexNumber);
    map['generation_id'] = Variable<int>(generationId);
    map['is_default'] = Variable<bool>(isDefault);
    if (!nullToAbsent || artworkUrl != null) {
      map['artwork_url'] = Variable<String>(artworkUrl);
    }
    if (!nullToAbsent || spriteUrl != null) {
      map['sprite_url'] = Variable<String>(spriteUrl);
    }
    if (!nullToAbsent || baseStatTotal != null) {
      map['base_stat_total'] = Variable<int>(baseStatTotal);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || weight != null) {
      map['weight'] = Variable<int>(weight);
    }
    if (!nullToAbsent || shinyArtworkUrl != null) {
      map['shiny_artwork_url'] = Variable<String>(shinyArtworkUrl);
    }
    if (!nullToAbsent || shinySpriteUrl != null) {
      map['shiny_sprite_url'] = Variable<String>(shinySpriteUrl);
    }
    if (!nullToAbsent || detailFetchedAt != null) {
      map['detail_fetched_at'] = Variable<DateTime>(detailFetchedAt);
    }
    if (!nullToAbsent || sha1 != null) {
      map['sha1'] = Variable<String>(sha1);
    }
    return map;
  }

  PokemonEntriesCompanion toCompanion(bool nullToAbsent) {
    return PokemonEntriesCompanion(
      id: Value(id),
      name: Value(name),
      dexNumber: Value(dexNumber),
      generationId: Value(generationId),
      isDefault: Value(isDefault),
      artworkUrl: artworkUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkUrl),
      spriteUrl: spriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(spriteUrl),
      baseStatTotal: baseStatTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(baseStatTotal),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      weight: weight == null && nullToAbsent
          ? const Value.absent()
          : Value(weight),
      shinyArtworkUrl: shinyArtworkUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(shinyArtworkUrl),
      shinySpriteUrl: shinySpriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(shinySpriteUrl),
      detailFetchedAt: detailFetchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(detailFetchedAt),
      sha1: sha1 == null && nullToAbsent ? const Value.absent() : Value(sha1),
    );
  }

  factory PokemonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      dexNumber: serializer.fromJson<int>(json['dexNumber']),
      generationId: serializer.fromJson<int>(json['generationId']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      artworkUrl: serializer.fromJson<String?>(json['artworkUrl']),
      spriteUrl: serializer.fromJson<String?>(json['spriteUrl']),
      baseStatTotal: serializer.fromJson<int?>(json['baseStatTotal']),
      height: serializer.fromJson<int?>(json['height']),
      weight: serializer.fromJson<int?>(json['weight']),
      shinyArtworkUrl: serializer.fromJson<String?>(json['shinyArtworkUrl']),
      shinySpriteUrl: serializer.fromJson<String?>(json['shinySpriteUrl']),
      detailFetchedAt: serializer.fromJson<DateTime?>(json['detailFetchedAt']),
      sha1: serializer.fromJson<String?>(json['sha1']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'dexNumber': serializer.toJson<int>(dexNumber),
      'generationId': serializer.toJson<int>(generationId),
      'isDefault': serializer.toJson<bool>(isDefault),
      'artworkUrl': serializer.toJson<String?>(artworkUrl),
      'spriteUrl': serializer.toJson<String?>(spriteUrl),
      'baseStatTotal': serializer.toJson<int?>(baseStatTotal),
      'height': serializer.toJson<int?>(height),
      'weight': serializer.toJson<int?>(weight),
      'shinyArtworkUrl': serializer.toJson<String?>(shinyArtworkUrl),
      'shinySpriteUrl': serializer.toJson<String?>(shinySpriteUrl),
      'detailFetchedAt': serializer.toJson<DateTime?>(detailFetchedAt),
      'sha1': serializer.toJson<String?>(sha1),
    };
  }

  PokemonRow copyWith({
    int? id,
    String? name,
    int? dexNumber,
    int? generationId,
    bool? isDefault,
    Value<String?> artworkUrl = const Value.absent(),
    Value<String?> spriteUrl = const Value.absent(),
    Value<int?> baseStatTotal = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<int?> weight = const Value.absent(),
    Value<String?> shinyArtworkUrl = const Value.absent(),
    Value<String?> shinySpriteUrl = const Value.absent(),
    Value<DateTime?> detailFetchedAt = const Value.absent(),
    Value<String?> sha1 = const Value.absent(),
  }) => PokemonRow(
    id: id ?? this.id,
    name: name ?? this.name,
    dexNumber: dexNumber ?? this.dexNumber,
    generationId: generationId ?? this.generationId,
    isDefault: isDefault ?? this.isDefault,
    artworkUrl: artworkUrl.present ? artworkUrl.value : this.artworkUrl,
    spriteUrl: spriteUrl.present ? spriteUrl.value : this.spriteUrl,
    baseStatTotal: baseStatTotal.present
        ? baseStatTotal.value
        : this.baseStatTotal,
    height: height.present ? height.value : this.height,
    weight: weight.present ? weight.value : this.weight,
    shinyArtworkUrl: shinyArtworkUrl.present
        ? shinyArtworkUrl.value
        : this.shinyArtworkUrl,
    shinySpriteUrl: shinySpriteUrl.present
        ? shinySpriteUrl.value
        : this.shinySpriteUrl,
    detailFetchedAt: detailFetchedAt.present
        ? detailFetchedAt.value
        : this.detailFetchedAt,
    sha1: sha1.present ? sha1.value : this.sha1,
  );
  PokemonRow copyWithCompanion(PokemonEntriesCompanion data) {
    return PokemonRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      dexNumber: data.dexNumber.present ? data.dexNumber.value : this.dexNumber,
      generationId: data.generationId.present
          ? data.generationId.value
          : this.generationId,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      artworkUrl: data.artworkUrl.present
          ? data.artworkUrl.value
          : this.artworkUrl,
      spriteUrl: data.spriteUrl.present ? data.spriteUrl.value : this.spriteUrl,
      baseStatTotal: data.baseStatTotal.present
          ? data.baseStatTotal.value
          : this.baseStatTotal,
      height: data.height.present ? data.height.value : this.height,
      weight: data.weight.present ? data.weight.value : this.weight,
      shinyArtworkUrl: data.shinyArtworkUrl.present
          ? data.shinyArtworkUrl.value
          : this.shinyArtworkUrl,
      shinySpriteUrl: data.shinySpriteUrl.present
          ? data.shinySpriteUrl.value
          : this.shinySpriteUrl,
      detailFetchedAt: data.detailFetchedAt.present
          ? data.detailFetchedAt.value
          : this.detailFetchedAt,
      sha1: data.sha1.present ? data.sha1.value : this.sha1,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dexNumber: $dexNumber, ')
          ..write('generationId: $generationId, ')
          ..write('isDefault: $isDefault, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('baseStatTotal: $baseStatTotal, ')
          ..write('height: $height, ')
          ..write('weight: $weight, ')
          ..write('shinyArtworkUrl: $shinyArtworkUrl, ')
          ..write('shinySpriteUrl: $shinySpriteUrl, ')
          ..write('detailFetchedAt: $detailFetchedAt, ')
          ..write('sha1: $sha1')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    dexNumber,
    generationId,
    isDefault,
    artworkUrl,
    spriteUrl,
    baseStatTotal,
    height,
    weight,
    shinyArtworkUrl,
    shinySpriteUrl,
    detailFetchedAt,
    sha1,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.dexNumber == this.dexNumber &&
          other.generationId == this.generationId &&
          other.isDefault == this.isDefault &&
          other.artworkUrl == this.artworkUrl &&
          other.spriteUrl == this.spriteUrl &&
          other.baseStatTotal == this.baseStatTotal &&
          other.height == this.height &&
          other.weight == this.weight &&
          other.shinyArtworkUrl == this.shinyArtworkUrl &&
          other.shinySpriteUrl == this.shinySpriteUrl &&
          other.detailFetchedAt == this.detailFetchedAt &&
          other.sha1 == this.sha1);
}

class PokemonEntriesCompanion extends UpdateCompanion<PokemonRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> dexNumber;
  final Value<int> generationId;
  final Value<bool> isDefault;
  final Value<String?> artworkUrl;
  final Value<String?> spriteUrl;
  final Value<int?> baseStatTotal;
  final Value<int?> height;
  final Value<int?> weight;
  final Value<String?> shinyArtworkUrl;
  final Value<String?> shinySpriteUrl;
  final Value<DateTime?> detailFetchedAt;
  final Value<String?> sha1;
  const PokemonEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.dexNumber = const Value.absent(),
    this.generationId = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.artworkUrl = const Value.absent(),
    this.spriteUrl = const Value.absent(),
    this.baseStatTotal = const Value.absent(),
    this.height = const Value.absent(),
    this.weight = const Value.absent(),
    this.shinyArtworkUrl = const Value.absent(),
    this.shinySpriteUrl = const Value.absent(),
    this.detailFetchedAt = const Value.absent(),
    this.sha1 = const Value.absent(),
  });
  PokemonEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int dexNumber,
    required int generationId,
    this.isDefault = const Value.absent(),
    this.artworkUrl = const Value.absent(),
    this.spriteUrl = const Value.absent(),
    this.baseStatTotal = const Value.absent(),
    this.height = const Value.absent(),
    this.weight = const Value.absent(),
    this.shinyArtworkUrl = const Value.absent(),
    this.shinySpriteUrl = const Value.absent(),
    this.detailFetchedAt = const Value.absent(),
    this.sha1 = const Value.absent(),
  }) : name = Value(name),
       dexNumber = Value(dexNumber),
       generationId = Value(generationId);
  static Insertable<PokemonRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? dexNumber,
    Expression<int>? generationId,
    Expression<bool>? isDefault,
    Expression<String>? artworkUrl,
    Expression<String>? spriteUrl,
    Expression<int>? baseStatTotal,
    Expression<int>? height,
    Expression<int>? weight,
    Expression<String>? shinyArtworkUrl,
    Expression<String>? shinySpriteUrl,
    Expression<DateTime>? detailFetchedAt,
    Expression<String>? sha1,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (dexNumber != null) 'dex_number': dexNumber,
      if (generationId != null) 'generation_id': generationId,
      if (isDefault != null) 'is_default': isDefault,
      if (artworkUrl != null) 'artwork_url': artworkUrl,
      if (spriteUrl != null) 'sprite_url': spriteUrl,
      if (baseStatTotal != null) 'base_stat_total': baseStatTotal,
      if (height != null) 'height': height,
      if (weight != null) 'weight': weight,
      if (shinyArtworkUrl != null) 'shiny_artwork_url': shinyArtworkUrl,
      if (shinySpriteUrl != null) 'shiny_sprite_url': shinySpriteUrl,
      if (detailFetchedAt != null) 'detail_fetched_at': detailFetchedAt,
      if (sha1 != null) 'sha1': sha1,
    });
  }

  PokemonEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? dexNumber,
    Value<int>? generationId,
    Value<bool>? isDefault,
    Value<String?>? artworkUrl,
    Value<String?>? spriteUrl,
    Value<int?>? baseStatTotal,
    Value<int?>? height,
    Value<int?>? weight,
    Value<String?>? shinyArtworkUrl,
    Value<String?>? shinySpriteUrl,
    Value<DateTime?>? detailFetchedAt,
    Value<String?>? sha1,
  }) {
    return PokemonEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      dexNumber: dexNumber ?? this.dexNumber,
      generationId: generationId ?? this.generationId,
      isDefault: isDefault ?? this.isDefault,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      spriteUrl: spriteUrl ?? this.spriteUrl,
      baseStatTotal: baseStatTotal ?? this.baseStatTotal,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      shinyArtworkUrl: shinyArtworkUrl ?? this.shinyArtworkUrl,
      shinySpriteUrl: shinySpriteUrl ?? this.shinySpriteUrl,
      detailFetchedAt: detailFetchedAt ?? this.detailFetchedAt,
      sha1: sha1 ?? this.sha1,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dexNumber.present) {
      map['dex_number'] = Variable<int>(dexNumber.value);
    }
    if (generationId.present) {
      map['generation_id'] = Variable<int>(generationId.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (artworkUrl.present) {
      map['artwork_url'] = Variable<String>(artworkUrl.value);
    }
    if (spriteUrl.present) {
      map['sprite_url'] = Variable<String>(spriteUrl.value);
    }
    if (baseStatTotal.present) {
      map['base_stat_total'] = Variable<int>(baseStatTotal.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (weight.present) {
      map['weight'] = Variable<int>(weight.value);
    }
    if (shinyArtworkUrl.present) {
      map['shiny_artwork_url'] = Variable<String>(shinyArtworkUrl.value);
    }
    if (shinySpriteUrl.present) {
      map['shiny_sprite_url'] = Variable<String>(shinySpriteUrl.value);
    }
    if (detailFetchedAt.present) {
      map['detail_fetched_at'] = Variable<DateTime>(detailFetchedAt.value);
    }
    if (sha1.present) {
      map['sha1'] = Variable<String>(sha1.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dexNumber: $dexNumber, ')
          ..write('generationId: $generationId, ')
          ..write('isDefault: $isDefault, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('baseStatTotal: $baseStatTotal, ')
          ..write('height: $height, ')
          ..write('weight: $weight, ')
          ..write('shinyArtworkUrl: $shinyArtworkUrl, ')
          ..write('shinySpriteUrl: $shinySpriteUrl, ')
          ..write('detailFetchedAt: $detailFetchedAt, ')
          ..write('sha1: $sha1')
          ..write(')'))
        .toString();
  }
}

class $TypeEntriesTable extends TypeEntries
    with TableInfo<$TypeEntriesTable, TypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TypeEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'type';
  @override
  VerificationContext validateIntegrity(
    Insertable<TypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $TypeEntriesTable createAlias(String alias) {
    return $TypeEntriesTable(attachedDatabase, alias);
  }
}

class TypeRow extends DataClass implements Insertable<TypeRow> {
  final int id;
  final String name;
  const TypeRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  TypeEntriesCompanion toCompanion(bool nullToAbsent) {
    return TypeEntriesCompanion(id: Value(id), name: Value(name));
  }

  factory TypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TypeRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  TypeRow copyWith({int? id, String? name}) =>
      TypeRow(id: id ?? this.id, name: name ?? this.name);
  TypeRow copyWithCompanion(TypeEntriesCompanion data) {
    return TypeRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TypeRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TypeRow && other.id == this.id && other.name == this.name);
}

class TypeEntriesCompanion extends UpdateCompanion<TypeRow> {
  final Value<int> id;
  final Value<String> name;
  const TypeEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  TypeEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<TypeRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  TypeEntriesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return TypeEntriesCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TypeEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $PokemonTypeEntriesTable extends PokemonTypeEntries
    with TableInfo<$PokemonTypeEntriesTable, PokemonTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonTypeEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<int> typeId = GeneratedColumn<int>(
    'type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES type (id)',
    ),
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [pokemonId, typeId, slot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_type';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pokemonIdMeta);
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_typeIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pokemonId, slot};
  @override
  PokemonTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonTypeRow(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
    );
  }

  @override
  $PokemonTypeEntriesTable createAlias(String alias) {
    return $PokemonTypeEntriesTable(attachedDatabase, alias);
  }
}

class PokemonTypeRow extends DataClass implements Insertable<PokemonTypeRow> {
  final int pokemonId;
  final int typeId;
  final int slot;
  const PokemonTypeRow({
    required this.pokemonId,
    required this.typeId,
    required this.slot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['type_id'] = Variable<int>(typeId);
    map['slot'] = Variable<int>(slot);
    return map;
  }

  PokemonTypeEntriesCompanion toCompanion(bool nullToAbsent) {
    return PokemonTypeEntriesCompanion(
      pokemonId: Value(pokemonId),
      typeId: Value(typeId),
      slot: Value(slot),
    );
  }

  factory PokemonTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonTypeRow(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      typeId: serializer.fromJson<int>(json['typeId']),
      slot: serializer.fromJson<int>(json['slot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'typeId': serializer.toJson<int>(typeId),
      'slot': serializer.toJson<int>(slot),
    };
  }

  PokemonTypeRow copyWith({int? pokemonId, int? typeId, int? slot}) =>
      PokemonTypeRow(
        pokemonId: pokemonId ?? this.pokemonId,
        typeId: typeId ?? this.typeId,
        slot: slot ?? this.slot,
      );
  PokemonTypeRow copyWithCompanion(PokemonTypeEntriesCompanion data) {
    return PokemonTypeRow(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
      slot: data.slot.present ? data.slot.value : this.slot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonTypeRow(')
          ..write('pokemonId: $pokemonId, ')
          ..write('typeId: $typeId, ')
          ..write('slot: $slot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pokemonId, typeId, slot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonTypeRow &&
          other.pokemonId == this.pokemonId &&
          other.typeId == this.typeId &&
          other.slot == this.slot);
}

class PokemonTypeEntriesCompanion extends UpdateCompanion<PokemonTypeRow> {
  final Value<int> pokemonId;
  final Value<int> typeId;
  final Value<int> slot;
  final Value<int> rowid;
  const PokemonTypeEntriesCompanion({
    this.pokemonId = const Value.absent(),
    this.typeId = const Value.absent(),
    this.slot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PokemonTypeEntriesCompanion.insert({
    required int pokemonId,
    required int typeId,
    required int slot,
    this.rowid = const Value.absent(),
  }) : pokemonId = Value(pokemonId),
       typeId = Value(typeId),
       slot = Value(slot);
  static Insertable<PokemonTypeRow> custom({
    Expression<int>? pokemonId,
    Expression<int>? typeId,
    Expression<int>? slot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (typeId != null) 'type_id': typeId,
      if (slot != null) 'slot': slot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PokemonTypeEntriesCompanion copyWith({
    Value<int>? pokemonId,
    Value<int>? typeId,
    Value<int>? slot,
    Value<int>? rowid,
  }) {
    return PokemonTypeEntriesCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      typeId: typeId ?? this.typeId,
      slot: slot ?? this.slot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<int>(typeId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonTypeEntriesCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('typeId: $typeId, ')
          ..write('slot: $slot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoriteEntriesTable extends FavoriteEntries
    with TableInfo<$FavoriteEntriesTable, FavoriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [pokemonId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pokemonId};
  @override
  FavoriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRow(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FavoriteEntriesTable createAlias(String alias) {
    return $FavoriteEntriesTable(attachedDatabase, alias);
  }
}

class FavoriteRow extends DataClass implements Insertable<FavoriteRow> {
  final int pokemonId;
  final DateTime createdAt;
  const FavoriteRow({required this.pokemonId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoriteEntriesCompanion toCompanion(bool nullToAbsent) {
    return FavoriteEntriesCompanion(
      pokemonId: Value(pokemonId),
      createdAt: Value(createdAt),
    );
  }

  factory FavoriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRow(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FavoriteRow copyWith({int? pokemonId, DateTime? createdAt}) => FavoriteRow(
    pokemonId: pokemonId ?? this.pokemonId,
    createdAt: createdAt ?? this.createdAt,
  );
  FavoriteRow copyWithCompanion(FavoriteEntriesCompanion data) {
    return FavoriteRow(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRow(')
          ..write('pokemonId: $pokemonId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pokemonId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRow &&
          other.pokemonId == this.pokemonId &&
          other.createdAt == this.createdAt);
}

class FavoriteEntriesCompanion extends UpdateCompanion<FavoriteRow> {
  final Value<int> pokemonId;
  final Value<DateTime> createdAt;
  const FavoriteEntriesCompanion({
    this.pokemonId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FavoriteEntriesCompanion.insert({
    this.pokemonId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  static Insertable<FavoriteRow> custom({
    Expression<int>? pokemonId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FavoriteEntriesCompanion copyWith({
    Value<int>? pokemonId,
    Value<DateTime>? createdAt,
  }) {
    return FavoriteEntriesCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteEntriesCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataEntriesTable extends SyncMetadataEntries
    with TableInfo<$SyncMetadataEntriesTable, SyncMetadataRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _resourceMeta = const VerificationMeta(
    'resource',
  );
  @override
  late final GeneratedColumn<String> resource = GeneratedColumn<String>(
    'resource',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorOffsetMeta = const VerificationMeta(
    'cursorOffset',
  );
  @override
  late final GeneratedColumn<int> cursorOffset = GeneratedColumn<int>(
    'cursor_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalCountMeta = const VerificationMeta(
    'totalCount',
  );
  @override
  late final GeneratedColumn<int> totalCount = GeneratedColumn<int>(
    'total_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    resource,
    cursorOffset,
    totalCount,
    startedAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetadataRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('resource')) {
      context.handle(
        _resourceMeta,
        resource.isAcceptableOrUnknown(data['resource']!, _resourceMeta),
      );
    } else if (isInserting) {
      context.missing(_resourceMeta);
    }
    if (data.containsKey('cursor_offset')) {
      context.handle(
        _cursorOffsetMeta,
        cursorOffset.isAcceptableOrUnknown(
          data['cursor_offset']!,
          _cursorOffsetMeta,
        ),
      );
    }
    if (data.containsKey('total_count')) {
      context.handle(
        _totalCountMeta,
        totalCount.isAcceptableOrUnknown(data['total_count']!, _totalCountMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {resource};
  @override
  SyncMetadataRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataRow(
      resource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource'],
      )!,
      cursorOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor_offset'],
      )!,
      totalCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_count'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $SyncMetadataEntriesTable createAlias(String alias) {
    return $SyncMetadataEntriesTable(attachedDatabase, alias);
  }
}

class SyncMetadataRow extends DataClass implements Insertable<SyncMetadataRow> {
  final String resource;
  final int cursorOffset;
  final int? totalCount;
  final DateTime? startedAt;
  final DateTime? completedAt;
  const SyncMetadataRow({
    required this.resource,
    required this.cursorOffset,
    this.totalCount,
    this.startedAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['resource'] = Variable<String>(resource);
    map['cursor_offset'] = Variable<int>(cursorOffset);
    if (!nullToAbsent || totalCount != null) {
      map['total_count'] = Variable<int>(totalCount);
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  SyncMetadataEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataEntriesCompanion(
      resource: Value(resource),
      cursorOffset: Value(cursorOffset),
      totalCount: totalCount == null && nullToAbsent
          ? const Value.absent()
          : Value(totalCount),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory SyncMetadataRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataRow(
      resource: serializer.fromJson<String>(json['resource']),
      cursorOffset: serializer.fromJson<int>(json['cursorOffset']),
      totalCount: serializer.fromJson<int?>(json['totalCount']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'resource': serializer.toJson<String>(resource),
      'cursorOffset': serializer.toJson<int>(cursorOffset),
      'totalCount': serializer.toJson<int?>(totalCount),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  SyncMetadataRow copyWith({
    String? resource,
    int? cursorOffset,
    Value<int?> totalCount = const Value.absent(),
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
  }) => SyncMetadataRow(
    resource: resource ?? this.resource,
    cursorOffset: cursorOffset ?? this.cursorOffset,
    totalCount: totalCount.present ? totalCount.value : this.totalCount,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  SyncMetadataRow copyWithCompanion(SyncMetadataEntriesCompanion data) {
    return SyncMetadataRow(
      resource: data.resource.present ? data.resource.value : this.resource,
      cursorOffset: data.cursorOffset.present
          ? data.cursorOffset.value
          : this.cursorOffset,
      totalCount: data.totalCount.present
          ? data.totalCount.value
          : this.totalCount,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataRow(')
          ..write('resource: $resource, ')
          ..write('cursorOffset: $cursorOffset, ')
          ..write('totalCount: $totalCount, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(resource, cursorOffset, totalCount, startedAt, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataRow &&
          other.resource == this.resource &&
          other.cursorOffset == this.cursorOffset &&
          other.totalCount == this.totalCount &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt);
}

class SyncMetadataEntriesCompanion extends UpdateCompanion<SyncMetadataRow> {
  final Value<String> resource;
  final Value<int> cursorOffset;
  final Value<int?> totalCount;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const SyncMetadataEntriesCompanion({
    this.resource = const Value.absent(),
    this.cursorOffset = const Value.absent(),
    this.totalCount = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataEntriesCompanion.insert({
    required String resource,
    this.cursorOffset = const Value.absent(),
    this.totalCount = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : resource = Value(resource);
  static Insertable<SyncMetadataRow> custom({
    Expression<String>? resource,
    Expression<int>? cursorOffset,
    Expression<int>? totalCount,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (resource != null) 'resource': resource,
      if (cursorOffset != null) 'cursor_offset': cursorOffset,
      if (totalCount != null) 'total_count': totalCount,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataEntriesCompanion copyWith({
    Value<String>? resource,
    Value<int>? cursorOffset,
    Value<int?>? totalCount,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return SyncMetadataEntriesCompanion(
      resource: resource ?? this.resource,
      cursorOffset: cursorOffset ?? this.cursorOffset,
      totalCount: totalCount ?? this.totalCount,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (resource.present) {
      map['resource'] = Variable<String>(resource.value);
    }
    if (cursorOffset.present) {
      map['cursor_offset'] = Variable<int>(cursorOffset.value);
    }
    if (totalCount.present) {
      map['total_count'] = Variable<int>(totalCount.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataEntriesCompanion(')
          ..write('resource: $resource, ')
          ..write('cursorOffset: $cursorOffset, ')
          ..write('totalCount: $totalCount, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StatEntriesTable extends StatEntries
    with TableInfo<$StatEntriesTable, StatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StatEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stat';
  @override
  VerificationContext validateIntegrity(
    Insertable<StatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StatRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $StatEntriesTable createAlias(String alias) {
    return $StatEntriesTable(attachedDatabase, alias);
  }
}

class StatRow extends DataClass implements Insertable<StatRow> {
  final int id;
  final String name;
  const StatRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  StatEntriesCompanion toCompanion(bool nullToAbsent) {
    return StatEntriesCompanion(id: Value(id), name: Value(name));
  }

  factory StatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StatRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  StatRow copyWith({int? id, String? name}) =>
      StatRow(id: id ?? this.id, name: name ?? this.name);
  StatRow copyWithCompanion(StatEntriesCompanion data) {
    return StatRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StatRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StatRow && other.id == this.id && other.name == this.name);
}

class StatEntriesCompanion extends UpdateCompanion<StatRow> {
  final Value<int> id;
  final Value<String> name;
  const StatEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  StatEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<StatRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  StatEntriesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return StatEntriesCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StatEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $PokemonStatEntriesTable extends PokemonStatEntries
    with TableInfo<$PokemonStatEntriesTable, PokemonStatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonStatEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _statIdMeta = const VerificationMeta('statId');
  @override
  late final GeneratedColumn<int> statId = GeneratedColumn<int>(
    'stat_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stat (id)',
    ),
  );
  static const VerificationMeta _baseStatMeta = const VerificationMeta(
    'baseStat',
  );
  @override
  late final GeneratedColumn<int> baseStat = GeneratedColumn<int>(
    'base_stat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effortMeta = const VerificationMeta('effort');
  @override
  late final GeneratedColumn<int> effort = GeneratedColumn<int>(
    'effort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [pokemonId, statId, baseStat, effort];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_stat';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonStatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pokemonIdMeta);
    }
    if (data.containsKey('stat_id')) {
      context.handle(
        _statIdMeta,
        statId.isAcceptableOrUnknown(data['stat_id']!, _statIdMeta),
      );
    } else if (isInserting) {
      context.missing(_statIdMeta);
    }
    if (data.containsKey('base_stat')) {
      context.handle(
        _baseStatMeta,
        baseStat.isAcceptableOrUnknown(data['base_stat']!, _baseStatMeta),
      );
    } else if (isInserting) {
      context.missing(_baseStatMeta);
    }
    if (data.containsKey('effort')) {
      context.handle(
        _effortMeta,
        effort.isAcceptableOrUnknown(data['effort']!, _effortMeta),
      );
    } else if (isInserting) {
      context.missing(_effortMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pokemonId, statId};
  @override
  PokemonStatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonStatRow(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      statId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stat_id'],
      )!,
      baseStat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_stat'],
      )!,
      effort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effort'],
      )!,
    );
  }

  @override
  $PokemonStatEntriesTable createAlias(String alias) {
    return $PokemonStatEntriesTable(attachedDatabase, alias);
  }
}

class PokemonStatRow extends DataClass implements Insertable<PokemonStatRow> {
  final int pokemonId;
  final int statId;
  final int baseStat;

  /// Puntos de esfuerzo (EV) que da al ser derrotado.
  final int effort;
  const PokemonStatRow({
    required this.pokemonId,
    required this.statId,
    required this.baseStat,
    required this.effort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['stat_id'] = Variable<int>(statId);
    map['base_stat'] = Variable<int>(baseStat);
    map['effort'] = Variable<int>(effort);
    return map;
  }

  PokemonStatEntriesCompanion toCompanion(bool nullToAbsent) {
    return PokemonStatEntriesCompanion(
      pokemonId: Value(pokemonId),
      statId: Value(statId),
      baseStat: Value(baseStat),
      effort: Value(effort),
    );
  }

  factory PokemonStatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonStatRow(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      statId: serializer.fromJson<int>(json['statId']),
      baseStat: serializer.fromJson<int>(json['baseStat']),
      effort: serializer.fromJson<int>(json['effort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'statId': serializer.toJson<int>(statId),
      'baseStat': serializer.toJson<int>(baseStat),
      'effort': serializer.toJson<int>(effort),
    };
  }

  PokemonStatRow copyWith({
    int? pokemonId,
    int? statId,
    int? baseStat,
    int? effort,
  }) => PokemonStatRow(
    pokemonId: pokemonId ?? this.pokemonId,
    statId: statId ?? this.statId,
    baseStat: baseStat ?? this.baseStat,
    effort: effort ?? this.effort,
  );
  PokemonStatRow copyWithCompanion(PokemonStatEntriesCompanion data) {
    return PokemonStatRow(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      statId: data.statId.present ? data.statId.value : this.statId,
      baseStat: data.baseStat.present ? data.baseStat.value : this.baseStat,
      effort: data.effort.present ? data.effort.value : this.effort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonStatRow(')
          ..write('pokemonId: $pokemonId, ')
          ..write('statId: $statId, ')
          ..write('baseStat: $baseStat, ')
          ..write('effort: $effort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pokemonId, statId, baseStat, effort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonStatRow &&
          other.pokemonId == this.pokemonId &&
          other.statId == this.statId &&
          other.baseStat == this.baseStat &&
          other.effort == this.effort);
}

class PokemonStatEntriesCompanion extends UpdateCompanion<PokemonStatRow> {
  final Value<int> pokemonId;
  final Value<int> statId;
  final Value<int> baseStat;
  final Value<int> effort;
  final Value<int> rowid;
  const PokemonStatEntriesCompanion({
    this.pokemonId = const Value.absent(),
    this.statId = const Value.absent(),
    this.baseStat = const Value.absent(),
    this.effort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PokemonStatEntriesCompanion.insert({
    required int pokemonId,
    required int statId,
    required int baseStat,
    required int effort,
    this.rowid = const Value.absent(),
  }) : pokemonId = Value(pokemonId),
       statId = Value(statId),
       baseStat = Value(baseStat),
       effort = Value(effort);
  static Insertable<PokemonStatRow> custom({
    Expression<int>? pokemonId,
    Expression<int>? statId,
    Expression<int>? baseStat,
    Expression<int>? effort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (statId != null) 'stat_id': statId,
      if (baseStat != null) 'base_stat': baseStat,
      if (effort != null) 'effort': effort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PokemonStatEntriesCompanion copyWith({
    Value<int>? pokemonId,
    Value<int>? statId,
    Value<int>? baseStat,
    Value<int>? effort,
    Value<int>? rowid,
  }) {
    return PokemonStatEntriesCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      statId: statId ?? this.statId,
      baseStat: baseStat ?? this.baseStat,
      effort: effort ?? this.effort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (statId.present) {
      map['stat_id'] = Variable<int>(statId.value);
    }
    if (baseStat.present) {
      map['base_stat'] = Variable<int>(baseStat.value);
    }
    if (effort.present) {
      map['effort'] = Variable<int>(effort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonStatEntriesCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('statId: $statId, ')
          ..write('baseStat: $baseStat, ')
          ..write('effort: $effort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AbilityEntriesTable extends AbilityEntries
    with TableInfo<$AbilityEntriesTable, AbilityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AbilityEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spanishNameMeta = const VerificationMeta(
    'spanishName',
  );
  @override
  late final GeneratedColumn<String> spanishName = GeneratedColumn<String>(
    'spanish_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shortEffectMeta = const VerificationMeta(
    'shortEffect',
  );
  @override
  late final GeneratedColumn<String> shortEffect = GeneratedColumn<String>(
    'short_effect',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shortEffectLanguageMeta =
      const VerificationMeta('shortEffectLanguage');
  @override
  late final GeneratedColumn<String> shortEffectLanguage =
      GeneratedColumn<String>(
        'short_effect_language',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    spanishName,
    shortEffect,
    shortEffectLanguage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ability';
  @override
  VerificationContext validateIntegrity(
    Insertable<AbilityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('spanish_name')) {
      context.handle(
        _spanishNameMeta,
        spanishName.isAcceptableOrUnknown(
          data['spanish_name']!,
          _spanishNameMeta,
        ),
      );
    }
    if (data.containsKey('short_effect')) {
      context.handle(
        _shortEffectMeta,
        shortEffect.isAcceptableOrUnknown(
          data['short_effect']!,
          _shortEffectMeta,
        ),
      );
    }
    if (data.containsKey('short_effect_language')) {
      context.handle(
        _shortEffectLanguageMeta,
        shortEffectLanguage.isAcceptableOrUnknown(
          data['short_effect_language']!,
          _shortEffectLanguageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AbilityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AbilityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      spanishName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spanish_name'],
      ),
      shortEffect: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_effect'],
      ),
      shortEffectLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_effect_language'],
      ),
    );
  }

  @override
  $AbilityEntriesTable createAlias(String alias) {
    return $AbilityEntriesTable(attachedDatabase, alias);
  }
}

class AbilityRow extends DataClass implements Insertable<AbilityRow> {
  final int id;

  /// Nombre interno de PokeAPI (`run-away`).
  final String name;
  final String? spanishName;
  final String? shortEffect;
  final String? shortEffectLanguage;
  const AbilityRow({
    required this.id,
    required this.name,
    this.spanishName,
    this.shortEffect,
    this.shortEffectLanguage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || spanishName != null) {
      map['spanish_name'] = Variable<String>(spanishName);
    }
    if (!nullToAbsent || shortEffect != null) {
      map['short_effect'] = Variable<String>(shortEffect);
    }
    if (!nullToAbsent || shortEffectLanguage != null) {
      map['short_effect_language'] = Variable<String>(shortEffectLanguage);
    }
    return map;
  }

  AbilityEntriesCompanion toCompanion(bool nullToAbsent) {
    return AbilityEntriesCompanion(
      id: Value(id),
      name: Value(name),
      spanishName: spanishName == null && nullToAbsent
          ? const Value.absent()
          : Value(spanishName),
      shortEffect: shortEffect == null && nullToAbsent
          ? const Value.absent()
          : Value(shortEffect),
      shortEffectLanguage: shortEffectLanguage == null && nullToAbsent
          ? const Value.absent()
          : Value(shortEffectLanguage),
    );
  }

  factory AbilityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AbilityRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      spanishName: serializer.fromJson<String?>(json['spanishName']),
      shortEffect: serializer.fromJson<String?>(json['shortEffect']),
      shortEffectLanguage: serializer.fromJson<String?>(
        json['shortEffectLanguage'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'spanishName': serializer.toJson<String?>(spanishName),
      'shortEffect': serializer.toJson<String?>(shortEffect),
      'shortEffectLanguage': serializer.toJson<String?>(shortEffectLanguage),
    };
  }

  AbilityRow copyWith({
    int? id,
    String? name,
    Value<String?> spanishName = const Value.absent(),
    Value<String?> shortEffect = const Value.absent(),
    Value<String?> shortEffectLanguage = const Value.absent(),
  }) => AbilityRow(
    id: id ?? this.id,
    name: name ?? this.name,
    spanishName: spanishName.present ? spanishName.value : this.spanishName,
    shortEffect: shortEffect.present ? shortEffect.value : this.shortEffect,
    shortEffectLanguage: shortEffectLanguage.present
        ? shortEffectLanguage.value
        : this.shortEffectLanguage,
  );
  AbilityRow copyWithCompanion(AbilityEntriesCompanion data) {
    return AbilityRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      spanishName: data.spanishName.present
          ? data.spanishName.value
          : this.spanishName,
      shortEffect: data.shortEffect.present
          ? data.shortEffect.value
          : this.shortEffect,
      shortEffectLanguage: data.shortEffectLanguage.present
          ? data.shortEffectLanguage.value
          : this.shortEffectLanguage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AbilityRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('spanishName: $spanishName, ')
          ..write('shortEffect: $shortEffect, ')
          ..write('shortEffectLanguage: $shortEffectLanguage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, spanishName, shortEffect, shortEffectLanguage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AbilityRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.spanishName == this.spanishName &&
          other.shortEffect == this.shortEffect &&
          other.shortEffectLanguage == this.shortEffectLanguage);
}

class AbilityEntriesCompanion extends UpdateCompanion<AbilityRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> spanishName;
  final Value<String?> shortEffect;
  final Value<String?> shortEffectLanguage;
  const AbilityEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.spanishName = const Value.absent(),
    this.shortEffect = const Value.absent(),
    this.shortEffectLanguage = const Value.absent(),
  });
  AbilityEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.spanishName = const Value.absent(),
    this.shortEffect = const Value.absent(),
    this.shortEffectLanguage = const Value.absent(),
  }) : name = Value(name);
  static Insertable<AbilityRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? spanishName,
    Expression<String>? shortEffect,
    Expression<String>? shortEffectLanguage,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (spanishName != null) 'spanish_name': spanishName,
      if (shortEffect != null) 'short_effect': shortEffect,
      if (shortEffectLanguage != null)
        'short_effect_language': shortEffectLanguage,
    });
  }

  AbilityEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? spanishName,
    Value<String?>? shortEffect,
    Value<String?>? shortEffectLanguage,
  }) {
    return AbilityEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      spanishName: spanishName ?? this.spanishName,
      shortEffect: shortEffect ?? this.shortEffect,
      shortEffectLanguage: shortEffectLanguage ?? this.shortEffectLanguage,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (spanishName.present) {
      map['spanish_name'] = Variable<String>(spanishName.value);
    }
    if (shortEffect.present) {
      map['short_effect'] = Variable<String>(shortEffect.value);
    }
    if (shortEffectLanguage.present) {
      map['short_effect_language'] = Variable<String>(
        shortEffectLanguage.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AbilityEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('spanishName: $spanishName, ')
          ..write('shortEffect: $shortEffect, ')
          ..write('shortEffectLanguage: $shortEffectLanguage')
          ..write(')'))
        .toString();
  }
}

class $PokemonAbilityEntriesTable extends PokemonAbilityEntries
    with TableInfo<$PokemonAbilityEntriesTable, PokemonAbilityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonAbilityEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _abilityIdMeta = const VerificationMeta(
    'abilityId',
  );
  @override
  late final GeneratedColumn<int> abilityId = GeneratedColumn<int>(
    'ability_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ability (id)',
    ),
  );
  static const VerificationMeta _isHiddenMeta = const VerificationMeta(
    'isHidden',
  );
  @override
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
    'is_hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_hidden" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [pokemonId, slot, abilityId, isHidden];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_ability';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonAbilityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pokemonIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('ability_id')) {
      context.handle(
        _abilityIdMeta,
        abilityId.isAcceptableOrUnknown(data['ability_id']!, _abilityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_abilityIdMeta);
    }
    if (data.containsKey('is_hidden')) {
      context.handle(
        _isHiddenMeta,
        isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta),
      );
    } else if (isInserting) {
      context.missing(_isHiddenMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pokemonId, slot};
  @override
  PokemonAbilityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonAbilityRow(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      abilityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ability_id'],
      )!,
      isHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_hidden'],
      )!,
    );
  }

  @override
  $PokemonAbilityEntriesTable createAlias(String alias) {
    return $PokemonAbilityEntriesTable(attachedDatabase, alias);
  }
}

class PokemonAbilityRow extends DataClass
    implements Insertable<PokemonAbilityRow> {
  final int pokemonId;
  final int slot;
  final int abilityId;
  final bool isHidden;
  const PokemonAbilityRow({
    required this.pokemonId,
    required this.slot,
    required this.abilityId,
    required this.isHidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['slot'] = Variable<int>(slot);
    map['ability_id'] = Variable<int>(abilityId);
    map['is_hidden'] = Variable<bool>(isHidden);
    return map;
  }

  PokemonAbilityEntriesCompanion toCompanion(bool nullToAbsent) {
    return PokemonAbilityEntriesCompanion(
      pokemonId: Value(pokemonId),
      slot: Value(slot),
      abilityId: Value(abilityId),
      isHidden: Value(isHidden),
    );
  }

  factory PokemonAbilityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonAbilityRow(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      slot: serializer.fromJson<int>(json['slot']),
      abilityId: serializer.fromJson<int>(json['abilityId']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'slot': serializer.toJson<int>(slot),
      'abilityId': serializer.toJson<int>(abilityId),
      'isHidden': serializer.toJson<bool>(isHidden),
    };
  }

  PokemonAbilityRow copyWith({
    int? pokemonId,
    int? slot,
    int? abilityId,
    bool? isHidden,
  }) => PokemonAbilityRow(
    pokemonId: pokemonId ?? this.pokemonId,
    slot: slot ?? this.slot,
    abilityId: abilityId ?? this.abilityId,
    isHidden: isHidden ?? this.isHidden,
  );
  PokemonAbilityRow copyWithCompanion(PokemonAbilityEntriesCompanion data) {
    return PokemonAbilityRow(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      slot: data.slot.present ? data.slot.value : this.slot,
      abilityId: data.abilityId.present ? data.abilityId.value : this.abilityId,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonAbilityRow(')
          ..write('pokemonId: $pokemonId, ')
          ..write('slot: $slot, ')
          ..write('abilityId: $abilityId, ')
          ..write('isHidden: $isHidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pokemonId, slot, abilityId, isHidden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonAbilityRow &&
          other.pokemonId == this.pokemonId &&
          other.slot == this.slot &&
          other.abilityId == this.abilityId &&
          other.isHidden == this.isHidden);
}

class PokemonAbilityEntriesCompanion
    extends UpdateCompanion<PokemonAbilityRow> {
  final Value<int> pokemonId;
  final Value<int> slot;
  final Value<int> abilityId;
  final Value<bool> isHidden;
  final Value<int> rowid;
  const PokemonAbilityEntriesCompanion({
    this.pokemonId = const Value.absent(),
    this.slot = const Value.absent(),
    this.abilityId = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PokemonAbilityEntriesCompanion.insert({
    required int pokemonId,
    required int slot,
    required int abilityId,
    required bool isHidden,
    this.rowid = const Value.absent(),
  }) : pokemonId = Value(pokemonId),
       slot = Value(slot),
       abilityId = Value(abilityId),
       isHidden = Value(isHidden);
  static Insertable<PokemonAbilityRow> custom({
    Expression<int>? pokemonId,
    Expression<int>? slot,
    Expression<int>? abilityId,
    Expression<bool>? isHidden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (slot != null) 'slot': slot,
      if (abilityId != null) 'ability_id': abilityId,
      if (isHidden != null) 'is_hidden': isHidden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PokemonAbilityEntriesCompanion copyWith({
    Value<int>? pokemonId,
    Value<int>? slot,
    Value<int>? abilityId,
    Value<bool>? isHidden,
    Value<int>? rowid,
  }) {
    return PokemonAbilityEntriesCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      slot: slot ?? this.slot,
      abilityId: abilityId ?? this.abilityId,
      isHidden: isHidden ?? this.isHidden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (abilityId.present) {
      map['ability_id'] = Variable<int>(abilityId.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonAbilityEntriesCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('slot: $slot, ')
          ..write('abilityId: $abilityId, ')
          ..write('isHidden: $isHidden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MoveEntriesTable extends MoveEntries
    with TableInfo<$MoveEntriesTable, MoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoveEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _powerMeta = const VerificationMeta('power');
  @override
  late final GeneratedColumn<int> power = GeneratedColumn<int>(
    'power',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<int> accuracy = GeneratedColumn<int>(
    'accuracy',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ppMeta = const VerificationMeta('pp');
  @override
  late final GeneratedColumn<int> pp = GeneratedColumn<int>(
    'pp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<int> typeId = GeneratedColumn<int>(
    'type_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _damageClassMeta = const VerificationMeta(
    'damageClass',
  );
  @override
  late final GeneratedColumn<String> damageClass = GeneratedColumn<String>(
    'damage_class',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _spanishNameMeta = const VerificationMeta(
    'spanishName',
  );
  @override
  late final GeneratedColumn<String> spanishName = GeneratedColumn<String>(
    'spanish_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _flavorTextEsMeta = const VerificationMeta(
    'flavorTextEs',
  );
  @override
  late final GeneratedColumn<String> flavorTextEs = GeneratedColumn<String>(
    'flavor_text_es',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _flavorTextEnMeta = const VerificationMeta(
    'flavorTextEn',
  );
  @override
  late final GeneratedColumn<String> flavorTextEn = GeneratedColumn<String>(
    'flavor_text_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    power,
    accuracy,
    pp,
    priority,
    typeId,
    damageClass,
    spanishName,
    flavorTextEs,
    flavorTextEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'move';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('power')) {
      context.handle(
        _powerMeta,
        power.isAcceptableOrUnknown(data['power']!, _powerMeta),
      );
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('pp')) {
      context.handle(_ppMeta, pp.isAcceptableOrUnknown(data['pp']!, _ppMeta));
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    }
    if (data.containsKey('damage_class')) {
      context.handle(
        _damageClassMeta,
        damageClass.isAcceptableOrUnknown(
          data['damage_class']!,
          _damageClassMeta,
        ),
      );
    }
    if (data.containsKey('spanish_name')) {
      context.handle(
        _spanishNameMeta,
        spanishName.isAcceptableOrUnknown(
          data['spanish_name']!,
          _spanishNameMeta,
        ),
      );
    }
    if (data.containsKey('flavor_text_es')) {
      context.handle(
        _flavorTextEsMeta,
        flavorTextEs.isAcceptableOrUnknown(
          data['flavor_text_es']!,
          _flavorTextEsMeta,
        ),
      );
    }
    if (data.containsKey('flavor_text_en')) {
      context.handle(
        _flavorTextEnMeta,
        flavorTextEn.isAcceptableOrUnknown(
          data['flavor_text_en']!,
          _flavorTextEnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoveRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      power: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}power'],
      ),
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accuracy'],
      ),
      pp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pp'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      ),
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type_id'],
      ),
      damageClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}damage_class'],
      ),
      spanishName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spanish_name'],
      ),
      flavorTextEs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flavor_text_es'],
      ),
      flavorTextEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flavor_text_en'],
      ),
    );
  }

  @override
  $MoveEntriesTable createAlias(String alias) {
    return $MoveEntriesTable(attachedDatabase, alias);
  }
}

class MoveRow extends DataClass implements Insertable<MoveRow> {
  final int id;
  final String name;

  /// Nulo en los movimientos de estado (Gruñido) o de poder variable.
  final int? power;

  /// Nulo si nunca falla (Golpe aéreo).
  final int? accuracy;
  final int? pp;
  final int? priority;

  /// Id de tipo de PokeAPI (1 = normal … 18 = hada).
  final int? typeId;

  /// `physical`, `special` o `status`.
  final String? damageClass;
  final String? spanishName;

  /// Descripción del juego más reciente que la tenga, en cada idioma.
  final String? flavorTextEs;
  final String? flavorTextEn;
  const MoveRow({
    required this.id,
    required this.name,
    this.power,
    this.accuracy,
    this.pp,
    this.priority,
    this.typeId,
    this.damageClass,
    this.spanishName,
    this.flavorTextEs,
    this.flavorTextEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || power != null) {
      map['power'] = Variable<int>(power);
    }
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<int>(accuracy);
    }
    if (!nullToAbsent || pp != null) {
      map['pp'] = Variable<int>(pp);
    }
    if (!nullToAbsent || priority != null) {
      map['priority'] = Variable<int>(priority);
    }
    if (!nullToAbsent || typeId != null) {
      map['type_id'] = Variable<int>(typeId);
    }
    if (!nullToAbsent || damageClass != null) {
      map['damage_class'] = Variable<String>(damageClass);
    }
    if (!nullToAbsent || spanishName != null) {
      map['spanish_name'] = Variable<String>(spanishName);
    }
    if (!nullToAbsent || flavorTextEs != null) {
      map['flavor_text_es'] = Variable<String>(flavorTextEs);
    }
    if (!nullToAbsent || flavorTextEn != null) {
      map['flavor_text_en'] = Variable<String>(flavorTextEn);
    }
    return map;
  }

  MoveEntriesCompanion toCompanion(bool nullToAbsent) {
    return MoveEntriesCompanion(
      id: Value(id),
      name: Value(name),
      power: power == null && nullToAbsent
          ? const Value.absent()
          : Value(power),
      accuracy: accuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracy),
      pp: pp == null && nullToAbsent ? const Value.absent() : Value(pp),
      priority: priority == null && nullToAbsent
          ? const Value.absent()
          : Value(priority),
      typeId: typeId == null && nullToAbsent
          ? const Value.absent()
          : Value(typeId),
      damageClass: damageClass == null && nullToAbsent
          ? const Value.absent()
          : Value(damageClass),
      spanishName: spanishName == null && nullToAbsent
          ? const Value.absent()
          : Value(spanishName),
      flavorTextEs: flavorTextEs == null && nullToAbsent
          ? const Value.absent()
          : Value(flavorTextEs),
      flavorTextEn: flavorTextEn == null && nullToAbsent
          ? const Value.absent()
          : Value(flavorTextEn),
    );
  }

  factory MoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoveRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      power: serializer.fromJson<int?>(json['power']),
      accuracy: serializer.fromJson<int?>(json['accuracy']),
      pp: serializer.fromJson<int?>(json['pp']),
      priority: serializer.fromJson<int?>(json['priority']),
      typeId: serializer.fromJson<int?>(json['typeId']),
      damageClass: serializer.fromJson<String?>(json['damageClass']),
      spanishName: serializer.fromJson<String?>(json['spanishName']),
      flavorTextEs: serializer.fromJson<String?>(json['flavorTextEs']),
      flavorTextEn: serializer.fromJson<String?>(json['flavorTextEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'power': serializer.toJson<int?>(power),
      'accuracy': serializer.toJson<int?>(accuracy),
      'pp': serializer.toJson<int?>(pp),
      'priority': serializer.toJson<int?>(priority),
      'typeId': serializer.toJson<int?>(typeId),
      'damageClass': serializer.toJson<String?>(damageClass),
      'spanishName': serializer.toJson<String?>(spanishName),
      'flavorTextEs': serializer.toJson<String?>(flavorTextEs),
      'flavorTextEn': serializer.toJson<String?>(flavorTextEn),
    };
  }

  MoveRow copyWith({
    int? id,
    String? name,
    Value<int?> power = const Value.absent(),
    Value<int?> accuracy = const Value.absent(),
    Value<int?> pp = const Value.absent(),
    Value<int?> priority = const Value.absent(),
    Value<int?> typeId = const Value.absent(),
    Value<String?> damageClass = const Value.absent(),
    Value<String?> spanishName = const Value.absent(),
    Value<String?> flavorTextEs = const Value.absent(),
    Value<String?> flavorTextEn = const Value.absent(),
  }) => MoveRow(
    id: id ?? this.id,
    name: name ?? this.name,
    power: power.present ? power.value : this.power,
    accuracy: accuracy.present ? accuracy.value : this.accuracy,
    pp: pp.present ? pp.value : this.pp,
    priority: priority.present ? priority.value : this.priority,
    typeId: typeId.present ? typeId.value : this.typeId,
    damageClass: damageClass.present ? damageClass.value : this.damageClass,
    spanishName: spanishName.present ? spanishName.value : this.spanishName,
    flavorTextEs: flavorTextEs.present ? flavorTextEs.value : this.flavorTextEs,
    flavorTextEn: flavorTextEn.present ? flavorTextEn.value : this.flavorTextEn,
  );
  MoveRow copyWithCompanion(MoveEntriesCompanion data) {
    return MoveRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      power: data.power.present ? data.power.value : this.power,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      pp: data.pp.present ? data.pp.value : this.pp,
      priority: data.priority.present ? data.priority.value : this.priority,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
      damageClass: data.damageClass.present
          ? data.damageClass.value
          : this.damageClass,
      spanishName: data.spanishName.present
          ? data.spanishName.value
          : this.spanishName,
      flavorTextEs: data.flavorTextEs.present
          ? data.flavorTextEs.value
          : this.flavorTextEs,
      flavorTextEn: data.flavorTextEn.present
          ? data.flavorTextEn.value
          : this.flavorTextEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoveRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('power: $power, ')
          ..write('accuracy: $accuracy, ')
          ..write('pp: $pp, ')
          ..write('priority: $priority, ')
          ..write('typeId: $typeId, ')
          ..write('damageClass: $damageClass, ')
          ..write('spanishName: $spanishName, ')
          ..write('flavorTextEs: $flavorTextEs, ')
          ..write('flavorTextEn: $flavorTextEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    power,
    accuracy,
    pp,
    priority,
    typeId,
    damageClass,
    spanishName,
    flavorTextEs,
    flavorTextEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoveRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.power == this.power &&
          other.accuracy == this.accuracy &&
          other.pp == this.pp &&
          other.priority == this.priority &&
          other.typeId == this.typeId &&
          other.damageClass == this.damageClass &&
          other.spanishName == this.spanishName &&
          other.flavorTextEs == this.flavorTextEs &&
          other.flavorTextEn == this.flavorTextEn);
}

class MoveEntriesCompanion extends UpdateCompanion<MoveRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> power;
  final Value<int?> accuracy;
  final Value<int?> pp;
  final Value<int?> priority;
  final Value<int?> typeId;
  final Value<String?> damageClass;
  final Value<String?> spanishName;
  final Value<String?> flavorTextEs;
  final Value<String?> flavorTextEn;
  const MoveEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.power = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.pp = const Value.absent(),
    this.priority = const Value.absent(),
    this.typeId = const Value.absent(),
    this.damageClass = const Value.absent(),
    this.spanishName = const Value.absent(),
    this.flavorTextEs = const Value.absent(),
    this.flavorTextEn = const Value.absent(),
  });
  MoveEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.power = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.pp = const Value.absent(),
    this.priority = const Value.absent(),
    this.typeId = const Value.absent(),
    this.damageClass = const Value.absent(),
    this.spanishName = const Value.absent(),
    this.flavorTextEs = const Value.absent(),
    this.flavorTextEn = const Value.absent(),
  }) : name = Value(name);
  static Insertable<MoveRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? power,
    Expression<int>? accuracy,
    Expression<int>? pp,
    Expression<int>? priority,
    Expression<int>? typeId,
    Expression<String>? damageClass,
    Expression<String>? spanishName,
    Expression<String>? flavorTextEs,
    Expression<String>? flavorTextEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (power != null) 'power': power,
      if (accuracy != null) 'accuracy': accuracy,
      if (pp != null) 'pp': pp,
      if (priority != null) 'priority': priority,
      if (typeId != null) 'type_id': typeId,
      if (damageClass != null) 'damage_class': damageClass,
      if (spanishName != null) 'spanish_name': spanishName,
      if (flavorTextEs != null) 'flavor_text_es': flavorTextEs,
      if (flavorTextEn != null) 'flavor_text_en': flavorTextEn,
    });
  }

  MoveEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? power,
    Value<int?>? accuracy,
    Value<int?>? pp,
    Value<int?>? priority,
    Value<int?>? typeId,
    Value<String?>? damageClass,
    Value<String?>? spanishName,
    Value<String?>? flavorTextEs,
    Value<String?>? flavorTextEn,
  }) {
    return MoveEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      power: power ?? this.power,
      accuracy: accuracy ?? this.accuracy,
      pp: pp ?? this.pp,
      priority: priority ?? this.priority,
      typeId: typeId ?? this.typeId,
      damageClass: damageClass ?? this.damageClass,
      spanishName: spanishName ?? this.spanishName,
      flavorTextEs: flavorTextEs ?? this.flavorTextEs,
      flavorTextEn: flavorTextEn ?? this.flavorTextEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (power.present) {
      map['power'] = Variable<int>(power.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<int>(accuracy.value);
    }
    if (pp.present) {
      map['pp'] = Variable<int>(pp.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<int>(typeId.value);
    }
    if (damageClass.present) {
      map['damage_class'] = Variable<String>(damageClass.value);
    }
    if (spanishName.present) {
      map['spanish_name'] = Variable<String>(spanishName.value);
    }
    if (flavorTextEs.present) {
      map['flavor_text_es'] = Variable<String>(flavorTextEs.value);
    }
    if (flavorTextEn.present) {
      map['flavor_text_en'] = Variable<String>(flavorTextEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoveEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('power: $power, ')
          ..write('accuracy: $accuracy, ')
          ..write('pp: $pp, ')
          ..write('priority: $priority, ')
          ..write('typeId: $typeId, ')
          ..write('damageClass: $damageClass, ')
          ..write('spanishName: $spanishName, ')
          ..write('flavorTextEs: $flavorTextEs, ')
          ..write('flavorTextEn: $flavorTextEn')
          ..write(')'))
        .toString();
  }
}

class $VersionGroupEntriesTable extends VersionGroupEntries
    with TableInfo<$VersionGroupEntriesTable, VersionGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VersionGroupEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'version_group';
  @override
  VerificationContext validateIntegrity(
    Insertable<VersionGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VersionGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VersionGroupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $VersionGroupEntriesTable createAlias(String alias) {
    return $VersionGroupEntriesTable(attachedDatabase, alias);
  }
}

class VersionGroupRow extends DataClass implements Insertable<VersionGroupRow> {
  final int id;
  final String name;
  const VersionGroupRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  VersionGroupEntriesCompanion toCompanion(bool nullToAbsent) {
    return VersionGroupEntriesCompanion(id: Value(id), name: Value(name));
  }

  factory VersionGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VersionGroupRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  VersionGroupRow copyWith({int? id, String? name}) =>
      VersionGroupRow(id: id ?? this.id, name: name ?? this.name);
  VersionGroupRow copyWithCompanion(VersionGroupEntriesCompanion data) {
    return VersionGroupRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VersionGroupRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VersionGroupRow &&
          other.id == this.id &&
          other.name == this.name);
}

class VersionGroupEntriesCompanion extends UpdateCompanion<VersionGroupRow> {
  final Value<int> id;
  final Value<String> name;
  const VersionGroupEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  VersionGroupEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<VersionGroupRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  VersionGroupEntriesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return VersionGroupEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VersionGroupEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $MoveLearnMethodEntriesTable extends MoveLearnMethodEntries
    with TableInfo<$MoveLearnMethodEntriesTable, MoveLearnMethodRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoveLearnMethodEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'move_learn_method';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoveLearnMethodRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoveLearnMethodRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoveLearnMethodRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $MoveLearnMethodEntriesTable createAlias(String alias) {
    return $MoveLearnMethodEntriesTable(attachedDatabase, alias);
  }
}

class MoveLearnMethodRow extends DataClass
    implements Insertable<MoveLearnMethodRow> {
  final int id;
  final String name;
  const MoveLearnMethodRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  MoveLearnMethodEntriesCompanion toCompanion(bool nullToAbsent) {
    return MoveLearnMethodEntriesCompanion(id: Value(id), name: Value(name));
  }

  factory MoveLearnMethodRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoveLearnMethodRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  MoveLearnMethodRow copyWith({int? id, String? name}) =>
      MoveLearnMethodRow(id: id ?? this.id, name: name ?? this.name);
  MoveLearnMethodRow copyWithCompanion(MoveLearnMethodEntriesCompanion data) {
    return MoveLearnMethodRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoveLearnMethodRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoveLearnMethodRow &&
          other.id == this.id &&
          other.name == this.name);
}

class MoveLearnMethodEntriesCompanion
    extends UpdateCompanion<MoveLearnMethodRow> {
  final Value<int> id;
  final Value<String> name;
  const MoveLearnMethodEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  MoveLearnMethodEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<MoveLearnMethodRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  MoveLearnMethodEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
  }) {
    return MoveLearnMethodEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoveLearnMethodEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $PokemonMoveEntriesTable extends PokemonMoveEntries
    with TableInfo<$PokemonMoveEntriesTable, PokemonMoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonMoveEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _versionGroupIdMeta = const VerificationMeta(
    'versionGroupId',
  );
  @override
  late final GeneratedColumn<int> versionGroupId = GeneratedColumn<int>(
    'version_group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES version_group (id)',
    ),
  );
  static const VerificationMeta _learnMethodIdMeta = const VerificationMeta(
    'learnMethodId',
  );
  @override
  late final GeneratedColumn<int> learnMethodId = GeneratedColumn<int>(
    'learn_method_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES move_learn_method (id)',
    ),
  );
  static const VerificationMeta _moveIdMeta = const VerificationMeta('moveId');
  @override
  late final GeneratedColumn<int> moveId = GeneratedColumn<int>(
    'move_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES move (id)',
    ),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    pokemonId,
    versionGroupId,
    learnMethodId,
    moveId,
    level,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_move';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonMoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pokemonIdMeta);
    }
    if (data.containsKey('version_group_id')) {
      context.handle(
        _versionGroupIdMeta,
        versionGroupId.isAcceptableOrUnknown(
          data['version_group_id']!,
          _versionGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionGroupIdMeta);
    }
    if (data.containsKey('learn_method_id')) {
      context.handle(
        _learnMethodIdMeta,
        learnMethodId.isAcceptableOrUnknown(
          data['learn_method_id']!,
          _learnMethodIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_learnMethodIdMeta);
    }
    if (data.containsKey('move_id')) {
      context.handle(
        _moveIdMeta,
        moveId.isAcceptableOrUnknown(data['move_id']!, _moveIdMeta),
      );
    } else if (isInserting) {
      context.missing(_moveIdMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    pokemonId,
    versionGroupId,
    learnMethodId,
    moveId,
    level,
  };
  @override
  PokemonMoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonMoveRow(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      versionGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_group_id'],
      )!,
      learnMethodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}learn_method_id'],
      )!,
      moveId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}move_id'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
    );
  }

  @override
  $PokemonMoveEntriesTable createAlias(String alias) {
    return $PokemonMoveEntriesTable(attachedDatabase, alias);
  }
}

class PokemonMoveRow extends DataClass implements Insertable<PokemonMoveRow> {
  final int pokemonId;
  final int versionGroupId;
  final int learnMethodId;
  final int moveId;

  /// Nivel al que lo aprende; 0 si el método no es por nivel.
  final int level;
  const PokemonMoveRow({
    required this.pokemonId,
    required this.versionGroupId,
    required this.learnMethodId,
    required this.moveId,
    required this.level,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['version_group_id'] = Variable<int>(versionGroupId);
    map['learn_method_id'] = Variable<int>(learnMethodId);
    map['move_id'] = Variable<int>(moveId);
    map['level'] = Variable<int>(level);
    return map;
  }

  PokemonMoveEntriesCompanion toCompanion(bool nullToAbsent) {
    return PokemonMoveEntriesCompanion(
      pokemonId: Value(pokemonId),
      versionGroupId: Value(versionGroupId),
      learnMethodId: Value(learnMethodId),
      moveId: Value(moveId),
      level: Value(level),
    );
  }

  factory PokemonMoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonMoveRow(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      versionGroupId: serializer.fromJson<int>(json['versionGroupId']),
      learnMethodId: serializer.fromJson<int>(json['learnMethodId']),
      moveId: serializer.fromJson<int>(json['moveId']),
      level: serializer.fromJson<int>(json['level']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'versionGroupId': serializer.toJson<int>(versionGroupId),
      'learnMethodId': serializer.toJson<int>(learnMethodId),
      'moveId': serializer.toJson<int>(moveId),
      'level': serializer.toJson<int>(level),
    };
  }

  PokemonMoveRow copyWith({
    int? pokemonId,
    int? versionGroupId,
    int? learnMethodId,
    int? moveId,
    int? level,
  }) => PokemonMoveRow(
    pokemonId: pokemonId ?? this.pokemonId,
    versionGroupId: versionGroupId ?? this.versionGroupId,
    learnMethodId: learnMethodId ?? this.learnMethodId,
    moveId: moveId ?? this.moveId,
    level: level ?? this.level,
  );
  PokemonMoveRow copyWithCompanion(PokemonMoveEntriesCompanion data) {
    return PokemonMoveRow(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      versionGroupId: data.versionGroupId.present
          ? data.versionGroupId.value
          : this.versionGroupId,
      learnMethodId: data.learnMethodId.present
          ? data.learnMethodId.value
          : this.learnMethodId,
      moveId: data.moveId.present ? data.moveId.value : this.moveId,
      level: data.level.present ? data.level.value : this.level,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonMoveRow(')
          ..write('pokemonId: $pokemonId, ')
          ..write('versionGroupId: $versionGroupId, ')
          ..write('learnMethodId: $learnMethodId, ')
          ..write('moveId: $moveId, ')
          ..write('level: $level')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(pokemonId, versionGroupId, learnMethodId, moveId, level);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonMoveRow &&
          other.pokemonId == this.pokemonId &&
          other.versionGroupId == this.versionGroupId &&
          other.learnMethodId == this.learnMethodId &&
          other.moveId == this.moveId &&
          other.level == this.level);
}

class PokemonMoveEntriesCompanion extends UpdateCompanion<PokemonMoveRow> {
  final Value<int> pokemonId;
  final Value<int> versionGroupId;
  final Value<int> learnMethodId;
  final Value<int> moveId;
  final Value<int> level;
  final Value<int> rowid;
  const PokemonMoveEntriesCompanion({
    this.pokemonId = const Value.absent(),
    this.versionGroupId = const Value.absent(),
    this.learnMethodId = const Value.absent(),
    this.moveId = const Value.absent(),
    this.level = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PokemonMoveEntriesCompanion.insert({
    required int pokemonId,
    required int versionGroupId,
    required int learnMethodId,
    required int moveId,
    required int level,
    this.rowid = const Value.absent(),
  }) : pokemonId = Value(pokemonId),
       versionGroupId = Value(versionGroupId),
       learnMethodId = Value(learnMethodId),
       moveId = Value(moveId),
       level = Value(level);
  static Insertable<PokemonMoveRow> custom({
    Expression<int>? pokemonId,
    Expression<int>? versionGroupId,
    Expression<int>? learnMethodId,
    Expression<int>? moveId,
    Expression<int>? level,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (versionGroupId != null) 'version_group_id': versionGroupId,
      if (learnMethodId != null) 'learn_method_id': learnMethodId,
      if (moveId != null) 'move_id': moveId,
      if (level != null) 'level': level,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PokemonMoveEntriesCompanion copyWith({
    Value<int>? pokemonId,
    Value<int>? versionGroupId,
    Value<int>? learnMethodId,
    Value<int>? moveId,
    Value<int>? level,
    Value<int>? rowid,
  }) {
    return PokemonMoveEntriesCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      versionGroupId: versionGroupId ?? this.versionGroupId,
      learnMethodId: learnMethodId ?? this.learnMethodId,
      moveId: moveId ?? this.moveId,
      level: level ?? this.level,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (versionGroupId.present) {
      map['version_group_id'] = Variable<int>(versionGroupId.value);
    }
    if (learnMethodId.present) {
      map['learn_method_id'] = Variable<int>(learnMethodId.value);
    }
    if (moveId.present) {
      map['move_id'] = Variable<int>(moveId.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonMoveEntriesCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('versionGroupId: $versionGroupId, ')
          ..write('learnMethodId: $learnMethodId, ')
          ..write('moveId: $moveId, ')
          ..write('level: $level, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SpeciesEntriesTable extends SpeciesEntries
    with TableInfo<$SpeciesEntriesTable, SpeciesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpeciesEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _evolutionChainIdMeta = const VerificationMeta(
    'evolutionChainId',
  );
  @override
  late final GeneratedColumn<int> evolutionChainId = GeneratedColumn<int>(
    'evolution_chain_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _evolvesFromSpeciesIdMeta =
      const VerificationMeta('evolvesFromSpeciesId');
  @override
  late final GeneratedColumn<int> evolvesFromSpeciesId = GeneratedColumn<int>(
    'evolves_from_species_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    evolutionChainId,
    evolvesFromSpeciesId,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_species';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpeciesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('evolution_chain_id')) {
      context.handle(
        _evolutionChainIdMeta,
        evolutionChainId.isAcceptableOrUnknown(
          data['evolution_chain_id']!,
          _evolutionChainIdMeta,
        ),
      );
    }
    if (data.containsKey('evolves_from_species_id')) {
      context.handle(
        _evolvesFromSpeciesIdMeta,
        evolvesFromSpeciesId.isAcceptableOrUnknown(
          data['evolves_from_species_id']!,
          _evolvesFromSpeciesIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpeciesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpeciesRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      evolutionChainId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}evolution_chain_id'],
      ),
      evolvesFromSpeciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}evolves_from_species_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      ),
    );
  }

  @override
  $SpeciesEntriesTable createAlias(String alias) {
    return $SpeciesEntriesTable(attachedDatabase, alias);
  }
}

class SpeciesRow extends DataClass implements Insertable<SpeciesRow> {
  final int id;
  final String name;

  /// Las especies de una misma cadena comparten este id.
  final int? evolutionChainId;

  /// De qué especie evoluciona; nulo en la raíz de la cadena. Varias
  /// especies con el mismo valor son ramas (Eevee).
  final int? evolvesFromSpeciesId;

  /// Orden de PokeAPI dentro de la cadena (los bebés van primero).
  final int? sortOrder;
  const SpeciesRow({
    required this.id,
    required this.name,
    this.evolutionChainId,
    this.evolvesFromSpeciesId,
    this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || evolutionChainId != null) {
      map['evolution_chain_id'] = Variable<int>(evolutionChainId);
    }
    if (!nullToAbsent || evolvesFromSpeciesId != null) {
      map['evolves_from_species_id'] = Variable<int>(evolvesFromSpeciesId);
    }
    if (!nullToAbsent || sortOrder != null) {
      map['sort_order'] = Variable<int>(sortOrder);
    }
    return map;
  }

  SpeciesEntriesCompanion toCompanion(bool nullToAbsent) {
    return SpeciesEntriesCompanion(
      id: Value(id),
      name: Value(name),
      evolutionChainId: evolutionChainId == null && nullToAbsent
          ? const Value.absent()
          : Value(evolutionChainId),
      evolvesFromSpeciesId: evolvesFromSpeciesId == null && nullToAbsent
          ? const Value.absent()
          : Value(evolvesFromSpeciesId),
      sortOrder: sortOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(sortOrder),
    );
  }

  factory SpeciesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpeciesRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      evolutionChainId: serializer.fromJson<int?>(json['evolutionChainId']),
      evolvesFromSpeciesId: serializer.fromJson<int?>(
        json['evolvesFromSpeciesId'],
      ),
      sortOrder: serializer.fromJson<int?>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'evolutionChainId': serializer.toJson<int?>(evolutionChainId),
      'evolvesFromSpeciesId': serializer.toJson<int?>(evolvesFromSpeciesId),
      'sortOrder': serializer.toJson<int?>(sortOrder),
    };
  }

  SpeciesRow copyWith({
    int? id,
    String? name,
    Value<int?> evolutionChainId = const Value.absent(),
    Value<int?> evolvesFromSpeciesId = const Value.absent(),
    Value<int?> sortOrder = const Value.absent(),
  }) => SpeciesRow(
    id: id ?? this.id,
    name: name ?? this.name,
    evolutionChainId: evolutionChainId.present
        ? evolutionChainId.value
        : this.evolutionChainId,
    evolvesFromSpeciesId: evolvesFromSpeciesId.present
        ? evolvesFromSpeciesId.value
        : this.evolvesFromSpeciesId,
    sortOrder: sortOrder.present ? sortOrder.value : this.sortOrder,
  );
  SpeciesRow copyWithCompanion(SpeciesEntriesCompanion data) {
    return SpeciesRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      evolutionChainId: data.evolutionChainId.present
          ? data.evolutionChainId.value
          : this.evolutionChainId,
      evolvesFromSpeciesId: data.evolvesFromSpeciesId.present
          ? data.evolvesFromSpeciesId.value
          : this.evolvesFromSpeciesId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpeciesRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('evolutionChainId: $evolutionChainId, ')
          ..write('evolvesFromSpeciesId: $evolvesFromSpeciesId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, evolutionChainId, evolvesFromSpeciesId, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpeciesRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.evolutionChainId == this.evolutionChainId &&
          other.evolvesFromSpeciesId == this.evolvesFromSpeciesId &&
          other.sortOrder == this.sortOrder);
}

class SpeciesEntriesCompanion extends UpdateCompanion<SpeciesRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> evolutionChainId;
  final Value<int?> evolvesFromSpeciesId;
  final Value<int?> sortOrder;
  const SpeciesEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.evolutionChainId = const Value.absent(),
    this.evolvesFromSpeciesId = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  SpeciesEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.evolutionChainId = const Value.absent(),
    this.evolvesFromSpeciesId = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : name = Value(name);
  static Insertable<SpeciesRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? evolutionChainId,
    Expression<int>? evolvesFromSpeciesId,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (evolutionChainId != null) 'evolution_chain_id': evolutionChainId,
      if (evolvesFromSpeciesId != null)
        'evolves_from_species_id': evolvesFromSpeciesId,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  SpeciesEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? evolutionChainId,
    Value<int?>? evolvesFromSpeciesId,
    Value<int?>? sortOrder,
  }) {
    return SpeciesEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      evolutionChainId: evolutionChainId ?? this.evolutionChainId,
      evolvesFromSpeciesId: evolvesFromSpeciesId ?? this.evolvesFromSpeciesId,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (evolutionChainId.present) {
      map['evolution_chain_id'] = Variable<int>(evolutionChainId.value);
    }
    if (evolvesFromSpeciesId.present) {
      map['evolves_from_species_id'] = Variable<int>(
        evolvesFromSpeciesId.value,
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpeciesEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('evolutionChainId: $evolutionChainId, ')
          ..write('evolvesFromSpeciesId: $evolvesFromSpeciesId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $EvolutionEntriesTable extends EvolutionEntries
    with TableInfo<$EvolutionEntriesTable, EvolutionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EvolutionEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speciesIdMeta = const VerificationMeta(
    'speciesId',
  );
  @override
  late final GeneratedColumn<int> speciesId = GeneratedColumn<int>(
    'species_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_species (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _triggerMeta = const VerificationMeta(
    'trigger',
  );
  @override
  late final GeneratedColumn<String> trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minLevelMeta = const VerificationMeta(
    'minLevel',
  );
  @override
  late final GeneratedColumn<int> minLevel = GeneratedColumn<int>(
    'min_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heldItemMeta = const VerificationMeta(
    'heldItem',
  );
  @override
  late final GeneratedColumn<String> heldItem = GeneratedColumn<String>(
    'held_item',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _knownMoveMeta = const VerificationMeta(
    'knownMove',
  );
  @override
  late final GeneratedColumn<String> knownMove = GeneratedColumn<String>(
    'known_move',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _knownMoveTypeMeta = const VerificationMeta(
    'knownMoveType',
  );
  @override
  late final GeneratedColumn<String> knownMoveType = GeneratedColumn<String>(
    'known_move_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minHappinessMeta = const VerificationMeta(
    'minHappiness',
  );
  @override
  late final GeneratedColumn<int> minHappiness = GeneratedColumn<int>(
    'min_happiness',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minAffectionMeta = const VerificationMeta(
    'minAffection',
  );
  @override
  late final GeneratedColumn<int> minAffection = GeneratedColumn<int>(
    'min_affection',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minBeautyMeta = const VerificationMeta(
    'minBeauty',
  );
  @override
  late final GeneratedColumn<int> minBeauty = GeneratedColumn<int>(
    'min_beauty',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeOfDayMeta = const VerificationMeta(
    'timeOfDay',
  );
  @override
  late final GeneratedColumn<String> timeOfDay = GeneratedColumn<String>(
    'time_of_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderIdMeta = const VerificationMeta(
    'genderId',
  );
  @override
  late final GeneratedColumn<int> genderId = GeneratedColumn<int>(
    'gender_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _needsOverworldRainMeta =
      const VerificationMeta('needsOverworldRain');
  @override
  late final GeneratedColumn<bool> needsOverworldRain = GeneratedColumn<bool>(
    'needs_overworld_rain',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_overworld_rain" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _turnUpsideDownMeta = const VerificationMeta(
    'turnUpsideDown',
  );
  @override
  late final GeneratedColumn<bool> turnUpsideDown = GeneratedColumn<bool>(
    'turn_upside_down',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("turn_upside_down" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _relativePhysicalStatsMeta =
      const VerificationMeta('relativePhysicalStats');
  @override
  late final GeneratedColumn<int> relativePhysicalStats = GeneratedColumn<int>(
    'relative_physical_stats',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    speciesId,
    trigger,
    minLevel,
    item,
    heldItem,
    knownMove,
    knownMoveType,
    location,
    minHappiness,
    minAffection,
    minBeauty,
    timeOfDay,
    genderId,
    needsOverworldRain,
    turnUpsideDown,
    relativePhysicalStats,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'evolution';
  @override
  VerificationContext validateIntegrity(
    Insertable<EvolutionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('species_id')) {
      context.handle(
        _speciesIdMeta,
        speciesId.isAcceptableOrUnknown(data['species_id']!, _speciesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesIdMeta);
    }
    if (data.containsKey('trigger')) {
      context.handle(
        _triggerMeta,
        trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta),
      );
    } else if (isInserting) {
      context.missing(_triggerMeta);
    }
    if (data.containsKey('min_level')) {
      context.handle(
        _minLevelMeta,
        minLevel.isAcceptableOrUnknown(data['min_level']!, _minLevelMeta),
      );
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    }
    if (data.containsKey('held_item')) {
      context.handle(
        _heldItemMeta,
        heldItem.isAcceptableOrUnknown(data['held_item']!, _heldItemMeta),
      );
    }
    if (data.containsKey('known_move')) {
      context.handle(
        _knownMoveMeta,
        knownMove.isAcceptableOrUnknown(data['known_move']!, _knownMoveMeta),
      );
    }
    if (data.containsKey('known_move_type')) {
      context.handle(
        _knownMoveTypeMeta,
        knownMoveType.isAcceptableOrUnknown(
          data['known_move_type']!,
          _knownMoveTypeMeta,
        ),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('min_happiness')) {
      context.handle(
        _minHappinessMeta,
        minHappiness.isAcceptableOrUnknown(
          data['min_happiness']!,
          _minHappinessMeta,
        ),
      );
    }
    if (data.containsKey('min_affection')) {
      context.handle(
        _minAffectionMeta,
        minAffection.isAcceptableOrUnknown(
          data['min_affection']!,
          _minAffectionMeta,
        ),
      );
    }
    if (data.containsKey('min_beauty')) {
      context.handle(
        _minBeautyMeta,
        minBeauty.isAcceptableOrUnknown(data['min_beauty']!, _minBeautyMeta),
      );
    }
    if (data.containsKey('time_of_day')) {
      context.handle(
        _timeOfDayMeta,
        timeOfDay.isAcceptableOrUnknown(data['time_of_day']!, _timeOfDayMeta),
      );
    }
    if (data.containsKey('gender_id')) {
      context.handle(
        _genderIdMeta,
        genderId.isAcceptableOrUnknown(data['gender_id']!, _genderIdMeta),
      );
    }
    if (data.containsKey('needs_overworld_rain')) {
      context.handle(
        _needsOverworldRainMeta,
        needsOverworldRain.isAcceptableOrUnknown(
          data['needs_overworld_rain']!,
          _needsOverworldRainMeta,
        ),
      );
    }
    if (data.containsKey('turn_upside_down')) {
      context.handle(
        _turnUpsideDownMeta,
        turnUpsideDown.isAcceptableOrUnknown(
          data['turn_upside_down']!,
          _turnUpsideDownMeta,
        ),
      );
    }
    if (data.containsKey('relative_physical_stats')) {
      context.handle(
        _relativePhysicalStatsMeta,
        relativePhysicalStats.isAcceptableOrUnknown(
          data['relative_physical_stats']!,
          _relativePhysicalStatsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EvolutionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EvolutionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      speciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}species_id'],
      )!,
      trigger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger'],
      )!,
      minLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_level'],
      ),
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      ),
      heldItem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}held_item'],
      ),
      knownMove: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}known_move'],
      ),
      knownMoveType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}known_move_type'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      minHappiness: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_happiness'],
      ),
      minAffection: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_affection'],
      ),
      minBeauty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_beauty'],
      ),
      timeOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_of_day'],
      ),
      genderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gender_id'],
      ),
      needsOverworldRain: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_overworld_rain'],
      )!,
      turnUpsideDown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}turn_upside_down'],
      )!,
      relativePhysicalStats: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relative_physical_stats'],
      ),
    );
  }

  @override
  $EvolutionEntriesTable createAlias(String alias) {
    return $EvolutionEntriesTable(attachedDatabase, alias);
  }
}

class EvolutionRow extends DataClass implements Insertable<EvolutionRow> {
  /// Id de `pokemonevolution` en PokeAPI.
  final int id;
  final int speciesId;

  /// `level-up`, `use-item`, `trade`…
  final String trigger;
  final int? minLevel;
  final String? item;
  final String? heldItem;
  final String? knownMove;
  final String? knownMoveType;
  final String? location;
  final int? minHappiness;
  final int? minAffection;
  final int? minBeauty;

  /// `day` o `night`; nulo si no importa la hora.
  final String? timeOfDay;

  /// 1 = hembra, 2 = macho.
  final int? genderId;
  final bool needsOverworldRain;
  final bool turnUpsideDown;

  /// Tyrogue: 1 ataque > defensa, -1 ataque < defensa, 0 iguales.
  final int? relativePhysicalStats;
  const EvolutionRow({
    required this.id,
    required this.speciesId,
    required this.trigger,
    this.minLevel,
    this.item,
    this.heldItem,
    this.knownMove,
    this.knownMoveType,
    this.location,
    this.minHappiness,
    this.minAffection,
    this.minBeauty,
    this.timeOfDay,
    this.genderId,
    required this.needsOverworldRain,
    required this.turnUpsideDown,
    this.relativePhysicalStats,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['species_id'] = Variable<int>(speciesId);
    map['trigger'] = Variable<String>(trigger);
    if (!nullToAbsent || minLevel != null) {
      map['min_level'] = Variable<int>(minLevel);
    }
    if (!nullToAbsent || item != null) {
      map['item'] = Variable<String>(item);
    }
    if (!nullToAbsent || heldItem != null) {
      map['held_item'] = Variable<String>(heldItem);
    }
    if (!nullToAbsent || knownMove != null) {
      map['known_move'] = Variable<String>(knownMove);
    }
    if (!nullToAbsent || knownMoveType != null) {
      map['known_move_type'] = Variable<String>(knownMoveType);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || minHappiness != null) {
      map['min_happiness'] = Variable<int>(minHappiness);
    }
    if (!nullToAbsent || minAffection != null) {
      map['min_affection'] = Variable<int>(minAffection);
    }
    if (!nullToAbsent || minBeauty != null) {
      map['min_beauty'] = Variable<int>(minBeauty);
    }
    if (!nullToAbsent || timeOfDay != null) {
      map['time_of_day'] = Variable<String>(timeOfDay);
    }
    if (!nullToAbsent || genderId != null) {
      map['gender_id'] = Variable<int>(genderId);
    }
    map['needs_overworld_rain'] = Variable<bool>(needsOverworldRain);
    map['turn_upside_down'] = Variable<bool>(turnUpsideDown);
    if (!nullToAbsent || relativePhysicalStats != null) {
      map['relative_physical_stats'] = Variable<int>(relativePhysicalStats);
    }
    return map;
  }

  EvolutionEntriesCompanion toCompanion(bool nullToAbsent) {
    return EvolutionEntriesCompanion(
      id: Value(id),
      speciesId: Value(speciesId),
      trigger: Value(trigger),
      minLevel: minLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(minLevel),
      item: item == null && nullToAbsent ? const Value.absent() : Value(item),
      heldItem: heldItem == null && nullToAbsent
          ? const Value.absent()
          : Value(heldItem),
      knownMove: knownMove == null && nullToAbsent
          ? const Value.absent()
          : Value(knownMove),
      knownMoveType: knownMoveType == null && nullToAbsent
          ? const Value.absent()
          : Value(knownMoveType),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      minHappiness: minHappiness == null && nullToAbsent
          ? const Value.absent()
          : Value(minHappiness),
      minAffection: minAffection == null && nullToAbsent
          ? const Value.absent()
          : Value(minAffection),
      minBeauty: minBeauty == null && nullToAbsent
          ? const Value.absent()
          : Value(minBeauty),
      timeOfDay: timeOfDay == null && nullToAbsent
          ? const Value.absent()
          : Value(timeOfDay),
      genderId: genderId == null && nullToAbsent
          ? const Value.absent()
          : Value(genderId),
      needsOverworldRain: Value(needsOverworldRain),
      turnUpsideDown: Value(turnUpsideDown),
      relativePhysicalStats: relativePhysicalStats == null && nullToAbsent
          ? const Value.absent()
          : Value(relativePhysicalStats),
    );
  }

  factory EvolutionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EvolutionRow(
      id: serializer.fromJson<int>(json['id']),
      speciesId: serializer.fromJson<int>(json['speciesId']),
      trigger: serializer.fromJson<String>(json['trigger']),
      minLevel: serializer.fromJson<int?>(json['minLevel']),
      item: serializer.fromJson<String?>(json['item']),
      heldItem: serializer.fromJson<String?>(json['heldItem']),
      knownMove: serializer.fromJson<String?>(json['knownMove']),
      knownMoveType: serializer.fromJson<String?>(json['knownMoveType']),
      location: serializer.fromJson<String?>(json['location']),
      minHappiness: serializer.fromJson<int?>(json['minHappiness']),
      minAffection: serializer.fromJson<int?>(json['minAffection']),
      minBeauty: serializer.fromJson<int?>(json['minBeauty']),
      timeOfDay: serializer.fromJson<String?>(json['timeOfDay']),
      genderId: serializer.fromJson<int?>(json['genderId']),
      needsOverworldRain: serializer.fromJson<bool>(json['needsOverworldRain']),
      turnUpsideDown: serializer.fromJson<bool>(json['turnUpsideDown']),
      relativePhysicalStats: serializer.fromJson<int?>(
        json['relativePhysicalStats'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'speciesId': serializer.toJson<int>(speciesId),
      'trigger': serializer.toJson<String>(trigger),
      'minLevel': serializer.toJson<int?>(minLevel),
      'item': serializer.toJson<String?>(item),
      'heldItem': serializer.toJson<String?>(heldItem),
      'knownMove': serializer.toJson<String?>(knownMove),
      'knownMoveType': serializer.toJson<String?>(knownMoveType),
      'location': serializer.toJson<String?>(location),
      'minHappiness': serializer.toJson<int?>(minHappiness),
      'minAffection': serializer.toJson<int?>(minAffection),
      'minBeauty': serializer.toJson<int?>(minBeauty),
      'timeOfDay': serializer.toJson<String?>(timeOfDay),
      'genderId': serializer.toJson<int?>(genderId),
      'needsOverworldRain': serializer.toJson<bool>(needsOverworldRain),
      'turnUpsideDown': serializer.toJson<bool>(turnUpsideDown),
      'relativePhysicalStats': serializer.toJson<int?>(relativePhysicalStats),
    };
  }

  EvolutionRow copyWith({
    int? id,
    int? speciesId,
    String? trigger,
    Value<int?> minLevel = const Value.absent(),
    Value<String?> item = const Value.absent(),
    Value<String?> heldItem = const Value.absent(),
    Value<String?> knownMove = const Value.absent(),
    Value<String?> knownMoveType = const Value.absent(),
    Value<String?> location = const Value.absent(),
    Value<int?> minHappiness = const Value.absent(),
    Value<int?> minAffection = const Value.absent(),
    Value<int?> minBeauty = const Value.absent(),
    Value<String?> timeOfDay = const Value.absent(),
    Value<int?> genderId = const Value.absent(),
    bool? needsOverworldRain,
    bool? turnUpsideDown,
    Value<int?> relativePhysicalStats = const Value.absent(),
  }) => EvolutionRow(
    id: id ?? this.id,
    speciesId: speciesId ?? this.speciesId,
    trigger: trigger ?? this.trigger,
    minLevel: minLevel.present ? minLevel.value : this.minLevel,
    item: item.present ? item.value : this.item,
    heldItem: heldItem.present ? heldItem.value : this.heldItem,
    knownMove: knownMove.present ? knownMove.value : this.knownMove,
    knownMoveType: knownMoveType.present
        ? knownMoveType.value
        : this.knownMoveType,
    location: location.present ? location.value : this.location,
    minHappiness: minHappiness.present ? minHappiness.value : this.minHappiness,
    minAffection: minAffection.present ? minAffection.value : this.minAffection,
    minBeauty: minBeauty.present ? minBeauty.value : this.minBeauty,
    timeOfDay: timeOfDay.present ? timeOfDay.value : this.timeOfDay,
    genderId: genderId.present ? genderId.value : this.genderId,
    needsOverworldRain: needsOverworldRain ?? this.needsOverworldRain,
    turnUpsideDown: turnUpsideDown ?? this.turnUpsideDown,
    relativePhysicalStats: relativePhysicalStats.present
        ? relativePhysicalStats.value
        : this.relativePhysicalStats,
  );
  EvolutionRow copyWithCompanion(EvolutionEntriesCompanion data) {
    return EvolutionRow(
      id: data.id.present ? data.id.value : this.id,
      speciesId: data.speciesId.present ? data.speciesId.value : this.speciesId,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      minLevel: data.minLevel.present ? data.minLevel.value : this.minLevel,
      item: data.item.present ? data.item.value : this.item,
      heldItem: data.heldItem.present ? data.heldItem.value : this.heldItem,
      knownMove: data.knownMove.present ? data.knownMove.value : this.knownMove,
      knownMoveType: data.knownMoveType.present
          ? data.knownMoveType.value
          : this.knownMoveType,
      location: data.location.present ? data.location.value : this.location,
      minHappiness: data.minHappiness.present
          ? data.minHappiness.value
          : this.minHappiness,
      minAffection: data.minAffection.present
          ? data.minAffection.value
          : this.minAffection,
      minBeauty: data.minBeauty.present ? data.minBeauty.value : this.minBeauty,
      timeOfDay: data.timeOfDay.present ? data.timeOfDay.value : this.timeOfDay,
      genderId: data.genderId.present ? data.genderId.value : this.genderId,
      needsOverworldRain: data.needsOverworldRain.present
          ? data.needsOverworldRain.value
          : this.needsOverworldRain,
      turnUpsideDown: data.turnUpsideDown.present
          ? data.turnUpsideDown.value
          : this.turnUpsideDown,
      relativePhysicalStats: data.relativePhysicalStats.present
          ? data.relativePhysicalStats.value
          : this.relativePhysicalStats,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EvolutionRow(')
          ..write('id: $id, ')
          ..write('speciesId: $speciesId, ')
          ..write('trigger: $trigger, ')
          ..write('minLevel: $minLevel, ')
          ..write('item: $item, ')
          ..write('heldItem: $heldItem, ')
          ..write('knownMove: $knownMove, ')
          ..write('knownMoveType: $knownMoveType, ')
          ..write('location: $location, ')
          ..write('minHappiness: $minHappiness, ')
          ..write('minAffection: $minAffection, ')
          ..write('minBeauty: $minBeauty, ')
          ..write('timeOfDay: $timeOfDay, ')
          ..write('genderId: $genderId, ')
          ..write('needsOverworldRain: $needsOverworldRain, ')
          ..write('turnUpsideDown: $turnUpsideDown, ')
          ..write('relativePhysicalStats: $relativePhysicalStats')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    speciesId,
    trigger,
    minLevel,
    item,
    heldItem,
    knownMove,
    knownMoveType,
    location,
    minHappiness,
    minAffection,
    minBeauty,
    timeOfDay,
    genderId,
    needsOverworldRain,
    turnUpsideDown,
    relativePhysicalStats,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EvolutionRow &&
          other.id == this.id &&
          other.speciesId == this.speciesId &&
          other.trigger == this.trigger &&
          other.minLevel == this.minLevel &&
          other.item == this.item &&
          other.heldItem == this.heldItem &&
          other.knownMove == this.knownMove &&
          other.knownMoveType == this.knownMoveType &&
          other.location == this.location &&
          other.minHappiness == this.minHappiness &&
          other.minAffection == this.minAffection &&
          other.minBeauty == this.minBeauty &&
          other.timeOfDay == this.timeOfDay &&
          other.genderId == this.genderId &&
          other.needsOverworldRain == this.needsOverworldRain &&
          other.turnUpsideDown == this.turnUpsideDown &&
          other.relativePhysicalStats == this.relativePhysicalStats);
}

class EvolutionEntriesCompanion extends UpdateCompanion<EvolutionRow> {
  final Value<int> id;
  final Value<int> speciesId;
  final Value<String> trigger;
  final Value<int?> minLevel;
  final Value<String?> item;
  final Value<String?> heldItem;
  final Value<String?> knownMove;
  final Value<String?> knownMoveType;
  final Value<String?> location;
  final Value<int?> minHappiness;
  final Value<int?> minAffection;
  final Value<int?> minBeauty;
  final Value<String?> timeOfDay;
  final Value<int?> genderId;
  final Value<bool> needsOverworldRain;
  final Value<bool> turnUpsideDown;
  final Value<int?> relativePhysicalStats;
  const EvolutionEntriesCompanion({
    this.id = const Value.absent(),
    this.speciesId = const Value.absent(),
    this.trigger = const Value.absent(),
    this.minLevel = const Value.absent(),
    this.item = const Value.absent(),
    this.heldItem = const Value.absent(),
    this.knownMove = const Value.absent(),
    this.knownMoveType = const Value.absent(),
    this.location = const Value.absent(),
    this.minHappiness = const Value.absent(),
    this.minAffection = const Value.absent(),
    this.minBeauty = const Value.absent(),
    this.timeOfDay = const Value.absent(),
    this.genderId = const Value.absent(),
    this.needsOverworldRain = const Value.absent(),
    this.turnUpsideDown = const Value.absent(),
    this.relativePhysicalStats = const Value.absent(),
  });
  EvolutionEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int speciesId,
    required String trigger,
    this.minLevel = const Value.absent(),
    this.item = const Value.absent(),
    this.heldItem = const Value.absent(),
    this.knownMove = const Value.absent(),
    this.knownMoveType = const Value.absent(),
    this.location = const Value.absent(),
    this.minHappiness = const Value.absent(),
    this.minAffection = const Value.absent(),
    this.minBeauty = const Value.absent(),
    this.timeOfDay = const Value.absent(),
    this.genderId = const Value.absent(),
    this.needsOverworldRain = const Value.absent(),
    this.turnUpsideDown = const Value.absent(),
    this.relativePhysicalStats = const Value.absent(),
  }) : speciesId = Value(speciesId),
       trigger = Value(trigger);
  static Insertable<EvolutionRow> custom({
    Expression<int>? id,
    Expression<int>? speciesId,
    Expression<String>? trigger,
    Expression<int>? minLevel,
    Expression<String>? item,
    Expression<String>? heldItem,
    Expression<String>? knownMove,
    Expression<String>? knownMoveType,
    Expression<String>? location,
    Expression<int>? minHappiness,
    Expression<int>? minAffection,
    Expression<int>? minBeauty,
    Expression<String>? timeOfDay,
    Expression<int>? genderId,
    Expression<bool>? needsOverworldRain,
    Expression<bool>? turnUpsideDown,
    Expression<int>? relativePhysicalStats,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (speciesId != null) 'species_id': speciesId,
      if (trigger != null) 'trigger': trigger,
      if (minLevel != null) 'min_level': minLevel,
      if (item != null) 'item': item,
      if (heldItem != null) 'held_item': heldItem,
      if (knownMove != null) 'known_move': knownMove,
      if (knownMoveType != null) 'known_move_type': knownMoveType,
      if (location != null) 'location': location,
      if (minHappiness != null) 'min_happiness': minHappiness,
      if (minAffection != null) 'min_affection': minAffection,
      if (minBeauty != null) 'min_beauty': minBeauty,
      if (timeOfDay != null) 'time_of_day': timeOfDay,
      if (genderId != null) 'gender_id': genderId,
      if (needsOverworldRain != null)
        'needs_overworld_rain': needsOverworldRain,
      if (turnUpsideDown != null) 'turn_upside_down': turnUpsideDown,
      if (relativePhysicalStats != null)
        'relative_physical_stats': relativePhysicalStats,
    });
  }

  EvolutionEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? speciesId,
    Value<String>? trigger,
    Value<int?>? minLevel,
    Value<String?>? item,
    Value<String?>? heldItem,
    Value<String?>? knownMove,
    Value<String?>? knownMoveType,
    Value<String?>? location,
    Value<int?>? minHappiness,
    Value<int?>? minAffection,
    Value<int?>? minBeauty,
    Value<String?>? timeOfDay,
    Value<int?>? genderId,
    Value<bool>? needsOverworldRain,
    Value<bool>? turnUpsideDown,
    Value<int?>? relativePhysicalStats,
  }) {
    return EvolutionEntriesCompanion(
      id: id ?? this.id,
      speciesId: speciesId ?? this.speciesId,
      trigger: trigger ?? this.trigger,
      minLevel: minLevel ?? this.minLevel,
      item: item ?? this.item,
      heldItem: heldItem ?? this.heldItem,
      knownMove: knownMove ?? this.knownMove,
      knownMoveType: knownMoveType ?? this.knownMoveType,
      location: location ?? this.location,
      minHappiness: minHappiness ?? this.minHappiness,
      minAffection: minAffection ?? this.minAffection,
      minBeauty: minBeauty ?? this.minBeauty,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      genderId: genderId ?? this.genderId,
      needsOverworldRain: needsOverworldRain ?? this.needsOverworldRain,
      turnUpsideDown: turnUpsideDown ?? this.turnUpsideDown,
      relativePhysicalStats:
          relativePhysicalStats ?? this.relativePhysicalStats,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (speciesId.present) {
      map['species_id'] = Variable<int>(speciesId.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(trigger.value);
    }
    if (minLevel.present) {
      map['min_level'] = Variable<int>(minLevel.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (heldItem.present) {
      map['held_item'] = Variable<String>(heldItem.value);
    }
    if (knownMove.present) {
      map['known_move'] = Variable<String>(knownMove.value);
    }
    if (knownMoveType.present) {
      map['known_move_type'] = Variable<String>(knownMoveType.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (minHappiness.present) {
      map['min_happiness'] = Variable<int>(minHappiness.value);
    }
    if (minAffection.present) {
      map['min_affection'] = Variable<int>(minAffection.value);
    }
    if (minBeauty.present) {
      map['min_beauty'] = Variable<int>(minBeauty.value);
    }
    if (timeOfDay.present) {
      map['time_of_day'] = Variable<String>(timeOfDay.value);
    }
    if (genderId.present) {
      map['gender_id'] = Variable<int>(genderId.value);
    }
    if (needsOverworldRain.present) {
      map['needs_overworld_rain'] = Variable<bool>(needsOverworldRain.value);
    }
    if (turnUpsideDown.present) {
      map['turn_upside_down'] = Variable<bool>(turnUpsideDown.value);
    }
    if (relativePhysicalStats.present) {
      map['relative_physical_stats'] = Variable<int>(
        relativePhysicalStats.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EvolutionEntriesCompanion(')
          ..write('id: $id, ')
          ..write('speciesId: $speciesId, ')
          ..write('trigger: $trigger, ')
          ..write('minLevel: $minLevel, ')
          ..write('item: $item, ')
          ..write('heldItem: $heldItem, ')
          ..write('knownMove: $knownMove, ')
          ..write('knownMoveType: $knownMoveType, ')
          ..write('location: $location, ')
          ..write('minHappiness: $minHappiness, ')
          ..write('minAffection: $minAffection, ')
          ..write('minBeauty: $minBeauty, ')
          ..write('timeOfDay: $timeOfDay, ')
          ..write('genderId: $genderId, ')
          ..write('needsOverworldRain: $needsOverworldRain, ')
          ..write('turnUpsideDown: $turnUpsideDown, ')
          ..write('relativePhysicalStats: $relativePhysicalStats')
          ..write(')'))
        .toString();
  }
}

class $EggGroupEntriesTable extends EggGroupEntries
    with TableInfo<$EggGroupEntriesTable, EggGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EggGroupEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'egg_group';
  @override
  VerificationContext validateIntegrity(
    Insertable<EggGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EggGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EggGroupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $EggGroupEntriesTable createAlias(String alias) {
    return $EggGroupEntriesTable(attachedDatabase, alias);
  }
}

class EggGroupRow extends DataClass implements Insertable<EggGroupRow> {
  final int id;
  final String name;
  const EggGroupRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  EggGroupEntriesCompanion toCompanion(bool nullToAbsent) {
    return EggGroupEntriesCompanion(id: Value(id), name: Value(name));
  }

  factory EggGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EggGroupRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  EggGroupRow copyWith({int? id, String? name}) =>
      EggGroupRow(id: id ?? this.id, name: name ?? this.name);
  EggGroupRow copyWithCompanion(EggGroupEntriesCompanion data) {
    return EggGroupRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EggGroupRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EggGroupRow && other.id == this.id && other.name == this.name);
}

class EggGroupEntriesCompanion extends UpdateCompanion<EggGroupRow> {
  final Value<int> id;
  final Value<String> name;
  const EggGroupEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  EggGroupEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<EggGroupRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  EggGroupEntriesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return EggGroupEntriesCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EggGroupEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $SpeciesEggGroupEntriesTable extends SpeciesEggGroupEntries
    with TableInfo<$SpeciesEggGroupEntriesTable, SpeciesEggGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpeciesEggGroupEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _speciesIdMeta = const VerificationMeta(
    'speciesId',
  );
  @override
  late final GeneratedColumn<int> speciesId = GeneratedColumn<int>(
    'species_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_species (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _eggGroupIdMeta = const VerificationMeta(
    'eggGroupId',
  );
  @override
  late final GeneratedColumn<int> eggGroupId = GeneratedColumn<int>(
    'egg_group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES egg_group (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [speciesId, eggGroupId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'species_egg_group';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpeciesEggGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('species_id')) {
      context.handle(
        _speciesIdMeta,
        speciesId.isAcceptableOrUnknown(data['species_id']!, _speciesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesIdMeta);
    }
    if (data.containsKey('egg_group_id')) {
      context.handle(
        _eggGroupIdMeta,
        eggGroupId.isAcceptableOrUnknown(
          data['egg_group_id']!,
          _eggGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_eggGroupIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {speciesId, eggGroupId};
  @override
  SpeciesEggGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpeciesEggGroupRow(
      speciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}species_id'],
      )!,
      eggGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}egg_group_id'],
      )!,
    );
  }

  @override
  $SpeciesEggGroupEntriesTable createAlias(String alias) {
    return $SpeciesEggGroupEntriesTable(attachedDatabase, alias);
  }
}

class SpeciesEggGroupRow extends DataClass
    implements Insertable<SpeciesEggGroupRow> {
  final int speciesId;
  final int eggGroupId;
  const SpeciesEggGroupRow({required this.speciesId, required this.eggGroupId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['species_id'] = Variable<int>(speciesId);
    map['egg_group_id'] = Variable<int>(eggGroupId);
    return map;
  }

  SpeciesEggGroupEntriesCompanion toCompanion(bool nullToAbsent) {
    return SpeciesEggGroupEntriesCompanion(
      speciesId: Value(speciesId),
      eggGroupId: Value(eggGroupId),
    );
  }

  factory SpeciesEggGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpeciesEggGroupRow(
      speciesId: serializer.fromJson<int>(json['speciesId']),
      eggGroupId: serializer.fromJson<int>(json['eggGroupId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'speciesId': serializer.toJson<int>(speciesId),
      'eggGroupId': serializer.toJson<int>(eggGroupId),
    };
  }

  SpeciesEggGroupRow copyWith({int? speciesId, int? eggGroupId}) =>
      SpeciesEggGroupRow(
        speciesId: speciesId ?? this.speciesId,
        eggGroupId: eggGroupId ?? this.eggGroupId,
      );
  SpeciesEggGroupRow copyWithCompanion(SpeciesEggGroupEntriesCompanion data) {
    return SpeciesEggGroupRow(
      speciesId: data.speciesId.present ? data.speciesId.value : this.speciesId,
      eggGroupId: data.eggGroupId.present
          ? data.eggGroupId.value
          : this.eggGroupId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpeciesEggGroupRow(')
          ..write('speciesId: $speciesId, ')
          ..write('eggGroupId: $eggGroupId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(speciesId, eggGroupId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpeciesEggGroupRow &&
          other.speciesId == this.speciesId &&
          other.eggGroupId == this.eggGroupId);
}

class SpeciesEggGroupEntriesCompanion
    extends UpdateCompanion<SpeciesEggGroupRow> {
  final Value<int> speciesId;
  final Value<int> eggGroupId;
  final Value<int> rowid;
  const SpeciesEggGroupEntriesCompanion({
    this.speciesId = const Value.absent(),
    this.eggGroupId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpeciesEggGroupEntriesCompanion.insert({
    required int speciesId,
    required int eggGroupId,
    this.rowid = const Value.absent(),
  }) : speciesId = Value(speciesId),
       eggGroupId = Value(eggGroupId);
  static Insertable<SpeciesEggGroupRow> custom({
    Expression<int>? speciesId,
    Expression<int>? eggGroupId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (speciesId != null) 'species_id': speciesId,
      if (eggGroupId != null) 'egg_group_id': eggGroupId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpeciesEggGroupEntriesCompanion copyWith({
    Value<int>? speciesId,
    Value<int>? eggGroupId,
    Value<int>? rowid,
  }) {
    return SpeciesEggGroupEntriesCompanion(
      speciesId: speciesId ?? this.speciesId,
      eggGroupId: eggGroupId ?? this.eggGroupId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (speciesId.present) {
      map['species_id'] = Variable<int>(speciesId.value);
    }
    if (eggGroupId.present) {
      map['egg_group_id'] = Variable<int>(eggGroupId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpeciesEggGroupEntriesCompanion(')
          ..write('speciesId: $speciesId, ')
          ..write('eggGroupId: $eggGroupId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PokemonFormEntriesTable extends PokemonFormEntries
    with TableInfo<$PokemonFormEntriesTable, PokemonFormRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonFormEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formNameMeta = const VerificationMeta(
    'formName',
  );
  @override
  late final GeneratedColumn<String> formName = GeneratedColumn<String>(
    'form_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isMegaMeta = const VerificationMeta('isMega');
  @override
  late final GeneratedColumn<bool> isMega = GeneratedColumn<bool>(
    'is_mega',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_mega" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isBattleOnlyMeta = const VerificationMeta(
    'isBattleOnly',
  );
  @override
  late final GeneratedColumn<bool> isBattleOnly = GeneratedColumn<bool>(
    'is_battle_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_battle_only" IN (0, 1))',
    ),
  );
  static const VerificationMeta _spriteUrlMeta = const VerificationMeta(
    'spriteUrl',
  );
  @override
  late final GeneratedColumn<String> spriteUrl = GeneratedColumn<String>(
    'sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pokemonId,
    name,
    formName,
    isDefault,
    isMega,
    isBattleOnly,
    spriteUrl,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_form';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonFormRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pokemonIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('form_name')) {
      context.handle(
        _formNameMeta,
        formName.isAcceptableOrUnknown(data['form_name']!, _formNameMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    } else if (isInserting) {
      context.missing(_isDefaultMeta);
    }
    if (data.containsKey('is_mega')) {
      context.handle(
        _isMegaMeta,
        isMega.isAcceptableOrUnknown(data['is_mega']!, _isMegaMeta),
      );
    } else if (isInserting) {
      context.missing(_isMegaMeta);
    }
    if (data.containsKey('is_battle_only')) {
      context.handle(
        _isBattleOnlyMeta,
        isBattleOnly.isAcceptableOrUnknown(
          data['is_battle_only']!,
          _isBattleOnlyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isBattleOnlyMeta);
    }
    if (data.containsKey('sprite_url')) {
      context.handle(
        _spriteUrlMeta,
        spriteUrl.isAcceptableOrUnknown(data['sprite_url']!, _spriteUrlMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PokemonFormRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonFormRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      formName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_name'],
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      isMega: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_mega'],
      )!,
      isBattleOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_battle_only'],
      )!,
      spriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sprite_url'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $PokemonFormEntriesTable createAlias(String alias) {
    return $PokemonFormEntriesTable(attachedDatabase, alias);
  }
}

class PokemonFormRow extends DataClass implements Insertable<PokemonFormRow> {
  final int id;
  final int pokemonId;
  final String name;

  /// Nulo en la forma por defecto.
  final String? formName;
  final bool isDefault;
  final bool isMega;
  final bool isBattleOnly;

  /// Imagen de la forma (v4). Nula si PokeAPI no la tiene.
  final String? spriteUrl;

  /// Posición en la lista de formas, tal como llega de PokeAPI.
  final int sortOrder;
  const PokemonFormRow({
    required this.id,
    required this.pokemonId,
    required this.name,
    this.formName,
    required this.isDefault,
    required this.isMega,
    required this.isBattleOnly,
    this.spriteUrl,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || formName != null) {
      map['form_name'] = Variable<String>(formName);
    }
    map['is_default'] = Variable<bool>(isDefault);
    map['is_mega'] = Variable<bool>(isMega);
    map['is_battle_only'] = Variable<bool>(isBattleOnly);
    if (!nullToAbsent || spriteUrl != null) {
      map['sprite_url'] = Variable<String>(spriteUrl);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  PokemonFormEntriesCompanion toCompanion(bool nullToAbsent) {
    return PokemonFormEntriesCompanion(
      id: Value(id),
      pokemonId: Value(pokemonId),
      name: Value(name),
      formName: formName == null && nullToAbsent
          ? const Value.absent()
          : Value(formName),
      isDefault: Value(isDefault),
      isMega: Value(isMega),
      isBattleOnly: Value(isBattleOnly),
      spriteUrl: spriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(spriteUrl),
      sortOrder: Value(sortOrder),
    );
  }

  factory PokemonFormRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonFormRow(
      id: serializer.fromJson<int>(json['id']),
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      name: serializer.fromJson<String>(json['name']),
      formName: serializer.fromJson<String?>(json['formName']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      isMega: serializer.fromJson<bool>(json['isMega']),
      isBattleOnly: serializer.fromJson<bool>(json['isBattleOnly']),
      spriteUrl: serializer.fromJson<String?>(json['spriteUrl']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pokemonId': serializer.toJson<int>(pokemonId),
      'name': serializer.toJson<String>(name),
      'formName': serializer.toJson<String?>(formName),
      'isDefault': serializer.toJson<bool>(isDefault),
      'isMega': serializer.toJson<bool>(isMega),
      'isBattleOnly': serializer.toJson<bool>(isBattleOnly),
      'spriteUrl': serializer.toJson<String?>(spriteUrl),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  PokemonFormRow copyWith({
    int? id,
    int? pokemonId,
    String? name,
    Value<String?> formName = const Value.absent(),
    bool? isDefault,
    bool? isMega,
    bool? isBattleOnly,
    Value<String?> spriteUrl = const Value.absent(),
    int? sortOrder,
  }) => PokemonFormRow(
    id: id ?? this.id,
    pokemonId: pokemonId ?? this.pokemonId,
    name: name ?? this.name,
    formName: formName.present ? formName.value : this.formName,
    isDefault: isDefault ?? this.isDefault,
    isMega: isMega ?? this.isMega,
    isBattleOnly: isBattleOnly ?? this.isBattleOnly,
    spriteUrl: spriteUrl.present ? spriteUrl.value : this.spriteUrl,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  PokemonFormRow copyWithCompanion(PokemonFormEntriesCompanion data) {
    return PokemonFormRow(
      id: data.id.present ? data.id.value : this.id,
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      name: data.name.present ? data.name.value : this.name,
      formName: data.formName.present ? data.formName.value : this.formName,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      isMega: data.isMega.present ? data.isMega.value : this.isMega,
      isBattleOnly: data.isBattleOnly.present
          ? data.isBattleOnly.value
          : this.isBattleOnly,
      spriteUrl: data.spriteUrl.present ? data.spriteUrl.value : this.spriteUrl,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonFormRow(')
          ..write('id: $id, ')
          ..write('pokemonId: $pokemonId, ')
          ..write('name: $name, ')
          ..write('formName: $formName, ')
          ..write('isDefault: $isDefault, ')
          ..write('isMega: $isMega, ')
          ..write('isBattleOnly: $isBattleOnly, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pokemonId,
    name,
    formName,
    isDefault,
    isMega,
    isBattleOnly,
    spriteUrl,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonFormRow &&
          other.id == this.id &&
          other.pokemonId == this.pokemonId &&
          other.name == this.name &&
          other.formName == this.formName &&
          other.isDefault == this.isDefault &&
          other.isMega == this.isMega &&
          other.isBattleOnly == this.isBattleOnly &&
          other.spriteUrl == this.spriteUrl &&
          other.sortOrder == this.sortOrder);
}

class PokemonFormEntriesCompanion extends UpdateCompanion<PokemonFormRow> {
  final Value<int> id;
  final Value<int> pokemonId;
  final Value<String> name;
  final Value<String?> formName;
  final Value<bool> isDefault;
  final Value<bool> isMega;
  final Value<bool> isBattleOnly;
  final Value<String?> spriteUrl;
  final Value<int> sortOrder;
  const PokemonFormEntriesCompanion({
    this.id = const Value.absent(),
    this.pokemonId = const Value.absent(),
    this.name = const Value.absent(),
    this.formName = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isMega = const Value.absent(),
    this.isBattleOnly = const Value.absent(),
    this.spriteUrl = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  PokemonFormEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int pokemonId,
    required String name,
    this.formName = const Value.absent(),
    required bool isDefault,
    required bool isMega,
    required bool isBattleOnly,
    this.spriteUrl = const Value.absent(),
    required int sortOrder,
  }) : pokemonId = Value(pokemonId),
       name = Value(name),
       isDefault = Value(isDefault),
       isMega = Value(isMega),
       isBattleOnly = Value(isBattleOnly),
       sortOrder = Value(sortOrder);
  static Insertable<PokemonFormRow> custom({
    Expression<int>? id,
    Expression<int>? pokemonId,
    Expression<String>? name,
    Expression<String>? formName,
    Expression<bool>? isDefault,
    Expression<bool>? isMega,
    Expression<bool>? isBattleOnly,
    Expression<String>? spriteUrl,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (name != null) 'name': name,
      if (formName != null) 'form_name': formName,
      if (isDefault != null) 'is_default': isDefault,
      if (isMega != null) 'is_mega': isMega,
      if (isBattleOnly != null) 'is_battle_only': isBattleOnly,
      if (spriteUrl != null) 'sprite_url': spriteUrl,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  PokemonFormEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? pokemonId,
    Value<String>? name,
    Value<String?>? formName,
    Value<bool>? isDefault,
    Value<bool>? isMega,
    Value<bool>? isBattleOnly,
    Value<String?>? spriteUrl,
    Value<int>? sortOrder,
  }) {
    return PokemonFormEntriesCompanion(
      id: id ?? this.id,
      pokemonId: pokemonId ?? this.pokemonId,
      name: name ?? this.name,
      formName: formName ?? this.formName,
      isDefault: isDefault ?? this.isDefault,
      isMega: isMega ?? this.isMega,
      isBattleOnly: isBattleOnly ?? this.isBattleOnly,
      spriteUrl: spriteUrl ?? this.spriteUrl,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (formName.present) {
      map['form_name'] = Variable<String>(formName.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (isMega.present) {
      map['is_mega'] = Variable<bool>(isMega.value);
    }
    if (isBattleOnly.present) {
      map['is_battle_only'] = Variable<bool>(isBattleOnly.value);
    }
    if (spriteUrl.present) {
      map['sprite_url'] = Variable<String>(spriteUrl.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonFormEntriesCompanion(')
          ..write('id: $id, ')
          ..write('pokemonId: $pokemonId, ')
          ..write('name: $name, ')
          ..write('formName: $formName, ')
          ..write('isDefault: $isDefault, ')
          ..write('isMega: $isMega, ')
          ..write('isBattleOnly: $isBattleOnly, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $TriviaResultEntriesTable extends TriviaResultEntries
    with TableInfo<$TriviaResultEntriesTable, TriviaResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TriviaResultEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playedAtMeta = const VerificationMeta(
    'playedAt',
  );
  @override
  late final GeneratedColumn<DateTime> playedAt = GeneratedColumn<DateTime>(
    'played_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    correctCount,
    questionCount,
    score,
    language,
    playedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trivia_result';
  @override
  VerificationContext validateIntegrity(
    Insertable<TriviaResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctCountMeta);
    }
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCountMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('played_at')) {
      context.handle(
        _playedAtMeta,
        playedAt.isAcceptableOrUnknown(data['played_at']!, _playedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_playedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TriviaResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TriviaResultRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      playedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}played_at'],
      )!,
    );
  }

  @override
  $TriviaResultEntriesTable createAlias(String alias) {
    return $TriviaResultEntriesTable(attachedDatabase, alias);
  }
}

class TriviaResultRow extends DataClass implements Insertable<TriviaResultRow> {
  final int id;

  /// Preguntas acertadas de [questionCount] (RF-TRV-03).
  final int correctCount;
  final int questionCount;

  /// Puntos según la regla de [TriviaRules.scoreFor].
  final int score;

  /// Idioma de la partida, `es` o `en` (RF-TRV-06).
  final String language;
  final DateTime playedAt;
  const TriviaResultRow({
    required this.id,
    required this.correctCount,
    required this.questionCount,
    required this.score,
    required this.language,
    required this.playedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['correct_count'] = Variable<int>(correctCount);
    map['question_count'] = Variable<int>(questionCount);
    map['score'] = Variable<int>(score);
    map['language'] = Variable<String>(language);
    map['played_at'] = Variable<DateTime>(playedAt);
    return map;
  }

  TriviaResultEntriesCompanion toCompanion(bool nullToAbsent) {
    return TriviaResultEntriesCompanion(
      id: Value(id),
      correctCount: Value(correctCount),
      questionCount: Value(questionCount),
      score: Value(score),
      language: Value(language),
      playedAt: Value(playedAt),
    );
  }

  factory TriviaResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TriviaResultRow(
      id: serializer.fromJson<int>(json['id']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      score: serializer.fromJson<int>(json['score']),
      language: serializer.fromJson<String>(json['language']),
      playedAt: serializer.fromJson<DateTime>(json['playedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'correctCount': serializer.toJson<int>(correctCount),
      'questionCount': serializer.toJson<int>(questionCount),
      'score': serializer.toJson<int>(score),
      'language': serializer.toJson<String>(language),
      'playedAt': serializer.toJson<DateTime>(playedAt),
    };
  }

  TriviaResultRow copyWith({
    int? id,
    int? correctCount,
    int? questionCount,
    int? score,
    String? language,
    DateTime? playedAt,
  }) => TriviaResultRow(
    id: id ?? this.id,
    correctCount: correctCount ?? this.correctCount,
    questionCount: questionCount ?? this.questionCount,
    score: score ?? this.score,
    language: language ?? this.language,
    playedAt: playedAt ?? this.playedAt,
  );
  TriviaResultRow copyWithCompanion(TriviaResultEntriesCompanion data) {
    return TriviaResultRow(
      id: data.id.present ? data.id.value : this.id,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      score: data.score.present ? data.score.value : this.score,
      language: data.language.present ? data.language.value : this.language,
      playedAt: data.playedAt.present ? data.playedAt.value : this.playedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TriviaResultRow(')
          ..write('id: $id, ')
          ..write('correctCount: $correctCount, ')
          ..write('questionCount: $questionCount, ')
          ..write('score: $score, ')
          ..write('language: $language, ')
          ..write('playedAt: $playedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, correctCount, questionCount, score, language, playedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TriviaResultRow &&
          other.id == this.id &&
          other.correctCount == this.correctCount &&
          other.questionCount == this.questionCount &&
          other.score == this.score &&
          other.language == this.language &&
          other.playedAt == this.playedAt);
}

class TriviaResultEntriesCompanion extends UpdateCompanion<TriviaResultRow> {
  final Value<int> id;
  final Value<int> correctCount;
  final Value<int> questionCount;
  final Value<int> score;
  final Value<String> language;
  final Value<DateTime> playedAt;
  const TriviaResultEntriesCompanion({
    this.id = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.score = const Value.absent(),
    this.language = const Value.absent(),
    this.playedAt = const Value.absent(),
  });
  TriviaResultEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int correctCount,
    required int questionCount,
    required int score,
    required String language,
    required DateTime playedAt,
  }) : correctCount = Value(correctCount),
       questionCount = Value(questionCount),
       score = Value(score),
       language = Value(language),
       playedAt = Value(playedAt);
  static Insertable<TriviaResultRow> custom({
    Expression<int>? id,
    Expression<int>? correctCount,
    Expression<int>? questionCount,
    Expression<int>? score,
    Expression<String>? language,
    Expression<DateTime>? playedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (correctCount != null) 'correct_count': correctCount,
      if (questionCount != null) 'question_count': questionCount,
      if (score != null) 'score': score,
      if (language != null) 'language': language,
      if (playedAt != null) 'played_at': playedAt,
    });
  }

  TriviaResultEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? correctCount,
    Value<int>? questionCount,
    Value<int>? score,
    Value<String>? language,
    Value<DateTime>? playedAt,
  }) {
    return TriviaResultEntriesCompanion(
      id: id ?? this.id,
      correctCount: correctCount ?? this.correctCount,
      questionCount: questionCount ?? this.questionCount,
      score: score ?? this.score,
      language: language ?? this.language,
      playedAt: playedAt ?? this.playedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (playedAt.present) {
      map['played_at'] = Variable<DateTime>(playedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TriviaResultEntriesCompanion(')
          ..write('id: $id, ')
          ..write('correctCount: $correctCount, ')
          ..write('questionCount: $questionCount, ')
          ..write('score: $score, ')
          ..write('language: $language, ')
          ..write('playedAt: $playedAt')
          ..write(')'))
        .toString();
  }
}

class $TriviaAnswerEntriesTable extends TriviaAnswerEntries
    with TableInfo<$TriviaAnswerEntriesTable, TriviaAnswerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TriviaAnswerEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _resultIdMeta = const VerificationMeta(
    'resultId',
  );
  @override
  late final GeneratedColumn<int> resultId = GeneratedColumn<int>(
    'result_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trivia_result (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _questionIndexMeta = const VerificationMeta(
    'questionIndex',
  );
  @override
  late final GeneratedColumn<int> questionIndex = GeneratedColumn<int>(
    'question_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionPokemonIdMeta = const VerificationMeta(
    'questionPokemonId',
  );
  @override
  late final GeneratedColumn<int> questionPokemonId = GeneratedColumn<int>(
    'question_pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chosenPokemonIdMeta = const VerificationMeta(
    'chosenPokemonId',
  );
  @override
  late final GeneratedColumn<int> chosenPokemonId = GeneratedColumn<int>(
    'chosen_pokemon_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _timeTakenMillisecondsMeta =
      const VerificationMeta('timeTakenMilliseconds');
  @override
  late final GeneratedColumn<int> timeTakenMilliseconds = GeneratedColumn<int>(
    'time_taken_milliseconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resultId,
    questionIndex,
    questionPokemonId,
    chosenPokemonId,
    correct,
    timeTakenMilliseconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trivia_answer';
  @override
  VerificationContext validateIntegrity(
    Insertable<TriviaAnswerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('result_id')) {
      context.handle(
        _resultIdMeta,
        resultId.isAcceptableOrUnknown(data['result_id']!, _resultIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resultIdMeta);
    }
    if (data.containsKey('question_index')) {
      context.handle(
        _questionIndexMeta,
        questionIndex.isAcceptableOrUnknown(
          data['question_index']!,
          _questionIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionIndexMeta);
    }
    if (data.containsKey('question_pokemon_id')) {
      context.handle(
        _questionPokemonIdMeta,
        questionPokemonId.isAcceptableOrUnknown(
          data['question_pokemon_id']!,
          _questionPokemonIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionPokemonIdMeta);
    }
    if (data.containsKey('chosen_pokemon_id')) {
      context.handle(
        _chosenPokemonIdMeta,
        chosenPokemonId.isAcceptableOrUnknown(
          data['chosen_pokemon_id']!,
          _chosenPokemonIdMeta,
        ),
      );
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('time_taken_milliseconds')) {
      context.handle(
        _timeTakenMillisecondsMeta,
        timeTakenMilliseconds.isAcceptableOrUnknown(
          data['time_taken_milliseconds']!,
          _timeTakenMillisecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeTakenMillisecondsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {resultId, questionIndex},
  ];
  @override
  TriviaAnswerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TriviaAnswerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      resultId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}result_id'],
      )!,
      questionIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_index'],
      )!,
      questionPokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_pokemon_id'],
      )!,
      chosenPokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chosen_pokemon_id'],
      ),
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct'],
      )!,
      timeTakenMilliseconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_taken_milliseconds'],
      )!,
    );
  }

  @override
  $TriviaAnswerEntriesTable createAlias(String alias) {
    return $TriviaAnswerEntriesTable(attachedDatabase, alias);
  }
}

class TriviaAnswerRow extends DataClass implements Insertable<TriviaAnswerRow> {
  final int id;
  final int resultId;

  /// Posición de la pregunta dentro de la partida, desde 0.
  final int questionIndex;

  /// Pokémon de la silueta y el que se eligió (nulo si se acabó el tiempo).
  final int questionPokemonId;
  final int? chosenPokemonId;
  final bool correct;
  final int timeTakenMilliseconds;
  const TriviaAnswerRow({
    required this.id,
    required this.resultId,
    required this.questionIndex,
    required this.questionPokemonId,
    this.chosenPokemonId,
    required this.correct,
    required this.timeTakenMilliseconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['result_id'] = Variable<int>(resultId);
    map['question_index'] = Variable<int>(questionIndex);
    map['question_pokemon_id'] = Variable<int>(questionPokemonId);
    if (!nullToAbsent || chosenPokemonId != null) {
      map['chosen_pokemon_id'] = Variable<int>(chosenPokemonId);
    }
    map['correct'] = Variable<bool>(correct);
    map['time_taken_milliseconds'] = Variable<int>(timeTakenMilliseconds);
    return map;
  }

  TriviaAnswerEntriesCompanion toCompanion(bool nullToAbsent) {
    return TriviaAnswerEntriesCompanion(
      id: Value(id),
      resultId: Value(resultId),
      questionIndex: Value(questionIndex),
      questionPokemonId: Value(questionPokemonId),
      chosenPokemonId: chosenPokemonId == null && nullToAbsent
          ? const Value.absent()
          : Value(chosenPokemonId),
      correct: Value(correct),
      timeTakenMilliseconds: Value(timeTakenMilliseconds),
    );
  }

  factory TriviaAnswerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TriviaAnswerRow(
      id: serializer.fromJson<int>(json['id']),
      resultId: serializer.fromJson<int>(json['resultId']),
      questionIndex: serializer.fromJson<int>(json['questionIndex']),
      questionPokemonId: serializer.fromJson<int>(json['questionPokemonId']),
      chosenPokemonId: serializer.fromJson<int?>(json['chosenPokemonId']),
      correct: serializer.fromJson<bool>(json['correct']),
      timeTakenMilliseconds: serializer.fromJson<int>(
        json['timeTakenMilliseconds'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'resultId': serializer.toJson<int>(resultId),
      'questionIndex': serializer.toJson<int>(questionIndex),
      'questionPokemonId': serializer.toJson<int>(questionPokemonId),
      'chosenPokemonId': serializer.toJson<int?>(chosenPokemonId),
      'correct': serializer.toJson<bool>(correct),
      'timeTakenMilliseconds': serializer.toJson<int>(timeTakenMilliseconds),
    };
  }

  TriviaAnswerRow copyWith({
    int? id,
    int? resultId,
    int? questionIndex,
    int? questionPokemonId,
    Value<int?> chosenPokemonId = const Value.absent(),
    bool? correct,
    int? timeTakenMilliseconds,
  }) => TriviaAnswerRow(
    id: id ?? this.id,
    resultId: resultId ?? this.resultId,
    questionIndex: questionIndex ?? this.questionIndex,
    questionPokemonId: questionPokemonId ?? this.questionPokemonId,
    chosenPokemonId: chosenPokemonId.present
        ? chosenPokemonId.value
        : this.chosenPokemonId,
    correct: correct ?? this.correct,
    timeTakenMilliseconds: timeTakenMilliseconds ?? this.timeTakenMilliseconds,
  );
  TriviaAnswerRow copyWithCompanion(TriviaAnswerEntriesCompanion data) {
    return TriviaAnswerRow(
      id: data.id.present ? data.id.value : this.id,
      resultId: data.resultId.present ? data.resultId.value : this.resultId,
      questionIndex: data.questionIndex.present
          ? data.questionIndex.value
          : this.questionIndex,
      questionPokemonId: data.questionPokemonId.present
          ? data.questionPokemonId.value
          : this.questionPokemonId,
      chosenPokemonId: data.chosenPokemonId.present
          ? data.chosenPokemonId.value
          : this.chosenPokemonId,
      correct: data.correct.present ? data.correct.value : this.correct,
      timeTakenMilliseconds: data.timeTakenMilliseconds.present
          ? data.timeTakenMilliseconds.value
          : this.timeTakenMilliseconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TriviaAnswerRow(')
          ..write('id: $id, ')
          ..write('resultId: $resultId, ')
          ..write('questionIndex: $questionIndex, ')
          ..write('questionPokemonId: $questionPokemonId, ')
          ..write('chosenPokemonId: $chosenPokemonId, ')
          ..write('correct: $correct, ')
          ..write('timeTakenMilliseconds: $timeTakenMilliseconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    resultId,
    questionIndex,
    questionPokemonId,
    chosenPokemonId,
    correct,
    timeTakenMilliseconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TriviaAnswerRow &&
          other.id == this.id &&
          other.resultId == this.resultId &&
          other.questionIndex == this.questionIndex &&
          other.questionPokemonId == this.questionPokemonId &&
          other.chosenPokemonId == this.chosenPokemonId &&
          other.correct == this.correct &&
          other.timeTakenMilliseconds == this.timeTakenMilliseconds);
}

class TriviaAnswerEntriesCompanion extends UpdateCompanion<TriviaAnswerRow> {
  final Value<int> id;
  final Value<int> resultId;
  final Value<int> questionIndex;
  final Value<int> questionPokemonId;
  final Value<int?> chosenPokemonId;
  final Value<bool> correct;
  final Value<int> timeTakenMilliseconds;
  const TriviaAnswerEntriesCompanion({
    this.id = const Value.absent(),
    this.resultId = const Value.absent(),
    this.questionIndex = const Value.absent(),
    this.questionPokemonId = const Value.absent(),
    this.chosenPokemonId = const Value.absent(),
    this.correct = const Value.absent(),
    this.timeTakenMilliseconds = const Value.absent(),
  });
  TriviaAnswerEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int resultId,
    required int questionIndex,
    required int questionPokemonId,
    this.chosenPokemonId = const Value.absent(),
    required bool correct,
    required int timeTakenMilliseconds,
  }) : resultId = Value(resultId),
       questionIndex = Value(questionIndex),
       questionPokemonId = Value(questionPokemonId),
       correct = Value(correct),
       timeTakenMilliseconds = Value(timeTakenMilliseconds);
  static Insertable<TriviaAnswerRow> custom({
    Expression<int>? id,
    Expression<int>? resultId,
    Expression<int>? questionIndex,
    Expression<int>? questionPokemonId,
    Expression<int>? chosenPokemonId,
    Expression<bool>? correct,
    Expression<int>? timeTakenMilliseconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resultId != null) 'result_id': resultId,
      if (questionIndex != null) 'question_index': questionIndex,
      if (questionPokemonId != null) 'question_pokemon_id': questionPokemonId,
      if (chosenPokemonId != null) 'chosen_pokemon_id': chosenPokemonId,
      if (correct != null) 'correct': correct,
      if (timeTakenMilliseconds != null)
        'time_taken_milliseconds': timeTakenMilliseconds,
    });
  }

  TriviaAnswerEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? resultId,
    Value<int>? questionIndex,
    Value<int>? questionPokemonId,
    Value<int?>? chosenPokemonId,
    Value<bool>? correct,
    Value<int>? timeTakenMilliseconds,
  }) {
    return TriviaAnswerEntriesCompanion(
      id: id ?? this.id,
      resultId: resultId ?? this.resultId,
      questionIndex: questionIndex ?? this.questionIndex,
      questionPokemonId: questionPokemonId ?? this.questionPokemonId,
      chosenPokemonId: chosenPokemonId ?? this.chosenPokemonId,
      correct: correct ?? this.correct,
      timeTakenMilliseconds:
          timeTakenMilliseconds ?? this.timeTakenMilliseconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (resultId.present) {
      map['result_id'] = Variable<int>(resultId.value);
    }
    if (questionIndex.present) {
      map['question_index'] = Variable<int>(questionIndex.value);
    }
    if (questionPokemonId.present) {
      map['question_pokemon_id'] = Variable<int>(questionPokemonId.value);
    }
    if (chosenPokemonId.present) {
      map['chosen_pokemon_id'] = Variable<int>(chosenPokemonId.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (timeTakenMilliseconds.present) {
      map['time_taken_milliseconds'] = Variable<int>(
        timeTakenMilliseconds.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TriviaAnswerEntriesCompanion(')
          ..write('id: $id, ')
          ..write('resultId: $resultId, ')
          ..write('questionIndex: $questionIndex, ')
          ..write('questionPokemonId: $questionPokemonId, ')
          ..write('chosenPokemonId: $chosenPokemonId, ')
          ..write('correct: $correct, ')
          ..write('timeTakenMilliseconds: $timeTakenMilliseconds')
          ..write(')'))
        .toString();
  }
}

class $AchievementEntriesTable extends AchievementEntries
    with TableInfo<$AchievementEntriesTable, AchievementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultIdMeta = const VerificationMeta(
    'resultId',
  );
  @override
  late final GeneratedColumn<int> resultId = GeneratedColumn<int>(
    'result_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trivia_result (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [code, resultId, unlockedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievement';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('result_id')) {
      context.handle(
        _resultIdMeta,
        resultId.isAcceptableOrUnknown(data['result_id']!, _resultIdMeta),
      );
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  AchievementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementRow(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      resultId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}result_id'],
      ),
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      )!,
    );
  }

  @override
  $AchievementEntriesTable createAlias(String alias) {
    return $AchievementEntriesTable(attachedDatabase, alias);
  }
}

class AchievementRow extends DataClass implements Insertable<AchievementRow> {
  /// Código estable del logro, p. ej. `perfect_round`. No cambia con el texto
  /// que se muestra, así la traducción no rompe los logros guardados.
  final String code;
  final int? resultId;
  final DateTime unlockedAt;
  const AchievementRow({
    required this.code,
    this.resultId,
    required this.unlockedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || resultId != null) {
      map['result_id'] = Variable<int>(resultId);
    }
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    return map;
  }

  AchievementEntriesCompanion toCompanion(bool nullToAbsent) {
    return AchievementEntriesCompanion(
      code: Value(code),
      resultId: resultId == null && nullToAbsent
          ? const Value.absent()
          : Value(resultId),
      unlockedAt: Value(unlockedAt),
    );
  }

  factory AchievementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementRow(
      code: serializer.fromJson<String>(json['code']),
      resultId: serializer.fromJson<int?>(json['resultId']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'resultId': serializer.toJson<int?>(resultId),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
    };
  }

  AchievementRow copyWith({
    String? code,
    Value<int?> resultId = const Value.absent(),
    DateTime? unlockedAt,
  }) => AchievementRow(
    code: code ?? this.code,
    resultId: resultId.present ? resultId.value : this.resultId,
    unlockedAt: unlockedAt ?? this.unlockedAt,
  );
  AchievementRow copyWithCompanion(AchievementEntriesCompanion data) {
    return AchievementRow(
      code: data.code.present ? data.code.value : this.code,
      resultId: data.resultId.present ? data.resultId.value : this.resultId,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementRow(')
          ..write('code: $code, ')
          ..write('resultId: $resultId, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, resultId, unlockedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementRow &&
          other.code == this.code &&
          other.resultId == this.resultId &&
          other.unlockedAt == this.unlockedAt);
}

class AchievementEntriesCompanion extends UpdateCompanion<AchievementRow> {
  final Value<String> code;
  final Value<int?> resultId;
  final Value<DateTime> unlockedAt;
  final Value<int> rowid;
  const AchievementEntriesCompanion({
    this.code = const Value.absent(),
    this.resultId = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementEntriesCompanion.insert({
    required String code,
    this.resultId = const Value.absent(),
    required DateTime unlockedAt,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       unlockedAt = Value(unlockedAt);
  static Insertable<AchievementRow> custom({
    Expression<String>? code,
    Expression<int>? resultId,
    Expression<DateTime>? unlockedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (resultId != null) 'result_id': resultId,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementEntriesCompanion copyWith({
    Value<String>? code,
    Value<int?>? resultId,
    Value<DateTime>? unlockedAt,
    Value<int>? rowid,
  }) {
    return AchievementEntriesCompanion(
      code: code ?? this.code,
      resultId: resultId ?? this.resultId,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (resultId.present) {
      map['result_id'] = Variable<int>(resultId.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementEntriesCompanion(')
          ..write('code: $code, ')
          ..write('resultId: $resultId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PokemonEntriesTable pokemonEntries = $PokemonEntriesTable(this);
  late final $TypeEntriesTable typeEntries = $TypeEntriesTable(this);
  late final $PokemonTypeEntriesTable pokemonTypeEntries =
      $PokemonTypeEntriesTable(this);
  late final $FavoriteEntriesTable favoriteEntries = $FavoriteEntriesTable(
    this,
  );
  late final $SyncMetadataEntriesTable syncMetadataEntries =
      $SyncMetadataEntriesTable(this);
  late final $StatEntriesTable statEntries = $StatEntriesTable(this);
  late final $PokemonStatEntriesTable pokemonStatEntries =
      $PokemonStatEntriesTable(this);
  late final $AbilityEntriesTable abilityEntries = $AbilityEntriesTable(this);
  late final $PokemonAbilityEntriesTable pokemonAbilityEntries =
      $PokemonAbilityEntriesTable(this);
  late final $MoveEntriesTable moveEntries = $MoveEntriesTable(this);
  late final $VersionGroupEntriesTable versionGroupEntries =
      $VersionGroupEntriesTable(this);
  late final $MoveLearnMethodEntriesTable moveLearnMethodEntries =
      $MoveLearnMethodEntriesTable(this);
  late final $PokemonMoveEntriesTable pokemonMoveEntries =
      $PokemonMoveEntriesTable(this);
  late final $SpeciesEntriesTable speciesEntries = $SpeciesEntriesTable(this);
  late final $EvolutionEntriesTable evolutionEntries = $EvolutionEntriesTable(
    this,
  );
  late final $EggGroupEntriesTable eggGroupEntries = $EggGroupEntriesTable(
    this,
  );
  late final $SpeciesEggGroupEntriesTable speciesEggGroupEntries =
      $SpeciesEggGroupEntriesTable(this);
  late final $PokemonFormEntriesTable pokemonFormEntries =
      $PokemonFormEntriesTable(this);
  late final $TriviaResultEntriesTable triviaResultEntries =
      $TriviaResultEntriesTable(this);
  late final $TriviaAnswerEntriesTable triviaAnswerEntries =
      $TriviaAnswerEntriesTable(this);
  late final $AchievementEntriesTable achievementEntries =
      $AchievementEntriesTable(this);
  late final Index idxPokemonName = Index(
    'idx_pokemon_name',
    'CREATE INDEX idx_pokemon_name ON pokemon (name)',
  );
  late final Index idxPokemonGenerationId = Index(
    'idx_pokemon_generation_id',
    'CREATE INDEX idx_pokemon_generation_id ON pokemon (generation_id)',
  );
  late final Index idxPokemonDexNumber = Index(
    'idx_pokemon_dex_number',
    'CREATE INDEX idx_pokemon_dex_number ON pokemon (dex_number)',
  );
  late final Index idxPokemonBaseStatTotal = Index(
    'idx_pokemon_base_stat_total',
    'CREATE INDEX idx_pokemon_base_stat_total ON pokemon (base_stat_total)',
  );
  late final Index idxPokemonTypeTypeId = Index(
    'idx_pokemon_type_type_id',
    'CREATE INDEX idx_pokemon_type_type_id ON pokemon_type (type_id)',
  );
  late final Index idxPokemonAbilityAbilityId = Index(
    'idx_pokemon_ability_ability_id',
    'CREATE INDEX idx_pokemon_ability_ability_id ON pokemon_ability (ability_id)',
  );
  late final Index idxPokemonMoveMoveId = Index(
    'idx_pokemon_move_move_id',
    'CREATE INDEX idx_pokemon_move_move_id ON pokemon_move (move_id)',
  );
  late final Index idxPokemonSpeciesEvolutionChainId = Index(
    'idx_pokemon_species_evolution_chain_id',
    'CREATE INDEX idx_pokemon_species_evolution_chain_id ON pokemon_species (evolution_chain_id)',
  );
  late final Index idxEvolutionSpeciesId = Index(
    'idx_evolution_species_id',
    'CREATE INDEX idx_evolution_species_id ON evolution (species_id)',
  );
  late final Index idxPokemonFormPokemonId = Index(
    'idx_pokemon_form_pokemon_id',
    'CREATE INDEX idx_pokemon_form_pokemon_id ON pokemon_form (pokemon_id)',
  );
  late final Index idxTriviaAnswerResultId = Index(
    'idx_trivia_answer_result_id',
    'CREATE INDEX idx_trivia_answer_result_id ON trivia_answer (result_id)',
  );
  late final PokemonDao pokemonDao = PokemonDao(this as AppDatabase);
  late final PokemonDetailDao pokemonDetailDao = PokemonDetailDao(
    this as AppDatabase,
  );
  late final TriviaDao triviaDao = TriviaDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    pokemonEntries,
    typeEntries,
    pokemonTypeEntries,
    favoriteEntries,
    syncMetadataEntries,
    statEntries,
    pokemonStatEntries,
    abilityEntries,
    pokemonAbilityEntries,
    moveEntries,
    versionGroupEntries,
    moveLearnMethodEntries,
    pokemonMoveEntries,
    speciesEntries,
    evolutionEntries,
    eggGroupEntries,
    speciesEggGroupEntries,
    pokemonFormEntries,
    triviaResultEntries,
    triviaAnswerEntries,
    achievementEntries,
    idxPokemonName,
    idxPokemonGenerationId,
    idxPokemonDexNumber,
    idxPokemonBaseStatTotal,
    idxPokemonTypeTypeId,
    idxPokemonAbilityAbilityId,
    idxPokemonMoveMoveId,
    idxPokemonSpeciesEvolutionChainId,
    idxEvolutionSpeciesId,
    idxPokemonFormPokemonId,
    idxTriviaAnswerResultId,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pokemon',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pokemon_type', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pokemon',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorite', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pokemon',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pokemon_stat', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pokemon',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pokemon_ability', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pokemon',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pokemon_move', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pokemon_species',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('evolution', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pokemon_species',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('species_egg_group', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pokemon',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pokemon_form', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trivia_result',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('trivia_answer', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trivia_result',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('achievement', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$PokemonEntriesTableCreateCompanionBuilder =
    PokemonEntriesCompanion Function({
      Value<int> id,
      required String name,
      required int dexNumber,
      required int generationId,
      Value<bool> isDefault,
      Value<String?> artworkUrl,
      Value<String?> spriteUrl,
      Value<int?> baseStatTotal,
      Value<int?> height,
      Value<int?> weight,
      Value<String?> shinyArtworkUrl,
      Value<String?> shinySpriteUrl,
      Value<DateTime?> detailFetchedAt,
      Value<String?> sha1,
    });
typedef $$PokemonEntriesTableUpdateCompanionBuilder =
    PokemonEntriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> dexNumber,
      Value<int> generationId,
      Value<bool> isDefault,
      Value<String?> artworkUrl,
      Value<String?> spriteUrl,
      Value<int?> baseStatTotal,
      Value<int?> height,
      Value<int?> weight,
      Value<String?> shinyArtworkUrl,
      Value<String?> shinySpriteUrl,
      Value<DateTime?> detailFetchedAt,
      Value<String?> sha1,
    });

final class $$PokemonEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $PokemonEntriesTable, PokemonRow> {
  $$PokemonEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PokemonTypeEntriesTable, List<PokemonTypeRow>>
  _pokemonTypeEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonTypeEntries,
        aliasName: 'pokemon__id__pokemon_type__pokemon_id',
      );

  $$PokemonTypeEntriesTableProcessedTableManager get pokemonTypeEntriesRefs {
    final manager = $$PokemonTypeEntriesTableTableManager(
      $_db,
      $_db.pokemonTypeEntries,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonTypeEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FavoriteEntriesTable, List<FavoriteRow>>
  _favoriteEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favoriteEntries,
    aliasName: 'pokemon__id__favorite__pokemon_id',
  );

  $$FavoriteEntriesTableProcessedTableManager get favoriteEntriesRefs {
    final manager = $$FavoriteEntriesTableTableManager(
      $_db,
      $_db.favoriteEntries,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _favoriteEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PokemonStatEntriesTable, List<PokemonStatRow>>
  _pokemonStatEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonStatEntries,
        aliasName: 'pokemon__id__pokemon_stat__pokemon_id',
      );

  $$PokemonStatEntriesTableProcessedTableManager get pokemonStatEntriesRefs {
    final manager = $$PokemonStatEntriesTableTableManager(
      $_db,
      $_db.pokemonStatEntries,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonStatEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PokemonAbilityEntriesTable,
    List<PokemonAbilityRow>
  >
  _pokemonAbilityEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonAbilityEntries,
        aliasName: 'pokemon__id__pokemon_ability__pokemon_id',
      );

  $$PokemonAbilityEntriesTableProcessedTableManager
  get pokemonAbilityEntriesRefs {
    final manager = $$PokemonAbilityEntriesTableTableManager(
      $_db,
      $_db.pokemonAbilityEntries,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonAbilityEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PokemonMoveEntriesTable, List<PokemonMoveRow>>
  _pokemonMoveEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonMoveEntries,
        aliasName: 'pokemon__id__pokemon_move__pokemon_id',
      );

  $$PokemonMoveEntriesTableProcessedTableManager get pokemonMoveEntriesRefs {
    final manager = $$PokemonMoveEntriesTableTableManager(
      $_db,
      $_db.pokemonMoveEntries,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonMoveEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PokemonFormEntriesTable, List<PokemonFormRow>>
  _pokemonFormEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonFormEntries,
        aliasName: 'pokemon__id__pokemon_form__pokemon_id',
      );

  $$PokemonFormEntriesTableProcessedTableManager get pokemonFormEntriesRefs {
    final manager = $$PokemonFormEntriesTableTableManager(
      $_db,
      $_db.pokemonFormEntries,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonFormEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PokemonEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonEntriesTable> {
  $$PokemonEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dexNumber => $composableBuilder(
    column: $table.dexNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generationId => $composableBuilder(
    column: $table.generationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artworkUrl => $composableBuilder(
    column: $table.artworkUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseStatTotal => $composableBuilder(
    column: $table.baseStatTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shinyArtworkUrl => $composableBuilder(
    column: $table.shinyArtworkUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get detailFetchedAt => $composableBuilder(
    column: $table.detailFetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha1 => $composableBuilder(
    column: $table.sha1,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonTypeEntriesRefs(
    Expression<bool> Function($$PokemonTypeEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonTypeEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonTypeEntries,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypeEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonTypeEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> favoriteEntriesRefs(
    Expression<bool> Function($$FavoriteEntriesTableFilterComposer f) f,
  ) {
    final $$FavoriteEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favoriteEntries,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoriteEntriesTableFilterComposer(
            $db: $db,
            $table: $db.favoriteEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pokemonStatEntriesRefs(
    Expression<bool> Function($$PokemonStatEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonStatEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonStatEntries,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonStatEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonStatEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pokemonAbilityEntriesRefs(
    Expression<bool> Function($$PokemonAbilityEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonAbilityEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonAbilityEntries,
          getReferencedColumn: (t) => t.pokemonId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonAbilityEntriesTableFilterComposer(
                $db: $db,
                $table: $db.pokemonAbilityEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> pokemonMoveEntriesRefs(
    Expression<bool> Function($$PokemonMoveEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonMoveEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveEntries,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonMoveEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pokemonFormEntriesRefs(
    Expression<bool> Function($$PokemonFormEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonFormEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonFormEntries,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonFormEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonFormEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PokemonEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonEntriesTable> {
  $$PokemonEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dexNumber => $composableBuilder(
    column: $table.dexNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generationId => $composableBuilder(
    column: $table.generationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artworkUrl => $composableBuilder(
    column: $table.artworkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseStatTotal => $composableBuilder(
    column: $table.baseStatTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shinyArtworkUrl => $composableBuilder(
    column: $table.shinyArtworkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detailFetchedAt => $composableBuilder(
    column: $table.detailFetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha1 => $composableBuilder(
    column: $table.sha1,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PokemonEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonEntriesTable> {
  $$PokemonEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get dexNumber =>
      $composableBuilder(column: $table.dexNumber, builder: (column) => column);

  GeneratedColumn<int> get generationId => $composableBuilder(
    column: $table.generationId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<String> get artworkUrl => $composableBuilder(
    column: $table.artworkUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get spriteUrl =>
      $composableBuilder(column: $table.spriteUrl, builder: (column) => column);

  GeneratedColumn<int> get baseStatTotal => $composableBuilder(
    column: $table.baseStatTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<String> get shinyArtworkUrl => $composableBuilder(
    column: $table.shinyArtworkUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get detailFetchedAt => $composableBuilder(
    column: $table.detailFetchedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha1 =>
      $composableBuilder(column: $table.sha1, builder: (column) => column);

  Expression<T> pokemonTypeEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonTypeEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonTypeEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonTypeEntries,
          getReferencedColumn: (t) => t.pokemonId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonTypeEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonTypeEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> favoriteEntriesRefs<T extends Object>(
    Expression<T> Function($$FavoriteEntriesTableAnnotationComposer a) f,
  ) {
    final $$FavoriteEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favoriteEntries,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoriteEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.favoriteEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pokemonStatEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonStatEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonStatEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonStatEntries,
          getReferencedColumn: (t) => t.pokemonId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonStatEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonStatEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pokemonAbilityEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonAbilityEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonAbilityEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonAbilityEntries,
          getReferencedColumn: (t) => t.pokemonId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonAbilityEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonAbilityEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pokemonMoveEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonMoveEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonMoveEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonMoveEntries,
          getReferencedColumn: (t) => t.pokemonId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonMoveEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonMoveEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pokemonFormEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonFormEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonFormEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonFormEntries,
          getReferencedColumn: (t) => t.pokemonId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonFormEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonFormEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PokemonEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonEntriesTable,
          PokemonRow,
          $$PokemonEntriesTableFilterComposer,
          $$PokemonEntriesTableOrderingComposer,
          $$PokemonEntriesTableAnnotationComposer,
          $$PokemonEntriesTableCreateCompanionBuilder,
          $$PokemonEntriesTableUpdateCompanionBuilder,
          (PokemonRow, $$PokemonEntriesTableReferences),
          PokemonRow,
          PrefetchHooks Function({
            bool pokemonTypeEntriesRefs,
            bool favoriteEntriesRefs,
            bool pokemonStatEntriesRefs,
            bool pokemonAbilityEntriesRefs,
            bool pokemonMoveEntriesRefs,
            bool pokemonFormEntriesRefs,
          })
        > {
  $$PokemonEntriesTableTableManager(
    _$AppDatabase db,
    $PokemonEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> dexNumber = const Value.absent(),
                Value<int> generationId = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<String?> artworkUrl = const Value.absent(),
                Value<String?> spriteUrl = const Value.absent(),
                Value<int?> baseStatTotal = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int?> weight = const Value.absent(),
                Value<String?> shinyArtworkUrl = const Value.absent(),
                Value<String?> shinySpriteUrl = const Value.absent(),
                Value<DateTime?> detailFetchedAt = const Value.absent(),
                Value<String?> sha1 = const Value.absent(),
              }) => PokemonEntriesCompanion(
                id: id,
                name: name,
                dexNumber: dexNumber,
                generationId: generationId,
                isDefault: isDefault,
                artworkUrl: artworkUrl,
                spriteUrl: spriteUrl,
                baseStatTotal: baseStatTotal,
                height: height,
                weight: weight,
                shinyArtworkUrl: shinyArtworkUrl,
                shinySpriteUrl: shinySpriteUrl,
                detailFetchedAt: detailFetchedAt,
                sha1: sha1,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int dexNumber,
                required int generationId,
                Value<bool> isDefault = const Value.absent(),
                Value<String?> artworkUrl = const Value.absent(),
                Value<String?> spriteUrl = const Value.absent(),
                Value<int?> baseStatTotal = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int?> weight = const Value.absent(),
                Value<String?> shinyArtworkUrl = const Value.absent(),
                Value<String?> shinySpriteUrl = const Value.absent(),
                Value<DateTime?> detailFetchedAt = const Value.absent(),
                Value<String?> sha1 = const Value.absent(),
              }) => PokemonEntriesCompanion.insert(
                id: id,
                name: name,
                dexNumber: dexNumber,
                generationId: generationId,
                isDefault: isDefault,
                artworkUrl: artworkUrl,
                spriteUrl: spriteUrl,
                baseStatTotal: baseStatTotal,
                height: height,
                weight: weight,
                shinyArtworkUrl: shinyArtworkUrl,
                shinySpriteUrl: shinySpriteUrl,
                detailFetchedAt: detailFetchedAt,
                sha1: sha1,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonEntriesTable, PokemonRow>(table),
                  $$PokemonEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pokemonTypeEntriesRefs = false,
                favoriteEntriesRefs = false,
                pokemonStatEntriesRefs = false,
                pokemonAbilityEntriesRefs = false,
                pokemonMoveEntriesRefs = false,
                pokemonFormEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pokemonTypeEntriesRefs) db.pokemonTypeEntries,
                    if (favoriteEntriesRefs) db.favoriteEntries,
                    if (pokemonStatEntriesRefs) db.pokemonStatEntries,
                    if (pokemonAbilityEntriesRefs) db.pokemonAbilityEntries,
                    if (pokemonMoveEntriesRefs) db.pokemonMoveEntries,
                    if (pokemonFormEntriesRefs) db.pokemonFormEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pokemonTypeEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonEntriesTable,
                          PokemonTypeRow,
                          $PokemonTypeEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonEntriesTableReferences
                              ._pokemonTypeEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonTypeEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                      if (favoriteEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonEntriesTable,
                          FavoriteRow,
                          $FavoriteEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonEntriesTableReferences
                              ._favoriteEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).favoriteEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                      if (pokemonStatEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonEntriesTable,
                          PokemonStatRow,
                          $PokemonStatEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonEntriesTableReferences
                              ._pokemonStatEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonStatEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                      if (pokemonAbilityEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonEntriesTable,
                          PokemonAbilityRow,
                          $PokemonAbilityEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonEntriesTableReferences
                              ._pokemonAbilityEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonAbilityEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                      if (pokemonMoveEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonEntriesTable,
                          PokemonMoveRow,
                          $PokemonMoveEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonEntriesTableReferences
                              ._pokemonMoveEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonMoveEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                      if (pokemonFormEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonEntriesTable,
                          PokemonFormRow,
                          $PokemonFormEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonEntriesTableReferences
                              ._pokemonFormEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonFormEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PokemonEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonEntriesTable,
      PokemonRow,
      $$PokemonEntriesTableFilterComposer,
      $$PokemonEntriesTableOrderingComposer,
      $$PokemonEntriesTableAnnotationComposer,
      $$PokemonEntriesTableCreateCompanionBuilder,
      $$PokemonEntriesTableUpdateCompanionBuilder,
      (PokemonRow, $$PokemonEntriesTableReferences),
      PokemonRow,
      PrefetchHooks Function({
        bool pokemonTypeEntriesRefs,
        bool favoriteEntriesRefs,
        bool pokemonStatEntriesRefs,
        bool pokemonAbilityEntriesRefs,
        bool pokemonMoveEntriesRefs,
        bool pokemonFormEntriesRefs,
      })
    >;
typedef $$TypeEntriesTableCreateCompanionBuilder =
    TypeEntriesCompanion Function({Value<int> id, required String name});
typedef $$TypeEntriesTableUpdateCompanionBuilder =
    TypeEntriesCompanion Function({Value<int> id, Value<String> name});

final class $$TypeEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $TypeEntriesTable, TypeRow> {
  $$TypeEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PokemonTypeEntriesTable, List<PokemonTypeRow>>
  _pokemonTypeEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonTypeEntries,
        aliasName: 'type__id__pokemon_type__type_id',
      );

  $$PokemonTypeEntriesTableProcessedTableManager get pokemonTypeEntriesRefs {
    final manager = $$PokemonTypeEntriesTableTableManager(
      $_db,
      $_db.pokemonTypeEntries,
    ).filter((f) => f.typeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonTypeEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TypeEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $TypeEntriesTable> {
  $$TypeEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonTypeEntriesRefs(
    Expression<bool> Function($$PokemonTypeEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonTypeEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonTypeEntries,
      getReferencedColumn: (t) => t.typeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypeEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonTypeEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TypeEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TypeEntriesTable> {
  $$TypeEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TypeEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TypeEntriesTable> {
  $$TypeEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> pokemonTypeEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonTypeEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonTypeEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonTypeEntries,
          getReferencedColumn: (t) => t.typeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonTypeEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonTypeEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TypeEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TypeEntriesTable,
          TypeRow,
          $$TypeEntriesTableFilterComposer,
          $$TypeEntriesTableOrderingComposer,
          $$TypeEntriesTableAnnotationComposer,
          $$TypeEntriesTableCreateCompanionBuilder,
          $$TypeEntriesTableUpdateCompanionBuilder,
          (TypeRow, $$TypeEntriesTableReferences),
          TypeRow,
          PrefetchHooks Function({bool pokemonTypeEntriesRefs})
        > {
  $$TypeEntriesTableTableManager(_$AppDatabase db, $TypeEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TypeEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TypeEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TypeEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => TypeEntriesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => TypeEntriesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TypeEntriesTable, TypeRow>(table),
                  $$TypeEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonTypeEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pokemonTypeEntriesRefs) db.pokemonTypeEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pokemonTypeEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      TypeRow,
                      $TypeEntriesTable,
                      PokemonTypeRow,
                      $PokemonTypeEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$TypeEntriesTableReferences
                          ._pokemonTypeEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TypeEntriesTableReferences(
                            db,
                            table,
                            p0,
                          ).pokemonTypeEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'type_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TypeEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TypeEntriesTable,
      TypeRow,
      $$TypeEntriesTableFilterComposer,
      $$TypeEntriesTableOrderingComposer,
      $$TypeEntriesTableAnnotationComposer,
      $$TypeEntriesTableCreateCompanionBuilder,
      $$TypeEntriesTableUpdateCompanionBuilder,
      (TypeRow, $$TypeEntriesTableReferences),
      TypeRow,
      PrefetchHooks Function({bool pokemonTypeEntriesRefs})
    >;
typedef $$PokemonTypeEntriesTableCreateCompanionBuilder =
    PokemonTypeEntriesCompanion Function({
      required int pokemonId,
      required int typeId,
      required int slot,
      Value<int> rowid,
    });
typedef $$PokemonTypeEntriesTableUpdateCompanionBuilder =
    PokemonTypeEntriesCompanion Function({
      Value<int> pokemonId,
      Value<int> typeId,
      Value<int> slot,
      Value<int> rowid,
    });

final class $$PokemonTypeEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonTypeEntriesTable,
          PokemonTypeRow
        > {
  $$PokemonTypeEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonEntriesTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemonEntries.createAlias('pokemon_type__pokemon_id__pokemon__id');

  $$PokemonEntriesTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonEntriesTableTableManager(
      $_db,
      $_db.pokemonEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TypeEntriesTable _typeIdTable(_$AppDatabase db) =>
      db.typeEntries.createAlias('pokemon_type__type_id__type__id');

  $$TypeEntriesTableProcessedTableManager get typeId {
    final $_column = $_itemColumn<int>('type_id')!;

    final manager = $$TypeEntriesTableTableManager(
      $_db,
      $_db.typeEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_typeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonTypeEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonTypeEntriesTable> {
  $$PokemonTypeEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonEntriesTableFilterComposer get pokemonId {
    final $$PokemonEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TypeEntriesTableFilterComposer get typeId {
    final $$TypeEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.typeEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TypeEntriesTableFilterComposer(
            $db: $db,
            $table: $db.typeEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonTypeEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonTypeEntriesTable> {
  $$PokemonTypeEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonEntriesTableOrderingComposer get pokemonId {
    final $$PokemonEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TypeEntriesTableOrderingComposer get typeId {
    final $$TypeEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.typeEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TypeEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.typeEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonTypeEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonTypeEntriesTable> {
  $$PokemonTypeEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  $$PokemonEntriesTableAnnotationComposer get pokemonId {
    final $$PokemonEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TypeEntriesTableAnnotationComposer get typeId {
    final $$TypeEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.typeEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TypeEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.typeEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonTypeEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonTypeEntriesTable,
          PokemonTypeRow,
          $$PokemonTypeEntriesTableFilterComposer,
          $$PokemonTypeEntriesTableOrderingComposer,
          $$PokemonTypeEntriesTableAnnotationComposer,
          $$PokemonTypeEntriesTableCreateCompanionBuilder,
          $$PokemonTypeEntriesTableUpdateCompanionBuilder,
          (PokemonTypeRow, $$PokemonTypeEntriesTableReferences),
          PokemonTypeRow,
          PrefetchHooks Function({bool pokemonId, bool typeId})
        > {
  $$PokemonTypeEntriesTableTableManager(
    _$AppDatabase db,
    $PokemonTypeEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonTypeEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonTypeEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonTypeEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<int> typeId = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PokemonTypeEntriesCompanion(
                pokemonId: pokemonId,
                typeId: typeId,
                slot: slot,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int pokemonId,
                required int typeId,
                required int slot,
                Value<int> rowid = const Value.absent(),
              }) => PokemonTypeEntriesCompanion.insert(
                pokemonId: pokemonId,
                typeId: typeId,
                slot: slot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonTypeEntriesTable, PokemonTypeRow>(table),
                  $$PokemonTypeEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonId = false, typeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (pokemonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pokemonId,
                        referencedTable: $$PokemonTypeEntriesTableReferences
                            ._pokemonIdTable(db),
                        referencedColumn: $$PokemonTypeEntriesTableReferences
                            ._pokemonIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (typeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.typeId,
                        referencedTable: $$PokemonTypeEntriesTableReferences
                            ._typeIdTable(db),
                        referencedColumn: $$PokemonTypeEntriesTableReferences
                            ._typeIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PokemonTypeEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonTypeEntriesTable,
      PokemonTypeRow,
      $$PokemonTypeEntriesTableFilterComposer,
      $$PokemonTypeEntriesTableOrderingComposer,
      $$PokemonTypeEntriesTableAnnotationComposer,
      $$PokemonTypeEntriesTableCreateCompanionBuilder,
      $$PokemonTypeEntriesTableUpdateCompanionBuilder,
      (PokemonTypeRow, $$PokemonTypeEntriesTableReferences),
      PokemonTypeRow,
      PrefetchHooks Function({bool pokemonId, bool typeId})
    >;
typedef $$FavoriteEntriesTableCreateCompanionBuilder =
    FavoriteEntriesCompanion Function({
      Value<int> pokemonId,
      Value<DateTime> createdAt,
    });
typedef $$FavoriteEntriesTableUpdateCompanionBuilder =
    FavoriteEntriesCompanion Function({
      Value<int> pokemonId,
      Value<DateTime> createdAt,
    });

final class $$FavoriteEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $FavoriteEntriesTable, FavoriteRow> {
  $$FavoriteEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonEntriesTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemonEntries.createAlias('favorite__pokemon_id__pokemon__id');

  $$PokemonEntriesTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonEntriesTableTableManager(
      $_db,
      $_db.pokemonEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FavoriteEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteEntriesTable> {
  $$FavoriteEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonEntriesTableFilterComposer get pokemonId {
    final $$PokemonEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoriteEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteEntriesTable> {
  $$FavoriteEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonEntriesTableOrderingComposer get pokemonId {
    final $$PokemonEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoriteEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteEntriesTable> {
  $$FavoriteEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PokemonEntriesTableAnnotationComposer get pokemonId {
    final $$PokemonEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoriteEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteEntriesTable,
          FavoriteRow,
          $$FavoriteEntriesTableFilterComposer,
          $$FavoriteEntriesTableOrderingComposer,
          $$FavoriteEntriesTableAnnotationComposer,
          $$FavoriteEntriesTableCreateCompanionBuilder,
          $$FavoriteEntriesTableUpdateCompanionBuilder,
          (FavoriteRow, $$FavoriteEntriesTableReferences),
          FavoriteRow,
          PrefetchHooks Function({bool pokemonId})
        > {
  $$FavoriteEntriesTableTableManager(
    _$AppDatabase db,
    $FavoriteEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FavoriteEntriesCompanion(
                pokemonId: pokemonId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FavoriteEntriesCompanion.insert(
                pokemonId: pokemonId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoriteEntriesTable, FavoriteRow>(table),
                  $$FavoriteEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (pokemonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pokemonId,
                        referencedTable: $$FavoriteEntriesTableReferences
                            ._pokemonIdTable(db),
                        referencedColumn: $$FavoriteEntriesTableReferences
                            ._pokemonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FavoriteEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteEntriesTable,
      FavoriteRow,
      $$FavoriteEntriesTableFilterComposer,
      $$FavoriteEntriesTableOrderingComposer,
      $$FavoriteEntriesTableAnnotationComposer,
      $$FavoriteEntriesTableCreateCompanionBuilder,
      $$FavoriteEntriesTableUpdateCompanionBuilder,
      (FavoriteRow, $$FavoriteEntriesTableReferences),
      FavoriteRow,
      PrefetchHooks Function({bool pokemonId})
    >;
typedef $$SyncMetadataEntriesTableCreateCompanionBuilder =
    SyncMetadataEntriesCompanion Function({
      required String resource,
      Value<int> cursorOffset,
      Value<int?> totalCount,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$SyncMetadataEntriesTableUpdateCompanionBuilder =
    SyncMetadataEntriesCompanion Function({
      Value<String> resource,
      Value<int> cursorOffset,
      Value<int?> totalCount,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$SyncMetadataEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataEntriesTable> {
  $$SyncMetadataEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get resource => $composableBuilder(
    column: $table.resource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursorOffset => $composableBuilder(
    column: $table.cursorOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCount => $composableBuilder(
    column: $table.totalCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetadataEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataEntriesTable> {
  $$SyncMetadataEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get resource => $composableBuilder(
    column: $table.resource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursorOffset => $composableBuilder(
    column: $table.cursorOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCount => $composableBuilder(
    column: $table.totalCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetadataEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataEntriesTable> {
  $$SyncMetadataEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get resource =>
      $composableBuilder(column: $table.resource, builder: (column) => column);

  GeneratedColumn<int> get cursorOffset => $composableBuilder(
    column: $table.cursorOffset,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCount => $composableBuilder(
    column: $table.totalCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$SyncMetadataEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetadataEntriesTable,
          SyncMetadataRow,
          $$SyncMetadataEntriesTableFilterComposer,
          $$SyncMetadataEntriesTableOrderingComposer,
          $$SyncMetadataEntriesTableAnnotationComposer,
          $$SyncMetadataEntriesTableCreateCompanionBuilder,
          $$SyncMetadataEntriesTableUpdateCompanionBuilder,
          (
            SyncMetadataRow,
            BaseReferences<
              _$AppDatabase,
              $SyncMetadataEntriesTable,
              SyncMetadataRow
            >,
          ),
          SyncMetadataRow,
          PrefetchHooks Function()
        > {
  $$SyncMetadataEntriesTableTableManager(
    _$AppDatabase db,
    $SyncMetadataEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SyncMetadataEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> resource = const Value.absent(),
                Value<int> cursorOffset = const Value.absent(),
                Value<int?> totalCount = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataEntriesCompanion(
                resource: resource,
                cursorOffset: cursorOffset,
                totalCount: totalCount,
                startedAt: startedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String resource,
                Value<int> cursorOffset = const Value.absent(),
                Value<int?> totalCount = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataEntriesCompanion.insert(
                resource: resource,
                cursorOffset: cursorOffset,
                totalCount: totalCount,
                startedAt: startedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetadataEntriesTable, SyncMetadataRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncMetadataEntriesTable,
                    SyncMetadataRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetadataEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetadataEntriesTable,
      SyncMetadataRow,
      $$SyncMetadataEntriesTableFilterComposer,
      $$SyncMetadataEntriesTableOrderingComposer,
      $$SyncMetadataEntriesTableAnnotationComposer,
      $$SyncMetadataEntriesTableCreateCompanionBuilder,
      $$SyncMetadataEntriesTableUpdateCompanionBuilder,
      (
        SyncMetadataRow,
        BaseReferences<
          _$AppDatabase,
          $SyncMetadataEntriesTable,
          SyncMetadataRow
        >,
      ),
      SyncMetadataRow,
      PrefetchHooks Function()
    >;
typedef $$StatEntriesTableCreateCompanionBuilder =
    StatEntriesCompanion Function({Value<int> id, required String name});
typedef $$StatEntriesTableUpdateCompanionBuilder =
    StatEntriesCompanion Function({Value<int> id, Value<String> name});

final class $$StatEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $StatEntriesTable, StatRow> {
  $$StatEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PokemonStatEntriesTable, List<PokemonStatRow>>
  _pokemonStatEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonStatEntries,
        aliasName: 'stat__id__pokemon_stat__stat_id',
      );

  $$PokemonStatEntriesTableProcessedTableManager get pokemonStatEntriesRefs {
    final manager = $$PokemonStatEntriesTableTableManager(
      $_db,
      $_db.pokemonStatEntries,
    ).filter((f) => f.statId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonStatEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StatEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $StatEntriesTable> {
  $$StatEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonStatEntriesRefs(
    Expression<bool> Function($$PokemonStatEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonStatEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonStatEntries,
      getReferencedColumn: (t) => t.statId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonStatEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonStatEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StatEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StatEntriesTable> {
  $$StatEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StatEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StatEntriesTable> {
  $$StatEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> pokemonStatEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonStatEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonStatEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonStatEntries,
          getReferencedColumn: (t) => t.statId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonStatEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonStatEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$StatEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StatEntriesTable,
          StatRow,
          $$StatEntriesTableFilterComposer,
          $$StatEntriesTableOrderingComposer,
          $$StatEntriesTableAnnotationComposer,
          $$StatEntriesTableCreateCompanionBuilder,
          $$StatEntriesTableUpdateCompanionBuilder,
          (StatRow, $$StatEntriesTableReferences),
          StatRow,
          PrefetchHooks Function({bool pokemonStatEntriesRefs})
        > {
  $$StatEntriesTableTableManager(_$AppDatabase db, $StatEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StatEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StatEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StatEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => StatEntriesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => StatEntriesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StatEntriesTable, StatRow>(table),
                  $$StatEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonStatEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pokemonStatEntriesRefs) db.pokemonStatEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pokemonStatEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      StatRow,
                      $StatEntriesTable,
                      PokemonStatRow,
                      $PokemonStatEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$StatEntriesTableReferences
                          ._pokemonStatEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$StatEntriesTableReferences(
                            db,
                            table,
                            p0,
                          ).pokemonStatEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'stat_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$StatEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StatEntriesTable,
      StatRow,
      $$StatEntriesTableFilterComposer,
      $$StatEntriesTableOrderingComposer,
      $$StatEntriesTableAnnotationComposer,
      $$StatEntriesTableCreateCompanionBuilder,
      $$StatEntriesTableUpdateCompanionBuilder,
      (StatRow, $$StatEntriesTableReferences),
      StatRow,
      PrefetchHooks Function({bool pokemonStatEntriesRefs})
    >;
typedef $$PokemonStatEntriesTableCreateCompanionBuilder =
    PokemonStatEntriesCompanion Function({
      required int pokemonId,
      required int statId,
      required int baseStat,
      required int effort,
      Value<int> rowid,
    });
typedef $$PokemonStatEntriesTableUpdateCompanionBuilder =
    PokemonStatEntriesCompanion Function({
      Value<int> pokemonId,
      Value<int> statId,
      Value<int> baseStat,
      Value<int> effort,
      Value<int> rowid,
    });

final class $$PokemonStatEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonStatEntriesTable,
          PokemonStatRow
        > {
  $$PokemonStatEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonEntriesTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemonEntries.createAlias('pokemon_stat__pokemon_id__pokemon__id');

  $$PokemonEntriesTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonEntriesTableTableManager(
      $_db,
      $_db.pokemonEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StatEntriesTable _statIdTable(_$AppDatabase db) =>
      db.statEntries.createAlias('pokemon_stat__stat_id__stat__id');

  $$StatEntriesTableProcessedTableManager get statId {
    final $_column = $_itemColumn<int>('stat_id')!;

    final manager = $$StatEntriesTableTableManager(
      $_db,
      $_db.statEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_statIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonStatEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonStatEntriesTable> {
  $$PokemonStatEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get baseStat => $composableBuilder(
    column: $table.baseStat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonEntriesTableFilterComposer get pokemonId {
    final $$PokemonEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StatEntriesTableFilterComposer get statId {
    final $$StatEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statId,
      referencedTable: $db.statEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatEntriesTableFilterComposer(
            $db: $db,
            $table: $db.statEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonStatEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonStatEntriesTable> {
  $$PokemonStatEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get baseStat => $composableBuilder(
    column: $table.baseStat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonEntriesTableOrderingComposer get pokemonId {
    final $$PokemonEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StatEntriesTableOrderingComposer get statId {
    final $$StatEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statId,
      referencedTable: $db.statEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.statEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonStatEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonStatEntriesTable> {
  $$PokemonStatEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get baseStat =>
      $composableBuilder(column: $table.baseStat, builder: (column) => column);

  GeneratedColumn<int> get effort =>
      $composableBuilder(column: $table.effort, builder: (column) => column);

  $$PokemonEntriesTableAnnotationComposer get pokemonId {
    final $$PokemonEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StatEntriesTableAnnotationComposer get statId {
    final $$StatEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statId,
      referencedTable: $db.statEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.statEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonStatEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonStatEntriesTable,
          PokemonStatRow,
          $$PokemonStatEntriesTableFilterComposer,
          $$PokemonStatEntriesTableOrderingComposer,
          $$PokemonStatEntriesTableAnnotationComposer,
          $$PokemonStatEntriesTableCreateCompanionBuilder,
          $$PokemonStatEntriesTableUpdateCompanionBuilder,
          (PokemonStatRow, $$PokemonStatEntriesTableReferences),
          PokemonStatRow,
          PrefetchHooks Function({bool pokemonId, bool statId})
        > {
  $$PokemonStatEntriesTableTableManager(
    _$AppDatabase db,
    $PokemonStatEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonStatEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonStatEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonStatEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<int> statId = const Value.absent(),
                Value<int> baseStat = const Value.absent(),
                Value<int> effort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PokemonStatEntriesCompanion(
                pokemonId: pokemonId,
                statId: statId,
                baseStat: baseStat,
                effort: effort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int pokemonId,
                required int statId,
                required int baseStat,
                required int effort,
                Value<int> rowid = const Value.absent(),
              }) => PokemonStatEntriesCompanion.insert(
                pokemonId: pokemonId,
                statId: statId,
                baseStat: baseStat,
                effort: effort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonStatEntriesTable, PokemonStatRow>(table),
                  $$PokemonStatEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonId = false, statId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (pokemonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pokemonId,
                        referencedTable: $$PokemonStatEntriesTableReferences
                            ._pokemonIdTable(db),
                        referencedColumn: $$PokemonStatEntriesTableReferences
                            ._pokemonIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (statId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.statId,
                        referencedTable: $$PokemonStatEntriesTableReferences
                            ._statIdTable(db),
                        referencedColumn: $$PokemonStatEntriesTableReferences
                            ._statIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PokemonStatEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonStatEntriesTable,
      PokemonStatRow,
      $$PokemonStatEntriesTableFilterComposer,
      $$PokemonStatEntriesTableOrderingComposer,
      $$PokemonStatEntriesTableAnnotationComposer,
      $$PokemonStatEntriesTableCreateCompanionBuilder,
      $$PokemonStatEntriesTableUpdateCompanionBuilder,
      (PokemonStatRow, $$PokemonStatEntriesTableReferences),
      PokemonStatRow,
      PrefetchHooks Function({bool pokemonId, bool statId})
    >;
typedef $$AbilityEntriesTableCreateCompanionBuilder =
    AbilityEntriesCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> spanishName,
      Value<String?> shortEffect,
      Value<String?> shortEffectLanguage,
    });
typedef $$AbilityEntriesTableUpdateCompanionBuilder =
    AbilityEntriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> spanishName,
      Value<String?> shortEffect,
      Value<String?> shortEffectLanguage,
    });

final class $$AbilityEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $AbilityEntriesTable, AbilityRow> {
  $$AbilityEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $PokemonAbilityEntriesTable,
    List<PokemonAbilityRow>
  >
  _pokemonAbilityEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonAbilityEntries,
        aliasName: 'ability__id__pokemon_ability__ability_id',
      );

  $$PokemonAbilityEntriesTableProcessedTableManager
  get pokemonAbilityEntriesRefs {
    final manager = $$PokemonAbilityEntriesTableTableManager(
      $_db,
      $_db.pokemonAbilityEntries,
    ).filter((f) => f.abilityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonAbilityEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AbilityEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AbilityEntriesTable> {
  $$AbilityEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spanishName => $composableBuilder(
    column: $table.spanishName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortEffect => $composableBuilder(
    column: $table.shortEffect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortEffectLanguage => $composableBuilder(
    column: $table.shortEffectLanguage,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonAbilityEntriesRefs(
    Expression<bool> Function($$PokemonAbilityEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonAbilityEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonAbilityEntries,
          getReferencedColumn: (t) => t.abilityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonAbilityEntriesTableFilterComposer(
                $db: $db,
                $table: $db.pokemonAbilityEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AbilityEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AbilityEntriesTable> {
  $$AbilityEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spanishName => $composableBuilder(
    column: $table.spanishName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortEffect => $composableBuilder(
    column: $table.shortEffect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortEffectLanguage => $composableBuilder(
    column: $table.shortEffectLanguage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AbilityEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AbilityEntriesTable> {
  $$AbilityEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get spanishName => $composableBuilder(
    column: $table.spanishName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shortEffect => $composableBuilder(
    column: $table.shortEffect,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shortEffectLanguage => $composableBuilder(
    column: $table.shortEffectLanguage,
    builder: (column) => column,
  );

  Expression<T> pokemonAbilityEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonAbilityEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonAbilityEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonAbilityEntries,
          getReferencedColumn: (t) => t.abilityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonAbilityEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonAbilityEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AbilityEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AbilityEntriesTable,
          AbilityRow,
          $$AbilityEntriesTableFilterComposer,
          $$AbilityEntriesTableOrderingComposer,
          $$AbilityEntriesTableAnnotationComposer,
          $$AbilityEntriesTableCreateCompanionBuilder,
          $$AbilityEntriesTableUpdateCompanionBuilder,
          (AbilityRow, $$AbilityEntriesTableReferences),
          AbilityRow,
          PrefetchHooks Function({bool pokemonAbilityEntriesRefs})
        > {
  $$AbilityEntriesTableTableManager(
    _$AppDatabase db,
    $AbilityEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AbilityEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AbilityEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AbilityEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> spanishName = const Value.absent(),
                Value<String?> shortEffect = const Value.absent(),
                Value<String?> shortEffectLanguage = const Value.absent(),
              }) => AbilityEntriesCompanion(
                id: id,
                name: name,
                spanishName: spanishName,
                shortEffect: shortEffect,
                shortEffectLanguage: shortEffectLanguage,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> spanishName = const Value.absent(),
                Value<String?> shortEffect = const Value.absent(),
                Value<String?> shortEffectLanguage = const Value.absent(),
              }) => AbilityEntriesCompanion.insert(
                id: id,
                name: name,
                spanishName: spanishName,
                shortEffect: shortEffect,
                shortEffectLanguage: shortEffectLanguage,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AbilityEntriesTable, AbilityRow>(table),
                  $$AbilityEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonAbilityEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pokemonAbilityEntriesRefs) db.pokemonAbilityEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pokemonAbilityEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      AbilityRow,
                      $AbilityEntriesTable,
                      PokemonAbilityRow,
                      $PokemonAbilityEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$AbilityEntriesTableReferences
                          ._pokemonAbilityEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AbilityEntriesTableReferences(
                            db,
                            table,
                            p0,
                          ).pokemonAbilityEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'ability_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AbilityEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AbilityEntriesTable,
      AbilityRow,
      $$AbilityEntriesTableFilterComposer,
      $$AbilityEntriesTableOrderingComposer,
      $$AbilityEntriesTableAnnotationComposer,
      $$AbilityEntriesTableCreateCompanionBuilder,
      $$AbilityEntriesTableUpdateCompanionBuilder,
      (AbilityRow, $$AbilityEntriesTableReferences),
      AbilityRow,
      PrefetchHooks Function({bool pokemonAbilityEntriesRefs})
    >;
typedef $$PokemonAbilityEntriesTableCreateCompanionBuilder =
    PokemonAbilityEntriesCompanion Function({
      required int pokemonId,
      required int slot,
      required int abilityId,
      required bool isHidden,
      Value<int> rowid,
    });
typedef $$PokemonAbilityEntriesTableUpdateCompanionBuilder =
    PokemonAbilityEntriesCompanion Function({
      Value<int> pokemonId,
      Value<int> slot,
      Value<int> abilityId,
      Value<bool> isHidden,
      Value<int> rowid,
    });

final class $$PokemonAbilityEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonAbilityEntriesTable,
          PokemonAbilityRow
        > {
  $$PokemonAbilityEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonEntriesTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemonEntries.createAlias('pokemon_ability__pokemon_id__pokemon__id');

  $$PokemonEntriesTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonEntriesTableTableManager(
      $_db,
      $_db.pokemonEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AbilityEntriesTable _abilityIdTable(_$AppDatabase db) =>
      db.abilityEntries.createAlias('pokemon_ability__ability_id__ability__id');

  $$AbilityEntriesTableProcessedTableManager get abilityId {
    final $_column = $_itemColumn<int>('ability_id')!;

    final manager = $$AbilityEntriesTableTableManager(
      $_db,
      $_db.abilityEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_abilityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonAbilityEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonAbilityEntriesTable> {
  $$PokemonAbilityEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonEntriesTableFilterComposer get pokemonId {
    final $$PokemonEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AbilityEntriesTableFilterComposer get abilityId {
    final $$AbilityEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.abilityId,
      referencedTable: $db.abilityEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AbilityEntriesTableFilterComposer(
            $db: $db,
            $table: $db.abilityEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonAbilityEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonAbilityEntriesTable> {
  $$PokemonAbilityEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonEntriesTableOrderingComposer get pokemonId {
    final $$PokemonEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AbilityEntriesTableOrderingComposer get abilityId {
    final $$AbilityEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.abilityId,
      referencedTable: $db.abilityEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AbilityEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.abilityEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonAbilityEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonAbilityEntriesTable> {
  $$PokemonAbilityEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  $$PokemonEntriesTableAnnotationComposer get pokemonId {
    final $$PokemonEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AbilityEntriesTableAnnotationComposer get abilityId {
    final $$AbilityEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.abilityId,
      referencedTable: $db.abilityEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AbilityEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.abilityEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonAbilityEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonAbilityEntriesTable,
          PokemonAbilityRow,
          $$PokemonAbilityEntriesTableFilterComposer,
          $$PokemonAbilityEntriesTableOrderingComposer,
          $$PokemonAbilityEntriesTableAnnotationComposer,
          $$PokemonAbilityEntriesTableCreateCompanionBuilder,
          $$PokemonAbilityEntriesTableUpdateCompanionBuilder,
          (PokemonAbilityRow, $$PokemonAbilityEntriesTableReferences),
          PokemonAbilityRow,
          PrefetchHooks Function({bool pokemonId, bool abilityId})
        > {
  $$PokemonAbilityEntriesTableTableManager(
    _$AppDatabase db,
    $PokemonAbilityEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonAbilityEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PokemonAbilityEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PokemonAbilityEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<int> abilityId = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PokemonAbilityEntriesCompanion(
                pokemonId: pokemonId,
                slot: slot,
                abilityId: abilityId,
                isHidden: isHidden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int pokemonId,
                required int slot,
                required int abilityId,
                required bool isHidden,
                Value<int> rowid = const Value.absent(),
              }) => PokemonAbilityEntriesCompanion.insert(
                pokemonId: pokemonId,
                slot: slot,
                abilityId: abilityId,
                isHidden: isHidden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonAbilityEntriesTable, PokemonAbilityRow>(
                    table,
                  ),
                  $$PokemonAbilityEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonId = false, abilityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (pokemonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pokemonId,
                        referencedTable: $$PokemonAbilityEntriesTableReferences
                            ._pokemonIdTable(db),
                        referencedColumn: $$PokemonAbilityEntriesTableReferences
                            ._pokemonIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (abilityId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.abilityId,
                        referencedTable: $$PokemonAbilityEntriesTableReferences
                            ._abilityIdTable(db),
                        referencedColumn: $$PokemonAbilityEntriesTableReferences
                            ._abilityIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PokemonAbilityEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonAbilityEntriesTable,
      PokemonAbilityRow,
      $$PokemonAbilityEntriesTableFilterComposer,
      $$PokemonAbilityEntriesTableOrderingComposer,
      $$PokemonAbilityEntriesTableAnnotationComposer,
      $$PokemonAbilityEntriesTableCreateCompanionBuilder,
      $$PokemonAbilityEntriesTableUpdateCompanionBuilder,
      (PokemonAbilityRow, $$PokemonAbilityEntriesTableReferences),
      PokemonAbilityRow,
      PrefetchHooks Function({bool pokemonId, bool abilityId})
    >;
typedef $$MoveEntriesTableCreateCompanionBuilder =
    MoveEntriesCompanion Function({
      Value<int> id,
      required String name,
      Value<int?> power,
      Value<int?> accuracy,
      Value<int?> pp,
      Value<int?> priority,
      Value<int?> typeId,
      Value<String?> damageClass,
      Value<String?> spanishName,
      Value<String?> flavorTextEs,
      Value<String?> flavorTextEn,
    });
typedef $$MoveEntriesTableUpdateCompanionBuilder =
    MoveEntriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int?> power,
      Value<int?> accuracy,
      Value<int?> pp,
      Value<int?> priority,
      Value<int?> typeId,
      Value<String?> damageClass,
      Value<String?> spanishName,
      Value<String?> flavorTextEs,
      Value<String?> flavorTextEn,
    });

final class $$MoveEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $MoveEntriesTable, MoveRow> {
  $$MoveEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PokemonMoveEntriesTable, List<PokemonMoveRow>>
  _pokemonMoveEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonMoveEntries,
        aliasName: 'move__id__pokemon_move__move_id',
      );

  $$PokemonMoveEntriesTableProcessedTableManager get pokemonMoveEntriesRefs {
    final manager = $$PokemonMoveEntriesTableTableManager(
      $_db,
      $_db.pokemonMoveEntries,
    ).filter((f) => f.moveId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonMoveEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MoveEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MoveEntriesTable> {
  $$MoveEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pp => $composableBuilder(
    column: $table.pp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get damageClass => $composableBuilder(
    column: $table.damageClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spanishName => $composableBuilder(
    column: $table.spanishName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flavorTextEs => $composableBuilder(
    column: $table.flavorTextEs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flavorTextEn => $composableBuilder(
    column: $table.flavorTextEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonMoveEntriesRefs(
    Expression<bool> Function($$PokemonMoveEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonMoveEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveEntries,
      getReferencedColumn: (t) => t.moveId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonMoveEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MoveEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MoveEntriesTable> {
  $$MoveEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pp => $composableBuilder(
    column: $table.pp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get damageClass => $composableBuilder(
    column: $table.damageClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spanishName => $composableBuilder(
    column: $table.spanishName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flavorTextEs => $composableBuilder(
    column: $table.flavorTextEs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flavorTextEn => $composableBuilder(
    column: $table.flavorTextEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoveEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoveEntriesTable> {
  $$MoveEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get power =>
      $composableBuilder(column: $table.power, builder: (column) => column);

  GeneratedColumn<int> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<int> get pp =>
      $composableBuilder(column: $table.pp, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get typeId =>
      $composableBuilder(column: $table.typeId, builder: (column) => column);

  GeneratedColumn<String> get damageClass => $composableBuilder(
    column: $table.damageClass,
    builder: (column) => column,
  );

  GeneratedColumn<String> get spanishName => $composableBuilder(
    column: $table.spanishName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get flavorTextEs => $composableBuilder(
    column: $table.flavorTextEs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get flavorTextEn => $composableBuilder(
    column: $table.flavorTextEn,
    builder: (column) => column,
  );

  Expression<T> pokemonMoveEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonMoveEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonMoveEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonMoveEntries,
          getReferencedColumn: (t) => t.moveId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonMoveEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonMoveEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MoveEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoveEntriesTable,
          MoveRow,
          $$MoveEntriesTableFilterComposer,
          $$MoveEntriesTableOrderingComposer,
          $$MoveEntriesTableAnnotationComposer,
          $$MoveEntriesTableCreateCompanionBuilder,
          $$MoveEntriesTableUpdateCompanionBuilder,
          (MoveRow, $$MoveEntriesTableReferences),
          MoveRow,
          PrefetchHooks Function({bool pokemonMoveEntriesRefs})
        > {
  $$MoveEntriesTableTableManager(_$AppDatabase db, $MoveEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoveEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoveEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoveEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> power = const Value.absent(),
                Value<int?> accuracy = const Value.absent(),
                Value<int?> pp = const Value.absent(),
                Value<int?> priority = const Value.absent(),
                Value<int?> typeId = const Value.absent(),
                Value<String?> damageClass = const Value.absent(),
                Value<String?> spanishName = const Value.absent(),
                Value<String?> flavorTextEs = const Value.absent(),
                Value<String?> flavorTextEn = const Value.absent(),
              }) => MoveEntriesCompanion(
                id: id,
                name: name,
                power: power,
                accuracy: accuracy,
                pp: pp,
                priority: priority,
                typeId: typeId,
                damageClass: damageClass,
                spanishName: spanishName,
                flavorTextEs: flavorTextEs,
                flavorTextEn: flavorTextEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> power = const Value.absent(),
                Value<int?> accuracy = const Value.absent(),
                Value<int?> pp = const Value.absent(),
                Value<int?> priority = const Value.absent(),
                Value<int?> typeId = const Value.absent(),
                Value<String?> damageClass = const Value.absent(),
                Value<String?> spanishName = const Value.absent(),
                Value<String?> flavorTextEs = const Value.absent(),
                Value<String?> flavorTextEn = const Value.absent(),
              }) => MoveEntriesCompanion.insert(
                id: id,
                name: name,
                power: power,
                accuracy: accuracy,
                pp: pp,
                priority: priority,
                typeId: typeId,
                damageClass: damageClass,
                spanishName: spanishName,
                flavorTextEs: flavorTextEs,
                flavorTextEn: flavorTextEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoveEntriesTable, MoveRow>(table),
                  $$MoveEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonMoveEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pokemonMoveEntriesRefs) db.pokemonMoveEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pokemonMoveEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      MoveRow,
                      $MoveEntriesTable,
                      PokemonMoveRow,
                      $PokemonMoveEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$MoveEntriesTableReferences
                          ._pokemonMoveEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MoveEntriesTableReferences(
                            db,
                            table,
                            p0,
                          ).pokemonMoveEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'move_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MoveEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoveEntriesTable,
      MoveRow,
      $$MoveEntriesTableFilterComposer,
      $$MoveEntriesTableOrderingComposer,
      $$MoveEntriesTableAnnotationComposer,
      $$MoveEntriesTableCreateCompanionBuilder,
      $$MoveEntriesTableUpdateCompanionBuilder,
      (MoveRow, $$MoveEntriesTableReferences),
      MoveRow,
      PrefetchHooks Function({bool pokemonMoveEntriesRefs})
    >;
typedef $$VersionGroupEntriesTableCreateCompanionBuilder =
    VersionGroupEntriesCompanion Function({
      Value<int> id,
      required String name,
    });
typedef $$VersionGroupEntriesTableUpdateCompanionBuilder =
    VersionGroupEntriesCompanion Function({Value<int> id, Value<String> name});

final class $$VersionGroupEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $VersionGroupEntriesTable,
          VersionGroupRow
        > {
  $$VersionGroupEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PokemonMoveEntriesTable, List<PokemonMoveRow>>
  _pokemonMoveEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonMoveEntries,
        aliasName: 'version_group__id__pokemon_move__version_group_id',
      );

  $$PokemonMoveEntriesTableProcessedTableManager get pokemonMoveEntriesRefs {
    final manager = $$PokemonMoveEntriesTableTableManager(
      $_db,
      $_db.pokemonMoveEntries,
    ).filter((f) => f.versionGroupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonMoveEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VersionGroupEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $VersionGroupEntriesTable> {
  $$VersionGroupEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonMoveEntriesRefs(
    Expression<bool> Function($$PokemonMoveEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonMoveEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveEntries,
      getReferencedColumn: (t) => t.versionGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonMoveEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VersionGroupEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $VersionGroupEntriesTable> {
  $$VersionGroupEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VersionGroupEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VersionGroupEntriesTable> {
  $$VersionGroupEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> pokemonMoveEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonMoveEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonMoveEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonMoveEntries,
          getReferencedColumn: (t) => t.versionGroupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonMoveEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonMoveEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$VersionGroupEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VersionGroupEntriesTable,
          VersionGroupRow,
          $$VersionGroupEntriesTableFilterComposer,
          $$VersionGroupEntriesTableOrderingComposer,
          $$VersionGroupEntriesTableAnnotationComposer,
          $$VersionGroupEntriesTableCreateCompanionBuilder,
          $$VersionGroupEntriesTableUpdateCompanionBuilder,
          (VersionGroupRow, $$VersionGroupEntriesTableReferences),
          VersionGroupRow,
          PrefetchHooks Function({bool pokemonMoveEntriesRefs})
        > {
  $$VersionGroupEntriesTableTableManager(
    _$AppDatabase db,
    $VersionGroupEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VersionGroupEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VersionGroupEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VersionGroupEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => VersionGroupEntriesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => VersionGroupEntriesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VersionGroupEntriesTable, VersionGroupRow>(
                    table,
                  ),
                  $$VersionGroupEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonMoveEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pokemonMoveEntriesRefs) db.pokemonMoveEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pokemonMoveEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      VersionGroupRow,
                      $VersionGroupEntriesTable,
                      PokemonMoveRow,
                      $PokemonMoveEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$VersionGroupEntriesTableReferences
                          ._pokemonMoveEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$VersionGroupEntriesTableReferences(
                            db,
                            table,
                            p0,
                          ).pokemonMoveEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'version_group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$VersionGroupEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VersionGroupEntriesTable,
      VersionGroupRow,
      $$VersionGroupEntriesTableFilterComposer,
      $$VersionGroupEntriesTableOrderingComposer,
      $$VersionGroupEntriesTableAnnotationComposer,
      $$VersionGroupEntriesTableCreateCompanionBuilder,
      $$VersionGroupEntriesTableUpdateCompanionBuilder,
      (VersionGroupRow, $$VersionGroupEntriesTableReferences),
      VersionGroupRow,
      PrefetchHooks Function({bool pokemonMoveEntriesRefs})
    >;
typedef $$MoveLearnMethodEntriesTableCreateCompanionBuilder =
    MoveLearnMethodEntriesCompanion Function({
      Value<int> id,
      required String name,
    });
typedef $$MoveLearnMethodEntriesTableUpdateCompanionBuilder =
    MoveLearnMethodEntriesCompanion Function({
      Value<int> id,
      Value<String> name,
    });

final class $$MoveLearnMethodEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MoveLearnMethodEntriesTable,
          MoveLearnMethodRow
        > {
  $$MoveLearnMethodEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PokemonMoveEntriesTable, List<PokemonMoveRow>>
  _pokemonMoveEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonMoveEntries,
        aliasName: 'move_learn_method__id__pokemon_move__learn_method_id',
      );

  $$PokemonMoveEntriesTableProcessedTableManager get pokemonMoveEntriesRefs {
    final manager = $$PokemonMoveEntriesTableTableManager(
      $_db,
      $_db.pokemonMoveEntries,
    ).filter((f) => f.learnMethodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonMoveEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MoveLearnMethodEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MoveLearnMethodEntriesTable> {
  $$MoveLearnMethodEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonMoveEntriesRefs(
    Expression<bool> Function($$PokemonMoveEntriesTableFilterComposer f) f,
  ) {
    final $$PokemonMoveEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveEntries,
      getReferencedColumn: (t) => t.learnMethodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonMoveEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MoveLearnMethodEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MoveLearnMethodEntriesTable> {
  $$MoveLearnMethodEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoveLearnMethodEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoveLearnMethodEntriesTable> {
  $$MoveLearnMethodEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> pokemonMoveEntriesRefs<T extends Object>(
    Expression<T> Function($$PokemonMoveEntriesTableAnnotationComposer a) f,
  ) {
    final $$PokemonMoveEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonMoveEntries,
          getReferencedColumn: (t) => t.learnMethodId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonMoveEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonMoveEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MoveLearnMethodEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoveLearnMethodEntriesTable,
          MoveLearnMethodRow,
          $$MoveLearnMethodEntriesTableFilterComposer,
          $$MoveLearnMethodEntriesTableOrderingComposer,
          $$MoveLearnMethodEntriesTableAnnotationComposer,
          $$MoveLearnMethodEntriesTableCreateCompanionBuilder,
          $$MoveLearnMethodEntriesTableUpdateCompanionBuilder,
          (MoveLearnMethodRow, $$MoveLearnMethodEntriesTableReferences),
          MoveLearnMethodRow,
          PrefetchHooks Function({bool pokemonMoveEntriesRefs})
        > {
  $$MoveLearnMethodEntriesTableTableManager(
    _$AppDatabase db,
    $MoveLearnMethodEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoveLearnMethodEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MoveLearnMethodEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MoveLearnMethodEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => MoveLearnMethodEntriesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => MoveLearnMethodEntriesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoveLearnMethodEntriesTable, MoveLearnMethodRow>(
                    table,
                  ),
                  $$MoveLearnMethodEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonMoveEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pokemonMoveEntriesRefs) db.pokemonMoveEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pokemonMoveEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      MoveLearnMethodRow,
                      $MoveLearnMethodEntriesTable,
                      PokemonMoveRow,
                      $PokemonMoveEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$MoveLearnMethodEntriesTableReferences
                          ._pokemonMoveEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MoveLearnMethodEntriesTableReferences(
                            db,
                            table,
                            p0,
                          ).pokemonMoveEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'learn_method_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MoveLearnMethodEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoveLearnMethodEntriesTable,
      MoveLearnMethodRow,
      $$MoveLearnMethodEntriesTableFilterComposer,
      $$MoveLearnMethodEntriesTableOrderingComposer,
      $$MoveLearnMethodEntriesTableAnnotationComposer,
      $$MoveLearnMethodEntriesTableCreateCompanionBuilder,
      $$MoveLearnMethodEntriesTableUpdateCompanionBuilder,
      (MoveLearnMethodRow, $$MoveLearnMethodEntriesTableReferences),
      MoveLearnMethodRow,
      PrefetchHooks Function({bool pokemonMoveEntriesRefs})
    >;
typedef $$PokemonMoveEntriesTableCreateCompanionBuilder =
    PokemonMoveEntriesCompanion Function({
      required int pokemonId,
      required int versionGroupId,
      required int learnMethodId,
      required int moveId,
      required int level,
      Value<int> rowid,
    });
typedef $$PokemonMoveEntriesTableUpdateCompanionBuilder =
    PokemonMoveEntriesCompanion Function({
      Value<int> pokemonId,
      Value<int> versionGroupId,
      Value<int> learnMethodId,
      Value<int> moveId,
      Value<int> level,
      Value<int> rowid,
    });

final class $$PokemonMoveEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonMoveEntriesTable,
          PokemonMoveRow
        > {
  $$PokemonMoveEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonEntriesTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemonEntries.createAlias('pokemon_move__pokemon_id__pokemon__id');

  $$PokemonEntriesTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonEntriesTableTableManager(
      $_db,
      $_db.pokemonEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VersionGroupEntriesTable _versionGroupIdTable(_$AppDatabase db) => db
      .versionGroupEntries
      .createAlias('pokemon_move__version_group_id__version_group__id');

  $$VersionGroupEntriesTableProcessedTableManager get versionGroupId {
    final $_column = $_itemColumn<int>('version_group_id')!;

    final manager = $$VersionGroupEntriesTableTableManager(
      $_db,
      $_db.versionGroupEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_versionGroupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MoveLearnMethodEntriesTable _learnMethodIdTable(_$AppDatabase db) =>
      db.moveLearnMethodEntries.createAlias(
        'pokemon_move__learn_method_id__move_learn_method__id',
      );

  $$MoveLearnMethodEntriesTableProcessedTableManager get learnMethodId {
    final $_column = $_itemColumn<int>('learn_method_id')!;

    final manager = $$MoveLearnMethodEntriesTableTableManager(
      $_db,
      $_db.moveLearnMethodEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_learnMethodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MoveEntriesTable _moveIdTable(_$AppDatabase db) =>
      db.moveEntries.createAlias('pokemon_move__move_id__move__id');

  $$MoveEntriesTableProcessedTableManager get moveId {
    final $_column = $_itemColumn<int>('move_id')!;

    final manager = $$MoveEntriesTableTableManager(
      $_db,
      $_db.moveEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_moveIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonMoveEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonMoveEntriesTable> {
  $$PokemonMoveEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonEntriesTableFilterComposer get pokemonId {
    final $$PokemonEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VersionGroupEntriesTableFilterComposer get versionGroupId {
    final $$VersionGroupEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.versionGroupId,
      referencedTable: $db.versionGroupEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VersionGroupEntriesTableFilterComposer(
            $db: $db,
            $table: $db.versionGroupEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoveLearnMethodEntriesTableFilterComposer get learnMethodId {
    final $$MoveLearnMethodEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.learnMethodId,
          referencedTable: $db.moveLearnMethodEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MoveLearnMethodEntriesTableFilterComposer(
                $db: $db,
                $table: $db.moveLearnMethodEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$MoveEntriesTableFilterComposer get moveId {
    final $$MoveEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moveId,
      referencedTable: $db.moveEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoveEntriesTableFilterComposer(
            $db: $db,
            $table: $db.moveEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonMoveEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonMoveEntriesTable> {
  $$PokemonMoveEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonEntriesTableOrderingComposer get pokemonId {
    final $$PokemonEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VersionGroupEntriesTableOrderingComposer get versionGroupId {
    final $$VersionGroupEntriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.versionGroupId,
          referencedTable: $db.versionGroupEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VersionGroupEntriesTableOrderingComposer(
                $db: $db,
                $table: $db.versionGroupEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$MoveLearnMethodEntriesTableOrderingComposer get learnMethodId {
    final $$MoveLearnMethodEntriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.learnMethodId,
          referencedTable: $db.moveLearnMethodEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MoveLearnMethodEntriesTableOrderingComposer(
                $db: $db,
                $table: $db.moveLearnMethodEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$MoveEntriesTableOrderingComposer get moveId {
    final $$MoveEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moveId,
      referencedTable: $db.moveEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoveEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.moveEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonMoveEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonMoveEntriesTable> {
  $$PokemonMoveEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  $$PokemonEntriesTableAnnotationComposer get pokemonId {
    final $$PokemonEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VersionGroupEntriesTableAnnotationComposer get versionGroupId {
    final $$VersionGroupEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.versionGroupId,
          referencedTable: $db.versionGroupEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VersionGroupEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.versionGroupEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$MoveLearnMethodEntriesTableAnnotationComposer get learnMethodId {
    final $$MoveLearnMethodEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.learnMethodId,
          referencedTable: $db.moveLearnMethodEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MoveLearnMethodEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.moveLearnMethodEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$MoveEntriesTableAnnotationComposer get moveId {
    final $$MoveEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moveId,
      referencedTable: $db.moveEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoveEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.moveEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonMoveEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonMoveEntriesTable,
          PokemonMoveRow,
          $$PokemonMoveEntriesTableFilterComposer,
          $$PokemonMoveEntriesTableOrderingComposer,
          $$PokemonMoveEntriesTableAnnotationComposer,
          $$PokemonMoveEntriesTableCreateCompanionBuilder,
          $$PokemonMoveEntriesTableUpdateCompanionBuilder,
          (PokemonMoveRow, $$PokemonMoveEntriesTableReferences),
          PokemonMoveRow,
          PrefetchHooks Function({
            bool pokemonId,
            bool versionGroupId,
            bool learnMethodId,
            bool moveId,
          })
        > {
  $$PokemonMoveEntriesTableTableManager(
    _$AppDatabase db,
    $PokemonMoveEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonMoveEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonMoveEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonMoveEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<int> versionGroupId = const Value.absent(),
                Value<int> learnMethodId = const Value.absent(),
                Value<int> moveId = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PokemonMoveEntriesCompanion(
                pokemonId: pokemonId,
                versionGroupId: versionGroupId,
                learnMethodId: learnMethodId,
                moveId: moveId,
                level: level,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int pokemonId,
                required int versionGroupId,
                required int learnMethodId,
                required int moveId,
                required int level,
                Value<int> rowid = const Value.absent(),
              }) => PokemonMoveEntriesCompanion.insert(
                pokemonId: pokemonId,
                versionGroupId: versionGroupId,
                learnMethodId: learnMethodId,
                moveId: moveId,
                level: level,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonMoveEntriesTable, PokemonMoveRow>(table),
                  $$PokemonMoveEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pokemonId = false,
                versionGroupId = false,
                learnMethodId = false,
                moveId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (pokemonId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pokemonId,
                            referencedTable: $$PokemonMoveEntriesTableReferences
                                ._pokemonIdTable(db),
                            referencedColumn:
                                $$PokemonMoveEntriesTableReferences
                                    ._pokemonIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (versionGroupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.versionGroupId,
                            referencedTable: $$PokemonMoveEntriesTableReferences
                                ._versionGroupIdTable(db),
                            referencedColumn:
                                $$PokemonMoveEntriesTableReferences
                                    ._versionGroupIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (learnMethodId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.learnMethodId,
                            referencedTable: $$PokemonMoveEntriesTableReferences
                                ._learnMethodIdTable(db),
                            referencedColumn:
                                $$PokemonMoveEntriesTableReferences
                                    ._learnMethodIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (moveId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.moveId,
                            referencedTable: $$PokemonMoveEntriesTableReferences
                                ._moveIdTable(db),
                            referencedColumn:
                                $$PokemonMoveEntriesTableReferences
                                    ._moveIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PokemonMoveEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonMoveEntriesTable,
      PokemonMoveRow,
      $$PokemonMoveEntriesTableFilterComposer,
      $$PokemonMoveEntriesTableOrderingComposer,
      $$PokemonMoveEntriesTableAnnotationComposer,
      $$PokemonMoveEntriesTableCreateCompanionBuilder,
      $$PokemonMoveEntriesTableUpdateCompanionBuilder,
      (PokemonMoveRow, $$PokemonMoveEntriesTableReferences),
      PokemonMoveRow,
      PrefetchHooks Function({
        bool pokemonId,
        bool versionGroupId,
        bool learnMethodId,
        bool moveId,
      })
    >;
typedef $$SpeciesEntriesTableCreateCompanionBuilder =
    SpeciesEntriesCompanion Function({
      Value<int> id,
      required String name,
      Value<int?> evolutionChainId,
      Value<int?> evolvesFromSpeciesId,
      Value<int?> sortOrder,
    });
typedef $$SpeciesEntriesTableUpdateCompanionBuilder =
    SpeciesEntriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int?> evolutionChainId,
      Value<int?> evolvesFromSpeciesId,
      Value<int?> sortOrder,
    });

final class $$SpeciesEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $SpeciesEntriesTable, SpeciesRow> {
  $$SpeciesEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$EvolutionEntriesTable, List<EvolutionRow>>
  _evolutionEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.evolutionEntries,
    aliasName: 'pokemon_species__id__evolution__species_id',
  );

  $$EvolutionEntriesTableProcessedTableManager get evolutionEntriesRefs {
    final manager = $$EvolutionEntriesTableTableManager(
      $_db,
      $_db.evolutionEntries,
    ).filter((f) => f.speciesId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _evolutionEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $SpeciesEggGroupEntriesTable,
    List<SpeciesEggGroupRow>
  >
  _speciesEggGroupEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.speciesEggGroupEntries,
        aliasName: 'pokemon_species__id__species_egg_group__species_id',
      );

  $$SpeciesEggGroupEntriesTableProcessedTableManager
  get speciesEggGroupEntriesRefs {
    final manager = $$SpeciesEggGroupEntriesTableTableManager(
      $_db,
      $_db.speciesEggGroupEntries,
    ).filter((f) => f.speciesId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _speciesEggGroupEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SpeciesEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SpeciesEntriesTable> {
  $$SpeciesEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get evolutionChainId => $composableBuilder(
    column: $table.evolutionChainId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get evolvesFromSpeciesId => $composableBuilder(
    column: $table.evolvesFromSpeciesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> evolutionEntriesRefs(
    Expression<bool> Function($$EvolutionEntriesTableFilterComposer f) f,
  ) {
    final $$EvolutionEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evolutionEntries,
      getReferencedColumn: (t) => t.speciesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvolutionEntriesTableFilterComposer(
            $db: $db,
            $table: $db.evolutionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> speciesEggGroupEntriesRefs(
    Expression<bool> Function($$SpeciesEggGroupEntriesTableFilterComposer f) f,
  ) {
    final $$SpeciesEggGroupEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.speciesEggGroupEntries,
          getReferencedColumn: (t) => t.speciesId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SpeciesEggGroupEntriesTableFilterComposer(
                $db: $db,
                $table: $db.speciesEggGroupEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SpeciesEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SpeciesEntriesTable> {
  $$SpeciesEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get evolutionChainId => $composableBuilder(
    column: $table.evolutionChainId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get evolvesFromSpeciesId => $composableBuilder(
    column: $table.evolvesFromSpeciesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpeciesEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpeciesEntriesTable> {
  $$SpeciesEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get evolutionChainId => $composableBuilder(
    column: $table.evolutionChainId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get evolvesFromSpeciesId => $composableBuilder(
    column: $table.evolvesFromSpeciesId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> evolutionEntriesRefs<T extends Object>(
    Expression<T> Function($$EvolutionEntriesTableAnnotationComposer a) f,
  ) {
    final $$EvolutionEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evolutionEntries,
      getReferencedColumn: (t) => t.speciesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvolutionEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.evolutionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> speciesEggGroupEntriesRefs<T extends Object>(
    Expression<T> Function($$SpeciesEggGroupEntriesTableAnnotationComposer a) f,
  ) {
    final $$SpeciesEggGroupEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.speciesEggGroupEntries,
          getReferencedColumn: (t) => t.speciesId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SpeciesEggGroupEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.speciesEggGroupEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SpeciesEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpeciesEntriesTable,
          SpeciesRow,
          $$SpeciesEntriesTableFilterComposer,
          $$SpeciesEntriesTableOrderingComposer,
          $$SpeciesEntriesTableAnnotationComposer,
          $$SpeciesEntriesTableCreateCompanionBuilder,
          $$SpeciesEntriesTableUpdateCompanionBuilder,
          (SpeciesRow, $$SpeciesEntriesTableReferences),
          SpeciesRow,
          PrefetchHooks Function({
            bool evolutionEntriesRefs,
            bool speciesEggGroupEntriesRefs,
          })
        > {
  $$SpeciesEntriesTableTableManager(
    _$AppDatabase db,
    $SpeciesEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpeciesEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpeciesEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpeciesEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> evolutionChainId = const Value.absent(),
                Value<int?> evolvesFromSpeciesId = const Value.absent(),
                Value<int?> sortOrder = const Value.absent(),
              }) => SpeciesEntriesCompanion(
                id: id,
                name: name,
                evolutionChainId: evolutionChainId,
                evolvesFromSpeciesId: evolvesFromSpeciesId,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> evolutionChainId = const Value.absent(),
                Value<int?> evolvesFromSpeciesId = const Value.absent(),
                Value<int?> sortOrder = const Value.absent(),
              }) => SpeciesEntriesCompanion.insert(
                id: id,
                name: name,
                evolutionChainId: evolutionChainId,
                evolvesFromSpeciesId: evolvesFromSpeciesId,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpeciesEntriesTable, SpeciesRow>(table),
                  $$SpeciesEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                evolutionEntriesRefs = false,
                speciesEggGroupEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (evolutionEntriesRefs) db.evolutionEntries,
                    if (speciesEggGroupEntriesRefs) db.speciesEggGroupEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (evolutionEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          SpeciesRow,
                          $SpeciesEntriesTable,
                          EvolutionRow,
                          $EvolutionEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SpeciesEntriesTableReferences
                              ._evolutionEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SpeciesEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).evolutionEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'species_id',
                          typedResults: items,
                        ),
                      if (speciesEggGroupEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          SpeciesRow,
                          $SpeciesEntriesTable,
                          SpeciesEggGroupRow,
                          $SpeciesEggGroupEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SpeciesEntriesTableReferences
                              ._speciesEggGroupEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SpeciesEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).speciesEggGroupEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'species_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SpeciesEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpeciesEntriesTable,
      SpeciesRow,
      $$SpeciesEntriesTableFilterComposer,
      $$SpeciesEntriesTableOrderingComposer,
      $$SpeciesEntriesTableAnnotationComposer,
      $$SpeciesEntriesTableCreateCompanionBuilder,
      $$SpeciesEntriesTableUpdateCompanionBuilder,
      (SpeciesRow, $$SpeciesEntriesTableReferences),
      SpeciesRow,
      PrefetchHooks Function({
        bool evolutionEntriesRefs,
        bool speciesEggGroupEntriesRefs,
      })
    >;
typedef $$EvolutionEntriesTableCreateCompanionBuilder =
    EvolutionEntriesCompanion Function({
      Value<int> id,
      required int speciesId,
      required String trigger,
      Value<int?> minLevel,
      Value<String?> item,
      Value<String?> heldItem,
      Value<String?> knownMove,
      Value<String?> knownMoveType,
      Value<String?> location,
      Value<int?> minHappiness,
      Value<int?> minAffection,
      Value<int?> minBeauty,
      Value<String?> timeOfDay,
      Value<int?> genderId,
      Value<bool> needsOverworldRain,
      Value<bool> turnUpsideDown,
      Value<int?> relativePhysicalStats,
    });
typedef $$EvolutionEntriesTableUpdateCompanionBuilder =
    EvolutionEntriesCompanion Function({
      Value<int> id,
      Value<int> speciesId,
      Value<String> trigger,
      Value<int?> minLevel,
      Value<String?> item,
      Value<String?> heldItem,
      Value<String?> knownMove,
      Value<String?> knownMoveType,
      Value<String?> location,
      Value<int?> minHappiness,
      Value<int?> minAffection,
      Value<int?> minBeauty,
      Value<String?> timeOfDay,
      Value<int?> genderId,
      Value<bool> needsOverworldRain,
      Value<bool> turnUpsideDown,
      Value<int?> relativePhysicalStats,
    });

final class $$EvolutionEntriesTableReferences
    extends
        BaseReferences<_$AppDatabase, $EvolutionEntriesTable, EvolutionRow> {
  $$EvolutionEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SpeciesEntriesTable _speciesIdTable(_$AppDatabase db) => db
      .speciesEntries
      .createAlias('evolution__species_id__pokemon_species__id');

  $$SpeciesEntriesTableProcessedTableManager get speciesId {
    final $_column = $_itemColumn<int>('species_id')!;

    final manager = $$SpeciesEntriesTableTableManager(
      $_db,
      $_db.speciesEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_speciesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EvolutionEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EvolutionEntriesTable> {
  $$EvolutionEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minLevel => $composableBuilder(
    column: $table.minLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heldItem => $composableBuilder(
    column: $table.heldItem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get knownMove => $composableBuilder(
    column: $table.knownMove,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get knownMoveType => $composableBuilder(
    column: $table.knownMoveType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minHappiness => $composableBuilder(
    column: $table.minHappiness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minAffection => $composableBuilder(
    column: $table.minAffection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minBeauty => $composableBuilder(
    column: $table.minBeauty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeOfDay => $composableBuilder(
    column: $table.timeOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get genderId => $composableBuilder(
    column: $table.genderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsOverworldRain => $composableBuilder(
    column: $table.needsOverworldRain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get turnUpsideDown => $composableBuilder(
    column: $table.turnUpsideDown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get relativePhysicalStats => $composableBuilder(
    column: $table.relativePhysicalStats,
    builder: (column) => ColumnFilters(column),
  );

  $$SpeciesEntriesTableFilterComposer get speciesId {
    final $$SpeciesEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.speciesEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeciesEntriesTableFilterComposer(
            $db: $db,
            $table: $db.speciesEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvolutionEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EvolutionEntriesTable> {
  $$EvolutionEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minLevel => $composableBuilder(
    column: $table.minLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heldItem => $composableBuilder(
    column: $table.heldItem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get knownMove => $composableBuilder(
    column: $table.knownMove,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get knownMoveType => $composableBuilder(
    column: $table.knownMoveType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minHappiness => $composableBuilder(
    column: $table.minHappiness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minAffection => $composableBuilder(
    column: $table.minAffection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minBeauty => $composableBuilder(
    column: $table.minBeauty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeOfDay => $composableBuilder(
    column: $table.timeOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get genderId => $composableBuilder(
    column: $table.genderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsOverworldRain => $composableBuilder(
    column: $table.needsOverworldRain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get turnUpsideDown => $composableBuilder(
    column: $table.turnUpsideDown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get relativePhysicalStats => $composableBuilder(
    column: $table.relativePhysicalStats,
    builder: (column) => ColumnOrderings(column),
  );

  $$SpeciesEntriesTableOrderingComposer get speciesId {
    final $$SpeciesEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.speciesEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeciesEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.speciesEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvolutionEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EvolutionEntriesTable> {
  $$EvolutionEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<int> get minLevel =>
      $composableBuilder(column: $table.minLevel, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<String> get heldItem =>
      $composableBuilder(column: $table.heldItem, builder: (column) => column);

  GeneratedColumn<String> get knownMove =>
      $composableBuilder(column: $table.knownMove, builder: (column) => column);

  GeneratedColumn<String> get knownMoveType => $composableBuilder(
    column: $table.knownMoveType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<int> get minHappiness => $composableBuilder(
    column: $table.minHappiness,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minAffection => $composableBuilder(
    column: $table.minAffection,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minBeauty =>
      $composableBuilder(column: $table.minBeauty, builder: (column) => column);

  GeneratedColumn<String> get timeOfDay =>
      $composableBuilder(column: $table.timeOfDay, builder: (column) => column);

  GeneratedColumn<int> get genderId =>
      $composableBuilder(column: $table.genderId, builder: (column) => column);

  GeneratedColumn<bool> get needsOverworldRain => $composableBuilder(
    column: $table.needsOverworldRain,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get turnUpsideDown => $composableBuilder(
    column: $table.turnUpsideDown,
    builder: (column) => column,
  );

  GeneratedColumn<int> get relativePhysicalStats => $composableBuilder(
    column: $table.relativePhysicalStats,
    builder: (column) => column,
  );

  $$SpeciesEntriesTableAnnotationComposer get speciesId {
    final $$SpeciesEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.speciesEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeciesEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.speciesEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvolutionEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EvolutionEntriesTable,
          EvolutionRow,
          $$EvolutionEntriesTableFilterComposer,
          $$EvolutionEntriesTableOrderingComposer,
          $$EvolutionEntriesTableAnnotationComposer,
          $$EvolutionEntriesTableCreateCompanionBuilder,
          $$EvolutionEntriesTableUpdateCompanionBuilder,
          (EvolutionRow, $$EvolutionEntriesTableReferences),
          EvolutionRow,
          PrefetchHooks Function({bool speciesId})
        > {
  $$EvolutionEntriesTableTableManager(
    _$AppDatabase db,
    $EvolutionEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EvolutionEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EvolutionEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EvolutionEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> speciesId = const Value.absent(),
                Value<String> trigger = const Value.absent(),
                Value<int?> minLevel = const Value.absent(),
                Value<String?> item = const Value.absent(),
                Value<String?> heldItem = const Value.absent(),
                Value<String?> knownMove = const Value.absent(),
                Value<String?> knownMoveType = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<int?> minHappiness = const Value.absent(),
                Value<int?> minAffection = const Value.absent(),
                Value<int?> minBeauty = const Value.absent(),
                Value<String?> timeOfDay = const Value.absent(),
                Value<int?> genderId = const Value.absent(),
                Value<bool> needsOverworldRain = const Value.absent(),
                Value<bool> turnUpsideDown = const Value.absent(),
                Value<int?> relativePhysicalStats = const Value.absent(),
              }) => EvolutionEntriesCompanion(
                id: id,
                speciesId: speciesId,
                trigger: trigger,
                minLevel: minLevel,
                item: item,
                heldItem: heldItem,
                knownMove: knownMove,
                knownMoveType: knownMoveType,
                location: location,
                minHappiness: minHappiness,
                minAffection: minAffection,
                minBeauty: minBeauty,
                timeOfDay: timeOfDay,
                genderId: genderId,
                needsOverworldRain: needsOverworldRain,
                turnUpsideDown: turnUpsideDown,
                relativePhysicalStats: relativePhysicalStats,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int speciesId,
                required String trigger,
                Value<int?> minLevel = const Value.absent(),
                Value<String?> item = const Value.absent(),
                Value<String?> heldItem = const Value.absent(),
                Value<String?> knownMove = const Value.absent(),
                Value<String?> knownMoveType = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<int?> minHappiness = const Value.absent(),
                Value<int?> minAffection = const Value.absent(),
                Value<int?> minBeauty = const Value.absent(),
                Value<String?> timeOfDay = const Value.absent(),
                Value<int?> genderId = const Value.absent(),
                Value<bool> needsOverworldRain = const Value.absent(),
                Value<bool> turnUpsideDown = const Value.absent(),
                Value<int?> relativePhysicalStats = const Value.absent(),
              }) => EvolutionEntriesCompanion.insert(
                id: id,
                speciesId: speciesId,
                trigger: trigger,
                minLevel: minLevel,
                item: item,
                heldItem: heldItem,
                knownMove: knownMove,
                knownMoveType: knownMoveType,
                location: location,
                minHappiness: minHappiness,
                minAffection: minAffection,
                minBeauty: minBeauty,
                timeOfDay: timeOfDay,
                genderId: genderId,
                needsOverworldRain: needsOverworldRain,
                turnUpsideDown: turnUpsideDown,
                relativePhysicalStats: relativePhysicalStats,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EvolutionEntriesTable, EvolutionRow>(table),
                  $$EvolutionEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({speciesId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (speciesId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.speciesId,
                        referencedTable: $$EvolutionEntriesTableReferences
                            ._speciesIdTable(db),
                        referencedColumn: $$EvolutionEntriesTableReferences
                            ._speciesIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EvolutionEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EvolutionEntriesTable,
      EvolutionRow,
      $$EvolutionEntriesTableFilterComposer,
      $$EvolutionEntriesTableOrderingComposer,
      $$EvolutionEntriesTableAnnotationComposer,
      $$EvolutionEntriesTableCreateCompanionBuilder,
      $$EvolutionEntriesTableUpdateCompanionBuilder,
      (EvolutionRow, $$EvolutionEntriesTableReferences),
      EvolutionRow,
      PrefetchHooks Function({bool speciesId})
    >;
typedef $$EggGroupEntriesTableCreateCompanionBuilder =
    EggGroupEntriesCompanion Function({Value<int> id, required String name});
typedef $$EggGroupEntriesTableUpdateCompanionBuilder =
    EggGroupEntriesCompanion Function({Value<int> id, Value<String> name});

final class $$EggGroupEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $EggGroupEntriesTable, EggGroupRow> {
  $$EggGroupEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $SpeciesEggGroupEntriesTable,
    List<SpeciesEggGroupRow>
  >
  _speciesEggGroupEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.speciesEggGroupEntries,
        aliasName: 'egg_group__id__species_egg_group__egg_group_id',
      );

  $$SpeciesEggGroupEntriesTableProcessedTableManager
  get speciesEggGroupEntriesRefs {
    final manager = $$SpeciesEggGroupEntriesTableTableManager(
      $_db,
      $_db.speciesEggGroupEntries,
    ).filter((f) => f.eggGroupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _speciesEggGroupEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EggGroupEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EggGroupEntriesTable> {
  $$EggGroupEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> speciesEggGroupEntriesRefs(
    Expression<bool> Function($$SpeciesEggGroupEntriesTableFilterComposer f) f,
  ) {
    final $$SpeciesEggGroupEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.speciesEggGroupEntries,
          getReferencedColumn: (t) => t.eggGroupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SpeciesEggGroupEntriesTableFilterComposer(
                $db: $db,
                $table: $db.speciesEggGroupEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EggGroupEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EggGroupEntriesTable> {
  $$EggGroupEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EggGroupEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EggGroupEntriesTable> {
  $$EggGroupEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> speciesEggGroupEntriesRefs<T extends Object>(
    Expression<T> Function($$SpeciesEggGroupEntriesTableAnnotationComposer a) f,
  ) {
    final $$SpeciesEggGroupEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.speciesEggGroupEntries,
          getReferencedColumn: (t) => t.eggGroupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SpeciesEggGroupEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.speciesEggGroupEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EggGroupEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EggGroupEntriesTable,
          EggGroupRow,
          $$EggGroupEntriesTableFilterComposer,
          $$EggGroupEntriesTableOrderingComposer,
          $$EggGroupEntriesTableAnnotationComposer,
          $$EggGroupEntriesTableCreateCompanionBuilder,
          $$EggGroupEntriesTableUpdateCompanionBuilder,
          (EggGroupRow, $$EggGroupEntriesTableReferences),
          EggGroupRow,
          PrefetchHooks Function({bool speciesEggGroupEntriesRefs})
        > {
  $$EggGroupEntriesTableTableManager(
    _$AppDatabase db,
    $EggGroupEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EggGroupEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EggGroupEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EggGroupEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => EggGroupEntriesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => EggGroupEntriesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EggGroupEntriesTable, EggGroupRow>(table),
                  $$EggGroupEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({speciesEggGroupEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (speciesEggGroupEntriesRefs) db.speciesEggGroupEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (speciesEggGroupEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      EggGroupRow,
                      $EggGroupEntriesTable,
                      SpeciesEggGroupRow,
                      $SpeciesEggGroupEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$EggGroupEntriesTableReferences
                          ._speciesEggGroupEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EggGroupEntriesTableReferences(
                            db,
                            table,
                            p0,
                          ).speciesEggGroupEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'egg_group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EggGroupEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EggGroupEntriesTable,
      EggGroupRow,
      $$EggGroupEntriesTableFilterComposer,
      $$EggGroupEntriesTableOrderingComposer,
      $$EggGroupEntriesTableAnnotationComposer,
      $$EggGroupEntriesTableCreateCompanionBuilder,
      $$EggGroupEntriesTableUpdateCompanionBuilder,
      (EggGroupRow, $$EggGroupEntriesTableReferences),
      EggGroupRow,
      PrefetchHooks Function({bool speciesEggGroupEntriesRefs})
    >;
typedef $$SpeciesEggGroupEntriesTableCreateCompanionBuilder =
    SpeciesEggGroupEntriesCompanion Function({
      required int speciesId,
      required int eggGroupId,
      Value<int> rowid,
    });
typedef $$SpeciesEggGroupEntriesTableUpdateCompanionBuilder =
    SpeciesEggGroupEntriesCompanion Function({
      Value<int> speciesId,
      Value<int> eggGroupId,
      Value<int> rowid,
    });

final class $$SpeciesEggGroupEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SpeciesEggGroupEntriesTable,
          SpeciesEggGroupRow
        > {
  $$SpeciesEggGroupEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SpeciesEntriesTable _speciesIdTable(_$AppDatabase db) => db
      .speciesEntries
      .createAlias('species_egg_group__species_id__pokemon_species__id');

  $$SpeciesEntriesTableProcessedTableManager get speciesId {
    final $_column = $_itemColumn<int>('species_id')!;

    final manager = $$SpeciesEntriesTableTableManager(
      $_db,
      $_db.speciesEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_speciesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EggGroupEntriesTable _eggGroupIdTable(_$AppDatabase db) => db
      .eggGroupEntries
      .createAlias('species_egg_group__egg_group_id__egg_group__id');

  $$EggGroupEntriesTableProcessedTableManager get eggGroupId {
    final $_column = $_itemColumn<int>('egg_group_id')!;

    final manager = $$EggGroupEntriesTableTableManager(
      $_db,
      $_db.eggGroupEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eggGroupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SpeciesEggGroupEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SpeciesEggGroupEntriesTable> {
  $$SpeciesEggGroupEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SpeciesEntriesTableFilterComposer get speciesId {
    final $$SpeciesEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.speciesEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeciesEntriesTableFilterComposer(
            $db: $db,
            $table: $db.speciesEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EggGroupEntriesTableFilterComposer get eggGroupId {
    final $$EggGroupEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eggGroupId,
      referencedTable: $db.eggGroupEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EggGroupEntriesTableFilterComposer(
            $db: $db,
            $table: $db.eggGroupEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeciesEggGroupEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SpeciesEggGroupEntriesTable> {
  $$SpeciesEggGroupEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SpeciesEntriesTableOrderingComposer get speciesId {
    final $$SpeciesEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.speciesEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeciesEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.speciesEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EggGroupEntriesTableOrderingComposer get eggGroupId {
    final $$EggGroupEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eggGroupId,
      referencedTable: $db.eggGroupEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EggGroupEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.eggGroupEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeciesEggGroupEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpeciesEggGroupEntriesTable> {
  $$SpeciesEggGroupEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$SpeciesEntriesTableAnnotationComposer get speciesId {
    final $$SpeciesEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.speciesEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeciesEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.speciesEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EggGroupEntriesTableAnnotationComposer get eggGroupId {
    final $$EggGroupEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eggGroupId,
      referencedTable: $db.eggGroupEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EggGroupEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.eggGroupEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeciesEggGroupEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpeciesEggGroupEntriesTable,
          SpeciesEggGroupRow,
          $$SpeciesEggGroupEntriesTableFilterComposer,
          $$SpeciesEggGroupEntriesTableOrderingComposer,
          $$SpeciesEggGroupEntriesTableAnnotationComposer,
          $$SpeciesEggGroupEntriesTableCreateCompanionBuilder,
          $$SpeciesEggGroupEntriesTableUpdateCompanionBuilder,
          (SpeciesEggGroupRow, $$SpeciesEggGroupEntriesTableReferences),
          SpeciesEggGroupRow,
          PrefetchHooks Function({bool speciesId, bool eggGroupId})
        > {
  $$SpeciesEggGroupEntriesTableTableManager(
    _$AppDatabase db,
    $SpeciesEggGroupEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpeciesEggGroupEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SpeciesEggGroupEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SpeciesEggGroupEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> speciesId = const Value.absent(),
                Value<int> eggGroupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpeciesEggGroupEntriesCompanion(
                speciesId: speciesId,
                eggGroupId: eggGroupId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int speciesId,
                required int eggGroupId,
                Value<int> rowid = const Value.absent(),
              }) => SpeciesEggGroupEntriesCompanion.insert(
                speciesId: speciesId,
                eggGroupId: eggGroupId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpeciesEggGroupEntriesTable, SpeciesEggGroupRow>(
                    table,
                  ),
                  $$SpeciesEggGroupEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({speciesId = false, eggGroupId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (speciesId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.speciesId,
                        referencedTable: $$SpeciesEggGroupEntriesTableReferences
                            ._speciesIdTable(db),
                        referencedColumn:
                            $$SpeciesEggGroupEntriesTableReferences
                                ._speciesIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (eggGroupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eggGroupId,
                        referencedTable: $$SpeciesEggGroupEntriesTableReferences
                            ._eggGroupIdTable(db),
                        referencedColumn:
                            $$SpeciesEggGroupEntriesTableReferences
                                ._eggGroupIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SpeciesEggGroupEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpeciesEggGroupEntriesTable,
      SpeciesEggGroupRow,
      $$SpeciesEggGroupEntriesTableFilterComposer,
      $$SpeciesEggGroupEntriesTableOrderingComposer,
      $$SpeciesEggGroupEntriesTableAnnotationComposer,
      $$SpeciesEggGroupEntriesTableCreateCompanionBuilder,
      $$SpeciesEggGroupEntriesTableUpdateCompanionBuilder,
      (SpeciesEggGroupRow, $$SpeciesEggGroupEntriesTableReferences),
      SpeciesEggGroupRow,
      PrefetchHooks Function({bool speciesId, bool eggGroupId})
    >;
typedef $$PokemonFormEntriesTableCreateCompanionBuilder =
    PokemonFormEntriesCompanion Function({
      Value<int> id,
      required int pokemonId,
      required String name,
      Value<String?> formName,
      required bool isDefault,
      required bool isMega,
      required bool isBattleOnly,
      Value<String?> spriteUrl,
      required int sortOrder,
    });
typedef $$PokemonFormEntriesTableUpdateCompanionBuilder =
    PokemonFormEntriesCompanion Function({
      Value<int> id,
      Value<int> pokemonId,
      Value<String> name,
      Value<String?> formName,
      Value<bool> isDefault,
      Value<bool> isMega,
      Value<bool> isBattleOnly,
      Value<String?> spriteUrl,
      Value<int> sortOrder,
    });

final class $$PokemonFormEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonFormEntriesTable,
          PokemonFormRow
        > {
  $$PokemonFormEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonEntriesTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemonEntries.createAlias('pokemon_form__pokemon_id__pokemon__id');

  $$PokemonEntriesTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonEntriesTableTableManager(
      $_db,
      $_db.pokemonEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonFormEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonFormEntriesTable> {
  $$PokemonFormEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formName => $composableBuilder(
    column: $table.formName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMega => $composableBuilder(
    column: $table.isMega,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBattleOnly => $composableBuilder(
    column: $table.isBattleOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonEntriesTableFilterComposer get pokemonId {
    final $$PokemonEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonFormEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonFormEntriesTable> {
  $$PokemonFormEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formName => $composableBuilder(
    column: $table.formName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMega => $composableBuilder(
    column: $table.isMega,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBattleOnly => $composableBuilder(
    column: $table.isBattleOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonEntriesTableOrderingComposer get pokemonId {
    final $$PokemonEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonFormEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonFormEntriesTable> {
  $$PokemonFormEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get formName =>
      $composableBuilder(column: $table.formName, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<bool> get isMega =>
      $composableBuilder(column: $table.isMega, builder: (column) => column);

  GeneratedColumn<bool> get isBattleOnly => $composableBuilder(
    column: $table.isBattleOnly,
    builder: (column) => column,
  );

  GeneratedColumn<String> get spriteUrl =>
      $composableBuilder(column: $table.spriteUrl, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$PokemonEntriesTableAnnotationComposer get pokemonId {
    final $$PokemonEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonFormEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonFormEntriesTable,
          PokemonFormRow,
          $$PokemonFormEntriesTableFilterComposer,
          $$PokemonFormEntriesTableOrderingComposer,
          $$PokemonFormEntriesTableAnnotationComposer,
          $$PokemonFormEntriesTableCreateCompanionBuilder,
          $$PokemonFormEntriesTableUpdateCompanionBuilder,
          (PokemonFormRow, $$PokemonFormEntriesTableReferences),
          PokemonFormRow,
          PrefetchHooks Function({bool pokemonId})
        > {
  $$PokemonFormEntriesTableTableManager(
    _$AppDatabase db,
    $PokemonFormEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonFormEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonFormEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonFormEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> pokemonId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> formName = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isMega = const Value.absent(),
                Value<bool> isBattleOnly = const Value.absent(),
                Value<String?> spriteUrl = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => PokemonFormEntriesCompanion(
                id: id,
                pokemonId: pokemonId,
                name: name,
                formName: formName,
                isDefault: isDefault,
                isMega: isMega,
                isBattleOnly: isBattleOnly,
                spriteUrl: spriteUrl,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int pokemonId,
                required String name,
                Value<String?> formName = const Value.absent(),
                required bool isDefault,
                required bool isMega,
                required bool isBattleOnly,
                Value<String?> spriteUrl = const Value.absent(),
                required int sortOrder,
              }) => PokemonFormEntriesCompanion.insert(
                id: id,
                pokemonId: pokemonId,
                name: name,
                formName: formName,
                isDefault: isDefault,
                isMega: isMega,
                isBattleOnly: isBattleOnly,
                spriteUrl: spriteUrl,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonFormEntriesTable, PokemonFormRow>(table),
                  $$PokemonFormEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (pokemonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pokemonId,
                        referencedTable: $$PokemonFormEntriesTableReferences
                            ._pokemonIdTable(db),
                        referencedColumn: $$PokemonFormEntriesTableReferences
                            ._pokemonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PokemonFormEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonFormEntriesTable,
      PokemonFormRow,
      $$PokemonFormEntriesTableFilterComposer,
      $$PokemonFormEntriesTableOrderingComposer,
      $$PokemonFormEntriesTableAnnotationComposer,
      $$PokemonFormEntriesTableCreateCompanionBuilder,
      $$PokemonFormEntriesTableUpdateCompanionBuilder,
      (PokemonFormRow, $$PokemonFormEntriesTableReferences),
      PokemonFormRow,
      PrefetchHooks Function({bool pokemonId})
    >;
typedef $$TriviaResultEntriesTableCreateCompanionBuilder =
    TriviaResultEntriesCompanion Function({
      Value<int> id,
      required int correctCount,
      required int questionCount,
      required int score,
      required String language,
      required DateTime playedAt,
    });
typedef $$TriviaResultEntriesTableUpdateCompanionBuilder =
    TriviaResultEntriesCompanion Function({
      Value<int> id,
      Value<int> correctCount,
      Value<int> questionCount,
      Value<int> score,
      Value<String> language,
      Value<DateTime> playedAt,
    });

final class $$TriviaResultEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TriviaResultEntriesTable,
          TriviaResultRow
        > {
  $$TriviaResultEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$TriviaAnswerEntriesTable, List<TriviaAnswerRow>>
  _triviaAnswerEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.triviaAnswerEntries,
        aliasName: 'trivia_result__id__trivia_answer__result_id',
      );

  $$TriviaAnswerEntriesTableProcessedTableManager get triviaAnswerEntriesRefs {
    final manager = $$TriviaAnswerEntriesTableTableManager(
      $_db,
      $_db.triviaAnswerEntries,
    ).filter((f) => f.resultId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _triviaAnswerEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AchievementEntriesTable, List<AchievementRow>>
  _achievementEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.achievementEntries,
        aliasName: 'trivia_result__id__achievement__result_id',
      );

  $$AchievementEntriesTableProcessedTableManager get achievementEntriesRefs {
    final manager = $$AchievementEntriesTableTableManager(
      $_db,
      $_db.achievementEntries,
    ).filter((f) => f.resultId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _achievementEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TriviaResultEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $TriviaResultEntriesTable> {
  $$TriviaResultEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> triviaAnswerEntriesRefs(
    Expression<bool> Function($$TriviaAnswerEntriesTableFilterComposer f) f,
  ) {
    final $$TriviaAnswerEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.triviaAnswerEntries,
      getReferencedColumn: (t) => t.resultId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TriviaAnswerEntriesTableFilterComposer(
            $db: $db,
            $table: $db.triviaAnswerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> achievementEntriesRefs(
    Expression<bool> Function($$AchievementEntriesTableFilterComposer f) f,
  ) {
    final $$AchievementEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.achievementEntries,
      getReferencedColumn: (t) => t.resultId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchievementEntriesTableFilterComposer(
            $db: $db,
            $table: $db.achievementEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TriviaResultEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TriviaResultEntriesTable> {
  $$TriviaResultEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TriviaResultEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TriviaResultEntriesTable> {
  $$TriviaResultEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<DateTime> get playedAt =>
      $composableBuilder(column: $table.playedAt, builder: (column) => column);

  Expression<T> triviaAnswerEntriesRefs<T extends Object>(
    Expression<T> Function($$TriviaAnswerEntriesTableAnnotationComposer a) f,
  ) {
    final $$TriviaAnswerEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.triviaAnswerEntries,
          getReferencedColumn: (t) => t.resultId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TriviaAnswerEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.triviaAnswerEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> achievementEntriesRefs<T extends Object>(
    Expression<T> Function($$AchievementEntriesTableAnnotationComposer a) f,
  ) {
    final $$AchievementEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.achievementEntries,
          getReferencedColumn: (t) => t.resultId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AchievementEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.achievementEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TriviaResultEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TriviaResultEntriesTable,
          TriviaResultRow,
          $$TriviaResultEntriesTableFilterComposer,
          $$TriviaResultEntriesTableOrderingComposer,
          $$TriviaResultEntriesTableAnnotationComposer,
          $$TriviaResultEntriesTableCreateCompanionBuilder,
          $$TriviaResultEntriesTableUpdateCompanionBuilder,
          (TriviaResultRow, $$TriviaResultEntriesTableReferences),
          TriviaResultRow,
          PrefetchHooks Function({
            bool triviaAnswerEntriesRefs,
            bool achievementEntriesRefs,
          })
        > {
  $$TriviaResultEntriesTableTableManager(
    _$AppDatabase db,
    $TriviaResultEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TriviaResultEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TriviaResultEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TriviaResultEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<DateTime> playedAt = const Value.absent(),
              }) => TriviaResultEntriesCompanion(
                id: id,
                correctCount: correctCount,
                questionCount: questionCount,
                score: score,
                language: language,
                playedAt: playedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int correctCount,
                required int questionCount,
                required int score,
                required String language,
                required DateTime playedAt,
              }) => TriviaResultEntriesCompanion.insert(
                id: id,
                correctCount: correctCount,
                questionCount: questionCount,
                score: score,
                language: language,
                playedAt: playedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TriviaResultEntriesTable, TriviaResultRow>(
                    table,
                  ),
                  $$TriviaResultEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                triviaAnswerEntriesRefs = false,
                achievementEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (triviaAnswerEntriesRefs) db.triviaAnswerEntries,
                    if (achievementEntriesRefs) db.achievementEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (triviaAnswerEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          TriviaResultRow,
                          $TriviaResultEntriesTable,
                          TriviaAnswerRow,
                          $TriviaAnswerEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TriviaResultEntriesTableReferences
                              ._triviaAnswerEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TriviaResultEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).triviaAnswerEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'result_id',
                          typedResults: items,
                        ),
                      if (achievementEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          TriviaResultRow,
                          $TriviaResultEntriesTable,
                          AchievementRow,
                          $AchievementEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TriviaResultEntriesTableReferences
                              ._achievementEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TriviaResultEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).achievementEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'result_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TriviaResultEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TriviaResultEntriesTable,
      TriviaResultRow,
      $$TriviaResultEntriesTableFilterComposer,
      $$TriviaResultEntriesTableOrderingComposer,
      $$TriviaResultEntriesTableAnnotationComposer,
      $$TriviaResultEntriesTableCreateCompanionBuilder,
      $$TriviaResultEntriesTableUpdateCompanionBuilder,
      (TriviaResultRow, $$TriviaResultEntriesTableReferences),
      TriviaResultRow,
      PrefetchHooks Function({
        bool triviaAnswerEntriesRefs,
        bool achievementEntriesRefs,
      })
    >;
typedef $$TriviaAnswerEntriesTableCreateCompanionBuilder =
    TriviaAnswerEntriesCompanion Function({
      Value<int> id,
      required int resultId,
      required int questionIndex,
      required int questionPokemonId,
      Value<int?> chosenPokemonId,
      required bool correct,
      required int timeTakenMilliseconds,
    });
typedef $$TriviaAnswerEntriesTableUpdateCompanionBuilder =
    TriviaAnswerEntriesCompanion Function({
      Value<int> id,
      Value<int> resultId,
      Value<int> questionIndex,
      Value<int> questionPokemonId,
      Value<int?> chosenPokemonId,
      Value<bool> correct,
      Value<int> timeTakenMilliseconds,
    });

final class $$TriviaAnswerEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TriviaAnswerEntriesTable,
          TriviaAnswerRow
        > {
  $$TriviaAnswerEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TriviaResultEntriesTable _resultIdTable(_$AppDatabase db) => db
      .triviaResultEntries
      .createAlias('trivia_answer__result_id__trivia_result__id');

  $$TriviaResultEntriesTableProcessedTableManager get resultId {
    final $_column = $_itemColumn<int>('result_id')!;

    final manager = $$TriviaResultEntriesTableTableManager(
      $_db,
      $_db.triviaResultEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resultIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TriviaAnswerEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $TriviaAnswerEntriesTable> {
  $$TriviaAnswerEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionIndex => $composableBuilder(
    column: $table.questionIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionPokemonId => $composableBuilder(
    column: $table.questionPokemonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chosenPokemonId => $composableBuilder(
    column: $table.chosenPokemonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeTakenMilliseconds => $composableBuilder(
    column: $table.timeTakenMilliseconds,
    builder: (column) => ColumnFilters(column),
  );

  $$TriviaResultEntriesTableFilterComposer get resultId {
    final $$TriviaResultEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resultId,
      referencedTable: $db.triviaResultEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TriviaResultEntriesTableFilterComposer(
            $db: $db,
            $table: $db.triviaResultEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TriviaAnswerEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TriviaAnswerEntriesTable> {
  $$TriviaAnswerEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionIndex => $composableBuilder(
    column: $table.questionIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionPokemonId => $composableBuilder(
    column: $table.questionPokemonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chosenPokemonId => $composableBuilder(
    column: $table.chosenPokemonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeTakenMilliseconds => $composableBuilder(
    column: $table.timeTakenMilliseconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$TriviaResultEntriesTableOrderingComposer get resultId {
    final $$TriviaResultEntriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.resultId,
          referencedTable: $db.triviaResultEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TriviaResultEntriesTableOrderingComposer(
                $db: $db,
                $table: $db.triviaResultEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$TriviaAnswerEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TriviaAnswerEntriesTable> {
  $$TriviaAnswerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get questionIndex => $composableBuilder(
    column: $table.questionIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get questionPokemonId => $composableBuilder(
    column: $table.questionPokemonId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chosenPokemonId => $composableBuilder(
    column: $table.chosenPokemonId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get timeTakenMilliseconds => $composableBuilder(
    column: $table.timeTakenMilliseconds,
    builder: (column) => column,
  );

  $$TriviaResultEntriesTableAnnotationComposer get resultId {
    final $$TriviaResultEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.resultId,
          referencedTable: $db.triviaResultEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TriviaResultEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.triviaResultEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$TriviaAnswerEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TriviaAnswerEntriesTable,
          TriviaAnswerRow,
          $$TriviaAnswerEntriesTableFilterComposer,
          $$TriviaAnswerEntriesTableOrderingComposer,
          $$TriviaAnswerEntriesTableAnnotationComposer,
          $$TriviaAnswerEntriesTableCreateCompanionBuilder,
          $$TriviaAnswerEntriesTableUpdateCompanionBuilder,
          (TriviaAnswerRow, $$TriviaAnswerEntriesTableReferences),
          TriviaAnswerRow,
          PrefetchHooks Function({bool resultId})
        > {
  $$TriviaAnswerEntriesTableTableManager(
    _$AppDatabase db,
    $TriviaAnswerEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TriviaAnswerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TriviaAnswerEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TriviaAnswerEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> resultId = const Value.absent(),
                Value<int> questionIndex = const Value.absent(),
                Value<int> questionPokemonId = const Value.absent(),
                Value<int?> chosenPokemonId = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<int> timeTakenMilliseconds = const Value.absent(),
              }) => TriviaAnswerEntriesCompanion(
                id: id,
                resultId: resultId,
                questionIndex: questionIndex,
                questionPokemonId: questionPokemonId,
                chosenPokemonId: chosenPokemonId,
                correct: correct,
                timeTakenMilliseconds: timeTakenMilliseconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int resultId,
                required int questionIndex,
                required int questionPokemonId,
                Value<int?> chosenPokemonId = const Value.absent(),
                required bool correct,
                required int timeTakenMilliseconds,
              }) => TriviaAnswerEntriesCompanion.insert(
                id: id,
                resultId: resultId,
                questionIndex: questionIndex,
                questionPokemonId: questionPokemonId,
                chosenPokemonId: chosenPokemonId,
                correct: correct,
                timeTakenMilliseconds: timeTakenMilliseconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TriviaAnswerEntriesTable, TriviaAnswerRow>(
                    table,
                  ),
                  $$TriviaAnswerEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({resultId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (resultId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.resultId,
                        referencedTable: $$TriviaAnswerEntriesTableReferences
                            ._resultIdTable(db),
                        referencedColumn: $$TriviaAnswerEntriesTableReferences
                            ._resultIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TriviaAnswerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TriviaAnswerEntriesTable,
      TriviaAnswerRow,
      $$TriviaAnswerEntriesTableFilterComposer,
      $$TriviaAnswerEntriesTableOrderingComposer,
      $$TriviaAnswerEntriesTableAnnotationComposer,
      $$TriviaAnswerEntriesTableCreateCompanionBuilder,
      $$TriviaAnswerEntriesTableUpdateCompanionBuilder,
      (TriviaAnswerRow, $$TriviaAnswerEntriesTableReferences),
      TriviaAnswerRow,
      PrefetchHooks Function({bool resultId})
    >;
typedef $$AchievementEntriesTableCreateCompanionBuilder =
    AchievementEntriesCompanion Function({
      required String code,
      Value<int?> resultId,
      required DateTime unlockedAt,
      Value<int> rowid,
    });
typedef $$AchievementEntriesTableUpdateCompanionBuilder =
    AchievementEntriesCompanion Function({
      Value<String> code,
      Value<int?> resultId,
      Value<DateTime> unlockedAt,
      Value<int> rowid,
    });

final class $$AchievementEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AchievementEntriesTable,
          AchievementRow
        > {
  $$AchievementEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TriviaResultEntriesTable _resultIdTable(_$AppDatabase db) => db
      .triviaResultEntries
      .createAlias('achievement__result_id__trivia_result__id');

  $$TriviaResultEntriesTableProcessedTableManager? get resultId {
    final $_column = $_itemColumn<int>('result_id');
    if ($_column == null) return null;
    final manager = $$TriviaResultEntriesTableTableManager(
      $_db,
      $_db.triviaResultEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resultIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AchievementEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementEntriesTable> {
  $$AchievementEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TriviaResultEntriesTableFilterComposer get resultId {
    final $$TriviaResultEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resultId,
      referencedTable: $db.triviaResultEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TriviaResultEntriesTableFilterComposer(
            $db: $db,
            $table: $db.triviaResultEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AchievementEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementEntriesTable> {
  $$AchievementEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TriviaResultEntriesTableOrderingComposer get resultId {
    final $$TriviaResultEntriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.resultId,
          referencedTable: $db.triviaResultEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TriviaResultEntriesTableOrderingComposer(
                $db: $db,
                $table: $db.triviaResultEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AchievementEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementEntriesTable> {
  $$AchievementEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  $$TriviaResultEntriesTableAnnotationComposer get resultId {
    final $$TriviaResultEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.resultId,
          referencedTable: $db.triviaResultEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TriviaResultEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.triviaResultEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AchievementEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementEntriesTable,
          AchievementRow,
          $$AchievementEntriesTableFilterComposer,
          $$AchievementEntriesTableOrderingComposer,
          $$AchievementEntriesTableAnnotationComposer,
          $$AchievementEntriesTableCreateCompanionBuilder,
          $$AchievementEntriesTableUpdateCompanionBuilder,
          (AchievementRow, $$AchievementEntriesTableReferences),
          AchievementRow,
          PrefetchHooks Function({bool resultId})
        > {
  $$AchievementEntriesTableTableManager(
    _$AppDatabase db,
    $AchievementEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<int?> resultId = const Value.absent(),
                Value<DateTime> unlockedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementEntriesCompanion(
                code: code,
                resultId: resultId,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                Value<int?> resultId = const Value.absent(),
                required DateTime unlockedAt,
                Value<int> rowid = const Value.absent(),
              }) => AchievementEntriesCompanion.insert(
                code: code,
                resultId: resultId,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AchievementEntriesTable, AchievementRow>(table),
                  $$AchievementEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({resultId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (resultId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.resultId,
                        referencedTable: $$AchievementEntriesTableReferences
                            ._resultIdTable(db),
                        referencedColumn: $$AchievementEntriesTableReferences
                            ._resultIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AchievementEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementEntriesTable,
      AchievementRow,
      $$AchievementEntriesTableFilterComposer,
      $$AchievementEntriesTableOrderingComposer,
      $$AchievementEntriesTableAnnotationComposer,
      $$AchievementEntriesTableCreateCompanionBuilder,
      $$AchievementEntriesTableUpdateCompanionBuilder,
      (AchievementRow, $$AchievementEntriesTableReferences),
      AchievementRow,
      PrefetchHooks Function({bool resultId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PokemonEntriesTableTableManager get pokemonEntries =>
      $$PokemonEntriesTableTableManager(_db, _db.pokemonEntries);
  $$TypeEntriesTableTableManager get typeEntries =>
      $$TypeEntriesTableTableManager(_db, _db.typeEntries);
  $$PokemonTypeEntriesTableTableManager get pokemonTypeEntries =>
      $$PokemonTypeEntriesTableTableManager(_db, _db.pokemonTypeEntries);
  $$FavoriteEntriesTableTableManager get favoriteEntries =>
      $$FavoriteEntriesTableTableManager(_db, _db.favoriteEntries);
  $$SyncMetadataEntriesTableTableManager get syncMetadataEntries =>
      $$SyncMetadataEntriesTableTableManager(_db, _db.syncMetadataEntries);
  $$StatEntriesTableTableManager get statEntries =>
      $$StatEntriesTableTableManager(_db, _db.statEntries);
  $$PokemonStatEntriesTableTableManager get pokemonStatEntries =>
      $$PokemonStatEntriesTableTableManager(_db, _db.pokemonStatEntries);
  $$AbilityEntriesTableTableManager get abilityEntries =>
      $$AbilityEntriesTableTableManager(_db, _db.abilityEntries);
  $$PokemonAbilityEntriesTableTableManager get pokemonAbilityEntries =>
      $$PokemonAbilityEntriesTableTableManager(_db, _db.pokemonAbilityEntries);
  $$MoveEntriesTableTableManager get moveEntries =>
      $$MoveEntriesTableTableManager(_db, _db.moveEntries);
  $$VersionGroupEntriesTableTableManager get versionGroupEntries =>
      $$VersionGroupEntriesTableTableManager(_db, _db.versionGroupEntries);
  $$MoveLearnMethodEntriesTableTableManager get moveLearnMethodEntries =>
      $$MoveLearnMethodEntriesTableTableManager(
        _db,
        _db.moveLearnMethodEntries,
      );
  $$PokemonMoveEntriesTableTableManager get pokemonMoveEntries =>
      $$PokemonMoveEntriesTableTableManager(_db, _db.pokemonMoveEntries);
  $$SpeciesEntriesTableTableManager get speciesEntries =>
      $$SpeciesEntriesTableTableManager(_db, _db.speciesEntries);
  $$EvolutionEntriesTableTableManager get evolutionEntries =>
      $$EvolutionEntriesTableTableManager(_db, _db.evolutionEntries);
  $$EggGroupEntriesTableTableManager get eggGroupEntries =>
      $$EggGroupEntriesTableTableManager(_db, _db.eggGroupEntries);
  $$SpeciesEggGroupEntriesTableTableManager get speciesEggGroupEntries =>
      $$SpeciesEggGroupEntriesTableTableManager(
        _db,
        _db.speciesEggGroupEntries,
      );
  $$PokemonFormEntriesTableTableManager get pokemonFormEntries =>
      $$PokemonFormEntriesTableTableManager(_db, _db.pokemonFormEntries);
  $$TriviaResultEntriesTableTableManager get triviaResultEntries =>
      $$TriviaResultEntriesTableTableManager(_db, _db.triviaResultEntries);
  $$TriviaAnswerEntriesTableTableManager get triviaAnswerEntries =>
      $$TriviaAnswerEntriesTableTableManager(_db, _db.triviaAnswerEntries);
  $$AchievementEntriesTableTableManager get achievementEntries =>
      $$AchievementEntriesTableTableManager(_db, _db.achievementEntries);
}
