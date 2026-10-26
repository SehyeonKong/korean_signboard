// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CardsTable extends Cards with TableInfo<$CardsTable, CardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _inDeckMeta = const VerificationMeta('inDeck');
  @override
  late final GeneratedColumn<bool> inDeck = GeneratedColumn<bool>(
    'in_deck',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_deck" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> streetAddedAt =
      GeneratedColumn<int>(
        'street_added_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($CardsTable.$converterstreetAddedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CardsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    favorite,
    inDeck,
    archived,
    streetAddedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('in_deck')) {
      context.handle(
        _inDeckMeta,
        inDeck.isAcceptableOrUnknown(data['in_deck']!, _inDeckMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId};
  @override
  CardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardRow(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      inDeck: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_deck'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      streetAddedAt: $CardsTable.$converterstreetAddedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}street_added_at'],
        ),
      ),
      updatedAt: $CardsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterstreetAddedAt =
      const UtcMicros();
  static TypeConverter<DateTime?, int?> $converterstreetAddedAtn =
      NullAwareTypeConverter.wrap($converterstreetAddedAt);
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMicros();
}

class CardRow extends DataClass implements Insertable<CardRow> {
  final String entryId;
  final bool favorite;
  final bool inDeck;
  final bool archived;
  final DateTime? streetAddedAt;
  final DateTime updatedAt;
  const CardRow({
    required this.entryId,
    required this.favorite,
    required this.inDeck,
    required this.archived,
    this.streetAddedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['favorite'] = Variable<bool>(favorite);
    map['in_deck'] = Variable<bool>(inDeck);
    map['archived'] = Variable<bool>(archived);
    if (!nullToAbsent || streetAddedAt != null) {
      map['street_added_at'] = Variable<int>(
        $CardsTable.$converterstreetAddedAtn.toSql(streetAddedAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $CardsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      entryId: Value(entryId),
      favorite: Value(favorite),
      inDeck: Value(inDeck),
      archived: Value(archived),
      streetAddedAt: streetAddedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(streetAddedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardRow(
      entryId: serializer.fromJson<String>(json['entryId']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      inDeck: serializer.fromJson<bool>(json['inDeck']),
      archived: serializer.fromJson<bool>(json['archived']),
      streetAddedAt: serializer.fromJson<DateTime?>(json['streetAddedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<String>(entryId),
      'favorite': serializer.toJson<bool>(favorite),
      'inDeck': serializer.toJson<bool>(inDeck),
      'archived': serializer.toJson<bool>(archived),
      'streetAddedAt': serializer.toJson<DateTime?>(streetAddedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CardRow copyWith({
    String? entryId,
    bool? favorite,
    bool? inDeck,
    bool? archived,
    Value<DateTime?> streetAddedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => CardRow(
    entryId: entryId ?? this.entryId,
    favorite: favorite ?? this.favorite,
    inDeck: inDeck ?? this.inDeck,
    archived: archived ?? this.archived,
    streetAddedAt: streetAddedAt.present
        ? streetAddedAt.value
        : this.streetAddedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CardRow copyWithCompanion(CardsCompanion data) {
    return CardRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      inDeck: data.inDeck.present ? data.inDeck.value : this.inDeck,
      archived: data.archived.present ? data.archived.value : this.archived,
      streetAddedAt: data.streetAddedAt.present
          ? data.streetAddedAt.value
          : this.streetAddedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardRow(')
          ..write('entryId: $entryId, ')
          ..write('favorite: $favorite, ')
          ..write('inDeck: $inDeck, ')
          ..write('archived: $archived, ')
          ..write('streetAddedAt: $streetAddedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    entryId,
    favorite,
    inDeck,
    archived,
    streetAddedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardRow &&
          other.entryId == this.entryId &&
          other.favorite == this.favorite &&
          other.inDeck == this.inDeck &&
          other.archived == this.archived &&
          other.streetAddedAt == this.streetAddedAt &&
          other.updatedAt == this.updatedAt);
}

class CardsCompanion extends UpdateCompanion<CardRow> {
  final Value<String> entryId;
  final Value<bool> favorite;
  final Value<bool> inDeck;
  final Value<bool> archived;
  final Value<DateTime?> streetAddedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CardsCompanion({
    this.entryId = const Value.absent(),
    this.favorite = const Value.absent(),
    this.inDeck = const Value.absent(),
    this.archived = const Value.absent(),
    this.streetAddedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsCompanion.insert({
    required String entryId,
    this.favorite = const Value.absent(),
    this.inDeck = const Value.absent(),
    this.archived = const Value.absent(),
    this.streetAddedAt = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       updatedAt = Value(updatedAt);
  static Insertable<CardRow> custom({
    Expression<String>? entryId,
    Expression<bool>? favorite,
    Expression<bool>? inDeck,
    Expression<bool>? archived,
    Expression<int>? streetAddedAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (favorite != null) 'favorite': favorite,
      if (inDeck != null) 'in_deck': inDeck,
      if (archived != null) 'archived': archived,
      if (streetAddedAt != null) 'street_added_at': streetAddedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsCompanion copyWith({
    Value<String>? entryId,
    Value<bool>? favorite,
    Value<bool>? inDeck,
    Value<bool>? archived,
    Value<DateTime?>? streetAddedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CardsCompanion(
      entryId: entryId ?? this.entryId,
      favorite: favorite ?? this.favorite,
      inDeck: inDeck ?? this.inDeck,
      archived: archived ?? this.archived,
      streetAddedAt: streetAddedAt ?? this.streetAddedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (inDeck.present) {
      map['in_deck'] = Variable<bool>(inDeck.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (streetAddedAt.present) {
      map['street_added_at'] = Variable<int>(
        $CardsTable.$converterstreetAddedAtn.toSql(streetAddedAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $CardsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('favorite: $favorite, ')
          ..write('inDeck: $inDeck, ')
          ..write('archived: $archived, ')
          ..write('streetAddedAt: $streetAddedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewStatesTable extends ReviewStates
    with TableInfo<$ReviewStatesTable, ReviewStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<String> phase = GeneratedColumn<String>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> due =
      GeneratedColumn<int>(
        'due',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ReviewStatesTable.$converterdue);
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastReview =
      GeneratedColumn<int>(
        'last_review',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ReviewStatesTable.$converterlastReviewn);
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    phase,
    stability,
    difficulty,
    step,
    due,
    reps,
    lapses,
    lastReview,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseMeta);
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    } else if (isInserting) {
      context.missing(_lapsesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId};
  @override
  ReviewStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewStateRow(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      ),
      due: $ReviewStatesTable.$converterdue.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}due'],
        )!,
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      lastReview: $ReviewStatesTable.$converterlastReviewn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_review'],
        ),
      ),
    );
  }

  @override
  $ReviewStatesTable createAlias(String alias) {
    return $ReviewStatesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdue = const UtcMicros();
  static TypeConverter<DateTime, int> $converterlastReview = const UtcMicros();
  static TypeConverter<DateTime?, int?> $converterlastReviewn =
      NullAwareTypeConverter.wrap($converterlastReview);
}

class ReviewStateRow extends DataClass implements Insertable<ReviewStateRow> {
  final String entryId;
  final String phase;
  final double? stability;
  final double? difficulty;
  final int? step;
  final DateTime due;
  final int reps;
  final int lapses;
  final DateTime? lastReview;
  const ReviewStateRow({
    required this.entryId,
    required this.phase,
    this.stability,
    this.difficulty,
    this.step,
    required this.due,
    required this.reps,
    required this.lapses,
    this.lastReview,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['phase'] = Variable<String>(phase);
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    if (!nullToAbsent || step != null) {
      map['step'] = Variable<int>(step);
    }
    {
      map['due'] = Variable<int>($ReviewStatesTable.$converterdue.toSql(due));
    }
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    if (!nullToAbsent || lastReview != null) {
      map['last_review'] = Variable<int>(
        $ReviewStatesTable.$converterlastReviewn.toSql(lastReview),
      );
    }
    return map;
  }

  ReviewStatesCompanion toCompanion(bool nullToAbsent) {
    return ReviewStatesCompanion(
      entryId: Value(entryId),
      phase: Value(phase),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      step: step == null && nullToAbsent ? const Value.absent() : Value(step),
      due: Value(due),
      reps: Value(reps),
      lapses: Value(lapses),
      lastReview: lastReview == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReview),
    );
  }

  factory ReviewStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewStateRow(
      entryId: serializer.fromJson<String>(json['entryId']),
      phase: serializer.fromJson<String>(json['phase']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      step: serializer.fromJson<int?>(json['step']),
      due: serializer.fromJson<DateTime>(json['due']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      lastReview: serializer.fromJson<DateTime?>(json['lastReview']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<String>(entryId),
      'phase': serializer.toJson<String>(phase),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'step': serializer.toJson<int?>(step),
      'due': serializer.toJson<DateTime>(due),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'lastReview': serializer.toJson<DateTime?>(lastReview),
    };
  }

  ReviewStateRow copyWith({
    String? entryId,
    String? phase,
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    Value<int?> step = const Value.absent(),
    DateTime? due,
    int? reps,
    int? lapses,
    Value<DateTime?> lastReview = const Value.absent(),
  }) => ReviewStateRow(
    entryId: entryId ?? this.entryId,
    phase: phase ?? this.phase,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    step: step.present ? step.value : this.step,
    due: due ?? this.due,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    lastReview: lastReview.present ? lastReview.value : this.lastReview,
  );
  ReviewStateRow copyWithCompanion(ReviewStatesCompanion data) {
    return ReviewStateRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      phase: data.phase.present ? data.phase.value : this.phase,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      step: data.step.present ? data.step.value : this.step,
      due: data.due.present ? data.due.value : this.due,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      lastReview: data.lastReview.present
          ? data.lastReview.value
          : this.lastReview,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewStateRow(')
          ..write('entryId: $entryId, ')
          ..write('phase: $phase, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('step: $step, ')
          ..write('due: $due, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastReview: $lastReview')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    entryId,
    phase,
    stability,
    difficulty,
    step,
    due,
    reps,
    lapses,
    lastReview,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewStateRow &&
          other.entryId == this.entryId &&
          other.phase == this.phase &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.step == this.step &&
          other.due == this.due &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.lastReview == this.lastReview);
}

class ReviewStatesCompanion extends UpdateCompanion<ReviewStateRow> {
  final Value<String> entryId;
  final Value<String> phase;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<int?> step;
  final Value<DateTime> due;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<DateTime?> lastReview;
  final Value<int> rowid;
  const ReviewStatesCompanion({
    this.entryId = const Value.absent(),
    this.phase = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.step = const Value.absent(),
    this.due = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReview = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewStatesCompanion.insert({
    required String entryId,
    required String phase,
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.step = const Value.absent(),
    required DateTime due,
    required int reps,
    required int lapses,
    this.lastReview = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       phase = Value(phase),
       due = Value(due),
       reps = Value(reps),
       lapses = Value(lapses);
  static Insertable<ReviewStateRow> custom({
    Expression<String>? entryId,
    Expression<String>? phase,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? step,
    Expression<int>? due,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<int>? lastReview,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (phase != null) 'phase': phase,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (step != null) 'step': step,
      if (due != null) 'due': due,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (lastReview != null) 'last_review': lastReview,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewStatesCompanion copyWith({
    Value<String>? entryId,
    Value<String>? phase,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<int?>? step,
    Value<DateTime>? due,
    Value<int>? reps,
    Value<int>? lapses,
    Value<DateTime?>? lastReview,
    Value<int>? rowid,
  }) {
    return ReviewStatesCompanion(
      entryId: entryId ?? this.entryId,
      phase: phase ?? this.phase,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      step: step ?? this.step,
      due: due ?? this.due,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      lastReview: lastReview ?? this.lastReview,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (due.present) {
      map['due'] = Variable<int>(
        $ReviewStatesTable.$converterdue.toSql(due.value),
      );
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (lastReview.present) {
      map['last_review'] = Variable<int>(
        $ReviewStatesTable.$converterlastReviewn.toSql(lastReview.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewStatesCompanion(')
          ..write('entryId: $entryId, ')
          ..write('phase: $phase, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('step: $step, ')
          ..write('due: $due, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastReview: $lastReview, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<String> rating = GeneratedColumn<String>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> reviewedAt =
      GeneratedColumn<int>(
        'reviewed_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ReviewLogsTable.$converterreviewedAt);
  static const VerificationMeta _roundIdMeta = const VerificationMeta(
    'roundId',
  );
  @override
  late final GeneratedColumn<String> roundId = GeneratedColumn<String>(
    'round_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _undoneMeta = const VerificationMeta('undone');
  @override
  late final GeneratedColumn<bool> undone = GeneratedColumn<bool>(
    'undone',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("undone" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    id,
    entryId,
    rating,
    reviewedAt,
    roundId,
    undone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('round_id')) {
      context.handle(
        _roundIdMeta,
        roundId.isAcceptableOrUnknown(data['round_id']!, _roundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roundIdMeta);
    }
    if (data.containsKey('undone')) {
      context.handle(
        _undoneMeta,
        undone.isAcceptableOrUnknown(data['undone']!, _undoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  ReviewLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rating'],
      )!,
      reviewedAt: $ReviewLogsTable.$converterreviewedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}reviewed_at'],
        )!,
      ),
      roundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}round_id'],
      )!,
      undone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}undone'],
      )!,
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterreviewedAt = const UtcMicros();
}

class ReviewLogRow extends DataClass implements Insertable<ReviewLogRow> {
  final int seq;
  final String id;
  final String entryId;
  final String rating;
  final DateTime reviewedAt;
  final String roundId;
  final bool undone;
  const ReviewLogRow({
    required this.seq,
    required this.id,
    required this.entryId,
    required this.rating,
    required this.reviewedAt,
    required this.roundId,
    required this.undone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['id'] = Variable<String>(id);
    map['entry_id'] = Variable<String>(entryId);
    map['rating'] = Variable<String>(rating);
    {
      map['reviewed_at'] = Variable<int>(
        $ReviewLogsTable.$converterreviewedAt.toSql(reviewedAt),
      );
    }
    map['round_id'] = Variable<String>(roundId);
    map['undone'] = Variable<bool>(undone);
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      seq: Value(seq),
      id: Value(id),
      entryId: Value(entryId),
      rating: Value(rating),
      reviewedAt: Value(reviewedAt),
      roundId: Value(roundId),
      undone: Value(undone),
    );
  }

  factory ReviewLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogRow(
      seq: serializer.fromJson<int>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      entryId: serializer.fromJson<String>(json['entryId']),
      rating: serializer.fromJson<String>(json['rating']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      roundId: serializer.fromJson<String>(json['roundId']),
      undone: serializer.fromJson<bool>(json['undone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'id': serializer.toJson<String>(id),
      'entryId': serializer.toJson<String>(entryId),
      'rating': serializer.toJson<String>(rating),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'roundId': serializer.toJson<String>(roundId),
      'undone': serializer.toJson<bool>(undone),
    };
  }

  ReviewLogRow copyWith({
    int? seq,
    String? id,
    String? entryId,
    String? rating,
    DateTime? reviewedAt,
    String? roundId,
    bool? undone,
  }) => ReviewLogRow(
    seq: seq ?? this.seq,
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    rating: rating ?? this.rating,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    roundId: roundId ?? this.roundId,
    undone: undone ?? this.undone,
  );
  ReviewLogRow copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLogRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      rating: data.rating.present ? data.rating.value : this.rating,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      roundId: data.roundId.present ? data.roundId.value : this.roundId,
      undone: data.undone.present ? data.undone.value : this.undone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogRow(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('roundId: $roundId, ')
          ..write('undone: $undone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(seq, id, entryId, rating, reviewedAt, roundId, undone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogRow &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.rating == this.rating &&
          other.reviewedAt == this.reviewedAt &&
          other.roundId == this.roundId &&
          other.undone == this.undone);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLogRow> {
  final Value<int> seq;
  final Value<String> id;
  final Value<String> entryId;
  final Value<String> rating;
  final Value<DateTime> reviewedAt;
  final Value<String> roundId;
  final Value<bool> undone;
  const ReviewLogsCompanion({
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.rating = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.roundId = const Value.absent(),
    this.undone = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    this.seq = const Value.absent(),
    required String id,
    required String entryId,
    required String rating,
    required DateTime reviewedAt,
    required String roundId,
    this.undone = const Value.absent(),
  }) : id = Value(id),
       entryId = Value(entryId),
       rating = Value(rating),
       reviewedAt = Value(reviewedAt),
       roundId = Value(roundId);
  static Insertable<ReviewLogRow> custom({
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? entryId,
    Expression<String>? rating,
    Expression<int>? reviewedAt,
    Expression<String>? roundId,
    Expression<bool>? undone,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (rating != null) 'rating': rating,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (roundId != null) 'round_id': roundId,
      if (undone != null) 'undone': undone,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<int>? seq,
    Value<String>? id,
    Value<String>? entryId,
    Value<String>? rating,
    Value<DateTime>? reviewedAt,
    Value<String>? roundId,
    Value<bool>? undone,
  }) {
    return ReviewLogsCompanion(
      seq: seq ?? this.seq,
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      rating: rating ?? this.rating,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      roundId: roundId ?? this.roundId,
      undone: undone ?? this.undone,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<String>(rating.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<int>(
        $ReviewLogsTable.$converterreviewedAt.toSql(reviewedAt.value),
      );
    }
    if (roundId.present) {
      map['round_id'] = Variable<String>(roundId.value);
    }
    if (undone.present) {
      map['undone'] = Variable<bool>(undone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('roundId: $roundId, ')
          ..write('undone: $undone')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roundNoMeta = const VerificationMeta(
    'roundNo',
  );
  @override
  late final GeneratedColumn<int> roundNo = GeneratedColumn<int>(
    'round_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stopIdMeta = const VerificationMeta('stopId');
  @override
  late final GeneratedColumn<String> stopId = GeneratedColumn<String>(
    'stop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> startedAt =
      GeneratedColumn<int>(
        'started_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SessionsTable.$converterstartedAt);
  static const VerificationMeta _queueMeta = const VerificationMeta('queue');
  @override
  late final GeneratedColumn<String> queue = GeneratedColumn<String>(
    'queue',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryIdsMeta = const VerificationMeta(
    'entryIds',
  );
  @override
  late final GeneratedColumn<String> entryIds = GeneratedColumn<String>(
    'entry_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<String> done = GeneratedColumn<String>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstPassMeta = const VerificationMeta(
    'firstPass',
  );
  @override
  late final GeneratedColumn<String> firstPass = GeneratedColumn<String>(
    'first_pass',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> finishedAt =
      GeneratedColumn<int>(
        'finished_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SessionsTable.$converterfinishedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    roundNo,
    stopId,
    startedAt,
    queue,
    entryIds,
    done,
    firstPass,
    finishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('round_no')) {
      context.handle(
        _roundNoMeta,
        roundNo.isAcceptableOrUnknown(data['round_no']!, _roundNoMeta),
      );
    } else if (isInserting) {
      context.missing(_roundNoMeta);
    }
    if (data.containsKey('stop_id')) {
      context.handle(
        _stopIdMeta,
        stopId.isAcceptableOrUnknown(data['stop_id']!, _stopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stopIdMeta);
    }
    if (data.containsKey('queue')) {
      context.handle(
        _queueMeta,
        queue.isAcceptableOrUnknown(data['queue']!, _queueMeta),
      );
    } else if (isInserting) {
      context.missing(_queueMeta);
    }
    if (data.containsKey('entry_ids')) {
      context.handle(
        _entryIdsMeta,
        entryIds.isAcceptableOrUnknown(data['entry_ids']!, _entryIdsMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdsMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    } else if (isInserting) {
      context.missing(_doneMeta);
    }
    if (data.containsKey('first_pass')) {
      context.handle(
        _firstPassMeta,
        firstPass.isAcceptableOrUnknown(data['first_pass']!, _firstPassMeta),
      );
    } else if (isInserting) {
      context.missing(_firstPassMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      roundNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}round_no'],
      )!,
      stopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_id'],
      )!,
      startedAt: $SessionsTable.$converterstartedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}started_at'],
        )!,
      ),
      queue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}queue'],
      )!,
      entryIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_ids'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}done'],
      )!,
      firstPass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_pass'],
      )!,
      finishedAt: $SessionsTable.$converterfinishedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}finished_at'],
        ),
      ),
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterstartedAt = const UtcMicros();
  static TypeConverter<DateTime, int> $converterfinishedAt = const UtcMicros();
  static TypeConverter<DateTime?, int?> $converterfinishedAtn =
      NullAwareTypeConverter.wrap($converterfinishedAt);
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final String id;
  final int roundNo;
  final String stopId;
  final DateTime startedAt;
  final String queue;
  final String entryIds;
  final String done;
  final String firstPass;
  final DateTime? finishedAt;
  const SessionRow({
    required this.id,
    required this.roundNo,
    required this.stopId,
    required this.startedAt,
    required this.queue,
    required this.entryIds,
    required this.done,
    required this.firstPass,
    this.finishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['round_no'] = Variable<int>(roundNo);
    map['stop_id'] = Variable<String>(stopId);
    {
      map['started_at'] = Variable<int>(
        $SessionsTable.$converterstartedAt.toSql(startedAt),
      );
    }
    map['queue'] = Variable<String>(queue);
    map['entry_ids'] = Variable<String>(entryIds);
    map['done'] = Variable<String>(done);
    map['first_pass'] = Variable<String>(firstPass);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<int>(
        $SessionsTable.$converterfinishedAtn.toSql(finishedAt),
      );
    }
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      roundNo: Value(roundNo),
      stopId: Value(stopId),
      startedAt: Value(startedAt),
      queue: Value(queue),
      entryIds: Value(entryIds),
      done: Value(done),
      firstPass: Value(firstPass),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<String>(json['id']),
      roundNo: serializer.fromJson<int>(json['roundNo']),
      stopId: serializer.fromJson<String>(json['stopId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      queue: serializer.fromJson<String>(json['queue']),
      entryIds: serializer.fromJson<String>(json['entryIds']),
      done: serializer.fromJson<String>(json['done']),
      firstPass: serializer.fromJson<String>(json['firstPass']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'roundNo': serializer.toJson<int>(roundNo),
      'stopId': serializer.toJson<String>(stopId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'queue': serializer.toJson<String>(queue),
      'entryIds': serializer.toJson<String>(entryIds),
      'done': serializer.toJson<String>(done),
      'firstPass': serializer.toJson<String>(firstPass),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
    };
  }

  SessionRow copyWith({
    String? id,
    int? roundNo,
    String? stopId,
    DateTime? startedAt,
    String? queue,
    String? entryIds,
    String? done,
    String? firstPass,
    Value<DateTime?> finishedAt = const Value.absent(),
  }) => SessionRow(
    id: id ?? this.id,
    roundNo: roundNo ?? this.roundNo,
    stopId: stopId ?? this.stopId,
    startedAt: startedAt ?? this.startedAt,
    queue: queue ?? this.queue,
    entryIds: entryIds ?? this.entryIds,
    done: done ?? this.done,
    firstPass: firstPass ?? this.firstPass,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
  );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      roundNo: data.roundNo.present ? data.roundNo.value : this.roundNo,
      stopId: data.stopId.present ? data.stopId.value : this.stopId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      queue: data.queue.present ? data.queue.value : this.queue,
      entryIds: data.entryIds.present ? data.entryIds.value : this.entryIds,
      done: data.done.present ? data.done.value : this.done,
      firstPass: data.firstPass.present ? data.firstPass.value : this.firstPass,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('roundNo: $roundNo, ')
          ..write('stopId: $stopId, ')
          ..write('startedAt: $startedAt, ')
          ..write('queue: $queue, ')
          ..write('entryIds: $entryIds, ')
          ..write('done: $done, ')
          ..write('firstPass: $firstPass, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    roundNo,
    stopId,
    startedAt,
    queue,
    entryIds,
    done,
    firstPass,
    finishedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.roundNo == this.roundNo &&
          other.stopId == this.stopId &&
          other.startedAt == this.startedAt &&
          other.queue == this.queue &&
          other.entryIds == this.entryIds &&
          other.done == this.done &&
          other.firstPass == this.firstPass &&
          other.finishedAt == this.finishedAt);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<String> id;
  final Value<int> roundNo;
  final Value<String> stopId;
  final Value<DateTime> startedAt;
  final Value<String> queue;
  final Value<String> entryIds;
  final Value<String> done;
  final Value<String> firstPass;
  final Value<DateTime?> finishedAt;
  final Value<int> rowid;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.roundNo = const Value.absent(),
    this.stopId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.queue = const Value.absent(),
    this.entryIds = const Value.absent(),
    this.done = const Value.absent(),
    this.firstPass = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    required String id,
    required int roundNo,
    required String stopId,
    required DateTime startedAt,
    required String queue,
    required String entryIds,
    required String done,
    required String firstPass,
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       roundNo = Value(roundNo),
       stopId = Value(stopId),
       startedAt = Value(startedAt),
       queue = Value(queue),
       entryIds = Value(entryIds),
       done = Value(done),
       firstPass = Value(firstPass);
  static Insertable<SessionRow> custom({
    Expression<String>? id,
    Expression<int>? roundNo,
    Expression<String>? stopId,
    Expression<int>? startedAt,
    Expression<String>? queue,
    Expression<String>? entryIds,
    Expression<String>? done,
    Expression<String>? firstPass,
    Expression<int>? finishedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (roundNo != null) 'round_no': roundNo,
      if (stopId != null) 'stop_id': stopId,
      if (startedAt != null) 'started_at': startedAt,
      if (queue != null) 'queue': queue,
      if (entryIds != null) 'entry_ids': entryIds,
      if (done != null) 'done': done,
      if (firstPass != null) 'first_pass': firstPass,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith({
    Value<String>? id,
    Value<int>? roundNo,
    Value<String>? stopId,
    Value<DateTime>? startedAt,
    Value<String>? queue,
    Value<String>? entryIds,
    Value<String>? done,
    Value<String>? firstPass,
    Value<DateTime?>? finishedAt,
    Value<int>? rowid,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      roundNo: roundNo ?? this.roundNo,
      stopId: stopId ?? this.stopId,
      startedAt: startedAt ?? this.startedAt,
      queue: queue ?? this.queue,
      entryIds: entryIds ?? this.entryIds,
      done: done ?? this.done,
      firstPass: firstPass ?? this.firstPass,
      finishedAt: finishedAt ?? this.finishedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (roundNo.present) {
      map['round_no'] = Variable<int>(roundNo.value);
    }
    if (stopId.present) {
      map['stop_id'] = Variable<String>(stopId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(
        $SessionsTable.$converterstartedAt.toSql(startedAt.value),
      );
    }
    if (queue.present) {
      map['queue'] = Variable<String>(queue.value);
    }
    if (entryIds.present) {
      map['entry_ids'] = Variable<String>(entryIds.value);
    }
    if (done.present) {
      map['done'] = Variable<String>(done.value);
    }
    if (firstPass.present) {
      map['first_pass'] = Variable<String>(firstPass.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<int>(
        $SessionsTable.$converterfinishedAtn.toSql(finishedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('roundNo: $roundNo, ')
          ..write('stopId: $stopId, ')
          ..write('startedAt: $startedAt, ')
          ..write('queue: $queue, ')
          ..write('entryIds: $entryIds, ')
          ..write('done: $done, ')
          ..write('firstPass: $firstPass, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TripTable extends Trip with TableInfo<$TripTable, TripRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentStopIdMeta = const VerificationMeta(
    'currentStopId',
  );
  @override
  late final GeneratedColumn<String> currentStopId = GeneratedColumn<String>(
    'current_stop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roundNoMeta = const VerificationMeta(
    'roundNo',
  );
  @override
  late final GeneratedColumn<int> roundNo = GeneratedColumn<int>(
    'round_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> completedAt =
      GeneratedColumn<int>(
        'completed_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TripTable.$convertercompletedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentStopId,
    roundNo,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('current_stop_id')) {
      context.handle(
        _currentStopIdMeta,
        currentStopId.isAcceptableOrUnknown(
          data['current_stop_id']!,
          _currentStopIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentStopIdMeta);
    }
    if (data.containsKey('round_no')) {
      context.handle(
        _roundNoMeta,
        roundNo.isAcceptableOrUnknown(data['round_no']!, _roundNoMeta),
      );
    } else if (isInserting) {
      context.missing(_roundNoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currentStopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_stop_id'],
      )!,
      roundNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}round_no'],
      )!,
      completedAt: $TripTable.$convertercompletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}completed_at'],
        ),
      ),
    );
  }

  @override
  $TripTable createAlias(String alias) {
    return $TripTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercompletedAt = const UtcMicros();
  static TypeConverter<DateTime?, int?> $convertercompletedAtn =
      NullAwareTypeConverter.wrap($convertercompletedAt);
}

class TripRow extends DataClass implements Insertable<TripRow> {
  final int id;
  final String currentStopId;
  final int roundNo;
  final DateTime? completedAt;
  const TripRow({
    required this.id,
    required this.currentStopId,
    required this.roundNo,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['current_stop_id'] = Variable<String>(currentStopId);
    map['round_no'] = Variable<int>(roundNo);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(
        $TripTable.$convertercompletedAtn.toSql(completedAt),
      );
    }
    return map;
  }

  TripCompanion toCompanion(bool nullToAbsent) {
    return TripCompanion(
      id: Value(id),
      currentStopId: Value(currentStopId),
      roundNo: Value(roundNo),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory TripRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripRow(
      id: serializer.fromJson<int>(json['id']),
      currentStopId: serializer.fromJson<String>(json['currentStopId']),
      roundNo: serializer.fromJson<int>(json['roundNo']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currentStopId': serializer.toJson<String>(currentStopId),
      'roundNo': serializer.toJson<int>(roundNo),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  TripRow copyWith({
    int? id,
    String? currentStopId,
    int? roundNo,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => TripRow(
    id: id ?? this.id,
    currentStopId: currentStopId ?? this.currentStopId,
    roundNo: roundNo ?? this.roundNo,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  TripRow copyWithCompanion(TripCompanion data) {
    return TripRow(
      id: data.id.present ? data.id.value : this.id,
      currentStopId: data.currentStopId.present
          ? data.currentStopId.value
          : this.currentStopId,
      roundNo: data.roundNo.present ? data.roundNo.value : this.roundNo,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripRow(')
          ..write('id: $id, ')
          ..write('currentStopId: $currentStopId, ')
          ..write('roundNo: $roundNo, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, currentStopId, roundNo, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripRow &&
          other.id == this.id &&
          other.currentStopId == this.currentStopId &&
          other.roundNo == this.roundNo &&
          other.completedAt == this.completedAt);
}

class TripCompanion extends UpdateCompanion<TripRow> {
  final Value<int> id;
  final Value<String> currentStopId;
  final Value<int> roundNo;
  final Value<DateTime?> completedAt;
  const TripCompanion({
    this.id = const Value.absent(),
    this.currentStopId = const Value.absent(),
    this.roundNo = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  TripCompanion.insert({
    this.id = const Value.absent(),
    required String currentStopId,
    required int roundNo,
    this.completedAt = const Value.absent(),
  }) : currentStopId = Value(currentStopId),
       roundNo = Value(roundNo);
  static Insertable<TripRow> custom({
    Expression<int>? id,
    Expression<String>? currentStopId,
    Expression<int>? roundNo,
    Expression<int>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentStopId != null) 'current_stop_id': currentStopId,
      if (roundNo != null) 'round_no': roundNo,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  TripCompanion copyWith({
    Value<int>? id,
    Value<String>? currentStopId,
    Value<int>? roundNo,
    Value<DateTime?>? completedAt,
  }) {
    return TripCompanion(
      id: id ?? this.id,
      currentStopId: currentStopId ?? this.currentStopId,
      roundNo: roundNo ?? this.roundNo,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currentStopId.present) {
      map['current_stop_id'] = Variable<String>(currentStopId.value);
    }
    if (roundNo.present) {
      map['round_no'] = Variable<int>(roundNo.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(
        $TripTable.$convertercompletedAtn.toSql(completedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripCompanion(')
          ..write('id: $id, ')
          ..write('currentStopId: $currentStopId, ')
          ..write('roundNo: $roundNo, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $StopProgressTable extends StopProgress
    with TableInfo<$StopProgressTable, StopProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StopProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stopIdMeta = const VerificationMeta('stopId');
  @override
  late final GeneratedColumn<String> stopId = GeneratedColumn<String>(
    'stop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestStarsMeta = const VerificationMeta(
    'bestStars',
  );
  @override
  late final GeneratedColumn<int> bestStars = GeneratedColumn<int>(
    'best_stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> clearedAt =
      GeneratedColumn<int>(
        'cleared_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($StopProgressTable.$converterclearedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> firstSeenAt =
      GeneratedColumn<int>(
        'first_seen_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($StopProgressTable.$converterfirstSeenAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> visitedAt =
      GeneratedColumn<int>(
        'visited_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($StopProgressTable.$convertervisitedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    stopId,
    bestStars,
    clearedAt,
    firstSeenAt,
    visitedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stop_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<StopProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('stop_id')) {
      context.handle(
        _stopIdMeta,
        stopId.isAcceptableOrUnknown(data['stop_id']!, _stopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stopIdMeta);
    }
    if (data.containsKey('best_stars')) {
      context.handle(
        _bestStarsMeta,
        bestStars.isAcceptableOrUnknown(data['best_stars']!, _bestStarsMeta),
      );
    } else if (isInserting) {
      context.missing(_bestStarsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stopId};
  @override
  StopProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StopProgressRow(
      stopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_id'],
      )!,
      bestStars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_stars'],
      )!,
      clearedAt: $StopProgressTable.$converterclearedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}cleared_at'],
        ),
      ),
      firstSeenAt: $StopProgressTable.$converterfirstSeenAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}first_seen_at'],
        )!,
      ),
      visitedAt: $StopProgressTable.$convertervisitedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}visited_at'],
        ),
      ),
    );
  }

  @override
  $StopProgressTable createAlias(String alias) {
    return $StopProgressTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterclearedAt = const UtcMicros();
  static TypeConverter<DateTime?, int?> $converterclearedAtn =
      NullAwareTypeConverter.wrap($converterclearedAt);
  static TypeConverter<DateTime, int> $converterfirstSeenAt = const UtcMicros();
  static TypeConverter<DateTime, int> $convertervisitedAt = const UtcMicros();
  static TypeConverter<DateTime?, int?> $convertervisitedAtn =
      NullAwareTypeConverter.wrap($convertervisitedAt);
}

class StopProgressRow extends DataClass implements Insertable<StopProgressRow> {
  final String stopId;
  final int bestStars;
  final DateTime? clearedAt;
  final DateTime firstSeenAt;
  final DateTime? visitedAt;
  const StopProgressRow({
    required this.stopId,
    required this.bestStars,
    this.clearedAt,
    required this.firstSeenAt,
    this.visitedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['stop_id'] = Variable<String>(stopId);
    map['best_stars'] = Variable<int>(bestStars);
    if (!nullToAbsent || clearedAt != null) {
      map['cleared_at'] = Variable<int>(
        $StopProgressTable.$converterclearedAtn.toSql(clearedAt),
      );
    }
    {
      map['first_seen_at'] = Variable<int>(
        $StopProgressTable.$converterfirstSeenAt.toSql(firstSeenAt),
      );
    }
    if (!nullToAbsent || visitedAt != null) {
      map['visited_at'] = Variable<int>(
        $StopProgressTable.$convertervisitedAtn.toSql(visitedAt),
      );
    }
    return map;
  }

  StopProgressCompanion toCompanion(bool nullToAbsent) {
    return StopProgressCompanion(
      stopId: Value(stopId),
      bestStars: Value(bestStars),
      clearedAt: clearedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(clearedAt),
      firstSeenAt: Value(firstSeenAt),
      visitedAt: visitedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(visitedAt),
    );
  }

  factory StopProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StopProgressRow(
      stopId: serializer.fromJson<String>(json['stopId']),
      bestStars: serializer.fromJson<int>(json['bestStars']),
      clearedAt: serializer.fromJson<DateTime?>(json['clearedAt']),
      firstSeenAt: serializer.fromJson<DateTime>(json['firstSeenAt']),
      visitedAt: serializer.fromJson<DateTime?>(json['visitedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stopId': serializer.toJson<String>(stopId),
      'bestStars': serializer.toJson<int>(bestStars),
      'clearedAt': serializer.toJson<DateTime?>(clearedAt),
      'firstSeenAt': serializer.toJson<DateTime>(firstSeenAt),
      'visitedAt': serializer.toJson<DateTime?>(visitedAt),
    };
  }

  StopProgressRow copyWith({
    String? stopId,
    int? bestStars,
    Value<DateTime?> clearedAt = const Value.absent(),
    DateTime? firstSeenAt,
    Value<DateTime?> visitedAt = const Value.absent(),
  }) => StopProgressRow(
    stopId: stopId ?? this.stopId,
    bestStars: bestStars ?? this.bestStars,
    clearedAt: clearedAt.present ? clearedAt.value : this.clearedAt,
    firstSeenAt: firstSeenAt ?? this.firstSeenAt,
    visitedAt: visitedAt.present ? visitedAt.value : this.visitedAt,
  );
  StopProgressRow copyWithCompanion(StopProgressCompanion data) {
    return StopProgressRow(
      stopId: data.stopId.present ? data.stopId.value : this.stopId,
      bestStars: data.bestStars.present ? data.bestStars.value : this.bestStars,
      clearedAt: data.clearedAt.present ? data.clearedAt.value : this.clearedAt,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
      visitedAt: data.visitedAt.present ? data.visitedAt.value : this.visitedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StopProgressRow(')
          ..write('stopId: $stopId, ')
          ..write('bestStars: $bestStars, ')
          ..write('clearedAt: $clearedAt, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('visitedAt: $visitedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(stopId, bestStars, clearedAt, firstSeenAt, visitedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StopProgressRow &&
          other.stopId == this.stopId &&
          other.bestStars == this.bestStars &&
          other.clearedAt == this.clearedAt &&
          other.firstSeenAt == this.firstSeenAt &&
          other.visitedAt == this.visitedAt);
}

class StopProgressCompanion extends UpdateCompanion<StopProgressRow> {
  final Value<String> stopId;
  final Value<int> bestStars;
  final Value<DateTime?> clearedAt;
  final Value<DateTime> firstSeenAt;
  final Value<DateTime?> visitedAt;
  final Value<int> rowid;
  const StopProgressCompanion({
    this.stopId = const Value.absent(),
    this.bestStars = const Value.absent(),
    this.clearedAt = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.visitedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StopProgressCompanion.insert({
    required String stopId,
    required int bestStars,
    this.clearedAt = const Value.absent(),
    required DateTime firstSeenAt,
    this.visitedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : stopId = Value(stopId),
       bestStars = Value(bestStars),
       firstSeenAt = Value(firstSeenAt);
  static Insertable<StopProgressRow> custom({
    Expression<String>? stopId,
    Expression<int>? bestStars,
    Expression<int>? clearedAt,
    Expression<int>? firstSeenAt,
    Expression<int>? visitedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stopId != null) 'stop_id': stopId,
      if (bestStars != null) 'best_stars': bestStars,
      if (clearedAt != null) 'cleared_at': clearedAt,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (visitedAt != null) 'visited_at': visitedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StopProgressCompanion copyWith({
    Value<String>? stopId,
    Value<int>? bestStars,
    Value<DateTime?>? clearedAt,
    Value<DateTime>? firstSeenAt,
    Value<DateTime?>? visitedAt,
    Value<int>? rowid,
  }) {
    return StopProgressCompanion(
      stopId: stopId ?? this.stopId,
      bestStars: bestStars ?? this.bestStars,
      clearedAt: clearedAt ?? this.clearedAt,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      visitedAt: visitedAt ?? this.visitedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stopId.present) {
      map['stop_id'] = Variable<String>(stopId.value);
    }
    if (bestStars.present) {
      map['best_stars'] = Variable<int>(bestStars.value);
    }
    if (clearedAt.present) {
      map['cleared_at'] = Variable<int>(
        $StopProgressTable.$converterclearedAtn.toSql(clearedAt.value),
      );
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<int>(
        $StopProgressTable.$converterfirstSeenAt.toSql(firstSeenAt.value),
      );
    }
    if (visitedAt.present) {
      map['visited_at'] = Variable<int>(
        $StopProgressTable.$convertervisitedAtn.toSql(visitedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StopProgressCompanion(')
          ..write('stopId: $stopId, ')
          ..write('bestStars: $bestStars, ')
          ..write('clearedAt: $clearedAt, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('visitedAt: $visitedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfileTableTable extends ProfileTable
    with TableInfo<$ProfileTableTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfileTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visitExperienceMeta = const VerificationMeta(
    'visitExperience',
  );
  @override
  late final GeneratedColumn<String> visitExperience = GeneratedColumn<String>(
    'visit_experience',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> onboardedAt =
      GeneratedColumn<int>(
        'onboarded_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ProfileTableTable.$converteronboardedAtn);
  @override
  List<GeneratedColumn> get $columns => [id, visitExperience, onboardedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('visit_experience')) {
      context.handle(
        _visitExperienceMeta,
        visitExperience.isAcceptableOrUnknown(
          data['visit_experience']!,
          _visitExperienceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      visitExperience: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_experience'],
      ),
      onboardedAt: $ProfileTableTable.$converteronboardedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}onboarded_at'],
        ),
      ),
    );
  }

  @override
  $ProfileTableTable createAlias(String alias) {
    return $ProfileTableTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converteronboardedAt = const UtcMicros();
  static TypeConverter<DateTime?, int?> $converteronboardedAtn =
      NullAwareTypeConverter.wrap($converteronboardedAt);
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final int id;
  final String? visitExperience;
  final DateTime? onboardedAt;
  const ProfileRow({required this.id, this.visitExperience, this.onboardedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || visitExperience != null) {
      map['visit_experience'] = Variable<String>(visitExperience);
    }
    if (!nullToAbsent || onboardedAt != null) {
      map['onboarded_at'] = Variable<int>(
        $ProfileTableTable.$converteronboardedAtn.toSql(onboardedAt),
      );
    }
    return map;
  }

  ProfileTableCompanion toCompanion(bool nullToAbsent) {
    return ProfileTableCompanion(
      id: Value(id),
      visitExperience: visitExperience == null && nullToAbsent
          ? const Value.absent()
          : Value(visitExperience),
      onboardedAt: onboardedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(onboardedAt),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<int>(json['id']),
      visitExperience: serializer.fromJson<String?>(json['visitExperience']),
      onboardedAt: serializer.fromJson<DateTime?>(json['onboardedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'visitExperience': serializer.toJson<String?>(visitExperience),
      'onboardedAt': serializer.toJson<DateTime?>(onboardedAt),
    };
  }

  ProfileRow copyWith({
    int? id,
    Value<String?> visitExperience = const Value.absent(),
    Value<DateTime?> onboardedAt = const Value.absent(),
  }) => ProfileRow(
    id: id ?? this.id,
    visitExperience: visitExperience.present
        ? visitExperience.value
        : this.visitExperience,
    onboardedAt: onboardedAt.present ? onboardedAt.value : this.onboardedAt,
  );
  ProfileRow copyWithCompanion(ProfileTableCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      visitExperience: data.visitExperience.present
          ? data.visitExperience.value
          : this.visitExperience,
      onboardedAt: data.onboardedAt.present
          ? data.onboardedAt.value
          : this.onboardedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('visitExperience: $visitExperience, ')
          ..write('onboardedAt: $onboardedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, visitExperience, onboardedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.visitExperience == this.visitExperience &&
          other.onboardedAt == this.onboardedAt);
}

class ProfileTableCompanion extends UpdateCompanion<ProfileRow> {
  final Value<int> id;
  final Value<String?> visitExperience;
  final Value<DateTime?> onboardedAt;
  const ProfileTableCompanion({
    this.id = const Value.absent(),
    this.visitExperience = const Value.absent(),
    this.onboardedAt = const Value.absent(),
  });
  ProfileTableCompanion.insert({
    this.id = const Value.absent(),
    this.visitExperience = const Value.absent(),
    this.onboardedAt = const Value.absent(),
  });
  static Insertable<ProfileRow> custom({
    Expression<int>? id,
    Expression<String>? visitExperience,
    Expression<int>? onboardedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (visitExperience != null) 'visit_experience': visitExperience,
      if (onboardedAt != null) 'onboarded_at': onboardedAt,
    });
  }

  ProfileTableCompanion copyWith({
    Value<int>? id,
    Value<String?>? visitExperience,
    Value<DateTime?>? onboardedAt,
  }) {
    return ProfileTableCompanion(
      id: id ?? this.id,
      visitExperience: visitExperience ?? this.visitExperience,
      onboardedAt: onboardedAt ?? this.onboardedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (visitExperience.present) {
      map['visit_experience'] = Variable<String>(visitExperience.value);
    }
    if (onboardedAt.present) {
      map['onboarded_at'] = Variable<int>(
        $ProfileTableTable.$converteronboardedAtn.toSql(onboardedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfileTableCompanion(')
          ..write('id: $id, ')
          ..write('visitExperience: $visitExperience, ')
          ..write('onboardedAt: $onboardedAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsTableCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsTableCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardImagesTable extends CardImages
    with TableInfo<$CardImagesTable, CardImageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageIdMeta = const VerificationMeta(
    'imageId',
  );
  @override
  late final GeneratedColumn<String> imageId = GeneratedColumn<String>(
    'image_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> addedAt =
      GeneratedColumn<int>(
        'added_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CardImagesTable.$converteraddedAt);
  @override
  List<GeneratedColumn> get $columns => [seq, entryId, imageId, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardImageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('image_id')) {
      context.handle(
        _imageIdMeta,
        imageId.isAcceptableOrUnknown(data['image_id']!, _imageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_imageIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  CardImageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardImageRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      imageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_id'],
      )!,
      addedAt: $CardImagesTable.$converteraddedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}added_at'],
        )!,
      ),
    );
  }

  @override
  $CardImagesTable createAlias(String alias) {
    return $CardImagesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converteraddedAt = const UtcMicros();
}

class CardImageRow extends DataClass implements Insertable<CardImageRow> {
  final int seq;
  final String entryId;
  final String imageId;
  final DateTime addedAt;
  const CardImageRow({
    required this.seq,
    required this.entryId,
    required this.imageId,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['entry_id'] = Variable<String>(entryId);
    map['image_id'] = Variable<String>(imageId);
    {
      map['added_at'] = Variable<int>(
        $CardImagesTable.$converteraddedAt.toSql(addedAt),
      );
    }
    return map;
  }

  CardImagesCompanion toCompanion(bool nullToAbsent) {
    return CardImagesCompanion(
      seq: Value(seq),
      entryId: Value(entryId),
      imageId: Value(imageId),
      addedAt: Value(addedAt),
    );
  }

  factory CardImageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardImageRow(
      seq: serializer.fromJson<int>(json['seq']),
      entryId: serializer.fromJson<String>(json['entryId']),
      imageId: serializer.fromJson<String>(json['imageId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'entryId': serializer.toJson<String>(entryId),
      'imageId': serializer.toJson<String>(imageId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  CardImageRow copyWith({
    int? seq,
    String? entryId,
    String? imageId,
    DateTime? addedAt,
  }) => CardImageRow(
    seq: seq ?? this.seq,
    entryId: entryId ?? this.entryId,
    imageId: imageId ?? this.imageId,
    addedAt: addedAt ?? this.addedAt,
  );
  CardImageRow copyWithCompanion(CardImagesCompanion data) {
    return CardImageRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      imageId: data.imageId.present ? data.imageId.value : this.imageId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardImageRow(')
          ..write('seq: $seq, ')
          ..write('entryId: $entryId, ')
          ..write('imageId: $imageId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, entryId, imageId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardImageRow &&
          other.seq == this.seq &&
          other.entryId == this.entryId &&
          other.imageId == this.imageId &&
          other.addedAt == this.addedAt);
}

class CardImagesCompanion extends UpdateCompanion<CardImageRow> {
  final Value<int> seq;
  final Value<String> entryId;
  final Value<String> imageId;
  final Value<DateTime> addedAt;
  const CardImagesCompanion({
    this.seq = const Value.absent(),
    this.entryId = const Value.absent(),
    this.imageId = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  CardImagesCompanion.insert({
    this.seq = const Value.absent(),
    required String entryId,
    required String imageId,
    required DateTime addedAt,
  }) : entryId = Value(entryId),
       imageId = Value(imageId),
       addedAt = Value(addedAt);
  static Insertable<CardImageRow> custom({
    Expression<int>? seq,
    Expression<String>? entryId,
    Expression<String>? imageId,
    Expression<int>? addedAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (entryId != null) 'entry_id': entryId,
      if (imageId != null) 'image_id': imageId,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  CardImagesCompanion copyWith({
    Value<int>? seq,
    Value<String>? entryId,
    Value<String>? imageId,
    Value<DateTime>? addedAt,
  }) {
    return CardImagesCompanion(
      seq: seq ?? this.seq,
      entryId: entryId ?? this.entryId,
      imageId: imageId ?? this.imageId,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (imageId.present) {
      map['image_id'] = Variable<String>(imageId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(
        $CardImagesTable.$converteraddedAt.toSql(addedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardImagesCompanion(')
          ..write('seq: $seq, ')
          ..write('entryId: $entryId, ')
          ..write('imageId: $imageId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $ImageAssetsTable extends ImageAssets
    with TableInfo<$ImageAssetsTable, ImageAssetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImageAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  @override
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attributionMeta = const VerificationMeta(
    'attribution',
  );
  @override
  late final GeneratedColumn<String> attribution = GeneratedColumn<String>(
    'attribution',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keywordBoxMeta = const VerificationMeta(
    'keywordBox',
  );
  @override
  late final GeneratedColumn<String> keywordBox = GeneratedColumn<String>(
    'keyword_box',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    license,
    author,
    sourceUrl,
    attribution,
    keywordBox,
    path,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'image_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImageAssetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('attribution')) {
      context.handle(
        _attributionMeta,
        attribution.isAcceptableOrUnknown(
          data['attribution']!,
          _attributionMeta,
        ),
      );
    }
    if (data.containsKey('keyword_box')) {
      context.handle(
        _keywordBoxMeta,
        keywordBox.isAcceptableOrUnknown(data['keyword_box']!, _keywordBoxMeta),
      );
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImageAssetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImageAssetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      ),
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      attribution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribution'],
      ),
      keywordBox: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keyword_box'],
      ),
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
    );
  }

  @override
  $ImageAssetsTable createAlias(String alias) {
    return $ImageAssetsTable(attachedDatabase, alias);
  }
}

class ImageAssetRow extends DataClass implements Insertable<ImageAssetRow> {
  final String id;
  final String source;
  final String? license;
  final String? author;
  final String? sourceUrl;
  final String? attribution;
  final String? keywordBox;
  final String path;
  const ImageAssetRow({
    required this.id,
    required this.source,
    this.license,
    this.author,
    this.sourceUrl,
    this.attribution,
    this.keywordBox,
    required this.path,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || license != null) {
      map['license'] = Variable<String>(license);
    }
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || attribution != null) {
      map['attribution'] = Variable<String>(attribution);
    }
    if (!nullToAbsent || keywordBox != null) {
      map['keyword_box'] = Variable<String>(keywordBox);
    }
    map['path'] = Variable<String>(path);
    return map;
  }

  ImageAssetsCompanion toCompanion(bool nullToAbsent) {
    return ImageAssetsCompanion(
      id: Value(id),
      source: Value(source),
      license: license == null && nullToAbsent
          ? const Value.absent()
          : Value(license),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      attribution: attribution == null && nullToAbsent
          ? const Value.absent()
          : Value(attribution),
      keywordBox: keywordBox == null && nullToAbsent
          ? const Value.absent()
          : Value(keywordBox),
      path: Value(path),
    );
  }

  factory ImageAssetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImageAssetRow(
      id: serializer.fromJson<String>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      license: serializer.fromJson<String?>(json['license']),
      author: serializer.fromJson<String?>(json['author']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      attribution: serializer.fromJson<String?>(json['attribution']),
      keywordBox: serializer.fromJson<String?>(json['keywordBox']),
      path: serializer.fromJson<String>(json['path']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'source': serializer.toJson<String>(source),
      'license': serializer.toJson<String?>(license),
      'author': serializer.toJson<String?>(author),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'attribution': serializer.toJson<String?>(attribution),
      'keywordBox': serializer.toJson<String?>(keywordBox),
      'path': serializer.toJson<String>(path),
    };
  }

  ImageAssetRow copyWith({
    String? id,
    String? source,
    Value<String?> license = const Value.absent(),
    Value<String?> author = const Value.absent(),
    Value<String?> sourceUrl = const Value.absent(),
    Value<String?> attribution = const Value.absent(),
    Value<String?> keywordBox = const Value.absent(),
    String? path,
  }) => ImageAssetRow(
    id: id ?? this.id,
    source: source ?? this.source,
    license: license.present ? license.value : this.license,
    author: author.present ? author.value : this.author,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    attribution: attribution.present ? attribution.value : this.attribution,
    keywordBox: keywordBox.present ? keywordBox.value : this.keywordBox,
    path: path ?? this.path,
  );
  ImageAssetRow copyWithCompanion(ImageAssetsCompanion data) {
    return ImageAssetRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      license: data.license.present ? data.license.value : this.license,
      author: data.author.present ? data.author.value : this.author,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      attribution: data.attribution.present
          ? data.attribution.value
          : this.attribution,
      keywordBox: data.keywordBox.present
          ? data.keywordBox.value
          : this.keywordBox,
      path: data.path.present ? data.path.value : this.path,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImageAssetRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('license: $license, ')
          ..write('author: $author, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('attribution: $attribution, ')
          ..write('keywordBox: $keywordBox, ')
          ..write('path: $path')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    license,
    author,
    sourceUrl,
    attribution,
    keywordBox,
    path,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImageAssetRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.license == this.license &&
          other.author == this.author &&
          other.sourceUrl == this.sourceUrl &&
          other.attribution == this.attribution &&
          other.keywordBox == this.keywordBox &&
          other.path == this.path);
}

class ImageAssetsCompanion extends UpdateCompanion<ImageAssetRow> {
  final Value<String> id;
  final Value<String> source;
  final Value<String?> license;
  final Value<String?> author;
  final Value<String?> sourceUrl;
  final Value<String?> attribution;
  final Value<String?> keywordBox;
  final Value<String> path;
  final Value<int> rowid;
  const ImageAssetsCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.license = const Value.absent(),
    this.author = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.attribution = const Value.absent(),
    this.keywordBox = const Value.absent(),
    this.path = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImageAssetsCompanion.insert({
    required String id,
    required String source,
    this.license = const Value.absent(),
    this.author = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.attribution = const Value.absent(),
    this.keywordBox = const Value.absent(),
    required String path,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       source = Value(source),
       path = Value(path);
  static Insertable<ImageAssetRow> custom({
    Expression<String>? id,
    Expression<String>? source,
    Expression<String>? license,
    Expression<String>? author,
    Expression<String>? sourceUrl,
    Expression<String>? attribution,
    Expression<String>? keywordBox,
    Expression<String>? path,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (license != null) 'license': license,
      if (author != null) 'author': author,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (attribution != null) 'attribution': attribution,
      if (keywordBox != null) 'keyword_box': keywordBox,
      if (path != null) 'path': path,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImageAssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? source,
    Value<String?>? license,
    Value<String?>? author,
    Value<String?>? sourceUrl,
    Value<String?>? attribution,
    Value<String?>? keywordBox,
    Value<String>? path,
    Value<int>? rowid,
  }) {
    return ImageAssetsCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      license: license ?? this.license,
      author: author ?? this.author,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      attribution: attribution ?? this.attribution,
      keywordBox: keywordBox ?? this.keywordBox,
      path: path ?? this.path,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (attribution.present) {
      map['attribution'] = Variable<String>(attribution.value);
    }
    if (keywordBox.present) {
      map['keyword_box'] = Variable<String>(keywordBox.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImageAssetsCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('license: $license, ')
          ..write('author: $author, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('attribution: $attribution, ')
          ..write('keywordBox: $keywordBox, ')
          ..write('path: $path, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PriorityQueueTable extends PriorityQueue
    with TableInfo<$PriorityQueueTable, PriorityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriorityQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> addedAt =
      GeneratedColumn<int>(
        'added_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PriorityQueueTable.$converteraddedAt);
  @override
  List<GeneratedColumn> get $columns => [seq, entryId, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'priority_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriorityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  PriorityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriorityRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      addedAt: $PriorityQueueTable.$converteraddedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}added_at'],
        )!,
      ),
    );
  }

  @override
  $PriorityQueueTable createAlias(String alias) {
    return $PriorityQueueTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converteraddedAt = const UtcMicros();
}

class PriorityRow extends DataClass implements Insertable<PriorityRow> {
  final int seq;
  final String entryId;
  final DateTime addedAt;
  const PriorityRow({
    required this.seq,
    required this.entryId,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['entry_id'] = Variable<String>(entryId);
    {
      map['added_at'] = Variable<int>(
        $PriorityQueueTable.$converteraddedAt.toSql(addedAt),
      );
    }
    return map;
  }

  PriorityQueueCompanion toCompanion(bool nullToAbsent) {
    return PriorityQueueCompanion(
      seq: Value(seq),
      entryId: Value(entryId),
      addedAt: Value(addedAt),
    );
  }

  factory PriorityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriorityRow(
      seq: serializer.fromJson<int>(json['seq']),
      entryId: serializer.fromJson<String>(json['entryId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'entryId': serializer.toJson<String>(entryId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  PriorityRow copyWith({int? seq, String? entryId, DateTime? addedAt}) =>
      PriorityRow(
        seq: seq ?? this.seq,
        entryId: entryId ?? this.entryId,
        addedAt: addedAt ?? this.addedAt,
      );
  PriorityRow copyWithCompanion(PriorityQueueCompanion data) {
    return PriorityRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriorityRow(')
          ..write('seq: $seq, ')
          ..write('entryId: $entryId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, entryId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriorityRow &&
          other.seq == this.seq &&
          other.entryId == this.entryId &&
          other.addedAt == this.addedAt);
}

class PriorityQueueCompanion extends UpdateCompanion<PriorityRow> {
  final Value<int> seq;
  final Value<String> entryId;
  final Value<DateTime> addedAt;
  const PriorityQueueCompanion({
    this.seq = const Value.absent(),
    this.entryId = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  PriorityQueueCompanion.insert({
    this.seq = const Value.absent(),
    required String entryId,
    required DateTime addedAt,
  }) : entryId = Value(entryId),
       addedAt = Value(addedAt);
  static Insertable<PriorityRow> custom({
    Expression<int>? seq,
    Expression<String>? entryId,
    Expression<int>? addedAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (entryId != null) 'entry_id': entryId,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  PriorityQueueCompanion copyWith({
    Value<int>? seq,
    Value<String>? entryId,
    Value<DateTime>? addedAt,
  }) {
    return PriorityQueueCompanion(
      seq: seq ?? this.seq,
      entryId: entryId ?? this.entryId,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(
        $PriorityQueueTable.$converteraddedAt.toSql(addedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriorityQueueCompanion(')
          ..write('seq: $seq, ')
          ..write('entryId: $entryId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $QuizLogsTable extends QuizLogs
    with TableInfo<$QuizLogsTable, QuizLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> answeredAt =
      GeneratedColumn<int>(
        'answered_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($QuizLogsTable.$converteransweredAt);
  @override
  List<GeneratedColumn> get $columns => [seq, id, entryId, correct, answeredAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  QuizLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizLogRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct'],
      )!,
      answeredAt: $QuizLogsTable.$converteransweredAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}answered_at'],
        )!,
      ),
    );
  }

  @override
  $QuizLogsTable createAlias(String alias) {
    return $QuizLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converteransweredAt = const UtcMicros();
}

class QuizLogRow extends DataClass implements Insertable<QuizLogRow> {
  final int seq;
  final String id;
  final String entryId;
  final bool correct;
  final DateTime answeredAt;
  const QuizLogRow({
    required this.seq,
    required this.id,
    required this.entryId,
    required this.correct,
    required this.answeredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['id'] = Variable<String>(id);
    map['entry_id'] = Variable<String>(entryId);
    map['correct'] = Variable<bool>(correct);
    {
      map['answered_at'] = Variable<int>(
        $QuizLogsTable.$converteransweredAt.toSql(answeredAt),
      );
    }
    return map;
  }

  QuizLogsCompanion toCompanion(bool nullToAbsent) {
    return QuizLogsCompanion(
      seq: Value(seq),
      id: Value(id),
      entryId: Value(entryId),
      correct: Value(correct),
      answeredAt: Value(answeredAt),
    );
  }

  factory QuizLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizLogRow(
      seq: serializer.fromJson<int>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      entryId: serializer.fromJson<String>(json['entryId']),
      correct: serializer.fromJson<bool>(json['correct']),
      answeredAt: serializer.fromJson<DateTime>(json['answeredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'id': serializer.toJson<String>(id),
      'entryId': serializer.toJson<String>(entryId),
      'correct': serializer.toJson<bool>(correct),
      'answeredAt': serializer.toJson<DateTime>(answeredAt),
    };
  }

  QuizLogRow copyWith({
    int? seq,
    String? id,
    String? entryId,
    bool? correct,
    DateTime? answeredAt,
  }) => QuizLogRow(
    seq: seq ?? this.seq,
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    correct: correct ?? this.correct,
    answeredAt: answeredAt ?? this.answeredAt,
  );
  QuizLogRow copyWithCompanion(QuizLogsCompanion data) {
    return QuizLogRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      correct: data.correct.present ? data.correct.value : this.correct,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizLogRow(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('correct: $correct, ')
          ..write('answeredAt: $answeredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, id, entryId, correct, answeredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizLogRow &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.correct == this.correct &&
          other.answeredAt == this.answeredAt);
}

class QuizLogsCompanion extends UpdateCompanion<QuizLogRow> {
  final Value<int> seq;
  final Value<String> id;
  final Value<String> entryId;
  final Value<bool> correct;
  final Value<DateTime> answeredAt;
  const QuizLogsCompanion({
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.correct = const Value.absent(),
    this.answeredAt = const Value.absent(),
  });
  QuizLogsCompanion.insert({
    this.seq = const Value.absent(),
    required String id,
    required String entryId,
    required bool correct,
    required DateTime answeredAt,
  }) : id = Value(id),
       entryId = Value(entryId),
       correct = Value(correct),
       answeredAt = Value(answeredAt);
  static Insertable<QuizLogRow> custom({
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? entryId,
    Expression<bool>? correct,
    Expression<int>? answeredAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (correct != null) 'correct': correct,
      if (answeredAt != null) 'answered_at': answeredAt,
    });
  }

  QuizLogsCompanion copyWith({
    Value<int>? seq,
    Value<String>? id,
    Value<String>? entryId,
    Value<bool>? correct,
    Value<DateTime>? answeredAt,
  }) {
    return QuizLogsCompanion(
      seq: seq ?? this.seq,
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      correct: correct ?? this.correct,
      answeredAt: answeredAt ?? this.answeredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<int>(
        $QuizLogsTable.$converteransweredAt.toSql(answeredAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizLogsCompanion(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('correct: $correct, ')
          ..write('answeredAt: $answeredAt')
          ..write(')'))
        .toString();
  }
}

class $UnknownSignsTable extends UnknownSigns
    with TableInfo<$UnknownSignsTable, UnknownSignRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnknownSignsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedMeta = const VerificationMeta(
    'normalized',
  );
  @override
  late final GeneratedColumn<String> normalized = GeneratedColumn<String>(
    'normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _machineTranslationMeta =
      const VerificationMeta('machineTranslation');
  @override
  late final GeneratedColumn<String> machineTranslation =
      GeneratedColumn<String>(
        'machine_translation',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _mtLocaleMeta = const VerificationMeta(
    'mtLocale',
  );
  @override
  late final GeneratedColumn<String> mtLocale = GeneratedColumn<String>(
    'mt_locale',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageIdMeta = const VerificationMeta(
    'imageId',
  );
  @override
  late final GeneratedColumn<String> imageId = GeneratedColumn<String>(
    'image_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> savedAt =
      GeneratedColumn<int>(
        'saved_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($UnknownSignsTable.$convertersavedAt);
  static const VerificationMeta _matchedEntryIdMeta = const VerificationMeta(
    'matchedEntryId',
  );
  @override
  late final GeneratedColumn<String> matchedEntryId = GeneratedColumn<String>(
    'matched_entry_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    id,
    rawText,
    normalized,
    machineTranslation,
    mtLocale,
    imageId,
    savedAt,
    matchedEntryId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unknown_signs';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnknownSignRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('normalized')) {
      context.handle(
        _normalizedMeta,
        normalized.isAcceptableOrUnknown(data['normalized']!, _normalizedMeta),
      );
    } else if (isInserting) {
      context.missing(_normalizedMeta);
    }
    if (data.containsKey('machine_translation')) {
      context.handle(
        _machineTranslationMeta,
        machineTranslation.isAcceptableOrUnknown(
          data['machine_translation']!,
          _machineTranslationMeta,
        ),
      );
    }
    if (data.containsKey('mt_locale')) {
      context.handle(
        _mtLocaleMeta,
        mtLocale.isAcceptableOrUnknown(data['mt_locale']!, _mtLocaleMeta),
      );
    }
    if (data.containsKey('image_id')) {
      context.handle(
        _imageIdMeta,
        imageId.isAcceptableOrUnknown(data['image_id']!, _imageIdMeta),
      );
    }
    if (data.containsKey('matched_entry_id')) {
      context.handle(
        _matchedEntryIdMeta,
        matchedEntryId.isAcceptableOrUnknown(
          data['matched_entry_id']!,
          _matchedEntryIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  UnknownSignRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnknownSignRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      normalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized'],
      )!,
      machineTranslation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}machine_translation'],
      ),
      mtLocale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mt_locale'],
      ),
      imageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_id'],
      ),
      savedAt: $UnknownSignsTable.$convertersavedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}saved_at'],
        )!,
      ),
      matchedEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matched_entry_id'],
      ),
    );
  }

  @override
  $UnknownSignsTable createAlias(String alias) {
    return $UnknownSignsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertersavedAt = const UtcMicros();
}

class UnknownSignRow extends DataClass implements Insertable<UnknownSignRow> {
  final int seq;
  final String id;
  final String rawText;
  final String normalized;
  final String? machineTranslation;
  final String? mtLocale;
  final String? imageId;
  final DateTime savedAt;
  final String? matchedEntryId;
  const UnknownSignRow({
    required this.seq,
    required this.id,
    required this.rawText,
    required this.normalized,
    this.machineTranslation,
    this.mtLocale,
    this.imageId,
    required this.savedAt,
    this.matchedEntryId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['id'] = Variable<String>(id);
    map['raw_text'] = Variable<String>(rawText);
    map['normalized'] = Variable<String>(normalized);
    if (!nullToAbsent || machineTranslation != null) {
      map['machine_translation'] = Variable<String>(machineTranslation);
    }
    if (!nullToAbsent || mtLocale != null) {
      map['mt_locale'] = Variable<String>(mtLocale);
    }
    if (!nullToAbsent || imageId != null) {
      map['image_id'] = Variable<String>(imageId);
    }
    {
      map['saved_at'] = Variable<int>(
        $UnknownSignsTable.$convertersavedAt.toSql(savedAt),
      );
    }
    if (!nullToAbsent || matchedEntryId != null) {
      map['matched_entry_id'] = Variable<String>(matchedEntryId);
    }
    return map;
  }

  UnknownSignsCompanion toCompanion(bool nullToAbsent) {
    return UnknownSignsCompanion(
      seq: Value(seq),
      id: Value(id),
      rawText: Value(rawText),
      normalized: Value(normalized),
      machineTranslation: machineTranslation == null && nullToAbsent
          ? const Value.absent()
          : Value(machineTranslation),
      mtLocale: mtLocale == null && nullToAbsent
          ? const Value.absent()
          : Value(mtLocale),
      imageId: imageId == null && nullToAbsent
          ? const Value.absent()
          : Value(imageId),
      savedAt: Value(savedAt),
      matchedEntryId: matchedEntryId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedEntryId),
    );
  }

  factory UnknownSignRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnknownSignRow(
      seq: serializer.fromJson<int>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      rawText: serializer.fromJson<String>(json['rawText']),
      normalized: serializer.fromJson<String>(json['normalized']),
      machineTranslation: serializer.fromJson<String?>(
        json['machineTranslation'],
      ),
      mtLocale: serializer.fromJson<String?>(json['mtLocale']),
      imageId: serializer.fromJson<String?>(json['imageId']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
      matchedEntryId: serializer.fromJson<String?>(json['matchedEntryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'id': serializer.toJson<String>(id),
      'rawText': serializer.toJson<String>(rawText),
      'normalized': serializer.toJson<String>(normalized),
      'machineTranslation': serializer.toJson<String?>(machineTranslation),
      'mtLocale': serializer.toJson<String?>(mtLocale),
      'imageId': serializer.toJson<String?>(imageId),
      'savedAt': serializer.toJson<DateTime>(savedAt),
      'matchedEntryId': serializer.toJson<String?>(matchedEntryId),
    };
  }

  UnknownSignRow copyWith({
    int? seq,
    String? id,
    String? rawText,
    String? normalized,
    Value<String?> machineTranslation = const Value.absent(),
    Value<String?> mtLocale = const Value.absent(),
    Value<String?> imageId = const Value.absent(),
    DateTime? savedAt,
    Value<String?> matchedEntryId = const Value.absent(),
  }) => UnknownSignRow(
    seq: seq ?? this.seq,
    id: id ?? this.id,
    rawText: rawText ?? this.rawText,
    normalized: normalized ?? this.normalized,
    machineTranslation: machineTranslation.present
        ? machineTranslation.value
        : this.machineTranslation,
    mtLocale: mtLocale.present ? mtLocale.value : this.mtLocale,
    imageId: imageId.present ? imageId.value : this.imageId,
    savedAt: savedAt ?? this.savedAt,
    matchedEntryId: matchedEntryId.present
        ? matchedEntryId.value
        : this.matchedEntryId,
  );
  UnknownSignRow copyWithCompanion(UnknownSignsCompanion data) {
    return UnknownSignRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      normalized: data.normalized.present
          ? data.normalized.value
          : this.normalized,
      machineTranslation: data.machineTranslation.present
          ? data.machineTranslation.value
          : this.machineTranslation,
      mtLocale: data.mtLocale.present ? data.mtLocale.value : this.mtLocale,
      imageId: data.imageId.present ? data.imageId.value : this.imageId,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      matchedEntryId: data.matchedEntryId.present
          ? data.matchedEntryId.value
          : this.matchedEntryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnknownSignRow(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('rawText: $rawText, ')
          ..write('normalized: $normalized, ')
          ..write('machineTranslation: $machineTranslation, ')
          ..write('mtLocale: $mtLocale, ')
          ..write('imageId: $imageId, ')
          ..write('savedAt: $savedAt, ')
          ..write('matchedEntryId: $matchedEntryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    id,
    rawText,
    normalized,
    machineTranslation,
    mtLocale,
    imageId,
    savedAt,
    matchedEntryId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnknownSignRow &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.rawText == this.rawText &&
          other.normalized == this.normalized &&
          other.machineTranslation == this.machineTranslation &&
          other.mtLocale == this.mtLocale &&
          other.imageId == this.imageId &&
          other.savedAt == this.savedAt &&
          other.matchedEntryId == this.matchedEntryId);
}

class UnknownSignsCompanion extends UpdateCompanion<UnknownSignRow> {
  final Value<int> seq;
  final Value<String> id;
  final Value<String> rawText;
  final Value<String> normalized;
  final Value<String?> machineTranslation;
  final Value<String?> mtLocale;
  final Value<String?> imageId;
  final Value<DateTime> savedAt;
  final Value<String?> matchedEntryId;
  const UnknownSignsCompanion({
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.rawText = const Value.absent(),
    this.normalized = const Value.absent(),
    this.machineTranslation = const Value.absent(),
    this.mtLocale = const Value.absent(),
    this.imageId = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.matchedEntryId = const Value.absent(),
  });
  UnknownSignsCompanion.insert({
    this.seq = const Value.absent(),
    required String id,
    required String rawText,
    required String normalized,
    this.machineTranslation = const Value.absent(),
    this.mtLocale = const Value.absent(),
    this.imageId = const Value.absent(),
    required DateTime savedAt,
    this.matchedEntryId = const Value.absent(),
  }) : id = Value(id),
       rawText = Value(rawText),
       normalized = Value(normalized),
       savedAt = Value(savedAt);
  static Insertable<UnknownSignRow> custom({
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? rawText,
    Expression<String>? normalized,
    Expression<String>? machineTranslation,
    Expression<String>? mtLocale,
    Expression<String>? imageId,
    Expression<int>? savedAt,
    Expression<String>? matchedEntryId,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (rawText != null) 'raw_text': rawText,
      if (normalized != null) 'normalized': normalized,
      if (machineTranslation != null) 'machine_translation': machineTranslation,
      if (mtLocale != null) 'mt_locale': mtLocale,
      if (imageId != null) 'image_id': imageId,
      if (savedAt != null) 'saved_at': savedAt,
      if (matchedEntryId != null) 'matched_entry_id': matchedEntryId,
    });
  }

  UnknownSignsCompanion copyWith({
    Value<int>? seq,
    Value<String>? id,
    Value<String>? rawText,
    Value<String>? normalized,
    Value<String?>? machineTranslation,
    Value<String?>? mtLocale,
    Value<String?>? imageId,
    Value<DateTime>? savedAt,
    Value<String?>? matchedEntryId,
  }) {
    return UnknownSignsCompanion(
      seq: seq ?? this.seq,
      id: id ?? this.id,
      rawText: rawText ?? this.rawText,
      normalized: normalized ?? this.normalized,
      machineTranslation: machineTranslation ?? this.machineTranslation,
      mtLocale: mtLocale ?? this.mtLocale,
      imageId: imageId ?? this.imageId,
      savedAt: savedAt ?? this.savedAt,
      matchedEntryId: matchedEntryId ?? this.matchedEntryId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (normalized.present) {
      map['normalized'] = Variable<String>(normalized.value);
    }
    if (machineTranslation.present) {
      map['machine_translation'] = Variable<String>(machineTranslation.value);
    }
    if (mtLocale.present) {
      map['mt_locale'] = Variable<String>(mtLocale.value);
    }
    if (imageId.present) {
      map['image_id'] = Variable<String>(imageId.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<int>(
        $UnknownSignsTable.$convertersavedAt.toSql(savedAt.value),
      );
    }
    if (matchedEntryId.present) {
      map['matched_entry_id'] = Variable<String>(matchedEntryId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnknownSignsCompanion(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('rawText: $rawText, ')
          ..write('normalized: $normalized, ')
          ..write('machineTranslation: $machineTranslation, ')
          ..write('mtLocale: $mtLocale, ')
          ..write('imageId: $imageId, ')
          ..write('savedAt: $savedAt, ')
          ..write('matchedEntryId: $matchedEntryId')
          ..write(')'))
        .toString();
  }
}

class $CountersTable extends Counters
    with TableInfo<$CountersTable, CounterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CountersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'counters';
  @override
  VerificationContext validateIntegrity(
    Insertable<CounterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CounterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CounterRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $CountersTable createAlias(String alias) {
    return $CountersTable(attachedDatabase, alias);
  }
}

class CounterRow extends DataClass implements Insertable<CounterRow> {
  final String key;
  final int value;
  const CounterRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<int>(value);
    return map;
  }

  CountersCompanion toCompanion(bool nullToAbsent) {
    return CountersCompanion(key: Value(key), value: Value(value));
  }

  factory CounterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CounterRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<int>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<int>(value),
    };
  }

  CounterRow copyWith({String? key, int? value}) =>
      CounterRow(key: key ?? this.key, value: value ?? this.value);
  CounterRow copyWithCompanion(CountersCompanion data) {
    return CounterRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CounterRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CounterRow &&
          other.key == this.key &&
          other.value == this.value);
}

class CountersCompanion extends UpdateCompanion<CounterRow> {
  final Value<String> key;
  final Value<int> value;
  final Value<int> rowid;
  const CountersCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CountersCompanion.insert({
    required String key,
    required int value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<CounterRow> custom({
    Expression<String>? key,
    Expression<int>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CountersCompanion copyWith({
    Value<String>? key,
    Value<int>? value,
    Value<int>? rowid,
  }) {
    return CountersCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CountersCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$GanpanDatabase extends GeneratedDatabase {
  _$GanpanDatabase(QueryExecutor e) : super(e);
  $GanpanDatabaseManager get managers => $GanpanDatabaseManager(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $ReviewStatesTable reviewStates = $ReviewStatesTable(this);
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $TripTable trip = $TripTable(this);
  late final $StopProgressTable stopProgress = $StopProgressTable(this);
  late final $ProfileTableTable profileTable = $ProfileTableTable(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  late final $CardImagesTable cardImages = $CardImagesTable(this);
  late final $ImageAssetsTable imageAssets = $ImageAssetsTable(this);
  late final $PriorityQueueTable priorityQueue = $PriorityQueueTable(this);
  late final $QuizLogsTable quizLogs = $QuizLogsTable(this);
  late final $UnknownSignsTable unknownSigns = $UnknownSignsTable(this);
  late final $CountersTable counters = $CountersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cards,
    reviewStates,
    reviewLogs,
    sessions,
    trip,
    stopProgress,
    profileTable,
    settingsTable,
    cardImages,
    imageAssets,
    priorityQueue,
    quizLogs,
    unknownSigns,
    counters,
  ];
}

typedef $$CardsTableCreateCompanionBuilder =
    CardsCompanion Function({
      required String entryId,
      Value<bool> favorite,
      Value<bool> inDeck,
      Value<bool> archived,
      Value<DateTime?> streetAddedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CardsTableUpdateCompanionBuilder =
    CardsCompanion Function({
      Value<String> entryId,
      Value<bool> favorite,
      Value<bool> inDeck,
      Value<bool> archived,
      Value<DateTime?> streetAddedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CardsTableFilterComposer
    extends Composer<_$GanpanDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inDeck => $composableBuilder(
    column: $table.inDeck,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get streetAddedAt =>
      $composableBuilder(
        column: $table.streetAddedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$CardsTableOrderingComposer
    extends Composer<_$GanpanDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inDeck => $composableBuilder(
    column: $table.inDeck,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streetAddedAt => $composableBuilder(
    column: $table.streetAddedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardsTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<bool> get inDeck =>
      $composableBuilder(column: $table.inDeck, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get streetAddedAt =>
      $composableBuilder(
        column: $table.streetAddedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $CardsTable,
          CardRow,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (CardRow, BaseReferences<_$GanpanDatabase, $CardsTable, CardRow>),
          CardRow,
          PrefetchHooks Function()
        > {
  $$CardsTableTableManager(_$GanpanDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entryId = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<bool> inDeck = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime?> streetAddedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion(
                entryId: entryId,
                favorite: favorite,
                inDeck: inDeck,
                archived: archived,
                streetAddedAt: streetAddedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryId,
                Value<bool> favorite = const Value.absent(),
                Value<bool> inDeck = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime?> streetAddedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion.insert(
                entryId: entryId,
                favorite: favorite,
                inDeck: inDeck,
                archived: archived,
                streetAddedAt: streetAddedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $CardsTable,
      CardRow,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (CardRow, BaseReferences<_$GanpanDatabase, $CardsTable, CardRow>),
      CardRow,
      PrefetchHooks Function()
    >;
typedef $$ReviewStatesTableCreateCompanionBuilder =
    ReviewStatesCompanion Function({
      required String entryId,
      required String phase,
      Value<double?> stability,
      Value<double?> difficulty,
      Value<int?> step,
      required DateTime due,
      required int reps,
      required int lapses,
      Value<DateTime?> lastReview,
      Value<int> rowid,
    });
typedef $$ReviewStatesTableUpdateCompanionBuilder =
    ReviewStatesCompanion Function({
      Value<String> entryId,
      Value<String> phase,
      Value<double?> stability,
      Value<double?> difficulty,
      Value<int?> step,
      Value<DateTime> due,
      Value<int> reps,
      Value<int> lapses,
      Value<DateTime?> lastReview,
      Value<int> rowid,
    });

class $$ReviewStatesTableFilterComposer
    extends Composer<_$GanpanDatabase, $ReviewStatesTable> {
  $$ReviewStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get due =>
      $composableBuilder(
        column: $table.due,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get lastReview =>
      $composableBuilder(
        column: $table.lastReview,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ReviewStatesTableOrderingComposer
    extends Composer<_$GanpanDatabase, $ReviewStatesTable> {
  $$ReviewStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewStatesTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $ReviewStatesTable> {
  $$ReviewStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastReview =>
      $composableBuilder(
        column: $table.lastReview,
        builder: (column) => column,
      );
}

class $$ReviewStatesTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $ReviewStatesTable,
          ReviewStateRow,
          $$ReviewStatesTableFilterComposer,
          $$ReviewStatesTableOrderingComposer,
          $$ReviewStatesTableAnnotationComposer,
          $$ReviewStatesTableCreateCompanionBuilder,
          $$ReviewStatesTableUpdateCompanionBuilder,
          (
            ReviewStateRow,
            BaseReferences<
              _$GanpanDatabase,
              $ReviewStatesTable,
              ReviewStateRow
            >,
          ),
          ReviewStateRow,
          PrefetchHooks Function()
        > {
  $$ReviewStatesTableTableManager(_$GanpanDatabase db, $ReviewStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entryId = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int?> step = const Value.absent(),
                Value<DateTime> due = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewStatesCompanion(
                entryId: entryId,
                phase: phase,
                stability: stability,
                difficulty: difficulty,
                step: step,
                due: due,
                reps: reps,
                lapses: lapses,
                lastReview: lastReview,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryId,
                required String phase,
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int?> step = const Value.absent(),
                required DateTime due,
                required int reps,
                required int lapses,
                Value<DateTime?> lastReview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewStatesCompanion.insert(
                entryId: entryId,
                phase: phase,
                stability: stability,
                difficulty: difficulty,
                step: step,
                due: due,
                reps: reps,
                lapses: lapses,
                lastReview: lastReview,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $ReviewStatesTable,
      ReviewStateRow,
      $$ReviewStatesTableFilterComposer,
      $$ReviewStatesTableOrderingComposer,
      $$ReviewStatesTableAnnotationComposer,
      $$ReviewStatesTableCreateCompanionBuilder,
      $$ReviewStatesTableUpdateCompanionBuilder,
      (
        ReviewStateRow,
        BaseReferences<_$GanpanDatabase, $ReviewStatesTable, ReviewStateRow>,
      ),
      ReviewStateRow,
      PrefetchHooks Function()
    >;
typedef $$ReviewLogsTableCreateCompanionBuilder =
    ReviewLogsCompanion Function({
      Value<int> seq,
      required String id,
      required String entryId,
      required String rating,
      required DateTime reviewedAt,
      required String roundId,
      Value<bool> undone,
    });
typedef $$ReviewLogsTableUpdateCompanionBuilder =
    ReviewLogsCompanion Function({
      Value<int> seq,
      Value<String> id,
      Value<String> entryId,
      Value<String> rating,
      Value<DateTime> reviewedAt,
      Value<String> roundId,
      Value<bool> undone,
    });

class $$ReviewLogsTableFilterComposer
    extends Composer<_$GanpanDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get reviewedAt =>
      $composableBuilder(
        column: $table.reviewedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get roundId => $composableBuilder(
    column: $table.roundId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get undone => $composableBuilder(
    column: $table.undone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$GanpanDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roundId => $composableBuilder(
    column: $table.roundId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get undone => $composableBuilder(
    column: $table.undone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get reviewedAt =>
      $composableBuilder(
        column: $table.reviewedAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get roundId =>
      $composableBuilder(column: $table.roundId, builder: (column) => column);

  GeneratedColumn<bool> get undone =>
      $composableBuilder(column: $table.undone, builder: (column) => column);
}

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $ReviewLogsTable,
          ReviewLogRow,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (
            ReviewLogRow,
            BaseReferences<_$GanpanDatabase, $ReviewLogsTable, ReviewLogRow>,
          ),
          ReviewLogRow,
          PrefetchHooks Function()
        > {
  $$ReviewLogsTableTableManager(_$GanpanDatabase db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> rating = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<String> roundId = const Value.absent(),
                Value<bool> undone = const Value.absent(),
              }) => ReviewLogsCompanion(
                seq: seq,
                id: id,
                entryId: entryId,
                rating: rating,
                reviewedAt: reviewedAt,
                roundId: roundId,
                undone: undone,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String id,
                required String entryId,
                required String rating,
                required DateTime reviewedAt,
                required String roundId,
                Value<bool> undone = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                seq: seq,
                id: id,
                entryId: entryId,
                rating: rating,
                reviewedAt: reviewedAt,
                roundId: roundId,
                undone: undone,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $ReviewLogsTable,
      ReviewLogRow,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (
        ReviewLogRow,
        BaseReferences<_$GanpanDatabase, $ReviewLogsTable, ReviewLogRow>,
      ),
      ReviewLogRow,
      PrefetchHooks Function()
    >;
typedef $$SessionsTableCreateCompanionBuilder =
    SessionsCompanion Function({
      required String id,
      required int roundNo,
      required String stopId,
      required DateTime startedAt,
      required String queue,
      required String entryIds,
      required String done,
      required String firstPass,
      Value<DateTime?> finishedAt,
      Value<int> rowid,
    });
typedef $$SessionsTableUpdateCompanionBuilder =
    SessionsCompanion Function({
      Value<String> id,
      Value<int> roundNo,
      Value<String> stopId,
      Value<DateTime> startedAt,
      Value<String> queue,
      Value<String> entryIds,
      Value<String> done,
      Value<String> firstPass,
      Value<DateTime?> finishedAt,
      Value<int> rowid,
    });

class $$SessionsTableFilterComposer
    extends Composer<_$GanpanDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roundNo => $composableBuilder(
    column: $table.roundNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get startedAt =>
      $composableBuilder(
        column: $table.startedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get queue => $composableBuilder(
    column: $table.queue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryIds => $composableBuilder(
    column: $table.entryIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstPass => $composableBuilder(
    column: $table.firstPass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get finishedAt =>
      $composableBuilder(
        column: $table.finishedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$SessionsTableOrderingComposer
    extends Composer<_$GanpanDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roundNo => $composableBuilder(
    column: $table.roundNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queue => $composableBuilder(
    column: $table.queue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryIds => $composableBuilder(
    column: $table.entryIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstPass => $composableBuilder(
    column: $table.firstPass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get roundNo =>
      $composableBuilder(column: $table.roundNo, builder: (column) => column);

  GeneratedColumn<String> get stopId =>
      $composableBuilder(column: $table.stopId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get queue =>
      $composableBuilder(column: $table.queue, builder: (column) => column);

  GeneratedColumn<String> get entryIds =>
      $composableBuilder(column: $table.entryIds, builder: (column) => column);

  GeneratedColumn<String> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<String> get firstPass =>
      $composableBuilder(column: $table.firstPass, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get finishedAt =>
      $composableBuilder(
        column: $table.finishedAt,
        builder: (column) => column,
      );
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $SessionsTable,
          SessionRow,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (
            SessionRow,
            BaseReferences<_$GanpanDatabase, $SessionsTable, SessionRow>,
          ),
          SessionRow,
          PrefetchHooks Function()
        > {
  $$SessionsTableTableManager(_$GanpanDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> roundNo = const Value.absent(),
                Value<String> stopId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<String> queue = const Value.absent(),
                Value<String> entryIds = const Value.absent(),
                Value<String> done = const Value.absent(),
                Value<String> firstPass = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                roundNo: roundNo,
                stopId: stopId,
                startedAt: startedAt,
                queue: queue,
                entryIds: entryIds,
                done: done,
                firstPass: firstPass,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int roundNo,
                required String stopId,
                required DateTime startedAt,
                required String queue,
                required String entryIds,
                required String done,
                required String firstPass,
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                roundNo: roundNo,
                stopId: stopId,
                startedAt: startedAt,
                queue: queue,
                entryIds: entryIds,
                done: done,
                firstPass: firstPass,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $SessionsTable,
      SessionRow,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (
        SessionRow,
        BaseReferences<_$GanpanDatabase, $SessionsTable, SessionRow>,
      ),
      SessionRow,
      PrefetchHooks Function()
    >;
typedef $$TripTableCreateCompanionBuilder =
    TripCompanion Function({
      Value<int> id,
      required String currentStopId,
      required int roundNo,
      Value<DateTime?> completedAt,
    });
typedef $$TripTableUpdateCompanionBuilder =
    TripCompanion Function({
      Value<int> id,
      Value<String> currentStopId,
      Value<int> roundNo,
      Value<DateTime?> completedAt,
    });

class $$TripTableFilterComposer extends Composer<_$GanpanDatabase, $TripTable> {
  $$TripTableFilterComposer({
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

  ColumnFilters<String> get currentStopId => $composableBuilder(
    column: $table.currentStopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roundNo => $composableBuilder(
    column: $table.roundNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get completedAt =>
      $composableBuilder(
        column: $table.completedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$TripTableOrderingComposer
    extends Composer<_$GanpanDatabase, $TripTable> {
  $$TripTableOrderingComposer({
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

  ColumnOrderings<String> get currentStopId => $composableBuilder(
    column: $table.currentStopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roundNo => $composableBuilder(
    column: $table.roundNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $TripTable> {
  $$TripTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get currentStopId => $composableBuilder(
    column: $table.currentStopId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get roundNo =>
      $composableBuilder(column: $table.roundNo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get completedAt =>
      $composableBuilder(
        column: $table.completedAt,
        builder: (column) => column,
      );
}

class $$TripTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $TripTable,
          TripRow,
          $$TripTableFilterComposer,
          $$TripTableOrderingComposer,
          $$TripTableAnnotationComposer,
          $$TripTableCreateCompanionBuilder,
          $$TripTableUpdateCompanionBuilder,
          (TripRow, BaseReferences<_$GanpanDatabase, $TripTable, TripRow>),
          TripRow,
          PrefetchHooks Function()
        > {
  $$TripTableTableManager(_$GanpanDatabase db, $TripTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> currentStopId = const Value.absent(),
                Value<int> roundNo = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => TripCompanion(
                id: id,
                currentStopId: currentStopId,
                roundNo: roundNo,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String currentStopId,
                required int roundNo,
                Value<DateTime?> completedAt = const Value.absent(),
              }) => TripCompanion.insert(
                id: id,
                currentStopId: currentStopId,
                roundNo: roundNo,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TripTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $TripTable,
      TripRow,
      $$TripTableFilterComposer,
      $$TripTableOrderingComposer,
      $$TripTableAnnotationComposer,
      $$TripTableCreateCompanionBuilder,
      $$TripTableUpdateCompanionBuilder,
      (TripRow, BaseReferences<_$GanpanDatabase, $TripTable, TripRow>),
      TripRow,
      PrefetchHooks Function()
    >;
typedef $$StopProgressTableCreateCompanionBuilder =
    StopProgressCompanion Function({
      required String stopId,
      required int bestStars,
      Value<DateTime?> clearedAt,
      required DateTime firstSeenAt,
      Value<DateTime?> visitedAt,
      Value<int> rowid,
    });
typedef $$StopProgressTableUpdateCompanionBuilder =
    StopProgressCompanion Function({
      Value<String> stopId,
      Value<int> bestStars,
      Value<DateTime?> clearedAt,
      Value<DateTime> firstSeenAt,
      Value<DateTime?> visitedAt,
      Value<int> rowid,
    });

class $$StopProgressTableFilterComposer
    extends Composer<_$GanpanDatabase, $StopProgressTable> {
  $$StopProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestStars => $composableBuilder(
    column: $table.bestStars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get clearedAt =>
      $composableBuilder(
        column: $table.clearedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get firstSeenAt =>
      $composableBuilder(
        column: $table.firstSeenAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get visitedAt =>
      $composableBuilder(
        column: $table.visitedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$StopProgressTableOrderingComposer
    extends Composer<_$GanpanDatabase, $StopProgressTable> {
  $$StopProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestStars => $composableBuilder(
    column: $table.bestStars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clearedAt => $composableBuilder(
    column: $table.clearedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get visitedAt => $composableBuilder(
    column: $table.visitedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StopProgressTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $StopProgressTable> {
  $$StopProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stopId =>
      $composableBuilder(column: $table.stopId, builder: (column) => column);

  GeneratedColumn<int> get bestStars =>
      $composableBuilder(column: $table.bestStars, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get clearedAt =>
      $composableBuilder(column: $table.clearedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get firstSeenAt =>
      $composableBuilder(
        column: $table.firstSeenAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get visitedAt =>
      $composableBuilder(column: $table.visitedAt, builder: (column) => column);
}

class $$StopProgressTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $StopProgressTable,
          StopProgressRow,
          $$StopProgressTableFilterComposer,
          $$StopProgressTableOrderingComposer,
          $$StopProgressTableAnnotationComposer,
          $$StopProgressTableCreateCompanionBuilder,
          $$StopProgressTableUpdateCompanionBuilder,
          (
            StopProgressRow,
            BaseReferences<
              _$GanpanDatabase,
              $StopProgressTable,
              StopProgressRow
            >,
          ),
          StopProgressRow,
          PrefetchHooks Function()
        > {
  $$StopProgressTableTableManager(_$GanpanDatabase db, $StopProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StopProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StopProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StopProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> stopId = const Value.absent(),
                Value<int> bestStars = const Value.absent(),
                Value<DateTime?> clearedAt = const Value.absent(),
                Value<DateTime> firstSeenAt = const Value.absent(),
                Value<DateTime?> visitedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StopProgressCompanion(
                stopId: stopId,
                bestStars: bestStars,
                clearedAt: clearedAt,
                firstSeenAt: firstSeenAt,
                visitedAt: visitedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String stopId,
                required int bestStars,
                Value<DateTime?> clearedAt = const Value.absent(),
                required DateTime firstSeenAt,
                Value<DateTime?> visitedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StopProgressCompanion.insert(
                stopId: stopId,
                bestStars: bestStars,
                clearedAt: clearedAt,
                firstSeenAt: firstSeenAt,
                visitedAt: visitedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StopProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $StopProgressTable,
      StopProgressRow,
      $$StopProgressTableFilterComposer,
      $$StopProgressTableOrderingComposer,
      $$StopProgressTableAnnotationComposer,
      $$StopProgressTableCreateCompanionBuilder,
      $$StopProgressTableUpdateCompanionBuilder,
      (
        StopProgressRow,
        BaseReferences<_$GanpanDatabase, $StopProgressTable, StopProgressRow>,
      ),
      StopProgressRow,
      PrefetchHooks Function()
    >;
typedef $$ProfileTableTableCreateCompanionBuilder =
    ProfileTableCompanion Function({
      Value<int> id,
      Value<String?> visitExperience,
      Value<DateTime?> onboardedAt,
    });
typedef $$ProfileTableTableUpdateCompanionBuilder =
    ProfileTableCompanion Function({
      Value<int> id,
      Value<String?> visitExperience,
      Value<DateTime?> onboardedAt,
    });

class $$ProfileTableTableFilterComposer
    extends Composer<_$GanpanDatabase, $ProfileTableTable> {
  $$ProfileTableTableFilterComposer({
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

  ColumnFilters<String> get visitExperience => $composableBuilder(
    column: $table.visitExperience,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get onboardedAt =>
      $composableBuilder(
        column: $table.onboardedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ProfileTableTableOrderingComposer
    extends Composer<_$GanpanDatabase, $ProfileTableTable> {
  $$ProfileTableTableOrderingComposer({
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

  ColumnOrderings<String> get visitExperience => $composableBuilder(
    column: $table.visitExperience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onboardedAt => $composableBuilder(
    column: $table.onboardedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfileTableTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $ProfileTableTable> {
  $$ProfileTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get visitExperience => $composableBuilder(
    column: $table.visitExperience,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get onboardedAt =>
      $composableBuilder(
        column: $table.onboardedAt,
        builder: (column) => column,
      );
}

class $$ProfileTableTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $ProfileTableTable,
          ProfileRow,
          $$ProfileTableTableFilterComposer,
          $$ProfileTableTableOrderingComposer,
          $$ProfileTableTableAnnotationComposer,
          $$ProfileTableTableCreateCompanionBuilder,
          $$ProfileTableTableUpdateCompanionBuilder,
          (
            ProfileRow,
            BaseReferences<_$GanpanDatabase, $ProfileTableTable, ProfileRow>,
          ),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfileTableTableTableManager(_$GanpanDatabase db, $ProfileTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfileTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfileTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfileTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> visitExperience = const Value.absent(),
                Value<DateTime?> onboardedAt = const Value.absent(),
              }) => ProfileTableCompanion(
                id: id,
                visitExperience: visitExperience,
                onboardedAt: onboardedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> visitExperience = const Value.absent(),
                Value<DateTime?> onboardedAt = const Value.absent(),
              }) => ProfileTableCompanion.insert(
                id: id,
                visitExperience: visitExperience,
                onboardedAt: onboardedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfileTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $ProfileTableTable,
      ProfileRow,
      $$ProfileTableTableFilterComposer,
      $$ProfileTableTableOrderingComposer,
      $$ProfileTableTableAnnotationComposer,
      $$ProfileTableTableCreateCompanionBuilder,
      $$ProfileTableTableUpdateCompanionBuilder,
      (
        ProfileRow,
        BaseReferences<_$GanpanDatabase, $ProfileTableTable, ProfileRow>,
      ),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableTableCreateCompanionBuilder =
    SettingsTableCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableTableUpdateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableTableFilterComposer
    extends Composer<_$GanpanDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableTableOrderingComposer
    extends Composer<_$GanpanDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $SettingsTableTable,
          SettingRow,
          $$SettingsTableTableFilterComposer,
          $$SettingsTableTableOrderingComposer,
          $$SettingsTableTableAnnotationComposer,
          $$SettingsTableTableCreateCompanionBuilder,
          $$SettingsTableTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$GanpanDatabase, $SettingsTableTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableTableManager(
    _$GanpanDatabase db,
    $SettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  SettingsTableCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsTableCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $SettingsTableTable,
      SettingRow,
      $$SettingsTableTableFilterComposer,
      $$SettingsTableTableOrderingComposer,
      $$SettingsTableTableAnnotationComposer,
      $$SettingsTableTableCreateCompanionBuilder,
      $$SettingsTableTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$GanpanDatabase, $SettingsTableTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$CardImagesTableCreateCompanionBuilder =
    CardImagesCompanion Function({
      Value<int> seq,
      required String entryId,
      required String imageId,
      required DateTime addedAt,
    });
typedef $$CardImagesTableUpdateCompanionBuilder =
    CardImagesCompanion Function({
      Value<int> seq,
      Value<String> entryId,
      Value<String> imageId,
      Value<DateTime> addedAt,
    });

class $$CardImagesTableFilterComposer
    extends Composer<_$GanpanDatabase, $CardImagesTable> {
  $$CardImagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get addedAt =>
      $composableBuilder(
        column: $table.addedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$CardImagesTableOrderingComposer
    extends Composer<_$GanpanDatabase, $CardImagesTable> {
  $$CardImagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardImagesTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $CardImagesTable> {
  $$CardImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get imageId =>
      $composableBuilder(column: $table.imageId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$CardImagesTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $CardImagesTable,
          CardImageRow,
          $$CardImagesTableFilterComposer,
          $$CardImagesTableOrderingComposer,
          $$CardImagesTableAnnotationComposer,
          $$CardImagesTableCreateCompanionBuilder,
          $$CardImagesTableUpdateCompanionBuilder,
          (
            CardImageRow,
            BaseReferences<_$GanpanDatabase, $CardImagesTable, CardImageRow>,
          ),
          CardImageRow,
          PrefetchHooks Function()
        > {
  $$CardImagesTableTableManager(_$GanpanDatabase db, $CardImagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> imageId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => CardImagesCompanion(
                seq: seq,
                entryId: entryId,
                imageId: imageId,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String entryId,
                required String imageId,
                required DateTime addedAt,
              }) => CardImagesCompanion.insert(
                seq: seq,
                entryId: entryId,
                imageId: imageId,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $CardImagesTable,
      CardImageRow,
      $$CardImagesTableFilterComposer,
      $$CardImagesTableOrderingComposer,
      $$CardImagesTableAnnotationComposer,
      $$CardImagesTableCreateCompanionBuilder,
      $$CardImagesTableUpdateCompanionBuilder,
      (
        CardImageRow,
        BaseReferences<_$GanpanDatabase, $CardImagesTable, CardImageRow>,
      ),
      CardImageRow,
      PrefetchHooks Function()
    >;
typedef $$ImageAssetsTableCreateCompanionBuilder =
    ImageAssetsCompanion Function({
      required String id,
      required String source,
      Value<String?> license,
      Value<String?> author,
      Value<String?> sourceUrl,
      Value<String?> attribution,
      Value<String?> keywordBox,
      required String path,
      Value<int> rowid,
    });
typedef $$ImageAssetsTableUpdateCompanionBuilder =
    ImageAssetsCompanion Function({
      Value<String> id,
      Value<String> source,
      Value<String?> license,
      Value<String?> author,
      Value<String?> sourceUrl,
      Value<String?> attribution,
      Value<String?> keywordBox,
      Value<String> path,
      Value<int> rowid,
    });

class $$ImageAssetsTableFilterComposer
    extends Composer<_$GanpanDatabase, $ImageAssetsTable> {
  $$ImageAssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keywordBox => $composableBuilder(
    column: $table.keywordBox,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImageAssetsTableOrderingComposer
    extends Composer<_$GanpanDatabase, $ImageAssetsTable> {
  $$ImageAssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keywordBox => $composableBuilder(
    column: $table.keywordBox,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImageAssetsTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $ImageAssetsTable> {
  $$ImageAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get keywordBox => $composableBuilder(
    column: $table.keywordBox,
    builder: (column) => column,
  );

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);
}

class $$ImageAssetsTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $ImageAssetsTable,
          ImageAssetRow,
          $$ImageAssetsTableFilterComposer,
          $$ImageAssetsTableOrderingComposer,
          $$ImageAssetsTableAnnotationComposer,
          $$ImageAssetsTableCreateCompanionBuilder,
          $$ImageAssetsTableUpdateCompanionBuilder,
          (
            ImageAssetRow,
            BaseReferences<_$GanpanDatabase, $ImageAssetsTable, ImageAssetRow>,
          ),
          ImageAssetRow,
          PrefetchHooks Function()
        > {
  $$ImageAssetsTableTableManager(_$GanpanDatabase db, $ImageAssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImageAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImageAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImageAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> license = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> attribution = const Value.absent(),
                Value<String?> keywordBox = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImageAssetsCompanion(
                id: id,
                source: source,
                license: license,
                author: author,
                sourceUrl: sourceUrl,
                attribution: attribution,
                keywordBox: keywordBox,
                path: path,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String source,
                Value<String?> license = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> attribution = const Value.absent(),
                Value<String?> keywordBox = const Value.absent(),
                required String path,
                Value<int> rowid = const Value.absent(),
              }) => ImageAssetsCompanion.insert(
                id: id,
                source: source,
                license: license,
                author: author,
                sourceUrl: sourceUrl,
                attribution: attribution,
                keywordBox: keywordBox,
                path: path,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImageAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $ImageAssetsTable,
      ImageAssetRow,
      $$ImageAssetsTableFilterComposer,
      $$ImageAssetsTableOrderingComposer,
      $$ImageAssetsTableAnnotationComposer,
      $$ImageAssetsTableCreateCompanionBuilder,
      $$ImageAssetsTableUpdateCompanionBuilder,
      (
        ImageAssetRow,
        BaseReferences<_$GanpanDatabase, $ImageAssetsTable, ImageAssetRow>,
      ),
      ImageAssetRow,
      PrefetchHooks Function()
    >;
typedef $$PriorityQueueTableCreateCompanionBuilder =
    PriorityQueueCompanion Function({
      Value<int> seq,
      required String entryId,
      required DateTime addedAt,
    });
typedef $$PriorityQueueTableUpdateCompanionBuilder =
    PriorityQueueCompanion Function({
      Value<int> seq,
      Value<String> entryId,
      Value<DateTime> addedAt,
    });

class $$PriorityQueueTableFilterComposer
    extends Composer<_$GanpanDatabase, $PriorityQueueTable> {
  $$PriorityQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get addedAt =>
      $composableBuilder(
        column: $table.addedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$PriorityQueueTableOrderingComposer
    extends Composer<_$GanpanDatabase, $PriorityQueueTable> {
  $$PriorityQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PriorityQueueTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $PriorityQueueTable> {
  $$PriorityQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$PriorityQueueTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $PriorityQueueTable,
          PriorityRow,
          $$PriorityQueueTableFilterComposer,
          $$PriorityQueueTableOrderingComposer,
          $$PriorityQueueTableAnnotationComposer,
          $$PriorityQueueTableCreateCompanionBuilder,
          $$PriorityQueueTableUpdateCompanionBuilder,
          (
            PriorityRow,
            BaseReferences<_$GanpanDatabase, $PriorityQueueTable, PriorityRow>,
          ),
          PriorityRow,
          PrefetchHooks Function()
        > {
  $$PriorityQueueTableTableManager(
    _$GanpanDatabase db,
    $PriorityQueueTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriorityQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriorityQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriorityQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => PriorityQueueCompanion(
                seq: seq,
                entryId: entryId,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String entryId,
                required DateTime addedAt,
              }) => PriorityQueueCompanion.insert(
                seq: seq,
                entryId: entryId,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PriorityQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $PriorityQueueTable,
      PriorityRow,
      $$PriorityQueueTableFilterComposer,
      $$PriorityQueueTableOrderingComposer,
      $$PriorityQueueTableAnnotationComposer,
      $$PriorityQueueTableCreateCompanionBuilder,
      $$PriorityQueueTableUpdateCompanionBuilder,
      (
        PriorityRow,
        BaseReferences<_$GanpanDatabase, $PriorityQueueTable, PriorityRow>,
      ),
      PriorityRow,
      PrefetchHooks Function()
    >;
typedef $$QuizLogsTableCreateCompanionBuilder =
    QuizLogsCompanion Function({
      Value<int> seq,
      required String id,
      required String entryId,
      required bool correct,
      required DateTime answeredAt,
    });
typedef $$QuizLogsTableUpdateCompanionBuilder =
    QuizLogsCompanion Function({
      Value<int> seq,
      Value<String> id,
      Value<String> entryId,
      Value<bool> correct,
      Value<DateTime> answeredAt,
    });

class $$QuizLogsTableFilterComposer
    extends Composer<_$GanpanDatabase, $QuizLogsTable> {
  $$QuizLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get answeredAt =>
      $composableBuilder(
        column: $table.answeredAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$QuizLogsTableOrderingComposer
    extends Composer<_$GanpanDatabase, $QuizLogsTable> {
  $$QuizLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizLogsTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $QuizLogsTable> {
  $$QuizLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get answeredAt =>
      $composableBuilder(
        column: $table.answeredAt,
        builder: (column) => column,
      );
}

class $$QuizLogsTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $QuizLogsTable,
          QuizLogRow,
          $$QuizLogsTableFilterComposer,
          $$QuizLogsTableOrderingComposer,
          $$QuizLogsTableAnnotationComposer,
          $$QuizLogsTableCreateCompanionBuilder,
          $$QuizLogsTableUpdateCompanionBuilder,
          (
            QuizLogRow,
            BaseReferences<_$GanpanDatabase, $QuizLogsTable, QuizLogRow>,
          ),
          QuizLogRow,
          PrefetchHooks Function()
        > {
  $$QuizLogsTableTableManager(_$GanpanDatabase db, $QuizLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
              }) => QuizLogsCompanion(
                seq: seq,
                id: id,
                entryId: entryId,
                correct: correct,
                answeredAt: answeredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String id,
                required String entryId,
                required bool correct,
                required DateTime answeredAt,
              }) => QuizLogsCompanion.insert(
                seq: seq,
                id: id,
                entryId: entryId,
                correct: correct,
                answeredAt: answeredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuizLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $QuizLogsTable,
      QuizLogRow,
      $$QuizLogsTableFilterComposer,
      $$QuizLogsTableOrderingComposer,
      $$QuizLogsTableAnnotationComposer,
      $$QuizLogsTableCreateCompanionBuilder,
      $$QuizLogsTableUpdateCompanionBuilder,
      (
        QuizLogRow,
        BaseReferences<_$GanpanDatabase, $QuizLogsTable, QuizLogRow>,
      ),
      QuizLogRow,
      PrefetchHooks Function()
    >;
typedef $$UnknownSignsTableCreateCompanionBuilder =
    UnknownSignsCompanion Function({
      Value<int> seq,
      required String id,
      required String rawText,
      required String normalized,
      Value<String?> machineTranslation,
      Value<String?> mtLocale,
      Value<String?> imageId,
      required DateTime savedAt,
      Value<String?> matchedEntryId,
    });
typedef $$UnknownSignsTableUpdateCompanionBuilder =
    UnknownSignsCompanion Function({
      Value<int> seq,
      Value<String> id,
      Value<String> rawText,
      Value<String> normalized,
      Value<String?> machineTranslation,
      Value<String?> mtLocale,
      Value<String?> imageId,
      Value<DateTime> savedAt,
      Value<String?> matchedEntryId,
    });

class $$UnknownSignsTableFilterComposer
    extends Composer<_$GanpanDatabase, $UnknownSignsTable> {
  $$UnknownSignsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalized => $composableBuilder(
    column: $table.normalized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get machineTranslation => $composableBuilder(
    column: $table.machineTranslation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mtLocale => $composableBuilder(
    column: $table.mtLocale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get savedAt =>
      $composableBuilder(
        column: $table.savedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get matchedEntryId => $composableBuilder(
    column: $table.matchedEntryId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnknownSignsTableOrderingComposer
    extends Composer<_$GanpanDatabase, $UnknownSignsTable> {
  $$UnknownSignsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalized => $composableBuilder(
    column: $table.normalized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get machineTranslation => $composableBuilder(
    column: $table.machineTranslation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mtLocale => $composableBuilder(
    column: $table.mtLocale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchedEntryId => $composableBuilder(
    column: $table.matchedEntryId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnknownSignsTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $UnknownSignsTable> {
  $$UnknownSignsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get normalized => $composableBuilder(
    column: $table.normalized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get machineTranslation => $composableBuilder(
    column: $table.machineTranslation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mtLocale =>
      $composableBuilder(column: $table.mtLocale, builder: (column) => column);

  GeneratedColumn<String> get imageId =>
      $composableBuilder(column: $table.imageId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<String> get matchedEntryId => $composableBuilder(
    column: $table.matchedEntryId,
    builder: (column) => column,
  );
}

class $$UnknownSignsTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $UnknownSignsTable,
          UnknownSignRow,
          $$UnknownSignsTableFilterComposer,
          $$UnknownSignsTableOrderingComposer,
          $$UnknownSignsTableAnnotationComposer,
          $$UnknownSignsTableCreateCompanionBuilder,
          $$UnknownSignsTableUpdateCompanionBuilder,
          (
            UnknownSignRow,
            BaseReferences<
              _$GanpanDatabase,
              $UnknownSignsTable,
              UnknownSignRow
            >,
          ),
          UnknownSignRow,
          PrefetchHooks Function()
        > {
  $$UnknownSignsTableTableManager(_$GanpanDatabase db, $UnknownSignsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnknownSignsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnknownSignsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnknownSignsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String> normalized = const Value.absent(),
                Value<String?> machineTranslation = const Value.absent(),
                Value<String?> mtLocale = const Value.absent(),
                Value<String?> imageId = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<String?> matchedEntryId = const Value.absent(),
              }) => UnknownSignsCompanion(
                seq: seq,
                id: id,
                rawText: rawText,
                normalized: normalized,
                machineTranslation: machineTranslation,
                mtLocale: mtLocale,
                imageId: imageId,
                savedAt: savedAt,
                matchedEntryId: matchedEntryId,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String id,
                required String rawText,
                required String normalized,
                Value<String?> machineTranslation = const Value.absent(),
                Value<String?> mtLocale = const Value.absent(),
                Value<String?> imageId = const Value.absent(),
                required DateTime savedAt,
                Value<String?> matchedEntryId = const Value.absent(),
              }) => UnknownSignsCompanion.insert(
                seq: seq,
                id: id,
                rawText: rawText,
                normalized: normalized,
                machineTranslation: machineTranslation,
                mtLocale: mtLocale,
                imageId: imageId,
                savedAt: savedAt,
                matchedEntryId: matchedEntryId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnknownSignsTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $UnknownSignsTable,
      UnknownSignRow,
      $$UnknownSignsTableFilterComposer,
      $$UnknownSignsTableOrderingComposer,
      $$UnknownSignsTableAnnotationComposer,
      $$UnknownSignsTableCreateCompanionBuilder,
      $$UnknownSignsTableUpdateCompanionBuilder,
      (
        UnknownSignRow,
        BaseReferences<_$GanpanDatabase, $UnknownSignsTable, UnknownSignRow>,
      ),
      UnknownSignRow,
      PrefetchHooks Function()
    >;
typedef $$CountersTableCreateCompanionBuilder =
    CountersCompanion Function({
      required String key,
      required int value,
      Value<int> rowid,
    });
typedef $$CountersTableUpdateCompanionBuilder =
    CountersCompanion Function({
      Value<String> key,
      Value<int> value,
      Value<int> rowid,
    });

class $$CountersTableFilterComposer
    extends Composer<_$GanpanDatabase, $CountersTable> {
  $$CountersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CountersTableOrderingComposer
    extends Composer<_$GanpanDatabase, $CountersTable> {
  $$CountersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CountersTableAnnotationComposer
    extends Composer<_$GanpanDatabase, $CountersTable> {
  $$CountersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$CountersTableTableManager
    extends
        RootTableManager<
          _$GanpanDatabase,
          $CountersTable,
          CounterRow,
          $$CountersTableFilterComposer,
          $$CountersTableOrderingComposer,
          $$CountersTableAnnotationComposer,
          $$CountersTableCreateCompanionBuilder,
          $$CountersTableUpdateCompanionBuilder,
          (
            CounterRow,
            BaseReferences<_$GanpanDatabase, $CountersTable, CounterRow>,
          ),
          CounterRow,
          PrefetchHooks Function()
        > {
  $$CountersTableTableManager(_$GanpanDatabase db, $CountersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CountersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CountersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CountersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CountersCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required int value,
                Value<int> rowid = const Value.absent(),
              }) => CountersCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CountersTableProcessedTableManager =
    ProcessedTableManager<
      _$GanpanDatabase,
      $CountersTable,
      CounterRow,
      $$CountersTableFilterComposer,
      $$CountersTableOrderingComposer,
      $$CountersTableAnnotationComposer,
      $$CountersTableCreateCompanionBuilder,
      $$CountersTableUpdateCompanionBuilder,
      (
        CounterRow,
        BaseReferences<_$GanpanDatabase, $CountersTable, CounterRow>,
      ),
      CounterRow,
      PrefetchHooks Function()
    >;

class $GanpanDatabaseManager {
  final _$GanpanDatabase _db;
  $GanpanDatabaseManager(this._db);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$ReviewStatesTableTableManager get reviewStates =>
      $$ReviewStatesTableTableManager(_db, _db.reviewStates);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$TripTableTableManager get trip => $$TripTableTableManager(_db, _db.trip);
  $$StopProgressTableTableManager get stopProgress =>
      $$StopProgressTableTableManager(_db, _db.stopProgress);
  $$ProfileTableTableTableManager get profileTable =>
      $$ProfileTableTableTableManager(_db, _db.profileTable);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
  $$CardImagesTableTableManager get cardImages =>
      $$CardImagesTableTableManager(_db, _db.cardImages);
  $$ImageAssetsTableTableManager get imageAssets =>
      $$ImageAssetsTableTableManager(_db, _db.imageAssets);
  $$PriorityQueueTableTableManager get priorityQueue =>
      $$PriorityQueueTableTableManager(_db, _db.priorityQueue);
  $$QuizLogsTableTableManager get quizLogs =>
      $$QuizLogsTableTableManager(_db, _db.quizLogs);
  $$UnknownSignsTableTableManager get unknownSigns =>
      $$UnknownSignsTableTableManager(_db, _db.unknownSigns);
  $$CountersTableTableManager get counters =>
      $$CountersTableTableManager(_db, _db.counters);
}
