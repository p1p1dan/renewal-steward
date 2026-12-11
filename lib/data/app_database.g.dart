// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CreditCardsTable extends CreditCards
    with TableInfo<$CreditCardsTable, CreditCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditCardsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastFourMeta = const VerificationMeta(
    'lastFour',
  );
  @override
  late final GeneratedColumn<String> lastFour = GeneratedColumn<String>(
    'last_four',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNumberMeta = const VerificationMeta(
    'fullNumber',
  );
  @override
  late final GeneratedColumn<String> fullNumber = GeneratedColumn<String>(
    'full_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiryMonthMeta = const VerificationMeta(
    'expiryMonth',
  );
  @override
  late final GeneratedColumn<int> expiryMonth = GeneratedColumn<int>(
    'expiry_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryYearMeta = const VerificationMeta(
    'expiryYear',
  );
  @override
  late final GeneratedColumn<int> expiryYear = GeneratedColumn<int>(
    'expiry_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    nickname,
    lastFour,
    fullNumber,
    brand,
    expiryMonth,
    expiryYear,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CreditCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    } else if (isInserting) {
      context.missing(_nicknameMeta);
    }
    if (data.containsKey('last_four')) {
      context.handle(
        _lastFourMeta,
        lastFour.isAcceptableOrUnknown(data['last_four']!, _lastFourMeta),
      );
    } else if (isInserting) {
      context.missing(_lastFourMeta);
    }
    if (data.containsKey('full_number')) {
      context.handle(
        _fullNumberMeta,
        fullNumber.isAcceptableOrUnknown(data['full_number']!, _fullNumberMeta),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    } else if (isInserting) {
      context.missing(_brandMeta);
    }
    if (data.containsKey('expiry_month')) {
      context.handle(
        _expiryMonthMeta,
        expiryMonth.isAcceptableOrUnknown(
          data['expiry_month']!,
          _expiryMonthMeta,
        ),
      );
    }
    if (data.containsKey('expiry_year')) {
      context.handle(
        _expiryYearMeta,
        expiryYear.isAcceptableOrUnknown(data['expiry_year']!, _expiryYearMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CreditCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditCard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      lastFour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_four'],
      )!,
      fullNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_number'],
      ),
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      expiryMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expiry_month'],
      ),
      expiryYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expiry_year'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CreditCardsTable createAlias(String alias) {
    return $CreditCardsTable(attachedDatabase, alias);
  }
}

class CreditCard extends DataClass implements Insertable<CreditCard> {
  final int id;
  final String guid;
  final String nickname;
  final String lastFour;
  final String? fullNumber;
  final String brand;
  final int? expiryMonth;
  final int? expiryYear;
  final String notes;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CreditCard({
    required this.id,
    required this.guid,
    required this.nickname,
    required this.lastFour,
    this.fullNumber,
    required this.brand,
    this.expiryMonth,
    this.expiryYear,
    required this.notes,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['nickname'] = Variable<String>(nickname);
    map['last_four'] = Variable<String>(lastFour);
    if (!nullToAbsent || fullNumber != null) {
      map['full_number'] = Variable<String>(fullNumber);
    }
    map['brand'] = Variable<String>(brand);
    if (!nullToAbsent || expiryMonth != null) {
      map['expiry_month'] = Variable<int>(expiryMonth);
    }
    if (!nullToAbsent || expiryYear != null) {
      map['expiry_year'] = Variable<int>(expiryYear);
    }
    map['notes'] = Variable<String>(notes);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CreditCardsCompanion toCompanion(bool nullToAbsent) {
    return CreditCardsCompanion(
      id: Value(id),
      guid: Value(guid),
      nickname: Value(nickname),
      lastFour: Value(lastFour),
      fullNumber: fullNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(fullNumber),
      brand: Value(brand),
      expiryMonth: expiryMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryMonth),
      expiryYear: expiryYear == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryYear),
      notes: Value(notes),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CreditCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditCard(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      nickname: serializer.fromJson<String>(json['nickname']),
      lastFour: serializer.fromJson<String>(json['lastFour']),
      fullNumber: serializer.fromJson<String?>(json['fullNumber']),
      brand: serializer.fromJson<String>(json['brand']),
      expiryMonth: serializer.fromJson<int?>(json['expiryMonth']),
      expiryYear: serializer.fromJson<int?>(json['expiryYear']),
      notes: serializer.fromJson<String>(json['notes']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'nickname': serializer.toJson<String>(nickname),
      'lastFour': serializer.toJson<String>(lastFour),
      'fullNumber': serializer.toJson<String?>(fullNumber),
      'brand': serializer.toJson<String>(brand),
      'expiryMonth': serializer.toJson<int?>(expiryMonth),
      'expiryYear': serializer.toJson<int?>(expiryYear),
      'notes': serializer.toJson<String>(notes),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CreditCard copyWith({
    int? id,
    String? guid,
    String? nickname,
    String? lastFour,
    Value<String?> fullNumber = const Value.absent(),
    String? brand,
    Value<int?> expiryMonth = const Value.absent(),
    Value<int?> expiryYear = const Value.absent(),
    String? notes,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CreditCard(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    nickname: nickname ?? this.nickname,
    lastFour: lastFour ?? this.lastFour,
    fullNumber: fullNumber.present ? fullNumber.value : this.fullNumber,
    brand: brand ?? this.brand,
    expiryMonth: expiryMonth.present ? expiryMonth.value : this.expiryMonth,
    expiryYear: expiryYear.present ? expiryYear.value : this.expiryYear,
    notes: notes ?? this.notes,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CreditCard copyWithCompanion(CreditCardsCompanion data) {
    return CreditCard(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      lastFour: data.lastFour.present ? data.lastFour.value : this.lastFour,
      fullNumber: data.fullNumber.present
          ? data.fullNumber.value
          : this.fullNumber,
      brand: data.brand.present ? data.brand.value : this.brand,
      expiryMonth: data.expiryMonth.present
          ? data.expiryMonth.value
          : this.expiryMonth,
      expiryYear: data.expiryYear.present
          ? data.expiryYear.value
          : this.expiryYear,
      notes: data.notes.present ? data.notes.value : this.notes,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditCard(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('nickname: $nickname, ')
          ..write('lastFour: $lastFour, ')
          ..write('fullNumber: $fullNumber, ')
          ..write('brand: $brand, ')
          ..write('expiryMonth: $expiryMonth, ')
          ..write('expiryYear: $expiryYear, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guid,
    nickname,
    lastFour,
    fullNumber,
    brand,
    expiryMonth,
    expiryYear,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditCard &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.nickname == this.nickname &&
          other.lastFour == this.lastFour &&
          other.fullNumber == this.fullNumber &&
          other.brand == this.brand &&
          other.expiryMonth == this.expiryMonth &&
          other.expiryYear == this.expiryYear &&
          other.notes == this.notes &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CreditCardsCompanion extends UpdateCompanion<CreditCard> {
  final Value<int> id;
  final Value<String> guid;
  final Value<String> nickname;
  final Value<String> lastFour;
  final Value<String?> fullNumber;
  final Value<String> brand;
  final Value<int?> expiryMonth;
  final Value<int?> expiryYear;
  final Value<String> notes;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const CreditCardsCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.nickname = const Value.absent(),
    this.lastFour = const Value.absent(),
    this.fullNumber = const Value.absent(),
    this.brand = const Value.absent(),
    this.expiryMonth = const Value.absent(),
    this.expiryYear = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CreditCardsCompanion.insert({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    required String nickname,
    required String lastFour,
    this.fullNumber = const Value.absent(),
    required String brand,
    this.expiryMonth = const Value.absent(),
    this.expiryYear = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : nickname = Value(nickname),
       lastFour = Value(lastFour),
       brand = Value(brand),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CreditCard> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<String>? nickname,
    Expression<String>? lastFour,
    Expression<String>? fullNumber,
    Expression<String>? brand,
    Expression<int>? expiryMonth,
    Expression<int>? expiryYear,
    Expression<String>? notes,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (nickname != null) 'nickname': nickname,
      if (lastFour != null) 'last_four': lastFour,
      if (fullNumber != null) 'full_number': fullNumber,
      if (brand != null) 'brand': brand,
      if (expiryMonth != null) 'expiry_month': expiryMonth,
      if (expiryYear != null) 'expiry_year': expiryYear,
      if (notes != null) 'notes': notes,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CreditCardsCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<String>? nickname,
    Value<String>? lastFour,
    Value<String?>? fullNumber,
    Value<String>? brand,
    Value<int?>? expiryMonth,
    Value<int?>? expiryYear,
    Value<String>? notes,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return CreditCardsCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      nickname: nickname ?? this.nickname,
      lastFour: lastFour ?? this.lastFour,
      fullNumber: fullNumber ?? this.fullNumber,
      brand: brand ?? this.brand,
      expiryMonth: expiryMonth ?? this.expiryMonth,
      expiryYear: expiryYear ?? this.expiryYear,
      notes: notes ?? this.notes,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (lastFour.present) {
      map['last_four'] = Variable<String>(lastFour.value);
    }
    if (fullNumber.present) {
      map['full_number'] = Variable<String>(fullNumber.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (expiryMonth.present) {
      map['expiry_month'] = Variable<int>(expiryMonth.value);
    }
    if (expiryYear.present) {
      map['expiry_year'] = Variable<int>(expiryYear.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditCardsCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('nickname: $nickname, ')
          ..write('lastFour: $lastFour, ')
          ..write('fullNumber: $fullNumber, ')
          ..write('brand: $brand, ')
          ..write('expiryMonth: $expiryMonth, ')
          ..write('expiryYear: $expiryYear, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ServersTable extends Servers with TableInfo<$ServersTable, Server> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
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
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _primaryIpMeta = const VerificationMeta(
    'primaryIp',
  );
  @override
  late final GeneratedColumn<String> primaryIp = GeneratedColumn<String>(
    'primary_ip',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _specsMeta = const VerificationMeta('specs');
  @override
  late final GeneratedColumn<String> specs = GeneratedColumn<String>(
    'specs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _panelUrlMeta = const VerificationMeta(
    'panelUrl',
  );
  @override
  late final GeneratedColumn<String> panelUrl = GeneratedColumn<String>(
    'panel_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedOnMeta = const VerificationMeta(
    'openedOn',
  );
  @override
  late final GeneratedColumn<String> openedOn = GeneratedColumn<String>(
    'opened_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
    'fee',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('USD'),
  );
  static const VerificationMeta _billingCycleMeta = const VerificationMeta(
    'billingCycle',
  );
  @override
  late final GeneratedColumn<String> billingCycle = GeneratedColumn<String>(
    'billing_cycle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('yearly'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    name,
    provider,
    primaryIp,
    region,
    specs,
    panelUrl,
    openedOn,
    expiryDate,
    fee,
    currency,
    billingCycle,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'servers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Server> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    }
    if (data.containsKey('primary_ip')) {
      context.handle(
        _primaryIpMeta,
        primaryIp.isAcceptableOrUnknown(data['primary_ip']!, _primaryIpMeta),
      );
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    if (data.containsKey('specs')) {
      context.handle(
        _specsMeta,
        specs.isAcceptableOrUnknown(data['specs']!, _specsMeta),
      );
    }
    if (data.containsKey('panel_url')) {
      context.handle(
        _panelUrlMeta,
        panelUrl.isAcceptableOrUnknown(data['panel_url']!, _panelUrlMeta),
      );
    }
    if (data.containsKey('opened_on')) {
      context.handle(
        _openedOnMeta,
        openedOn.isAcceptableOrUnknown(data['opened_on']!, _openedOnMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('billing_cycle')) {
      context.handle(
        _billingCycleMeta,
        billingCycle.isAcceptableOrUnknown(
          data['billing_cycle']!,
          _billingCycleMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Server map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Server(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      primaryIp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_ip'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      )!,
      specs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}specs'],
      )!,
      panelUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}panel_url'],
      ),
      openedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opened_on'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      fee: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fee'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      billingCycle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_cycle'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ServersTable createAlias(String alias) {
    return $ServersTable(attachedDatabase, alias);
  }
}

class Server extends DataClass implements Insertable<Server> {
  final int id;
  final String guid;
  final String name;
  final String provider;
  final String primaryIp;
  final String region;
  final String specs;
  final String? panelUrl;
  final String? openedOn;
  final String? expiryDate;
  final double? fee;
  final String currency;
  final String billingCycle;
  final String notes;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Server({
    required this.id,
    required this.guid,
    required this.name,
    required this.provider,
    required this.primaryIp,
    required this.region,
    required this.specs,
    this.panelUrl,
    this.openedOn,
    this.expiryDate,
    this.fee,
    required this.currency,
    required this.billingCycle,
    required this.notes,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['name'] = Variable<String>(name);
    map['provider'] = Variable<String>(provider);
    map['primary_ip'] = Variable<String>(primaryIp);
    map['region'] = Variable<String>(region);
    map['specs'] = Variable<String>(specs);
    if (!nullToAbsent || panelUrl != null) {
      map['panel_url'] = Variable<String>(panelUrl);
    }
    if (!nullToAbsent || openedOn != null) {
      map['opened_on'] = Variable<String>(openedOn);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    if (!nullToAbsent || fee != null) {
      map['fee'] = Variable<double>(fee);
    }
    map['currency'] = Variable<String>(currency);
    map['billing_cycle'] = Variable<String>(billingCycle);
    map['notes'] = Variable<String>(notes);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ServersCompanion toCompanion(bool nullToAbsent) {
    return ServersCompanion(
      id: Value(id),
      guid: Value(guid),
      name: Value(name),
      provider: Value(provider),
      primaryIp: Value(primaryIp),
      region: Value(region),
      specs: Value(specs),
      panelUrl: panelUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(panelUrl),
      openedOn: openedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(openedOn),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      fee: fee == null && nullToAbsent ? const Value.absent() : Value(fee),
      currency: Value(currency),
      billingCycle: Value(billingCycle),
      notes: Value(notes),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Server.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Server(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      name: serializer.fromJson<String>(json['name']),
      provider: serializer.fromJson<String>(json['provider']),
      primaryIp: serializer.fromJson<String>(json['primaryIp']),
      region: serializer.fromJson<String>(json['region']),
      specs: serializer.fromJson<String>(json['specs']),
      panelUrl: serializer.fromJson<String?>(json['panelUrl']),
      openedOn: serializer.fromJson<String?>(json['openedOn']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      fee: serializer.fromJson<double?>(json['fee']),
      currency: serializer.fromJson<String>(json['currency']),
      billingCycle: serializer.fromJson<String>(json['billingCycle']),
      notes: serializer.fromJson<String>(json['notes']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'name': serializer.toJson<String>(name),
      'provider': serializer.toJson<String>(provider),
      'primaryIp': serializer.toJson<String>(primaryIp),
      'region': serializer.toJson<String>(region),
      'specs': serializer.toJson<String>(specs),
      'panelUrl': serializer.toJson<String?>(panelUrl),
      'openedOn': serializer.toJson<String?>(openedOn),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'fee': serializer.toJson<double?>(fee),
      'currency': serializer.toJson<String>(currency),
      'billingCycle': serializer.toJson<String>(billingCycle),
      'notes': serializer.toJson<String>(notes),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Server copyWith({
    int? id,
    String? guid,
    String? name,
    String? provider,
    String? primaryIp,
    String? region,
    String? specs,
    Value<String?> panelUrl = const Value.absent(),
    Value<String?> openedOn = const Value.absent(),
    Value<String?> expiryDate = const Value.absent(),
    Value<double?> fee = const Value.absent(),
    String? currency,
    String? billingCycle,
    String? notes,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Server(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    name: name ?? this.name,
    provider: provider ?? this.provider,
    primaryIp: primaryIp ?? this.primaryIp,
    region: region ?? this.region,
    specs: specs ?? this.specs,
    panelUrl: panelUrl.present ? panelUrl.value : this.panelUrl,
    openedOn: openedOn.present ? openedOn.value : this.openedOn,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    fee: fee.present ? fee.value : this.fee,
    currency: currency ?? this.currency,
    billingCycle: billingCycle ?? this.billingCycle,
    notes: notes ?? this.notes,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Server copyWithCompanion(ServersCompanion data) {
    return Server(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      name: data.name.present ? data.name.value : this.name,
      provider: data.provider.present ? data.provider.value : this.provider,
      primaryIp: data.primaryIp.present ? data.primaryIp.value : this.primaryIp,
      region: data.region.present ? data.region.value : this.region,
      specs: data.specs.present ? data.specs.value : this.specs,
      panelUrl: data.panelUrl.present ? data.panelUrl.value : this.panelUrl,
      openedOn: data.openedOn.present ? data.openedOn.value : this.openedOn,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      fee: data.fee.present ? data.fee.value : this.fee,
      currency: data.currency.present ? data.currency.value : this.currency,
      billingCycle: data.billingCycle.present
          ? data.billingCycle.value
          : this.billingCycle,
      notes: data.notes.present ? data.notes.value : this.notes,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Server(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('name: $name, ')
          ..write('provider: $provider, ')
          ..write('primaryIp: $primaryIp, ')
          ..write('region: $region, ')
          ..write('specs: $specs, ')
          ..write('panelUrl: $panelUrl, ')
          ..write('openedOn: $openedOn, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guid,
    name,
    provider,
    primaryIp,
    region,
    specs,
    panelUrl,
    openedOn,
    expiryDate,
    fee,
    currency,
    billingCycle,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Server &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.name == this.name &&
          other.provider == this.provider &&
          other.primaryIp == this.primaryIp &&
          other.region == this.region &&
          other.specs == this.specs &&
          other.panelUrl == this.panelUrl &&
          other.openedOn == this.openedOn &&
          other.expiryDate == this.expiryDate &&
          other.fee == this.fee &&
          other.currency == this.currency &&
          other.billingCycle == this.billingCycle &&
          other.notes == this.notes &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ServersCompanion extends UpdateCompanion<Server> {
  final Value<int> id;
  final Value<String> guid;
  final Value<String> name;
  final Value<String> provider;
  final Value<String> primaryIp;
  final Value<String> region;
  final Value<String> specs;
  final Value<String?> panelUrl;
  final Value<String?> openedOn;
  final Value<String?> expiryDate;
  final Value<double?> fee;
  final Value<String> currency;
  final Value<String> billingCycle;
  final Value<String> notes;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ServersCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.name = const Value.absent(),
    this.provider = const Value.absent(),
    this.primaryIp = const Value.absent(),
    this.region = const Value.absent(),
    this.specs = const Value.absent(),
    this.panelUrl = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ServersCompanion.insert({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    required String name,
    this.provider = const Value.absent(),
    this.primaryIp = const Value.absent(),
    this.region = const Value.absent(),
    this.specs = const Value.absent(),
    this.panelUrl = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Server> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<String>? name,
    Expression<String>? provider,
    Expression<String>? primaryIp,
    Expression<String>? region,
    Expression<String>? specs,
    Expression<String>? panelUrl,
    Expression<String>? openedOn,
    Expression<String>? expiryDate,
    Expression<double>? fee,
    Expression<String>? currency,
    Expression<String>? billingCycle,
    Expression<String>? notes,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (name != null) 'name': name,
      if (provider != null) 'provider': provider,
      if (primaryIp != null) 'primary_ip': primaryIp,
      if (region != null) 'region': region,
      if (specs != null) 'specs': specs,
      if (panelUrl != null) 'panel_url': panelUrl,
      if (openedOn != null) 'opened_on': openedOn,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (fee != null) 'fee': fee,
      if (currency != null) 'currency': currency,
      if (billingCycle != null) 'billing_cycle': billingCycle,
      if (notes != null) 'notes': notes,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ServersCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<String>? name,
    Value<String>? provider,
    Value<String>? primaryIp,
    Value<String>? region,
    Value<String>? specs,
    Value<String?>? panelUrl,
    Value<String?>? openedOn,
    Value<String?>? expiryDate,
    Value<double?>? fee,
    Value<String>? currency,
    Value<String>? billingCycle,
    Value<String>? notes,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ServersCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      name: name ?? this.name,
      provider: provider ?? this.provider,
      primaryIp: primaryIp ?? this.primaryIp,
      region: region ?? this.region,
      specs: specs ?? this.specs,
      panelUrl: panelUrl ?? this.panelUrl,
      openedOn: openedOn ?? this.openedOn,
      expiryDate: expiryDate ?? this.expiryDate,
      fee: fee ?? this.fee,
      currency: currency ?? this.currency,
      billingCycle: billingCycle ?? this.billingCycle,
      notes: notes ?? this.notes,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (primaryIp.present) {
      map['primary_ip'] = Variable<String>(primaryIp.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (specs.present) {
      map['specs'] = Variable<String>(specs.value);
    }
    if (panelUrl.present) {
      map['panel_url'] = Variable<String>(panelUrl.value);
    }
    if (openedOn.present) {
      map['opened_on'] = Variable<String>(openedOn.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (fee.present) {
      map['fee'] = Variable<double>(fee.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (billingCycle.present) {
      map['billing_cycle'] = Variable<String>(billingCycle.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServersCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('name: $name, ')
          ..write('provider: $provider, ')
          ..write('primaryIp: $primaryIp, ')
          ..write('region: $region, ')
          ..write('specs: $specs, ')
          ..write('panelUrl: $panelUrl, ')
          ..write('openedOn: $openedOn, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DomainsTable extends Domains with TableInfo<$DomainsTable, Domain> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DomainsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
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
  static const VerificationMeta _registrarMeta = const VerificationMeta(
    'registrar',
  );
  @override
  late final GeneratedColumn<String> registrar = GeneratedColumn<String>(
    'registrar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _openedOnMeta = const VerificationMeta(
    'openedOn',
  );
  @override
  late final GeneratedColumn<String> openedOn = GeneratedColumn<String>(
    'opened_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
    'fee',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('USD'),
  );
  static const VerificationMeta _billingCycleMeta = const VerificationMeta(
    'billingCycle',
  );
  @override
  late final GeneratedColumn<String> billingCycle = GeneratedColumn<String>(
    'billing_cycle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('yearly'),
  );
  static const VerificationMeta _creditCardIdMeta = const VerificationMeta(
    'creditCardId',
  );
  @override
  late final GeneratedColumn<int> creditCardId = GeneratedColumn<int>(
    'credit_card_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _staticIpIdMeta = const VerificationMeta(
    'staticIpId',
  );
  @override
  late final GeneratedColumn<int> staticIpId = GeneratedColumn<int>(
    'static_ip_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES static_ips (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _nameserversMeta = const VerificationMeta(
    'nameservers',
  );
  @override
  late final GeneratedColumn<String> nameservers = GeneratedColumn<String>(
    'nameservers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _mailInboxUrlMeta = const VerificationMeta(
    'mailInboxUrl',
  );
  @override
  late final GeneratedColumn<String> mailInboxUrl = GeneratedColumn<String>(
    'mail_inbox_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mailboxEmailsMeta = const VerificationMeta(
    'mailboxEmails',
  );
  @override
  late final GeneratedColumn<String> mailboxEmails = GeneratedColumn<String>(
    'mailbox_emails',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _mailNotesMeta = const VerificationMeta(
    'mailNotes',
  );
  @override
  late final GeneratedColumn<String> mailNotes = GeneratedColumn<String>(
    'mail_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _registryStatusMeta = const VerificationMeta(
    'registryStatus',
  );
  @override
  late final GeneratedColumn<String> registryStatus = GeneratedColumn<String>(
    'registry_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mailboxInvitesMeta = const VerificationMeta(
    'mailboxInvites',
  );
  @override
  late final GeneratedColumn<String> mailboxInvites = GeneratedColumn<String>(
    'mailbox_invites',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    name,
    registrar,
    openedOn,
    expiryDate,
    fee,
    currency,
    billingCycle,
    creditCardId,
    staticIpId,
    nameservers,
    mailInboxUrl,
    mailboxEmails,
    mailNotes,
    registryStatus,
    mailboxInvites,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'domains';
  @override
  VerificationContext validateIntegrity(
    Insertable<Domain> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('registrar')) {
      context.handle(
        _registrarMeta,
        registrar.isAcceptableOrUnknown(data['registrar']!, _registrarMeta),
      );
    }
    if (data.containsKey('opened_on')) {
      context.handle(
        _openedOnMeta,
        openedOn.isAcceptableOrUnknown(data['opened_on']!, _openedOnMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('billing_cycle')) {
      context.handle(
        _billingCycleMeta,
        billingCycle.isAcceptableOrUnknown(
          data['billing_cycle']!,
          _billingCycleMeta,
        ),
      );
    }
    if (data.containsKey('credit_card_id')) {
      context.handle(
        _creditCardIdMeta,
        creditCardId.isAcceptableOrUnknown(
          data['credit_card_id']!,
          _creditCardIdMeta,
        ),
      );
    }
    if (data.containsKey('static_ip_id')) {
      context.handle(
        _staticIpIdMeta,
        staticIpId.isAcceptableOrUnknown(
          data['static_ip_id']!,
          _staticIpIdMeta,
        ),
      );
    }
    if (data.containsKey('nameservers')) {
      context.handle(
        _nameserversMeta,
        nameservers.isAcceptableOrUnknown(
          data['nameservers']!,
          _nameserversMeta,
        ),
      );
    }
    if (data.containsKey('mail_inbox_url')) {
      context.handle(
        _mailInboxUrlMeta,
        mailInboxUrl.isAcceptableOrUnknown(
          data['mail_inbox_url']!,
          _mailInboxUrlMeta,
        ),
      );
    }
    if (data.containsKey('mailbox_emails')) {
      context.handle(
        _mailboxEmailsMeta,
        mailboxEmails.isAcceptableOrUnknown(
          data['mailbox_emails']!,
          _mailboxEmailsMeta,
        ),
      );
    }
    if (data.containsKey('mail_notes')) {
      context.handle(
        _mailNotesMeta,
        mailNotes.isAcceptableOrUnknown(data['mail_notes']!, _mailNotesMeta),
      );
    }
    if (data.containsKey('registry_status')) {
      context.handle(
        _registryStatusMeta,
        registryStatus.isAcceptableOrUnknown(
          data['registry_status']!,
          _registryStatusMeta,
        ),
      );
    }
    if (data.containsKey('mailbox_invites')) {
      context.handle(
        _mailboxInvitesMeta,
        mailboxInvites.isAcceptableOrUnknown(
          data['mailbox_invites']!,
          _mailboxInvitesMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Domain map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Domain(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      registrar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registrar'],
      )!,
      openedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opened_on'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      fee: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fee'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      billingCycle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_cycle'],
      )!,
      creditCardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_card_id'],
      ),
      staticIpId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}static_ip_id'],
      ),
      nameservers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nameservers'],
      )!,
      mailInboxUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mail_inbox_url'],
      ),
      mailboxEmails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mailbox_emails'],
      )!,
      mailNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mail_notes'],
      )!,
      registryStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registry_status'],
      )!,
      mailboxInvites: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mailbox_invites'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DomainsTable createAlias(String alias) {
    return $DomainsTable(attachedDatabase, alias);
  }
}

class Domain extends DataClass implements Insertable<Domain> {
  final int id;
  final String guid;
  final String name;
  final String registrar;
  final String? openedOn;
  final String? expiryDate;
  final double? fee;
  final String currency;
  final String billingCycle;
  final int? creditCardId;
  final int? staticIpId;
  final String nameservers;
  final String? mailInboxUrl;
  final String mailboxEmails;
  final String mailNotes;
  final String registryStatus;

  /// 已知邮箱的邀请日，键是小写邮箱，值是 yyyy-MM-dd。不是团队归属。
  final String mailboxInvites;
  final String notes;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Domain({
    required this.id,
    required this.guid,
    required this.name,
    required this.registrar,
    this.openedOn,
    this.expiryDate,
    this.fee,
    required this.currency,
    required this.billingCycle,
    this.creditCardId,
    this.staticIpId,
    required this.nameservers,
    this.mailInboxUrl,
    required this.mailboxEmails,
    required this.mailNotes,
    required this.registryStatus,
    required this.mailboxInvites,
    required this.notes,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['name'] = Variable<String>(name);
    map['registrar'] = Variable<String>(registrar);
    if (!nullToAbsent || openedOn != null) {
      map['opened_on'] = Variable<String>(openedOn);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    if (!nullToAbsent || fee != null) {
      map['fee'] = Variable<double>(fee);
    }
    map['currency'] = Variable<String>(currency);
    map['billing_cycle'] = Variable<String>(billingCycle);
    if (!nullToAbsent || creditCardId != null) {
      map['credit_card_id'] = Variable<int>(creditCardId);
    }
    if (!nullToAbsent || staticIpId != null) {
      map['static_ip_id'] = Variable<int>(staticIpId);
    }
    map['nameservers'] = Variable<String>(nameservers);
    if (!nullToAbsent || mailInboxUrl != null) {
      map['mail_inbox_url'] = Variable<String>(mailInboxUrl);
    }
    map['mailbox_emails'] = Variable<String>(mailboxEmails);
    map['mail_notes'] = Variable<String>(mailNotes);
    map['registry_status'] = Variable<String>(registryStatus);
    map['mailbox_invites'] = Variable<String>(mailboxInvites);
    map['notes'] = Variable<String>(notes);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DomainsCompanion toCompanion(bool nullToAbsent) {
    return DomainsCompanion(
      id: Value(id),
      guid: Value(guid),
      name: Value(name),
      registrar: Value(registrar),
      openedOn: openedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(openedOn),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      fee: fee == null && nullToAbsent ? const Value.absent() : Value(fee),
      currency: Value(currency),
      billingCycle: Value(billingCycle),
      creditCardId: creditCardId == null && nullToAbsent
          ? const Value.absent()
          : Value(creditCardId),
      staticIpId: staticIpId == null && nullToAbsent
          ? const Value.absent()
          : Value(staticIpId),
      nameservers: Value(nameservers),
      mailInboxUrl: mailInboxUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(mailInboxUrl),
      mailboxEmails: Value(mailboxEmails),
      mailNotes: Value(mailNotes),
      registryStatus: Value(registryStatus),
      mailboxInvites: Value(mailboxInvites),
      notes: Value(notes),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Domain.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Domain(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      name: serializer.fromJson<String>(json['name']),
      registrar: serializer.fromJson<String>(json['registrar']),
      openedOn: serializer.fromJson<String?>(json['openedOn']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      fee: serializer.fromJson<double?>(json['fee']),
      currency: serializer.fromJson<String>(json['currency']),
      billingCycle: serializer.fromJson<String>(json['billingCycle']),
      creditCardId: serializer.fromJson<int?>(json['creditCardId']),
      staticIpId: serializer.fromJson<int?>(json['staticIpId']),
      nameservers: serializer.fromJson<String>(json['nameservers']),
      mailInboxUrl: serializer.fromJson<String?>(json['mailInboxUrl']),
      mailboxEmails: serializer.fromJson<String>(json['mailboxEmails']),
      mailNotes: serializer.fromJson<String>(json['mailNotes']),
      registryStatus: serializer.fromJson<String>(json['registryStatus']),
      mailboxInvites: serializer.fromJson<String>(json['mailboxInvites']),
      notes: serializer.fromJson<String>(json['notes']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'name': serializer.toJson<String>(name),
      'registrar': serializer.toJson<String>(registrar),
      'openedOn': serializer.toJson<String?>(openedOn),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'fee': serializer.toJson<double?>(fee),
      'currency': serializer.toJson<String>(currency),
      'billingCycle': serializer.toJson<String>(billingCycle),
      'creditCardId': serializer.toJson<int?>(creditCardId),
      'staticIpId': serializer.toJson<int?>(staticIpId),
      'nameservers': serializer.toJson<String>(nameservers),
      'mailInboxUrl': serializer.toJson<String?>(mailInboxUrl),
      'mailboxEmails': serializer.toJson<String>(mailboxEmails),
      'mailNotes': serializer.toJson<String>(mailNotes),
      'registryStatus': serializer.toJson<String>(registryStatus),
      'mailboxInvites': serializer.toJson<String>(mailboxInvites),
      'notes': serializer.toJson<String>(notes),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Domain copyWith({
    int? id,
    String? guid,
    String? name,
    String? registrar,
    Value<String?> openedOn = const Value.absent(),
    Value<String?> expiryDate = const Value.absent(),
    Value<double?> fee = const Value.absent(),
    String? currency,
    String? billingCycle,
    Value<int?> creditCardId = const Value.absent(),
    Value<int?> staticIpId = const Value.absent(),
    String? nameservers,
    Value<String?> mailInboxUrl = const Value.absent(),
    String? mailboxEmails,
    String? mailNotes,
    String? registryStatus,
    String? mailboxInvites,
    String? notes,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Domain(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    name: name ?? this.name,
    registrar: registrar ?? this.registrar,
    openedOn: openedOn.present ? openedOn.value : this.openedOn,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    fee: fee.present ? fee.value : this.fee,
    currency: currency ?? this.currency,
    billingCycle: billingCycle ?? this.billingCycle,
    creditCardId: creditCardId.present ? creditCardId.value : this.creditCardId,
    staticIpId: staticIpId.present ? staticIpId.value : this.staticIpId,
    nameservers: nameservers ?? this.nameservers,
    mailInboxUrl: mailInboxUrl.present ? mailInboxUrl.value : this.mailInboxUrl,
    mailboxEmails: mailboxEmails ?? this.mailboxEmails,
    mailNotes: mailNotes ?? this.mailNotes,
    registryStatus: registryStatus ?? this.registryStatus,
    mailboxInvites: mailboxInvites ?? this.mailboxInvites,
    notes: notes ?? this.notes,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Domain copyWithCompanion(DomainsCompanion data) {
    return Domain(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      name: data.name.present ? data.name.value : this.name,
      registrar: data.registrar.present ? data.registrar.value : this.registrar,
      openedOn: data.openedOn.present ? data.openedOn.value : this.openedOn,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      fee: data.fee.present ? data.fee.value : this.fee,
      currency: data.currency.present ? data.currency.value : this.currency,
      billingCycle: data.billingCycle.present
          ? data.billingCycle.value
          : this.billingCycle,
      creditCardId: data.creditCardId.present
          ? data.creditCardId.value
          : this.creditCardId,
      staticIpId: data.staticIpId.present
          ? data.staticIpId.value
          : this.staticIpId,
      nameservers: data.nameservers.present
          ? data.nameservers.value
          : this.nameservers,
      mailInboxUrl: data.mailInboxUrl.present
          ? data.mailInboxUrl.value
          : this.mailInboxUrl,
      mailboxEmails: data.mailboxEmails.present
          ? data.mailboxEmails.value
          : this.mailboxEmails,
      mailNotes: data.mailNotes.present ? data.mailNotes.value : this.mailNotes,
      registryStatus: data.registryStatus.present
          ? data.registryStatus.value
          : this.registryStatus,
      mailboxInvites: data.mailboxInvites.present
          ? data.mailboxInvites.value
          : this.mailboxInvites,
      notes: data.notes.present ? data.notes.value : this.notes,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Domain(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('name: $name, ')
          ..write('registrar: $registrar, ')
          ..write('openedOn: $openedOn, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('creditCardId: $creditCardId, ')
          ..write('staticIpId: $staticIpId, ')
          ..write('nameservers: $nameservers, ')
          ..write('mailInboxUrl: $mailInboxUrl, ')
          ..write('mailboxEmails: $mailboxEmails, ')
          ..write('mailNotes: $mailNotes, ')
          ..write('registryStatus: $registryStatus, ')
          ..write('mailboxInvites: $mailboxInvites, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    guid,
    name,
    registrar,
    openedOn,
    expiryDate,
    fee,
    currency,
    billingCycle,
    creditCardId,
    staticIpId,
    nameservers,
    mailInboxUrl,
    mailboxEmails,
    mailNotes,
    registryStatus,
    mailboxInvites,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Domain &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.name == this.name &&
          other.registrar == this.registrar &&
          other.openedOn == this.openedOn &&
          other.expiryDate == this.expiryDate &&
          other.fee == this.fee &&
          other.currency == this.currency &&
          other.billingCycle == this.billingCycle &&
          other.creditCardId == this.creditCardId &&
          other.staticIpId == this.staticIpId &&
          other.nameservers == this.nameservers &&
          other.mailInboxUrl == this.mailInboxUrl &&
          other.mailboxEmails == this.mailboxEmails &&
          other.mailNotes == this.mailNotes &&
          other.registryStatus == this.registryStatus &&
          other.mailboxInvites == this.mailboxInvites &&
          other.notes == this.notes &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DomainsCompanion extends UpdateCompanion<Domain> {
  final Value<int> id;
  final Value<String> guid;
  final Value<String> name;
  final Value<String> registrar;
  final Value<String?> openedOn;
  final Value<String?> expiryDate;
  final Value<double?> fee;
  final Value<String> currency;
  final Value<String> billingCycle;
  final Value<int?> creditCardId;
  final Value<int?> staticIpId;
  final Value<String> nameservers;
  final Value<String?> mailInboxUrl;
  final Value<String> mailboxEmails;
  final Value<String> mailNotes;
  final Value<String> registryStatus;
  final Value<String> mailboxInvites;
  final Value<String> notes;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const DomainsCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.name = const Value.absent(),
    this.registrar = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.creditCardId = const Value.absent(),
    this.staticIpId = const Value.absent(),
    this.nameservers = const Value.absent(),
    this.mailInboxUrl = const Value.absent(),
    this.mailboxEmails = const Value.absent(),
    this.mailNotes = const Value.absent(),
    this.registryStatus = const Value.absent(),
    this.mailboxInvites = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DomainsCompanion.insert({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    required String name,
    this.registrar = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.creditCardId = const Value.absent(),
    this.staticIpId = const Value.absent(),
    this.nameservers = const Value.absent(),
    this.mailInboxUrl = const Value.absent(),
    this.mailboxEmails = const Value.absent(),
    this.mailNotes = const Value.absent(),
    this.registryStatus = const Value.absent(),
    this.mailboxInvites = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Domain> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<String>? name,
    Expression<String>? registrar,
    Expression<String>? openedOn,
    Expression<String>? expiryDate,
    Expression<double>? fee,
    Expression<String>? currency,
    Expression<String>? billingCycle,
    Expression<int>? creditCardId,
    Expression<int>? staticIpId,
    Expression<String>? nameservers,
    Expression<String>? mailInboxUrl,
    Expression<String>? mailboxEmails,
    Expression<String>? mailNotes,
    Expression<String>? registryStatus,
    Expression<String>? mailboxInvites,
    Expression<String>? notes,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (name != null) 'name': name,
      if (registrar != null) 'registrar': registrar,
      if (openedOn != null) 'opened_on': openedOn,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (fee != null) 'fee': fee,
      if (currency != null) 'currency': currency,
      if (billingCycle != null) 'billing_cycle': billingCycle,
      if (creditCardId != null) 'credit_card_id': creditCardId,
      if (staticIpId != null) 'static_ip_id': staticIpId,
      if (nameservers != null) 'nameservers': nameservers,
      if (mailInboxUrl != null) 'mail_inbox_url': mailInboxUrl,
      if (mailboxEmails != null) 'mailbox_emails': mailboxEmails,
      if (mailNotes != null) 'mail_notes': mailNotes,
      if (registryStatus != null) 'registry_status': registryStatus,
      if (mailboxInvites != null) 'mailbox_invites': mailboxInvites,
      if (notes != null) 'notes': notes,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DomainsCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<String>? name,
    Value<String>? registrar,
    Value<String?>? openedOn,
    Value<String?>? expiryDate,
    Value<double?>? fee,
    Value<String>? currency,
    Value<String>? billingCycle,
    Value<int?>? creditCardId,
    Value<int?>? staticIpId,
    Value<String>? nameservers,
    Value<String?>? mailInboxUrl,
    Value<String>? mailboxEmails,
    Value<String>? mailNotes,
    Value<String>? registryStatus,
    Value<String>? mailboxInvites,
    Value<String>? notes,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return DomainsCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      name: name ?? this.name,
      registrar: registrar ?? this.registrar,
      openedOn: openedOn ?? this.openedOn,
      expiryDate: expiryDate ?? this.expiryDate,
      fee: fee ?? this.fee,
      currency: currency ?? this.currency,
      billingCycle: billingCycle ?? this.billingCycle,
      creditCardId: creditCardId ?? this.creditCardId,
      staticIpId: staticIpId ?? this.staticIpId,
      nameservers: nameservers ?? this.nameservers,
      mailInboxUrl: mailInboxUrl ?? this.mailInboxUrl,
      mailboxEmails: mailboxEmails ?? this.mailboxEmails,
      mailNotes: mailNotes ?? this.mailNotes,
      registryStatus: registryStatus ?? this.registryStatus,
      mailboxInvites: mailboxInvites ?? this.mailboxInvites,
      notes: notes ?? this.notes,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (registrar.present) {
      map['registrar'] = Variable<String>(registrar.value);
    }
    if (openedOn.present) {
      map['opened_on'] = Variable<String>(openedOn.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (fee.present) {
      map['fee'] = Variable<double>(fee.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (billingCycle.present) {
      map['billing_cycle'] = Variable<String>(billingCycle.value);
    }
    if (creditCardId.present) {
      map['credit_card_id'] = Variable<int>(creditCardId.value);
    }
    if (staticIpId.present) {
      map['static_ip_id'] = Variable<int>(staticIpId.value);
    }
    if (nameservers.present) {
      map['nameservers'] = Variable<String>(nameservers.value);
    }
    if (mailInboxUrl.present) {
      map['mail_inbox_url'] = Variable<String>(mailInboxUrl.value);
    }
    if (mailboxEmails.present) {
      map['mailbox_emails'] = Variable<String>(mailboxEmails.value);
    }
    if (mailNotes.present) {
      map['mail_notes'] = Variable<String>(mailNotes.value);
    }
    if (registryStatus.present) {
      map['registry_status'] = Variable<String>(registryStatus.value);
    }
    if (mailboxInvites.present) {
      map['mailbox_invites'] = Variable<String>(mailboxInvites.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DomainsCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('name: $name, ')
          ..write('registrar: $registrar, ')
          ..write('openedOn: $openedOn, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('creditCardId: $creditCardId, ')
          ..write('staticIpId: $staticIpId, ')
          ..write('nameservers: $nameservers, ')
          ..write('mailInboxUrl: $mailInboxUrl, ')
          ..write('mailboxEmails: $mailboxEmails, ')
          ..write('mailNotes: $mailNotes, ')
          ..write('registryStatus: $registryStatus, ')
          ..write('mailboxInvites: $mailboxInvites, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StaticIpsTable extends StaticIps
    with TableInfo<$StaticIpsTable, StaticIp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StaticIpsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portMeta = const VerificationMeta('port');
  @override
  late final GeneratedColumn<int> port = GeneratedColumn<int>(
    'port',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _passwordMeta = const VerificationMeta(
    'password',
  );
  @override
  late final GeneratedColumn<String> password = GeneratedColumn<String>(
    'password',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _openedOnMeta = const VerificationMeta(
    'openedOn',
  );
  @override
  late final GeneratedColumn<String> openedOn = GeneratedColumn<String>(
    'opened_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
    'fee',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('USD'),
  );
  static const VerificationMeta _billingCycleMeta = const VerificationMeta(
    'billingCycle',
  );
  @override
  late final GeneratedColumn<String> billingCycle = GeneratedColumn<String>(
    'billing_cycle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('yearly'),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES servers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _domainIdMeta = const VerificationMeta(
    'domainId',
  );
  @override
  late final GeneratedColumn<int> domainId = GeneratedColumn<int>(
    'domain_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES domains (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _linkedEmailMeta = const VerificationMeta(
    'linkedEmail',
  );
  @override
  late final GeneratedColumn<String> linkedEmail = GeneratedColumn<String>(
    'linked_email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _planTypeMeta = const VerificationMeta(
    'planType',
  );
  @override
  late final GeneratedColumn<String> planType = GeneratedColumn<String>(
    'plan_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bandwidthMeta = const VerificationMeta(
    'bandwidth',
  );
  @override
  late final GeneratedColumn<String> bandwidth = GeneratedColumn<String>(
    'bandwidth',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _protocolMeta = const VerificationMeta(
    'protocol',
  );
  @override
  late final GeneratedColumn<String> protocol = GeneratedColumn<String>(
    'protocol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    address,
    port,
    username,
    password,
    provider,
    region,
    openedOn,
    expiryDate,
    fee,
    currency,
    billingCycle,
    serverId,
    domainId,
    linkedEmail,
    planType,
    bandwidth,
    protocol,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'static_ips';
  @override
  VerificationContext validateIntegrity(
    Insertable<StaticIp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('port')) {
      context.handle(
        _portMeta,
        port.isAcceptableOrUnknown(data['port']!, _portMeta),
      );
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('password')) {
      context.handle(
        _passwordMeta,
        password.isAcceptableOrUnknown(data['password']!, _passwordMeta),
      );
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    if (data.containsKey('opened_on')) {
      context.handle(
        _openedOnMeta,
        openedOn.isAcceptableOrUnknown(data['opened_on']!, _openedOnMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('billing_cycle')) {
      context.handle(
        _billingCycleMeta,
        billingCycle.isAcceptableOrUnknown(
          data['billing_cycle']!,
          _billingCycleMeta,
        ),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('domain_id')) {
      context.handle(
        _domainIdMeta,
        domainId.isAcceptableOrUnknown(data['domain_id']!, _domainIdMeta),
      );
    }
    if (data.containsKey('linked_email')) {
      context.handle(
        _linkedEmailMeta,
        linkedEmail.isAcceptableOrUnknown(
          data['linked_email']!,
          _linkedEmailMeta,
        ),
      );
    }
    if (data.containsKey('plan_type')) {
      context.handle(
        _planTypeMeta,
        planType.isAcceptableOrUnknown(data['plan_type']!, _planTypeMeta),
      );
    }
    if (data.containsKey('bandwidth')) {
      context.handle(
        _bandwidthMeta,
        bandwidth.isAcceptableOrUnknown(data['bandwidth']!, _bandwidthMeta),
      );
    }
    if (data.containsKey('protocol')) {
      context.handle(
        _protocolMeta,
        protocol.isAcceptableOrUnknown(data['protocol']!, _protocolMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StaticIp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StaticIp(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      port: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}port'],
      ),
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      password: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      )!,
      openedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opened_on'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      fee: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fee'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      billingCycle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_cycle'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      domainId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}domain_id'],
      ),
      linkedEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_email'],
      )!,
      planType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_type'],
      )!,
      bandwidth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bandwidth'],
      )!,
      protocol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protocol'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StaticIpsTable createAlias(String alias) {
    return $StaticIpsTable(attachedDatabase, alias);
  }
}

class StaticIp extends DataClass implements Insertable<StaticIp> {
  final int id;
  final String guid;
  final String address;
  final int? port;
  final String username;
  final String password;
  final String provider;
  final String region;
  final String? openedOn;
  final String? expiryDate;
  final double? fee;
  final String currency;
  final String billingCycle;
  final int? serverId;
  final int? domainId;
  final String linkedEmail;

  /// 套餐或线路类型，仅详情展示。
  final String planType;

  /// 如 20 Mbps，列表次行与详情展示。
  final String bandwidth;

  /// 如 HTTP、SOCKS5，仅详情展示。
  final String protocol;
  final String notes;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  const StaticIp({
    required this.id,
    required this.guid,
    required this.address,
    this.port,
    required this.username,
    required this.password,
    required this.provider,
    required this.region,
    this.openedOn,
    this.expiryDate,
    this.fee,
    required this.currency,
    required this.billingCycle,
    this.serverId,
    this.domainId,
    required this.linkedEmail,
    required this.planType,
    required this.bandwidth,
    required this.protocol,
    required this.notes,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['address'] = Variable<String>(address);
    if (!nullToAbsent || port != null) {
      map['port'] = Variable<int>(port);
    }
    map['username'] = Variable<String>(username);
    map['password'] = Variable<String>(password);
    map['provider'] = Variable<String>(provider);
    map['region'] = Variable<String>(region);
    if (!nullToAbsent || openedOn != null) {
      map['opened_on'] = Variable<String>(openedOn);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    if (!nullToAbsent || fee != null) {
      map['fee'] = Variable<double>(fee);
    }
    map['currency'] = Variable<String>(currency);
    map['billing_cycle'] = Variable<String>(billingCycle);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    if (!nullToAbsent || domainId != null) {
      map['domain_id'] = Variable<int>(domainId);
    }
    map['linked_email'] = Variable<String>(linkedEmail);
    map['plan_type'] = Variable<String>(planType);
    map['bandwidth'] = Variable<String>(bandwidth);
    map['protocol'] = Variable<String>(protocol);
    map['notes'] = Variable<String>(notes);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StaticIpsCompanion toCompanion(bool nullToAbsent) {
    return StaticIpsCompanion(
      id: Value(id),
      guid: Value(guid),
      address: Value(address),
      port: port == null && nullToAbsent ? const Value.absent() : Value(port),
      username: Value(username),
      password: Value(password),
      provider: Value(provider),
      region: Value(region),
      openedOn: openedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(openedOn),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      fee: fee == null && nullToAbsent ? const Value.absent() : Value(fee),
      currency: Value(currency),
      billingCycle: Value(billingCycle),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      domainId: domainId == null && nullToAbsent
          ? const Value.absent()
          : Value(domainId),
      linkedEmail: Value(linkedEmail),
      planType: Value(planType),
      bandwidth: Value(bandwidth),
      protocol: Value(protocol),
      notes: Value(notes),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory StaticIp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StaticIp(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      address: serializer.fromJson<String>(json['address']),
      port: serializer.fromJson<int?>(json['port']),
      username: serializer.fromJson<String>(json['username']),
      password: serializer.fromJson<String>(json['password']),
      provider: serializer.fromJson<String>(json['provider']),
      region: serializer.fromJson<String>(json['region']),
      openedOn: serializer.fromJson<String?>(json['openedOn']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      fee: serializer.fromJson<double?>(json['fee']),
      currency: serializer.fromJson<String>(json['currency']),
      billingCycle: serializer.fromJson<String>(json['billingCycle']),
      serverId: serializer.fromJson<int?>(json['serverId']),
      domainId: serializer.fromJson<int?>(json['domainId']),
      linkedEmail: serializer.fromJson<String>(json['linkedEmail']),
      planType: serializer.fromJson<String>(json['planType']),
      bandwidth: serializer.fromJson<String>(json['bandwidth']),
      protocol: serializer.fromJson<String>(json['protocol']),
      notes: serializer.fromJson<String>(json['notes']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'address': serializer.toJson<String>(address),
      'port': serializer.toJson<int?>(port),
      'username': serializer.toJson<String>(username),
      'password': serializer.toJson<String>(password),
      'provider': serializer.toJson<String>(provider),
      'region': serializer.toJson<String>(region),
      'openedOn': serializer.toJson<String?>(openedOn),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'fee': serializer.toJson<double?>(fee),
      'currency': serializer.toJson<String>(currency),
      'billingCycle': serializer.toJson<String>(billingCycle),
      'serverId': serializer.toJson<int?>(serverId),
      'domainId': serializer.toJson<int?>(domainId),
      'linkedEmail': serializer.toJson<String>(linkedEmail),
      'planType': serializer.toJson<String>(planType),
      'bandwidth': serializer.toJson<String>(bandwidth),
      'protocol': serializer.toJson<String>(protocol),
      'notes': serializer.toJson<String>(notes),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StaticIp copyWith({
    int? id,
    String? guid,
    String? address,
    Value<int?> port = const Value.absent(),
    String? username,
    String? password,
    String? provider,
    String? region,
    Value<String?> openedOn = const Value.absent(),
    Value<String?> expiryDate = const Value.absent(),
    Value<double?> fee = const Value.absent(),
    String? currency,
    String? billingCycle,
    Value<int?> serverId = const Value.absent(),
    Value<int?> domainId = const Value.absent(),
    String? linkedEmail,
    String? planType,
    String? bandwidth,
    String? protocol,
    String? notes,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => StaticIp(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    address: address ?? this.address,
    port: port.present ? port.value : this.port,
    username: username ?? this.username,
    password: password ?? this.password,
    provider: provider ?? this.provider,
    region: region ?? this.region,
    openedOn: openedOn.present ? openedOn.value : this.openedOn,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    fee: fee.present ? fee.value : this.fee,
    currency: currency ?? this.currency,
    billingCycle: billingCycle ?? this.billingCycle,
    serverId: serverId.present ? serverId.value : this.serverId,
    domainId: domainId.present ? domainId.value : this.domainId,
    linkedEmail: linkedEmail ?? this.linkedEmail,
    planType: planType ?? this.planType,
    bandwidth: bandwidth ?? this.bandwidth,
    protocol: protocol ?? this.protocol,
    notes: notes ?? this.notes,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StaticIp copyWithCompanion(StaticIpsCompanion data) {
    return StaticIp(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      address: data.address.present ? data.address.value : this.address,
      port: data.port.present ? data.port.value : this.port,
      username: data.username.present ? data.username.value : this.username,
      password: data.password.present ? data.password.value : this.password,
      provider: data.provider.present ? data.provider.value : this.provider,
      region: data.region.present ? data.region.value : this.region,
      openedOn: data.openedOn.present ? data.openedOn.value : this.openedOn,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      fee: data.fee.present ? data.fee.value : this.fee,
      currency: data.currency.present ? data.currency.value : this.currency,
      billingCycle: data.billingCycle.present
          ? data.billingCycle.value
          : this.billingCycle,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      domainId: data.domainId.present ? data.domainId.value : this.domainId,
      linkedEmail: data.linkedEmail.present
          ? data.linkedEmail.value
          : this.linkedEmail,
      planType: data.planType.present ? data.planType.value : this.planType,
      bandwidth: data.bandwidth.present ? data.bandwidth.value : this.bandwidth,
      protocol: data.protocol.present ? data.protocol.value : this.protocol,
      notes: data.notes.present ? data.notes.value : this.notes,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StaticIp(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('address: $address, ')
          ..write('port: $port, ')
          ..write('username: $username, ')
          ..write('password: $password, ')
          ..write('provider: $provider, ')
          ..write('region: $region, ')
          ..write('openedOn: $openedOn, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('serverId: $serverId, ')
          ..write('domainId: $domainId, ')
          ..write('linkedEmail: $linkedEmail, ')
          ..write('planType: $planType, ')
          ..write('bandwidth: $bandwidth, ')
          ..write('protocol: $protocol, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    guid,
    address,
    port,
    username,
    password,
    provider,
    region,
    openedOn,
    expiryDate,
    fee,
    currency,
    billingCycle,
    serverId,
    domainId,
    linkedEmail,
    planType,
    bandwidth,
    protocol,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StaticIp &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.address == this.address &&
          other.port == this.port &&
          other.username == this.username &&
          other.password == this.password &&
          other.provider == this.provider &&
          other.region == this.region &&
          other.openedOn == this.openedOn &&
          other.expiryDate == this.expiryDate &&
          other.fee == this.fee &&
          other.currency == this.currency &&
          other.billingCycle == this.billingCycle &&
          other.serverId == this.serverId &&
          other.domainId == this.domainId &&
          other.linkedEmail == this.linkedEmail &&
          other.planType == this.planType &&
          other.bandwidth == this.bandwidth &&
          other.protocol == this.protocol &&
          other.notes == this.notes &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class StaticIpsCompanion extends UpdateCompanion<StaticIp> {
  final Value<int> id;
  final Value<String> guid;
  final Value<String> address;
  final Value<int?> port;
  final Value<String> username;
  final Value<String> password;
  final Value<String> provider;
  final Value<String> region;
  final Value<String?> openedOn;
  final Value<String?> expiryDate;
  final Value<double?> fee;
  final Value<String> currency;
  final Value<String> billingCycle;
  final Value<int?> serverId;
  final Value<int?> domainId;
  final Value<String> linkedEmail;
  final Value<String> planType;
  final Value<String> bandwidth;
  final Value<String> protocol;
  final Value<String> notes;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const StaticIpsCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.address = const Value.absent(),
    this.port = const Value.absent(),
    this.username = const Value.absent(),
    this.password = const Value.absent(),
    this.provider = const Value.absent(),
    this.region = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.serverId = const Value.absent(),
    this.domainId = const Value.absent(),
    this.linkedEmail = const Value.absent(),
    this.planType = const Value.absent(),
    this.bandwidth = const Value.absent(),
    this.protocol = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  StaticIpsCompanion.insert({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    required String address,
    this.port = const Value.absent(),
    this.username = const Value.absent(),
    this.password = const Value.absent(),
    this.provider = const Value.absent(),
    this.region = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.serverId = const Value.absent(),
    this.domainId = const Value.absent(),
    this.linkedEmail = const Value.absent(),
    this.planType = const Value.absent(),
    this.bandwidth = const Value.absent(),
    this.protocol = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : address = Value(address),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<StaticIp> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<String>? address,
    Expression<int>? port,
    Expression<String>? username,
    Expression<String>? password,
    Expression<String>? provider,
    Expression<String>? region,
    Expression<String>? openedOn,
    Expression<String>? expiryDate,
    Expression<double>? fee,
    Expression<String>? currency,
    Expression<String>? billingCycle,
    Expression<int>? serverId,
    Expression<int>? domainId,
    Expression<String>? linkedEmail,
    Expression<String>? planType,
    Expression<String>? bandwidth,
    Expression<String>? protocol,
    Expression<String>? notes,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (address != null) 'address': address,
      if (port != null) 'port': port,
      if (username != null) 'username': username,
      if (password != null) 'password': password,
      if (provider != null) 'provider': provider,
      if (region != null) 'region': region,
      if (openedOn != null) 'opened_on': openedOn,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (fee != null) 'fee': fee,
      if (currency != null) 'currency': currency,
      if (billingCycle != null) 'billing_cycle': billingCycle,
      if (serverId != null) 'server_id': serverId,
      if (domainId != null) 'domain_id': domainId,
      if (linkedEmail != null) 'linked_email': linkedEmail,
      if (planType != null) 'plan_type': planType,
      if (bandwidth != null) 'bandwidth': bandwidth,
      if (protocol != null) 'protocol': protocol,
      if (notes != null) 'notes': notes,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  StaticIpsCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<String>? address,
    Value<int?>? port,
    Value<String>? username,
    Value<String>? password,
    Value<String>? provider,
    Value<String>? region,
    Value<String?>? openedOn,
    Value<String?>? expiryDate,
    Value<double?>? fee,
    Value<String>? currency,
    Value<String>? billingCycle,
    Value<int?>? serverId,
    Value<int?>? domainId,
    Value<String>? linkedEmail,
    Value<String>? planType,
    Value<String>? bandwidth,
    Value<String>? protocol,
    Value<String>? notes,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return StaticIpsCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      address: address ?? this.address,
      port: port ?? this.port,
      username: username ?? this.username,
      password: password ?? this.password,
      provider: provider ?? this.provider,
      region: region ?? this.region,
      openedOn: openedOn ?? this.openedOn,
      expiryDate: expiryDate ?? this.expiryDate,
      fee: fee ?? this.fee,
      currency: currency ?? this.currency,
      billingCycle: billingCycle ?? this.billingCycle,
      serverId: serverId ?? this.serverId,
      domainId: domainId ?? this.domainId,
      linkedEmail: linkedEmail ?? this.linkedEmail,
      planType: planType ?? this.planType,
      bandwidth: bandwidth ?? this.bandwidth,
      protocol: protocol ?? this.protocol,
      notes: notes ?? this.notes,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (port.present) {
      map['port'] = Variable<int>(port.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (password.present) {
      map['password'] = Variable<String>(password.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (openedOn.present) {
      map['opened_on'] = Variable<String>(openedOn.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (fee.present) {
      map['fee'] = Variable<double>(fee.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (billingCycle.present) {
      map['billing_cycle'] = Variable<String>(billingCycle.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (domainId.present) {
      map['domain_id'] = Variable<int>(domainId.value);
    }
    if (linkedEmail.present) {
      map['linked_email'] = Variable<String>(linkedEmail.value);
    }
    if (planType.present) {
      map['plan_type'] = Variable<String>(planType.value);
    }
    if (bandwidth.present) {
      map['bandwidth'] = Variable<String>(bandwidth.value);
    }
    if (protocol.present) {
      map['protocol'] = Variable<String>(protocol.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StaticIpsCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('address: $address, ')
          ..write('port: $port, ')
          ..write('username: $username, ')
          ..write('password: $password, ')
          ..write('provider: $provider, ')
          ..write('region: $region, ')
          ..write('openedOn: $openedOn, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('serverId: $serverId, ')
          ..write('domainId: $domainId, ')
          ..write('linkedEmail: $linkedEmail, ')
          ..write('planType: $planType, ')
          ..write('bandwidth: $bandwidth, ')
          ..write('protocol: $protocol, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DeployedAppsTable extends DeployedApps
    with TableInfo<$DeployedAppsTable, DeployedApp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeployedAppsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES servers (id) ON DELETE CASCADE',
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
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
    'fee',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billingCycleMeta = const VerificationMeta(
    'billingCycle',
  );
  @override
  late final GeneratedColumn<String> billingCycle = GeneratedColumn<String>(
    'billing_cycle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    serverId,
    name,
    url,
    description,
    expiryDate,
    fee,
    currency,
    billingCycle,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deployed_apps';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeployedApp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('billing_cycle')) {
      context.handle(
        _billingCycleMeta,
        billingCycle.isAcceptableOrUnknown(
          data['billing_cycle']!,
          _billingCycleMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeployedApp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeployedApp(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      fee: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fee'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      ),
      billingCycle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_cycle'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DeployedAppsTable createAlias(String alias) {
    return $DeployedAppsTable(attachedDatabase, alias);
  }
}

class DeployedApp extends DataClass implements Insertable<DeployedApp> {
  final int id;
  final String guid;
  final int serverId;
  final String name;
  final String? url;
  final String description;
  final String? expiryDate;
  final double? fee;
  final String? currency;
  final String? billingCycle;
  final String notes;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  const DeployedApp({
    required this.id,
    required this.guid,
    required this.serverId,
    required this.name,
    this.url,
    required this.description,
    this.expiryDate,
    this.fee,
    this.currency,
    this.billingCycle,
    required this.notes,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['server_id'] = Variable<int>(serverId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    if (!nullToAbsent || fee != null) {
      map['fee'] = Variable<double>(fee);
    }
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || billingCycle != null) {
      map['billing_cycle'] = Variable<String>(billingCycle);
    }
    map['notes'] = Variable<String>(notes);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DeployedAppsCompanion toCompanion(bool nullToAbsent) {
    return DeployedAppsCompanion(
      id: Value(id),
      guid: Value(guid),
      serverId: Value(serverId),
      name: Value(name),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      description: Value(description),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      fee: fee == null && nullToAbsent ? const Value.absent() : Value(fee),
      currency: currency == null && nullToAbsent
          ? const Value.absent()
          : Value(currency),
      billingCycle: billingCycle == null && nullToAbsent
          ? const Value.absent()
          : Value(billingCycle),
      notes: Value(notes),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DeployedApp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeployedApp(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      serverId: serializer.fromJson<int>(json['serverId']),
      name: serializer.fromJson<String>(json['name']),
      url: serializer.fromJson<String?>(json['url']),
      description: serializer.fromJson<String>(json['description']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      fee: serializer.fromJson<double?>(json['fee']),
      currency: serializer.fromJson<String?>(json['currency']),
      billingCycle: serializer.fromJson<String?>(json['billingCycle']),
      notes: serializer.fromJson<String>(json['notes']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'serverId': serializer.toJson<int>(serverId),
      'name': serializer.toJson<String>(name),
      'url': serializer.toJson<String?>(url),
      'description': serializer.toJson<String>(description),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'fee': serializer.toJson<double?>(fee),
      'currency': serializer.toJson<String?>(currency),
      'billingCycle': serializer.toJson<String?>(billingCycle),
      'notes': serializer.toJson<String>(notes),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DeployedApp copyWith({
    int? id,
    String? guid,
    int? serverId,
    String? name,
    Value<String?> url = const Value.absent(),
    String? description,
    Value<String?> expiryDate = const Value.absent(),
    Value<double?> fee = const Value.absent(),
    Value<String?> currency = const Value.absent(),
    Value<String?> billingCycle = const Value.absent(),
    String? notes,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => DeployedApp(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    serverId: serverId ?? this.serverId,
    name: name ?? this.name,
    url: url.present ? url.value : this.url,
    description: description ?? this.description,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    fee: fee.present ? fee.value : this.fee,
    currency: currency.present ? currency.value : this.currency,
    billingCycle: billingCycle.present ? billingCycle.value : this.billingCycle,
    notes: notes ?? this.notes,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DeployedApp copyWithCompanion(DeployedAppsCompanion data) {
    return DeployedApp(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      name: data.name.present ? data.name.value : this.name,
      url: data.url.present ? data.url.value : this.url,
      description: data.description.present
          ? data.description.value
          : this.description,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      fee: data.fee.present ? data.fee.value : this.fee,
      currency: data.currency.present ? data.currency.value : this.currency,
      billingCycle: data.billingCycle.present
          ? data.billingCycle.value
          : this.billingCycle,
      notes: data.notes.present ? data.notes.value : this.notes,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeployedApp(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('serverId: $serverId, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('description: $description, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guid,
    serverId,
    name,
    url,
    description,
    expiryDate,
    fee,
    currency,
    billingCycle,
    notes,
    isDemo,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeployedApp &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.serverId == this.serverId &&
          other.name == this.name &&
          other.url == this.url &&
          other.description == this.description &&
          other.expiryDate == this.expiryDate &&
          other.fee == this.fee &&
          other.currency == this.currency &&
          other.billingCycle == this.billingCycle &&
          other.notes == this.notes &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DeployedAppsCompanion extends UpdateCompanion<DeployedApp> {
  final Value<int> id;
  final Value<String> guid;
  final Value<int> serverId;
  final Value<String> name;
  final Value<String?> url;
  final Value<String> description;
  final Value<String?> expiryDate;
  final Value<double?> fee;
  final Value<String?> currency;
  final Value<String?> billingCycle;
  final Value<String> notes;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const DeployedAppsCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.serverId = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.description = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DeployedAppsCompanion.insert({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    required int serverId,
    required String name,
    this.url = const Value.absent(),
    this.description = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : serverId = Value(serverId),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DeployedApp> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<int>? serverId,
    Expression<String>? name,
    Expression<String>? url,
    Expression<String>? description,
    Expression<String>? expiryDate,
    Expression<double>? fee,
    Expression<String>? currency,
    Expression<String>? billingCycle,
    Expression<String>? notes,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (serverId != null) 'server_id': serverId,
      if (name != null) 'name': name,
      if (url != null) 'url': url,
      if (description != null) 'description': description,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (fee != null) 'fee': fee,
      if (currency != null) 'currency': currency,
      if (billingCycle != null) 'billing_cycle': billingCycle,
      if (notes != null) 'notes': notes,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DeployedAppsCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<int>? serverId,
    Value<String>? name,
    Value<String?>? url,
    Value<String>? description,
    Value<String?>? expiryDate,
    Value<double?>? fee,
    Value<String?>? currency,
    Value<String?>? billingCycle,
    Value<String>? notes,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return DeployedAppsCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      serverId: serverId ?? this.serverId,
      name: name ?? this.name,
      url: url ?? this.url,
      description: description ?? this.description,
      expiryDate: expiryDate ?? this.expiryDate,
      fee: fee ?? this.fee,
      currency: currency ?? this.currency,
      billingCycle: billingCycle ?? this.billingCycle,
      notes: notes ?? this.notes,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (fee.present) {
      map['fee'] = Variable<double>(fee.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (billingCycle.present) {
      map['billing_cycle'] = Variable<String>(billingCycle.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeployedAppsCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('serverId: $serverId, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('description: $description, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('notes: $notes, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ClaudeTeamsTable extends ClaudeTeams
    with TableInfo<$ClaudeTeamsTable, ClaudeTeam> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClaudeTeamsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _accountMeta = const VerificationMeta(
    'account',
  );
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seatCountMeta = const VerificationMeta(
    'seatCount',
  );
  @override
  late final GeneratedColumn<int> seatCount = GeneratedColumn<int>(
    'seat_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _seatEmailsMeta = const VerificationMeta(
    'seatEmails',
  );
  @override
  late final GeneratedColumn<String> seatEmails = GeneratedColumn<String>(
    'seat_emails',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _creditCardIdMeta = const VerificationMeta(
    'creditCardId',
  );
  @override
  late final GeneratedColumn<int> creditCardId = GeneratedColumn<int>(
    'credit_card_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _cardNumberOverrideMeta =
      const VerificationMeta('cardNumberOverride');
  @override
  late final GeneratedColumn<String> cardNumberOverride =
      GeneratedColumn<String>(
        'card_number_override',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _openedOnMeta = const VerificationMeta(
    'openedOn',
  );
  @override
  late final GeneratedColumn<String> openedOn = GeneratedColumn<String>(
    'opened_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _domainIdMeta = const VerificationMeta(
    'domainId',
  );
  @override
  late final GeneratedColumn<int> domainId = GeneratedColumn<int>(
    'domain_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES domains (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _staticIpIdMeta = const VerificationMeta(
    'staticIpId',
  );
  @override
  late final GeneratedColumn<int> staticIpId = GeneratedColumn<int>(
    'static_ip_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES static_ips (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
    'fee',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('USD'),
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billingCycleMeta = const VerificationMeta(
    'billingCycle',
  );
  @override
  late final GeneratedColumn<String> billingCycle = GeneratedColumn<String>(
    'billing_cycle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('monthly'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _isJoinedSeatMeta = const VerificationMeta(
    'isJoinedSeat',
  );
  @override
  late final GeneratedColumn<bool> isJoinedSeat = GeneratedColumn<bool>(
    'is_joined_seat',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_joined_seat" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _seatInvitedAtMeta = const VerificationMeta(
    'seatInvitedAt',
  );
  @override
  late final GeneratedColumn<String> seatInvitedAt = GeneratedColumn<String>(
    'seat_invited_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _invitedAtMeta = const VerificationMeta(
    'invitedAt',
  );
  @override
  late final GeneratedColumn<String> invitedAt = GeneratedColumn<String>(
    'invited_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notedMemberInvitesMeta =
      const VerificationMeta('notedMemberInvites');
  @override
  late final GeneratedColumn<String> notedMemberInvites =
      GeneratedColumn<String>(
        'noted_member_invites',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _workspaceNameMeta = const VerificationMeta(
    'workspaceName',
  );
  @override
  late final GeneratedColumn<String> workspaceName = GeneratedColumn<String>(
    'workspace_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _premiumSeatCountMeta = const VerificationMeta(
    'premiumSeatCount',
  );
  @override
  late final GeneratedColumn<int> premiumSeatCount = GeneratedColumn<int>(
    'premium_seat_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _standardSeatCountMeta = const VerificationMeta(
    'standardSeatCount',
  );
  @override
  late final GeneratedColumn<int> standardSeatCount = GeneratedColumn<int>(
    'standard_seat_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    account,
    seatCount,
    seatEmails,
    creditCardId,
    cardNumberOverride,
    openedOn,
    domainId,
    staticIpId,
    fee,
    currency,
    expiryDate,
    billingCycle,
    notes,
    status,
    isJoinedSeat,
    seatInvitedAt,
    invitedAt,
    notedMemberInvites,
    workspaceName,
    premiumSeatCount,
    standardSeatCount,
    isDemo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'claude_teams';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClaudeTeam> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('account')) {
      context.handle(
        _accountMeta,
        account.isAcceptableOrUnknown(data['account']!, _accountMeta),
      );
    } else if (isInserting) {
      context.missing(_accountMeta);
    }
    if (data.containsKey('seat_count')) {
      context.handle(
        _seatCountMeta,
        seatCount.isAcceptableOrUnknown(data['seat_count']!, _seatCountMeta),
      );
    }
    if (data.containsKey('seat_emails')) {
      context.handle(
        _seatEmailsMeta,
        seatEmails.isAcceptableOrUnknown(data['seat_emails']!, _seatEmailsMeta),
      );
    }
    if (data.containsKey('credit_card_id')) {
      context.handle(
        _creditCardIdMeta,
        creditCardId.isAcceptableOrUnknown(
          data['credit_card_id']!,
          _creditCardIdMeta,
        ),
      );
    }
    if (data.containsKey('card_number_override')) {
      context.handle(
        _cardNumberOverrideMeta,
        cardNumberOverride.isAcceptableOrUnknown(
          data['card_number_override']!,
          _cardNumberOverrideMeta,
        ),
      );
    }
    if (data.containsKey('opened_on')) {
      context.handle(
        _openedOnMeta,
        openedOn.isAcceptableOrUnknown(data['opened_on']!, _openedOnMeta),
      );
    }
    if (data.containsKey('domain_id')) {
      context.handle(
        _domainIdMeta,
        domainId.isAcceptableOrUnknown(data['domain_id']!, _domainIdMeta),
      );
    }
    if (data.containsKey('static_ip_id')) {
      context.handle(
        _staticIpIdMeta,
        staticIpId.isAcceptableOrUnknown(
          data['static_ip_id']!,
          _staticIpIdMeta,
        ),
      );
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('billing_cycle')) {
      context.handle(
        _billingCycleMeta,
        billingCycle.isAcceptableOrUnknown(
          data['billing_cycle']!,
          _billingCycleMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('is_joined_seat')) {
      context.handle(
        _isJoinedSeatMeta,
        isJoinedSeat.isAcceptableOrUnknown(
          data['is_joined_seat']!,
          _isJoinedSeatMeta,
        ),
      );
    }
    if (data.containsKey('seat_invited_at')) {
      context.handle(
        _seatInvitedAtMeta,
        seatInvitedAt.isAcceptableOrUnknown(
          data['seat_invited_at']!,
          _seatInvitedAtMeta,
        ),
      );
    }
    if (data.containsKey('invited_at')) {
      context.handle(
        _invitedAtMeta,
        invitedAt.isAcceptableOrUnknown(data['invited_at']!, _invitedAtMeta),
      );
    }
    if (data.containsKey('noted_member_invites')) {
      context.handle(
        _notedMemberInvitesMeta,
        notedMemberInvites.isAcceptableOrUnknown(
          data['noted_member_invites']!,
          _notedMemberInvitesMeta,
        ),
      );
    }
    if (data.containsKey('workspace_name')) {
      context.handle(
        _workspaceNameMeta,
        workspaceName.isAcceptableOrUnknown(
          data['workspace_name']!,
          _workspaceNameMeta,
        ),
      );
    }
    if (data.containsKey('premium_seat_count')) {
      context.handle(
        _premiumSeatCountMeta,
        premiumSeatCount.isAcceptableOrUnknown(
          data['premium_seat_count']!,
          _premiumSeatCountMeta,
        ),
      );
    }
    if (data.containsKey('standard_seat_count')) {
      context.handle(
        _standardSeatCountMeta,
        standardSeatCount.isAcceptableOrUnknown(
          data['standard_seat_count']!,
          _standardSeatCountMeta,
        ),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClaudeTeam map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClaudeTeam(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      )!,
      seatCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seat_count'],
      )!,
      seatEmails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seat_emails'],
      )!,
      creditCardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_card_id'],
      ),
      cardNumberOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_number_override'],
      ),
      openedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opened_on'],
      ),
      domainId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}domain_id'],
      ),
      staticIpId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}static_ip_id'],
      ),
      fee: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fee'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      billingCycle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_cycle'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      isJoinedSeat: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_joined_seat'],
      )!,
      seatInvitedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seat_invited_at'],
      )!,
      invitedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invited_at'],
      ),
      notedMemberInvites: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}noted_member_invites'],
      )!,
      workspaceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_name'],
      )!,
      premiumSeatCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}premium_seat_count'],
      )!,
      standardSeatCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}standard_seat_count'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ClaudeTeamsTable createAlias(String alias) {
    return $ClaudeTeamsTable(attachedDatabase, alias);
  }
}

class ClaudeTeam extends DataClass implements Insertable<ClaudeTeam> {
  final int id;
  final String guid;
  final String account;
  final int seatCount;

  /// JSON 数组，元素为可选邮箱；已填数量可以少于席位数。
  final String seatEmails;
  final int? creditCardId;
  final String? cardNumberOverride;
  final String? openedOn;
  final int? domainId;
  final int? staticIpId;
  final double? fee;
  final String currency;
  final String? expiryDate;
  final String billingCycle;
  final String notes;
  final String status;

  /// 我的子号：以成员身份加入、管理员不在本应用管理。
  final bool isJoinedSeat;

  /// 席位邮箱 → 邀请日（yyyy-MM-dd）。只注解 seatEmails 里的成员，不另建记录。
  final String seatInvitedAt;

  /// 外部成员这条记录自己的邀请日。
  final String? invitedAt;

  /// 备注里提到、但还没确认为席位的邮箱的邀请日。不表示属于这个管理员。
  final String notedMemberInvites;

  /// 工作区名称；子号用这个辨识加入的团队，管理员账户可留空。
  final String workspaceName;
  final int premiumSeatCount;
  final int standardSeatCount;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ClaudeTeam({
    required this.id,
    required this.guid,
    required this.account,
    required this.seatCount,
    required this.seatEmails,
    this.creditCardId,
    this.cardNumberOverride,
    this.openedOn,
    this.domainId,
    this.staticIpId,
    this.fee,
    required this.currency,
    this.expiryDate,
    required this.billingCycle,
    required this.notes,
    required this.status,
    required this.isJoinedSeat,
    required this.seatInvitedAt,
    this.invitedAt,
    required this.notedMemberInvites,
    required this.workspaceName,
    required this.premiumSeatCount,
    required this.standardSeatCount,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['account'] = Variable<String>(account);
    map['seat_count'] = Variable<int>(seatCount);
    map['seat_emails'] = Variable<String>(seatEmails);
    if (!nullToAbsent || creditCardId != null) {
      map['credit_card_id'] = Variable<int>(creditCardId);
    }
    if (!nullToAbsent || cardNumberOverride != null) {
      map['card_number_override'] = Variable<String>(cardNumberOverride);
    }
    if (!nullToAbsent || openedOn != null) {
      map['opened_on'] = Variable<String>(openedOn);
    }
    if (!nullToAbsent || domainId != null) {
      map['domain_id'] = Variable<int>(domainId);
    }
    if (!nullToAbsent || staticIpId != null) {
      map['static_ip_id'] = Variable<int>(staticIpId);
    }
    if (!nullToAbsent || fee != null) {
      map['fee'] = Variable<double>(fee);
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    map['billing_cycle'] = Variable<String>(billingCycle);
    map['notes'] = Variable<String>(notes);
    map['status'] = Variable<String>(status);
    map['is_joined_seat'] = Variable<bool>(isJoinedSeat);
    map['seat_invited_at'] = Variable<String>(seatInvitedAt);
    if (!nullToAbsent || invitedAt != null) {
      map['invited_at'] = Variable<String>(invitedAt);
    }
    map['noted_member_invites'] = Variable<String>(notedMemberInvites);
    map['workspace_name'] = Variable<String>(workspaceName);
    map['premium_seat_count'] = Variable<int>(premiumSeatCount);
    map['standard_seat_count'] = Variable<int>(standardSeatCount);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ClaudeTeamsCompanion toCompanion(bool nullToAbsent) {
    return ClaudeTeamsCompanion(
      id: Value(id),
      guid: Value(guid),
      account: Value(account),
      seatCount: Value(seatCount),
      seatEmails: Value(seatEmails),
      creditCardId: creditCardId == null && nullToAbsent
          ? const Value.absent()
          : Value(creditCardId),
      cardNumberOverride: cardNumberOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(cardNumberOverride),
      openedOn: openedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(openedOn),
      domainId: domainId == null && nullToAbsent
          ? const Value.absent()
          : Value(domainId),
      staticIpId: staticIpId == null && nullToAbsent
          ? const Value.absent()
          : Value(staticIpId),
      fee: fee == null && nullToAbsent ? const Value.absent() : Value(fee),
      currency: Value(currency),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      billingCycle: Value(billingCycle),
      notes: Value(notes),
      status: Value(status),
      isJoinedSeat: Value(isJoinedSeat),
      seatInvitedAt: Value(seatInvitedAt),
      invitedAt: invitedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(invitedAt),
      notedMemberInvites: Value(notedMemberInvites),
      workspaceName: Value(workspaceName),
      premiumSeatCount: Value(premiumSeatCount),
      standardSeatCount: Value(standardSeatCount),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ClaudeTeam.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClaudeTeam(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      account: serializer.fromJson<String>(json['account']),
      seatCount: serializer.fromJson<int>(json['seatCount']),
      seatEmails: serializer.fromJson<String>(json['seatEmails']),
      creditCardId: serializer.fromJson<int?>(json['creditCardId']),
      cardNumberOverride: serializer.fromJson<String?>(
        json['cardNumberOverride'],
      ),
      openedOn: serializer.fromJson<String?>(json['openedOn']),
      domainId: serializer.fromJson<int?>(json['domainId']),
      staticIpId: serializer.fromJson<int?>(json['staticIpId']),
      fee: serializer.fromJson<double?>(json['fee']),
      currency: serializer.fromJson<String>(json['currency']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      billingCycle: serializer.fromJson<String>(json['billingCycle']),
      notes: serializer.fromJson<String>(json['notes']),
      status: serializer.fromJson<String>(json['status']),
      isJoinedSeat: serializer.fromJson<bool>(json['isJoinedSeat']),
      seatInvitedAt: serializer.fromJson<String>(json['seatInvitedAt']),
      invitedAt: serializer.fromJson<String?>(json['invitedAt']),
      notedMemberInvites: serializer.fromJson<String>(
        json['notedMemberInvites'],
      ),
      workspaceName: serializer.fromJson<String>(json['workspaceName']),
      premiumSeatCount: serializer.fromJson<int>(json['premiumSeatCount']),
      standardSeatCount: serializer.fromJson<int>(json['standardSeatCount']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'account': serializer.toJson<String>(account),
      'seatCount': serializer.toJson<int>(seatCount),
      'seatEmails': serializer.toJson<String>(seatEmails),
      'creditCardId': serializer.toJson<int?>(creditCardId),
      'cardNumberOverride': serializer.toJson<String?>(cardNumberOverride),
      'openedOn': serializer.toJson<String?>(openedOn),
      'domainId': serializer.toJson<int?>(domainId),
      'staticIpId': serializer.toJson<int?>(staticIpId),
      'fee': serializer.toJson<double?>(fee),
      'currency': serializer.toJson<String>(currency),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'billingCycle': serializer.toJson<String>(billingCycle),
      'notes': serializer.toJson<String>(notes),
      'status': serializer.toJson<String>(status),
      'isJoinedSeat': serializer.toJson<bool>(isJoinedSeat),
      'seatInvitedAt': serializer.toJson<String>(seatInvitedAt),
      'invitedAt': serializer.toJson<String?>(invitedAt),
      'notedMemberInvites': serializer.toJson<String>(notedMemberInvites),
      'workspaceName': serializer.toJson<String>(workspaceName),
      'premiumSeatCount': serializer.toJson<int>(premiumSeatCount),
      'standardSeatCount': serializer.toJson<int>(standardSeatCount),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ClaudeTeam copyWith({
    int? id,
    String? guid,
    String? account,
    int? seatCount,
    String? seatEmails,
    Value<int?> creditCardId = const Value.absent(),
    Value<String?> cardNumberOverride = const Value.absent(),
    Value<String?> openedOn = const Value.absent(),
    Value<int?> domainId = const Value.absent(),
    Value<int?> staticIpId = const Value.absent(),
    Value<double?> fee = const Value.absent(),
    String? currency,
    Value<String?> expiryDate = const Value.absent(),
    String? billingCycle,
    String? notes,
    String? status,
    bool? isJoinedSeat,
    String? seatInvitedAt,
    Value<String?> invitedAt = const Value.absent(),
    String? notedMemberInvites,
    String? workspaceName,
    int? premiumSeatCount,
    int? standardSeatCount,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ClaudeTeam(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    account: account ?? this.account,
    seatCount: seatCount ?? this.seatCount,
    seatEmails: seatEmails ?? this.seatEmails,
    creditCardId: creditCardId.present ? creditCardId.value : this.creditCardId,
    cardNumberOverride: cardNumberOverride.present
        ? cardNumberOverride.value
        : this.cardNumberOverride,
    openedOn: openedOn.present ? openedOn.value : this.openedOn,
    domainId: domainId.present ? domainId.value : this.domainId,
    staticIpId: staticIpId.present ? staticIpId.value : this.staticIpId,
    fee: fee.present ? fee.value : this.fee,
    currency: currency ?? this.currency,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    billingCycle: billingCycle ?? this.billingCycle,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    isJoinedSeat: isJoinedSeat ?? this.isJoinedSeat,
    seatInvitedAt: seatInvitedAt ?? this.seatInvitedAt,
    invitedAt: invitedAt.present ? invitedAt.value : this.invitedAt,
    notedMemberInvites: notedMemberInvites ?? this.notedMemberInvites,
    workspaceName: workspaceName ?? this.workspaceName,
    premiumSeatCount: premiumSeatCount ?? this.premiumSeatCount,
    standardSeatCount: standardSeatCount ?? this.standardSeatCount,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ClaudeTeam copyWithCompanion(ClaudeTeamsCompanion data) {
    return ClaudeTeam(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      account: data.account.present ? data.account.value : this.account,
      seatCount: data.seatCount.present ? data.seatCount.value : this.seatCount,
      seatEmails: data.seatEmails.present
          ? data.seatEmails.value
          : this.seatEmails,
      creditCardId: data.creditCardId.present
          ? data.creditCardId.value
          : this.creditCardId,
      cardNumberOverride: data.cardNumberOverride.present
          ? data.cardNumberOverride.value
          : this.cardNumberOverride,
      openedOn: data.openedOn.present ? data.openedOn.value : this.openedOn,
      domainId: data.domainId.present ? data.domainId.value : this.domainId,
      staticIpId: data.staticIpId.present
          ? data.staticIpId.value
          : this.staticIpId,
      fee: data.fee.present ? data.fee.value : this.fee,
      currency: data.currency.present ? data.currency.value : this.currency,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      billingCycle: data.billingCycle.present
          ? data.billingCycle.value
          : this.billingCycle,
      notes: data.notes.present ? data.notes.value : this.notes,
      status: data.status.present ? data.status.value : this.status,
      isJoinedSeat: data.isJoinedSeat.present
          ? data.isJoinedSeat.value
          : this.isJoinedSeat,
      seatInvitedAt: data.seatInvitedAt.present
          ? data.seatInvitedAt.value
          : this.seatInvitedAt,
      invitedAt: data.invitedAt.present ? data.invitedAt.value : this.invitedAt,
      notedMemberInvites: data.notedMemberInvites.present
          ? data.notedMemberInvites.value
          : this.notedMemberInvites,
      workspaceName: data.workspaceName.present
          ? data.workspaceName.value
          : this.workspaceName,
      premiumSeatCount: data.premiumSeatCount.present
          ? data.premiumSeatCount.value
          : this.premiumSeatCount,
      standardSeatCount: data.standardSeatCount.present
          ? data.standardSeatCount.value
          : this.standardSeatCount,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClaudeTeam(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('account: $account, ')
          ..write('seatCount: $seatCount, ')
          ..write('seatEmails: $seatEmails, ')
          ..write('creditCardId: $creditCardId, ')
          ..write('cardNumberOverride: $cardNumberOverride, ')
          ..write('openedOn: $openedOn, ')
          ..write('domainId: $domainId, ')
          ..write('staticIpId: $staticIpId, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('isJoinedSeat: $isJoinedSeat, ')
          ..write('seatInvitedAt: $seatInvitedAt, ')
          ..write('invitedAt: $invitedAt, ')
          ..write('notedMemberInvites: $notedMemberInvites, ')
          ..write('workspaceName: $workspaceName, ')
          ..write('premiumSeatCount: $premiumSeatCount, ')
          ..write('standardSeatCount: $standardSeatCount, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    guid,
    account,
    seatCount,
    seatEmails,
    creditCardId,
    cardNumberOverride,
    openedOn,
    domainId,
    staticIpId,
    fee,
    currency,
    expiryDate,
    billingCycle,
    notes,
    status,
    isJoinedSeat,
    seatInvitedAt,
    invitedAt,
    notedMemberInvites,
    workspaceName,
    premiumSeatCount,
    standardSeatCount,
    isDemo,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClaudeTeam &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.account == this.account &&
          other.seatCount == this.seatCount &&
          other.seatEmails == this.seatEmails &&
          other.creditCardId == this.creditCardId &&
          other.cardNumberOverride == this.cardNumberOverride &&
          other.openedOn == this.openedOn &&
          other.domainId == this.domainId &&
          other.staticIpId == this.staticIpId &&
          other.fee == this.fee &&
          other.currency == this.currency &&
          other.expiryDate == this.expiryDate &&
          other.billingCycle == this.billingCycle &&
          other.notes == this.notes &&
          other.status == this.status &&
          other.isJoinedSeat == this.isJoinedSeat &&
          other.seatInvitedAt == this.seatInvitedAt &&
          other.invitedAt == this.invitedAt &&
          other.notedMemberInvites == this.notedMemberInvites &&
          other.workspaceName == this.workspaceName &&
          other.premiumSeatCount == this.premiumSeatCount &&
          other.standardSeatCount == this.standardSeatCount &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ClaudeTeamsCompanion extends UpdateCompanion<ClaudeTeam> {
  final Value<int> id;
  final Value<String> guid;
  final Value<String> account;
  final Value<int> seatCount;
  final Value<String> seatEmails;
  final Value<int?> creditCardId;
  final Value<String?> cardNumberOverride;
  final Value<String?> openedOn;
  final Value<int?> domainId;
  final Value<int?> staticIpId;
  final Value<double?> fee;
  final Value<String> currency;
  final Value<String?> expiryDate;
  final Value<String> billingCycle;
  final Value<String> notes;
  final Value<String> status;
  final Value<bool> isJoinedSeat;
  final Value<String> seatInvitedAt;
  final Value<String?> invitedAt;
  final Value<String> notedMemberInvites;
  final Value<String> workspaceName;
  final Value<int> premiumSeatCount;
  final Value<int> standardSeatCount;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ClaudeTeamsCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.account = const Value.absent(),
    this.seatCount = const Value.absent(),
    this.seatEmails = const Value.absent(),
    this.creditCardId = const Value.absent(),
    this.cardNumberOverride = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.domainId = const Value.absent(),
    this.staticIpId = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.isJoinedSeat = const Value.absent(),
    this.seatInvitedAt = const Value.absent(),
    this.invitedAt = const Value.absent(),
    this.notedMemberInvites = const Value.absent(),
    this.workspaceName = const Value.absent(),
    this.premiumSeatCount = const Value.absent(),
    this.standardSeatCount = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ClaudeTeamsCompanion.insert({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    required String account,
    this.seatCount = const Value.absent(),
    this.seatEmails = const Value.absent(),
    this.creditCardId = const Value.absent(),
    this.cardNumberOverride = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.domainId = const Value.absent(),
    this.staticIpId = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.isJoinedSeat = const Value.absent(),
    this.seatInvitedAt = const Value.absent(),
    this.invitedAt = const Value.absent(),
    this.notedMemberInvites = const Value.absent(),
    this.workspaceName = const Value.absent(),
    this.premiumSeatCount = const Value.absent(),
    this.standardSeatCount = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : account = Value(account),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ClaudeTeam> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<String>? account,
    Expression<int>? seatCount,
    Expression<String>? seatEmails,
    Expression<int>? creditCardId,
    Expression<String>? cardNumberOverride,
    Expression<String>? openedOn,
    Expression<int>? domainId,
    Expression<int>? staticIpId,
    Expression<double>? fee,
    Expression<String>? currency,
    Expression<String>? expiryDate,
    Expression<String>? billingCycle,
    Expression<String>? notes,
    Expression<String>? status,
    Expression<bool>? isJoinedSeat,
    Expression<String>? seatInvitedAt,
    Expression<String>? invitedAt,
    Expression<String>? notedMemberInvites,
    Expression<String>? workspaceName,
    Expression<int>? premiumSeatCount,
    Expression<int>? standardSeatCount,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (account != null) 'account': account,
      if (seatCount != null) 'seat_count': seatCount,
      if (seatEmails != null) 'seat_emails': seatEmails,
      if (creditCardId != null) 'credit_card_id': creditCardId,
      if (cardNumberOverride != null)
        'card_number_override': cardNumberOverride,
      if (openedOn != null) 'opened_on': openedOn,
      if (domainId != null) 'domain_id': domainId,
      if (staticIpId != null) 'static_ip_id': staticIpId,
      if (fee != null) 'fee': fee,
      if (currency != null) 'currency': currency,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (billingCycle != null) 'billing_cycle': billingCycle,
      if (notes != null) 'notes': notes,
      if (status != null) 'status': status,
      if (isJoinedSeat != null) 'is_joined_seat': isJoinedSeat,
      if (seatInvitedAt != null) 'seat_invited_at': seatInvitedAt,
      if (invitedAt != null) 'invited_at': invitedAt,
      if (notedMemberInvites != null)
        'noted_member_invites': notedMemberInvites,
      if (workspaceName != null) 'workspace_name': workspaceName,
      if (premiumSeatCount != null) 'premium_seat_count': premiumSeatCount,
      if (standardSeatCount != null) 'standard_seat_count': standardSeatCount,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ClaudeTeamsCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<String>? account,
    Value<int>? seatCount,
    Value<String>? seatEmails,
    Value<int?>? creditCardId,
    Value<String?>? cardNumberOverride,
    Value<String?>? openedOn,
    Value<int?>? domainId,
    Value<int?>? staticIpId,
    Value<double?>? fee,
    Value<String>? currency,
    Value<String?>? expiryDate,
    Value<String>? billingCycle,
    Value<String>? notes,
    Value<String>? status,
    Value<bool>? isJoinedSeat,
    Value<String>? seatInvitedAt,
    Value<String?>? invitedAt,
    Value<String>? notedMemberInvites,
    Value<String>? workspaceName,
    Value<int>? premiumSeatCount,
    Value<int>? standardSeatCount,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ClaudeTeamsCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      account: account ?? this.account,
      seatCount: seatCount ?? this.seatCount,
      seatEmails: seatEmails ?? this.seatEmails,
      creditCardId: creditCardId ?? this.creditCardId,
      cardNumberOverride: cardNumberOverride ?? this.cardNumberOverride,
      openedOn: openedOn ?? this.openedOn,
      domainId: domainId ?? this.domainId,
      staticIpId: staticIpId ?? this.staticIpId,
      fee: fee ?? this.fee,
      currency: currency ?? this.currency,
      expiryDate: expiryDate ?? this.expiryDate,
      billingCycle: billingCycle ?? this.billingCycle,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      isJoinedSeat: isJoinedSeat ?? this.isJoinedSeat,
      seatInvitedAt: seatInvitedAt ?? this.seatInvitedAt,
      invitedAt: invitedAt ?? this.invitedAt,
      notedMemberInvites: notedMemberInvites ?? this.notedMemberInvites,
      workspaceName: workspaceName ?? this.workspaceName,
      premiumSeatCount: premiumSeatCount ?? this.premiumSeatCount,
      standardSeatCount: standardSeatCount ?? this.standardSeatCount,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (seatCount.present) {
      map['seat_count'] = Variable<int>(seatCount.value);
    }
    if (seatEmails.present) {
      map['seat_emails'] = Variable<String>(seatEmails.value);
    }
    if (creditCardId.present) {
      map['credit_card_id'] = Variable<int>(creditCardId.value);
    }
    if (cardNumberOverride.present) {
      map['card_number_override'] = Variable<String>(cardNumberOverride.value);
    }
    if (openedOn.present) {
      map['opened_on'] = Variable<String>(openedOn.value);
    }
    if (domainId.present) {
      map['domain_id'] = Variable<int>(domainId.value);
    }
    if (staticIpId.present) {
      map['static_ip_id'] = Variable<int>(staticIpId.value);
    }
    if (fee.present) {
      map['fee'] = Variable<double>(fee.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (billingCycle.present) {
      map['billing_cycle'] = Variable<String>(billingCycle.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isJoinedSeat.present) {
      map['is_joined_seat'] = Variable<bool>(isJoinedSeat.value);
    }
    if (seatInvitedAt.present) {
      map['seat_invited_at'] = Variable<String>(seatInvitedAt.value);
    }
    if (invitedAt.present) {
      map['invited_at'] = Variable<String>(invitedAt.value);
    }
    if (notedMemberInvites.present) {
      map['noted_member_invites'] = Variable<String>(notedMemberInvites.value);
    }
    if (workspaceName.present) {
      map['workspace_name'] = Variable<String>(workspaceName.value);
    }
    if (premiumSeatCount.present) {
      map['premium_seat_count'] = Variable<int>(premiumSeatCount.value);
    }
    if (standardSeatCount.present) {
      map['standard_seat_count'] = Variable<int>(standardSeatCount.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClaudeTeamsCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('account: $account, ')
          ..write('seatCount: $seatCount, ')
          ..write('seatEmails: $seatEmails, ')
          ..write('creditCardId: $creditCardId, ')
          ..write('cardNumberOverride: $cardNumberOverride, ')
          ..write('openedOn: $openedOn, ')
          ..write('domainId: $domainId, ')
          ..write('staticIpId: $staticIpId, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('isJoinedSeat: $isJoinedSeat, ')
          ..write('seatInvitedAt: $seatInvitedAt, ')
          ..write('invitedAt: $invitedAt, ')
          ..write('notedMemberInvites: $notedMemberInvites, ')
          ..write('workspaceName: $workspaceName, ')
          ..write('premiumSeatCount: $premiumSeatCount, ')
          ..write('standardSeatCount: $standardSeatCount, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, Subscription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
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
  static const VerificationMeta _accountMeta = const VerificationMeta(
    'account',
  );
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _creditCardIdMeta = const VerificationMeta(
    'creditCardId',
  );
  @override
  late final GeneratedColumn<int> creditCardId = GeneratedColumn<int>(
    'credit_card_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
    'fee',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('USD'),
  );
  static const VerificationMeta _billingCycleMeta = const VerificationMeta(
    'billingCycle',
  );
  @override
  late final GeneratedColumn<String> billingCycle = GeneratedColumn<String>(
    'billing_cycle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('monthly'),
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    name,
    account,
    creditCardId,
    fee,
    currency,
    billingCycle,
    expiryDate,
    notes,
    status,
    isDemo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subscription> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('account')) {
      context.handle(
        _accountMeta,
        account.isAcceptableOrUnknown(data['account']!, _accountMeta),
      );
    }
    if (data.containsKey('credit_card_id')) {
      context.handle(
        _creditCardIdMeta,
        creditCardId.isAcceptableOrUnknown(
          data['credit_card_id']!,
          _creditCardIdMeta,
        ),
      );
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('billing_cycle')) {
      context.handle(
        _billingCycleMeta,
        billingCycle.isAcceptableOrUnknown(
          data['billing_cycle']!,
          _billingCycleMeta,
        ),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Subscription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subscription(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      )!,
      creditCardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_card_id'],
      ),
      fee: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fee'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      billingCycle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_cycle'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }
}

class Subscription extends DataClass implements Insertable<Subscription> {
  final int id;
  final String guid;
  final String name;
  final String account;
  final int? creditCardId;
  final double? fee;
  final String currency;
  final String billingCycle;
  final String? expiryDate;
  final String notes;
  final String status;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Subscription({
    required this.id,
    required this.guid,
    required this.name,
    required this.account,
    this.creditCardId,
    this.fee,
    required this.currency,
    required this.billingCycle,
    this.expiryDate,
    required this.notes,
    required this.status,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['name'] = Variable<String>(name);
    map['account'] = Variable<String>(account);
    if (!nullToAbsent || creditCardId != null) {
      map['credit_card_id'] = Variable<int>(creditCardId);
    }
    if (!nullToAbsent || fee != null) {
      map['fee'] = Variable<double>(fee);
    }
    map['currency'] = Variable<String>(currency);
    map['billing_cycle'] = Variable<String>(billingCycle);
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    map['notes'] = Variable<String>(notes);
    map['status'] = Variable<String>(status);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      guid: Value(guid),
      name: Value(name),
      account: Value(account),
      creditCardId: creditCardId == null && nullToAbsent
          ? const Value.absent()
          : Value(creditCardId),
      fee: fee == null && nullToAbsent ? const Value.absent() : Value(fee),
      currency: Value(currency),
      billingCycle: Value(billingCycle),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      notes: Value(notes),
      status: Value(status),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Subscription.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subscription(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      name: serializer.fromJson<String>(json['name']),
      account: serializer.fromJson<String>(json['account']),
      creditCardId: serializer.fromJson<int?>(json['creditCardId']),
      fee: serializer.fromJson<double?>(json['fee']),
      currency: serializer.fromJson<String>(json['currency']),
      billingCycle: serializer.fromJson<String>(json['billingCycle']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      notes: serializer.fromJson<String>(json['notes']),
      status: serializer.fromJson<String>(json['status']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'name': serializer.toJson<String>(name),
      'account': serializer.toJson<String>(account),
      'creditCardId': serializer.toJson<int?>(creditCardId),
      'fee': serializer.toJson<double?>(fee),
      'currency': serializer.toJson<String>(currency),
      'billingCycle': serializer.toJson<String>(billingCycle),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'notes': serializer.toJson<String>(notes),
      'status': serializer.toJson<String>(status),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Subscription copyWith({
    int? id,
    String? guid,
    String? name,
    String? account,
    Value<int?> creditCardId = const Value.absent(),
    Value<double?> fee = const Value.absent(),
    String? currency,
    String? billingCycle,
    Value<String?> expiryDate = const Value.absent(),
    String? notes,
    String? status,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Subscription(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    name: name ?? this.name,
    account: account ?? this.account,
    creditCardId: creditCardId.present ? creditCardId.value : this.creditCardId,
    fee: fee.present ? fee.value : this.fee,
    currency: currency ?? this.currency,
    billingCycle: billingCycle ?? this.billingCycle,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Subscription copyWithCompanion(SubscriptionsCompanion data) {
    return Subscription(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      name: data.name.present ? data.name.value : this.name,
      account: data.account.present ? data.account.value : this.account,
      creditCardId: data.creditCardId.present
          ? data.creditCardId.value
          : this.creditCardId,
      fee: data.fee.present ? data.fee.value : this.fee,
      currency: data.currency.present ? data.currency.value : this.currency,
      billingCycle: data.billingCycle.present
          ? data.billingCycle.value
          : this.billingCycle,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      status: data.status.present ? data.status.value : this.status,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subscription(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('name: $name, ')
          ..write('account: $account, ')
          ..write('creditCardId: $creditCardId, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guid,
    name,
    account,
    creditCardId,
    fee,
    currency,
    billingCycle,
    expiryDate,
    notes,
    status,
    isDemo,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subscription &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.name == this.name &&
          other.account == this.account &&
          other.creditCardId == this.creditCardId &&
          other.fee == this.fee &&
          other.currency == this.currency &&
          other.billingCycle == this.billingCycle &&
          other.expiryDate == this.expiryDate &&
          other.notes == this.notes &&
          other.status == this.status &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SubscriptionsCompanion extends UpdateCompanion<Subscription> {
  final Value<int> id;
  final Value<String> guid;
  final Value<String> name;
  final Value<String> account;
  final Value<int?> creditCardId;
  final Value<double?> fee;
  final Value<String> currency;
  final Value<String> billingCycle;
  final Value<String?> expiryDate;
  final Value<String> notes;
  final Value<String> status;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.name = const Value.absent(),
    this.account = const Value.absent(),
    this.creditCardId = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    required String name,
    this.account = const Value.absent(),
    this.creditCardId = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Subscription> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<String>? name,
    Expression<String>? account,
    Expression<int>? creditCardId,
    Expression<double>? fee,
    Expression<String>? currency,
    Expression<String>? billingCycle,
    Expression<String>? expiryDate,
    Expression<String>? notes,
    Expression<String>? status,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (name != null) 'name': name,
      if (account != null) 'account': account,
      if (creditCardId != null) 'credit_card_id': creditCardId,
      if (fee != null) 'fee': fee,
      if (currency != null) 'currency': currency,
      if (billingCycle != null) 'billing_cycle': billingCycle,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (notes != null) 'notes': notes,
      if (status != null) 'status': status,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<String>? name,
    Value<String>? account,
    Value<int?>? creditCardId,
    Value<double?>? fee,
    Value<String>? currency,
    Value<String>? billingCycle,
    Value<String?>? expiryDate,
    Value<String>? notes,
    Value<String>? status,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      name: name ?? this.name,
      account: account ?? this.account,
      creditCardId: creditCardId ?? this.creditCardId,
      fee: fee ?? this.fee,
      currency: currency ?? this.currency,
      billingCycle: billingCycle ?? this.billingCycle,
      expiryDate: expiryDate ?? this.expiryDate,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (creditCardId.present) {
      map['credit_card_id'] = Variable<int>(creditCardId.value);
    }
    if (fee.present) {
      map['fee'] = Variable<double>(fee.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (billingCycle.present) {
      map['billing_cycle'] = Variable<String>(billingCycle.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('name: $name, ')
          ..write('account: $account, ')
          ..write('creditCardId: $creditCardId, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LedgerEntriesTable extends LedgerEntries
    with TableInfo<$LedgerEntriesTable, LedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('USD'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _linkedTypeMeta = const VerificationMeta(
    'linkedType',
  );
  @override
  late final GeneratedColumn<String> linkedType = GeneratedColumn<String>(
    'linked_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedIdMeta = const VerificationMeta(
    'linkedId',
  );
  @override
  late final GeneratedColumn<int> linkedId = GeneratedColumn<int>(
    'linked_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _autoGeneratedMeta = const VerificationMeta(
    'autoGenerated',
  );
  @override
  late final GeneratedColumn<bool> autoGenerated = GeneratedColumn<bool>(
    'auto_generated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_generated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cadenceMeta = const VerificationMeta(
    'cadence',
  );
  @override
  late final GeneratedColumn<String> cadence = GeneratedColumn<String>(
    'cadence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('recurring'),
  );
  static const VerificationMeta _isEstimateMeta = const VerificationMeta(
    'isEstimate',
  );
  @override
  late final GeneratedColumn<bool> isEstimate = GeneratedColumn<bool>(
    'is_estimate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_estimate" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    type,
    amount,
    currency,
    date,
    category,
    linkedType,
    linkedId,
    notes,
    autoGenerated,
    cadence,
    isEstimate,
    isDemo,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('linked_type')) {
      context.handle(
        _linkedTypeMeta,
        linkedType.isAcceptableOrUnknown(data['linked_type']!, _linkedTypeMeta),
      );
    }
    if (data.containsKey('linked_id')) {
      context.handle(
        _linkedIdMeta,
        linkedId.isAcceptableOrUnknown(data['linked_id']!, _linkedIdMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('auto_generated')) {
      context.handle(
        _autoGeneratedMeta,
        autoGenerated.isAcceptableOrUnknown(
          data['auto_generated']!,
          _autoGeneratedMeta,
        ),
      );
    }
    if (data.containsKey('cadence')) {
      context.handle(
        _cadenceMeta,
        cadence.isAcceptableOrUnknown(data['cadence']!, _cadenceMeta),
      );
    }
    if (data.containsKey('is_estimate')) {
      context.handle(
        _isEstimateMeta,
        isEstimate.isAcceptableOrUnknown(data['is_estimate']!, _isEstimateMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      linkedType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_type'],
      ),
      linkedId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      autoGenerated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_generated'],
      )!,
      cadence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cadence'],
      )!,
      isEstimate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_estimate'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LedgerEntriesTable createAlias(String alias) {
    return $LedgerEntriesTable(attachedDatabase, alias);
  }
}

class LedgerEntry extends DataClass implements Insertable<LedgerEntry> {
  final int id;
  final String guid;
  final String type;
  final double amount;
  final String currency;
  final String date;
  final String category;
  final String? linkedType;
  final int? linkedId;
  final String notes;
  final bool autoGenerated;

  /// recurring / oneOff
  final String cadence;

  /// 估算不计入盈亏正账。
  final bool isEstimate;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LedgerEntry({
    required this.id,
    required this.guid,
    required this.type,
    required this.amount,
    required this.currency,
    required this.date,
    required this.category,
    this.linkedType,
    this.linkedId,
    required this.notes,
    required this.autoGenerated,
    required this.cadence,
    required this.isEstimate,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    map['currency'] = Variable<String>(currency);
    map['date'] = Variable<String>(date);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || linkedType != null) {
      map['linked_type'] = Variable<String>(linkedType);
    }
    if (!nullToAbsent || linkedId != null) {
      map['linked_id'] = Variable<int>(linkedId);
    }
    map['notes'] = Variable<String>(notes);
    map['auto_generated'] = Variable<bool>(autoGenerated);
    map['cadence'] = Variable<String>(cadence);
    map['is_estimate'] = Variable<bool>(isEstimate);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LedgerEntriesCompanion toCompanion(bool nullToAbsent) {
    return LedgerEntriesCompanion(
      id: Value(id),
      guid: Value(guid),
      type: Value(type),
      amount: Value(amount),
      currency: Value(currency),
      date: Value(date),
      category: Value(category),
      linkedType: linkedType == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedType),
      linkedId: linkedId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedId),
      notes: Value(notes),
      autoGenerated: Value(autoGenerated),
      cadence: Value(cadence),
      isEstimate: Value(isEstimate),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LedgerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerEntry(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      date: serializer.fromJson<String>(json['date']),
      category: serializer.fromJson<String>(json['category']),
      linkedType: serializer.fromJson<String?>(json['linkedType']),
      linkedId: serializer.fromJson<int?>(json['linkedId']),
      notes: serializer.fromJson<String>(json['notes']),
      autoGenerated: serializer.fromJson<bool>(json['autoGenerated']),
      cadence: serializer.fromJson<String>(json['cadence']),
      isEstimate: serializer.fromJson<bool>(json['isEstimate']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'currency': serializer.toJson<String>(currency),
      'date': serializer.toJson<String>(date),
      'category': serializer.toJson<String>(category),
      'linkedType': serializer.toJson<String?>(linkedType),
      'linkedId': serializer.toJson<int?>(linkedId),
      'notes': serializer.toJson<String>(notes),
      'autoGenerated': serializer.toJson<bool>(autoGenerated),
      'cadence': serializer.toJson<String>(cadence),
      'isEstimate': serializer.toJson<bool>(isEstimate),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LedgerEntry copyWith({
    int? id,
    String? guid,
    String? type,
    double? amount,
    String? currency,
    String? date,
    String? category,
    Value<String?> linkedType = const Value.absent(),
    Value<int?> linkedId = const Value.absent(),
    String? notes,
    bool? autoGenerated,
    String? cadence,
    bool? isEstimate,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LedgerEntry(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    date: date ?? this.date,
    category: category ?? this.category,
    linkedType: linkedType.present ? linkedType.value : this.linkedType,
    linkedId: linkedId.present ? linkedId.value : this.linkedId,
    notes: notes ?? this.notes,
    autoGenerated: autoGenerated ?? this.autoGenerated,
    cadence: cadence ?? this.cadence,
    isEstimate: isEstimate ?? this.isEstimate,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LedgerEntry copyWithCompanion(LedgerEntriesCompanion data) {
    return LedgerEntry(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      date: data.date.present ? data.date.value : this.date,
      category: data.category.present ? data.category.value : this.category,
      linkedType: data.linkedType.present
          ? data.linkedType.value
          : this.linkedType,
      linkedId: data.linkedId.present ? data.linkedId.value : this.linkedId,
      notes: data.notes.present ? data.notes.value : this.notes,
      autoGenerated: data.autoGenerated.present
          ? data.autoGenerated.value
          : this.autoGenerated,
      cadence: data.cadence.present ? data.cadence.value : this.cadence,
      isEstimate: data.isEstimate.present
          ? data.isEstimate.value
          : this.isEstimate,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntry(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('linkedType: $linkedType, ')
          ..write('linkedId: $linkedId, ')
          ..write('notes: $notes, ')
          ..write('autoGenerated: $autoGenerated, ')
          ..write('cadence: $cadence, ')
          ..write('isEstimate: $isEstimate, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guid,
    type,
    amount,
    currency,
    date,
    category,
    linkedType,
    linkedId,
    notes,
    autoGenerated,
    cadence,
    isEstimate,
    isDemo,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerEntry &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.date == this.date &&
          other.category == this.category &&
          other.linkedType == this.linkedType &&
          other.linkedId == this.linkedId &&
          other.notes == this.notes &&
          other.autoGenerated == this.autoGenerated &&
          other.cadence == this.cadence &&
          other.isEstimate == this.isEstimate &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LedgerEntriesCompanion extends UpdateCompanion<LedgerEntry> {
  final Value<int> id;
  final Value<String> guid;
  final Value<String> type;
  final Value<double> amount;
  final Value<String> currency;
  final Value<String> date;
  final Value<String> category;
  final Value<String?> linkedType;
  final Value<int?> linkedId;
  final Value<String> notes;
  final Value<bool> autoGenerated;
  final Value<String> cadence;
  final Value<bool> isEstimate;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const LedgerEntriesCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.date = const Value.absent(),
    this.category = const Value.absent(),
    this.linkedType = const Value.absent(),
    this.linkedId = const Value.absent(),
    this.notes = const Value.absent(),
    this.autoGenerated = const Value.absent(),
    this.cadence = const Value.absent(),
    this.isEstimate = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LedgerEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    required String type,
    required double amount,
    this.currency = const Value.absent(),
    required String date,
    this.category = const Value.absent(),
    this.linkedType = const Value.absent(),
    this.linkedId = const Value.absent(),
    this.notes = const Value.absent(),
    this.autoGenerated = const Value.absent(),
    this.cadence = const Value.absent(),
    this.isEstimate = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : type = Value(type),
       amount = Value(amount),
       date = Value(date),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LedgerEntry> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<String>? currency,
    Expression<String>? date,
    Expression<String>? category,
    Expression<String>? linkedType,
    Expression<int>? linkedId,
    Expression<String>? notes,
    Expression<bool>? autoGenerated,
    Expression<String>? cadence,
    Expression<bool>? isEstimate,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (date != null) 'date': date,
      if (category != null) 'category': category,
      if (linkedType != null) 'linked_type': linkedType,
      if (linkedId != null) 'linked_id': linkedId,
      if (notes != null) 'notes': notes,
      if (autoGenerated != null) 'auto_generated': autoGenerated,
      if (cadence != null) 'cadence': cadence,
      if (isEstimate != null) 'is_estimate': isEstimate,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LedgerEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<String>? type,
    Value<double>? amount,
    Value<String>? currency,
    Value<String>? date,
    Value<String>? category,
    Value<String?>? linkedType,
    Value<int?>? linkedId,
    Value<String>? notes,
    Value<bool>? autoGenerated,
    Value<String>? cadence,
    Value<bool>? isEstimate,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return LedgerEntriesCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      category: category ?? this.category,
      linkedType: linkedType ?? this.linkedType,
      linkedId: linkedId ?? this.linkedId,
      notes: notes ?? this.notes,
      autoGenerated: autoGenerated ?? this.autoGenerated,
      cadence: cadence ?? this.cadence,
      isEstimate: isEstimate ?? this.isEstimate,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (linkedType.present) {
      map['linked_type'] = Variable<String>(linkedType.value);
    }
    if (linkedId.present) {
      map['linked_id'] = Variable<int>(linkedId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (autoGenerated.present) {
      map['auto_generated'] = Variable<bool>(autoGenerated.value);
    }
    if (cadence.present) {
      map['cadence'] = Variable<String>(cadence.value);
    }
    if (isEstimate.present) {
      map['is_estimate'] = Variable<bool>(isEstimate.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntriesCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('linkedType: $linkedType, ')
          ..write('linkedId: $linkedId, ')
          ..write('notes: $notes, ')
          ..write('autoGenerated: $autoGenerated, ')
          ..write('cadence: $cadence, ')
          ..write('isEstimate: $isEstimate, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LedgerCategoriesTableTable extends LedgerCategoriesTable
    with TableInfo<$LedgerCategoriesTableTable, LedgerCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerCategoriesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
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
  static const VerificationMeta _appliesToMeta = const VerificationMeta(
    'appliesTo',
  );
  @override
  late final GeneratedColumn<String> appliesTo = GeneratedColumn<String>(
    'applies_to',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('both'),
  );
  static const VerificationMeta _isPresetMeta = const VerificationMeta(
    'isPreset',
  );
  @override
  late final GeneratedColumn<bool> isPreset = GeneratedColumn<bool>(
    'is_preset',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_preset" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDisabledMeta = const VerificationMeta(
    'isDisabled',
  );
  @override
  late final GeneratedColumn<bool> isDisabled = GeneratedColumn<bool>(
    'is_disabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_disabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    name,
    appliesTo,
    isPreset,
    isDisabled,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('applies_to')) {
      context.handle(
        _appliesToMeta,
        appliesTo.isAcceptableOrUnknown(data['applies_to']!, _appliesToMeta),
      );
    }
    if (data.containsKey('is_preset')) {
      context.handle(
        _isPresetMeta,
        isPreset.isAcceptableOrUnknown(data['is_preset']!, _isPresetMeta),
      );
    }
    if (data.containsKey('is_disabled')) {
      context.handle(
        _isDisabledMeta,
        isDisabled.isAcceptableOrUnknown(data['is_disabled']!, _isDisabledMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      appliesTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}applies_to'],
      )!,
      isPreset: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_preset'],
      )!,
      isDisabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_disabled'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LedgerCategoriesTableTable createAlias(String alias) {
    return $LedgerCategoriesTableTable(attachedDatabase, alias);
  }
}

class LedgerCategory extends DataClass implements Insertable<LedgerCategory> {
  final int id;
  final String guid;
  final String name;

  /// expense / income / both
  final String appliesTo;
  final bool isPreset;
  final bool isDisabled;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LedgerCategory({
    required this.id,
    required this.guid,
    required this.name,
    required this.appliesTo,
    required this.isPreset,
    required this.isDisabled,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['name'] = Variable<String>(name);
    map['applies_to'] = Variable<String>(appliesTo);
    map['is_preset'] = Variable<bool>(isPreset);
    map['is_disabled'] = Variable<bool>(isDisabled);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LedgerCategoriesTableCompanion toCompanion(bool nullToAbsent) {
    return LedgerCategoriesTableCompanion(
      id: Value(id),
      guid: Value(guid),
      name: Value(name),
      appliesTo: Value(appliesTo),
      isPreset: Value(isPreset),
      isDisabled: Value(isDisabled),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LedgerCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerCategory(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      name: serializer.fromJson<String>(json['name']),
      appliesTo: serializer.fromJson<String>(json['appliesTo']),
      isPreset: serializer.fromJson<bool>(json['isPreset']),
      isDisabled: serializer.fromJson<bool>(json['isDisabled']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'name': serializer.toJson<String>(name),
      'appliesTo': serializer.toJson<String>(appliesTo),
      'isPreset': serializer.toJson<bool>(isPreset),
      'isDisabled': serializer.toJson<bool>(isDisabled),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LedgerCategory copyWith({
    int? id,
    String? guid,
    String? name,
    String? appliesTo,
    bool? isPreset,
    bool? isDisabled,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LedgerCategory(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    name: name ?? this.name,
    appliesTo: appliesTo ?? this.appliesTo,
    isPreset: isPreset ?? this.isPreset,
    isDisabled: isDisabled ?? this.isDisabled,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LedgerCategory copyWithCompanion(LedgerCategoriesTableCompanion data) {
    return LedgerCategory(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      name: data.name.present ? data.name.value : this.name,
      appliesTo: data.appliesTo.present ? data.appliesTo.value : this.appliesTo,
      isPreset: data.isPreset.present ? data.isPreset.value : this.isPreset,
      isDisabled: data.isDisabled.present
          ? data.isDisabled.value
          : this.isDisabled,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerCategory(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('name: $name, ')
          ..write('appliesTo: $appliesTo, ')
          ..write('isPreset: $isPreset, ')
          ..write('isDisabled: $isDisabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guid,
    name,
    appliesTo,
    isPreset,
    isDisabled,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerCategory &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.name == this.name &&
          other.appliesTo == this.appliesTo &&
          other.isPreset == this.isPreset &&
          other.isDisabled == this.isDisabled &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LedgerCategoriesTableCompanion extends UpdateCompanion<LedgerCategory> {
  final Value<int> id;
  final Value<String> guid;
  final Value<String> name;
  final Value<String> appliesTo;
  final Value<bool> isPreset;
  final Value<bool> isDisabled;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const LedgerCategoriesTableCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.name = const Value.absent(),
    this.appliesTo = const Value.absent(),
    this.isPreset = const Value.absent(),
    this.isDisabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LedgerCategoriesTableCompanion.insert({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    required String name,
    this.appliesTo = const Value.absent(),
    this.isPreset = const Value.absent(),
    this.isDisabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LedgerCategory> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<String>? name,
    Expression<String>? appliesTo,
    Expression<bool>? isPreset,
    Expression<bool>? isDisabled,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (name != null) 'name': name,
      if (appliesTo != null) 'applies_to': appliesTo,
      if (isPreset != null) 'is_preset': isPreset,
      if (isDisabled != null) 'is_disabled': isDisabled,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LedgerCategoriesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<String>? name,
    Value<String>? appliesTo,
    Value<bool>? isPreset,
    Value<bool>? isDisabled,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return LedgerCategoriesTableCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      name: name ?? this.name,
      appliesTo: appliesTo ?? this.appliesTo,
      isPreset: isPreset ?? this.isPreset,
      isDisabled: isDisabled ?? this.isDisabled,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (appliesTo.present) {
      map['applies_to'] = Variable<String>(appliesTo.value);
    }
    if (isPreset.present) {
      map['is_preset'] = Variable<bool>(isPreset.value);
    }
    if (isDisabled.present) {
      map['is_disabled'] = Variable<bool>(isDisabled.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerCategoriesTableCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('name: $name, ')
          ..write('appliesTo: $appliesTo, ')
          ..write('isPreset: $isPreset, ')
          ..write('isDisabled: $isDisabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncTombstonesTable extends SyncTombstones
    with TableInfo<$SyncTombstonesTable, SyncTombstone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncTombstonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [guid, entityType, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_tombstones';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncTombstone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    } else if (isInserting) {
      context.missing(_guidMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {guid};
  @override
  SyncTombstone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncTombstone(
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      )!,
    );
  }

  @override
  $SyncTombstonesTable createAlias(String alias) {
    return $SyncTombstonesTable(attachedDatabase, alias);
  }
}

class SyncTombstone extends DataClass implements Insertable<SyncTombstone> {
  final String guid;
  final String entityType;
  final DateTime deletedAt;
  const SyncTombstone({
    required this.guid,
    required this.entityType,
    required this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['guid'] = Variable<String>(guid);
    map['entity_type'] = Variable<String>(entityType);
    map['deleted_at'] = Variable<DateTime>(deletedAt);
    return map;
  }

  SyncTombstonesCompanion toCompanion(bool nullToAbsent) {
    return SyncTombstonesCompanion(
      guid: Value(guid),
      entityType: Value(entityType),
      deletedAt: Value(deletedAt),
    );
  }

  factory SyncTombstone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncTombstone(
      guid: serializer.fromJson<String>(json['guid']),
      entityType: serializer.fromJson<String>(json['entityType']),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'guid': serializer.toJson<String>(guid),
      'entityType': serializer.toJson<String>(entityType),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
    };
  }

  SyncTombstone copyWith({
    String? guid,
    String? entityType,
    DateTime? deletedAt,
  }) => SyncTombstone(
    guid: guid ?? this.guid,
    entityType: entityType ?? this.entityType,
    deletedAt: deletedAt ?? this.deletedAt,
  );
  SyncTombstone copyWithCompanion(SyncTombstonesCompanion data) {
    return SyncTombstone(
      guid: data.guid.present ? data.guid.value : this.guid,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncTombstone(')
          ..write('guid: $guid, ')
          ..write('entityType: $entityType, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(guid, entityType, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncTombstone &&
          other.guid == this.guid &&
          other.entityType == this.entityType &&
          other.deletedAt == this.deletedAt);
}

class SyncTombstonesCompanion extends UpdateCompanion<SyncTombstone> {
  final Value<String> guid;
  final Value<String> entityType;
  final Value<DateTime> deletedAt;
  final Value<int> rowid;
  const SyncTombstonesCompanion({
    this.guid = const Value.absent(),
    this.entityType = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncTombstonesCompanion.insert({
    required String guid,
    required String entityType,
    required DateTime deletedAt,
    this.rowid = const Value.absent(),
  }) : guid = Value(guid),
       entityType = Value(entityType),
       deletedAt = Value(deletedAt);
  static Insertable<SyncTombstone> custom({
    Expression<String>? guid,
    Expression<String>? entityType,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (guid != null) 'guid': guid,
      if (entityType != null) 'entity_type': entityType,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncTombstonesCompanion copyWith({
    Value<String>? guid,
    Value<String>? entityType,
    Value<DateTime>? deletedAt,
    Value<int>? rowid,
  }) {
    return SyncTombstonesCompanion(
      guid: guid ?? this.guid,
      entityType: entityType ?? this.entityType,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncTombstonesCompanion(')
          ..write('guid: $guid, ')
          ..write('entityType: $entityType, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CreditCardsTable creditCards = $CreditCardsTable(this);
  late final $ServersTable servers = $ServersTable(this);
  late final $DomainsTable domains = $DomainsTable(this);
  late final $StaticIpsTable staticIps = $StaticIpsTable(this);
  late final $DeployedAppsTable deployedApps = $DeployedAppsTable(this);
  late final $ClaudeTeamsTable claudeTeams = $ClaudeTeamsTable(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $LedgerEntriesTable ledgerEntries = $LedgerEntriesTable(this);
  late final $LedgerCategoriesTableTable ledgerCategoriesTable =
      $LedgerCategoriesTableTable(this);
  late final $SyncTombstonesTable syncTombstones = $SyncTombstonesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    creditCards,
    servers,
    domains,
    staticIps,
    deployedApps,
    claudeTeams,
    subscriptions,
    ledgerEntries,
    ledgerCategoriesTable,
    syncTombstones,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('domains', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'static_ips',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('domains', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'servers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('static_ips', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'domains',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('static_ips', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'servers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deployed_apps', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('claude_teams', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'domains',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('claude_teams', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'static_ips',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('claude_teams', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('subscriptions', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$CreditCardsTableCreateCompanionBuilder =
    CreditCardsCompanion Function({
      Value<int> id,
      Value<String> guid,
      required String nickname,
      required String lastFour,
      Value<String?> fullNumber,
      required String brand,
      Value<int?> expiryMonth,
      Value<int?> expiryYear,
      Value<String> notes,
      Value<bool> isDemo,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$CreditCardsTableUpdateCompanionBuilder =
    CreditCardsCompanion Function({
      Value<int> id,
      Value<String> guid,
      Value<String> nickname,
      Value<String> lastFour,
      Value<String?> fullNumber,
      Value<String> brand,
      Value<int?> expiryMonth,
      Value<int?> expiryYear,
      Value<String> notes,
      Value<bool> isDemo,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$CreditCardsTableReferences
    extends BaseReferences<_$AppDatabase, $CreditCardsTable, CreditCard> {
  $$CreditCardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DomainsTable, List<Domain>> _domainsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.domains,
    aliasName: 'credit_cards__id__domains__credit_card_id',
  );

  $$DomainsTableProcessedTableManager get domainsRefs {
    final manager = $$DomainsTableTableManager(
      $_db,
      $_db.domains,
    ).filter((f) => f.creditCardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_domainsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ClaudeTeamsTable, List<ClaudeTeam>>
  _claudeTeamsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.claudeTeams,
    aliasName: 'credit_cards__id__claude_teams__credit_card_id',
  );

  $$ClaudeTeamsTableProcessedTableManager get claudeTeamsRefs {
    final manager = $$ClaudeTeamsTableTableManager(
      $_db,
      $_db.claudeTeams,
    ).filter((f) => f.creditCardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_claudeTeamsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SubscriptionsTable, List<Subscription>>
  _subscriptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subscriptions,
    aliasName: 'credit_cards__id__subscriptions__credit_card_id',
  );

  $$SubscriptionsTableProcessedTableManager get subscriptionsRefs {
    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.creditCardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_subscriptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CreditCardsTableFilterComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableFilterComposer({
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

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastFour => $composableBuilder(
    column: $table.lastFour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullNumber => $composableBuilder(
    column: $table.fullNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiryMonth => $composableBuilder(
    column: $table.expiryMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiryYear => $composableBuilder(
    column: $table.expiryYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> domainsRefs(
    Expression<bool> Function($$DomainsTableFilterComposer f) f,
  ) {
    final $$DomainsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.creditCardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableFilterComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> claudeTeamsRefs(
    Expression<bool> Function($$ClaudeTeamsTableFilterComposer f) f,
  ) {
    final $$ClaudeTeamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claudeTeams,
      getReferencedColumn: (t) => t.creditCardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaudeTeamsTableFilterComposer(
            $db: $db,
            $table: $db.claudeTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> subscriptionsRefs(
    Expression<bool> Function($$SubscriptionsTableFilterComposer f) f,
  ) {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.creditCardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CreditCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableOrderingComposer({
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

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastFour => $composableBuilder(
    column: $table.lastFour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullNumber => $composableBuilder(
    column: $table.fullNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiryMonth => $composableBuilder(
    column: $table.expiryMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiryYear => $composableBuilder(
    column: $table.expiryYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CreditCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get lastFour =>
      $composableBuilder(column: $table.lastFour, builder: (column) => column);

  GeneratedColumn<String> get fullNumber => $composableBuilder(
    column: $table.fullNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<int> get expiryMonth => $composableBuilder(
    column: $table.expiryMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expiryYear => $composableBuilder(
    column: $table.expiryYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> domainsRefs<T extends Object>(
    Expression<T> Function($$DomainsTableAnnotationComposer a) f,
  ) {
    final $$DomainsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.creditCardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableAnnotationComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> claudeTeamsRefs<T extends Object>(
    Expression<T> Function($$ClaudeTeamsTableAnnotationComposer a) f,
  ) {
    final $$ClaudeTeamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claudeTeams,
      getReferencedColumn: (t) => t.creditCardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaudeTeamsTableAnnotationComposer(
            $db: $db,
            $table: $db.claudeTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> subscriptionsRefs<T extends Object>(
    Expression<T> Function($$SubscriptionsTableAnnotationComposer a) f,
  ) {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.creditCardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CreditCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CreditCardsTable,
          CreditCard,
          $$CreditCardsTableFilterComposer,
          $$CreditCardsTableOrderingComposer,
          $$CreditCardsTableAnnotationComposer,
          $$CreditCardsTableCreateCompanionBuilder,
          $$CreditCardsTableUpdateCompanionBuilder,
          (CreditCard, $$CreditCardsTableReferences),
          CreditCard,
          PrefetchHooks Function({
            bool domainsRefs,
            bool claudeTeamsRefs,
            bool subscriptionsRefs,
          })
        > {
  $$CreditCardsTableTableManager(_$AppDatabase db, $CreditCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String> lastFour = const Value.absent(),
                Value<String?> fullNumber = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<int?> expiryMonth = const Value.absent(),
                Value<int?> expiryYear = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => CreditCardsCompanion(
                id: id,
                guid: guid,
                nickname: nickname,
                lastFour: lastFour,
                fullNumber: fullNumber,
                brand: brand,
                expiryMonth: expiryMonth,
                expiryYear: expiryYear,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                required String nickname,
                required String lastFour,
                Value<String?> fullNumber = const Value.absent(),
                required String brand,
                Value<int?> expiryMonth = const Value.absent(),
                Value<int?> expiryYear = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => CreditCardsCompanion.insert(
                id: id,
                guid: guid,
                nickname: nickname,
                lastFour: lastFour,
                fullNumber: fullNumber,
                brand: brand,
                expiryMonth: expiryMonth,
                expiryYear: expiryYear,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CreditCardsTable, CreditCard>(table),
                  $$CreditCardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                domainsRefs = false,
                claudeTeamsRefs = false,
                subscriptionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (domainsRefs) db.domains,
                    if (claudeTeamsRefs) db.claudeTeams,
                    if (subscriptionsRefs) db.subscriptions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (domainsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCard,
                          $CreditCardsTable,
                          Domain,
                          $DomainsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._domainsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).domainsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'credit_card_id',
                          typedResults: items,
                        ),
                      if (claudeTeamsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCard,
                          $CreditCardsTable,
                          ClaudeTeam,
                          $ClaudeTeamsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._claudeTeamsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).claudeTeamsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'credit_card_id',
                          typedResults: items,
                        ),
                      if (subscriptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCard,
                          $CreditCardsTable,
                          Subscription,
                          $SubscriptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._subscriptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).subscriptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'credit_card_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CreditCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CreditCardsTable,
      CreditCard,
      $$CreditCardsTableFilterComposer,
      $$CreditCardsTableOrderingComposer,
      $$CreditCardsTableAnnotationComposer,
      $$CreditCardsTableCreateCompanionBuilder,
      $$CreditCardsTableUpdateCompanionBuilder,
      (CreditCard, $$CreditCardsTableReferences),
      CreditCard,
      PrefetchHooks Function({
        bool domainsRefs,
        bool claudeTeamsRefs,
        bool subscriptionsRefs,
      })
    >;
typedef $$ServersTableCreateCompanionBuilder = ServersCompanion Function({
  Value<int> id,
  Value<String> guid,
  required String name,
  Value<String> provider,
  Value<String> primaryIp,
  Value<String> region,
  Value<String> specs,
  Value<String?> panelUrl,
  Value<String?> openedOn,
  Value<String?> expiryDate,
  Value<double?> fee,
  Value<String> currency,
  Value<String> billingCycle,
  Value<String> notes,
  Value<bool> isDemo,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$ServersTableUpdateCompanionBuilder = ServersCompanion Function({
  Value<int> id,
  Value<String> guid,
  Value<String> name,
  Value<String> provider,
  Value<String> primaryIp,
  Value<String> region,
  Value<String> specs,
  Value<String?> panelUrl,
  Value<String?> openedOn,
  Value<String?> expiryDate,
  Value<double?> fee,
  Value<String> currency,
  Value<String> billingCycle,
  Value<String> notes,
  Value<bool> isDemo,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$ServersTableReferences
    extends BaseReferences<_$AppDatabase, $ServersTable, Server> {
  $$ServersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StaticIpsTable, List<StaticIp>>
  _staticIpsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.staticIps,
    aliasName: 'servers__id__static_ips__server_id',
  );

  $$StaticIpsTableProcessedTableManager get staticIpsRefs {
    final manager = $$StaticIpsTableTableManager(
      $_db,
      $_db.staticIps,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_staticIpsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DeployedAppsTable, List<DeployedApp>>
  _deployedAppsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.deployedApps,
    aliasName: 'servers__id__deployed_apps__server_id',
  );

  $$DeployedAppsTableProcessedTableManager get deployedAppsRefs {
    final manager = $$DeployedAppsTableTableManager(
      $_db,
      $_db.deployedApps,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_deployedAppsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ServersTableFilterComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableFilterComposer({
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

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryIp => $composableBuilder(
    column: $table.primaryIp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get specs => $composableBuilder(
    column: $table.specs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get panelUrl => $composableBuilder(
    column: $table.panelUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> staticIpsRefs(
    Expression<bool> Function($$StaticIpsTableFilterComposer f) f,
  ) {
    final $$StaticIpsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableFilterComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deployedAppsRefs(
    Expression<bool> Function($$DeployedAppsTableFilterComposer f) f,
  ) {
    final $$DeployedAppsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deployedApps,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeployedAppsTableFilterComposer(
            $db: $db,
            $table: $db.deployedApps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServersTableOrderingComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableOrderingComposer({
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

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryIp => $composableBuilder(
    column: $table.primaryIp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get specs => $composableBuilder(
    column: $table.specs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get panelUrl => $composableBuilder(
    column: $table.panelUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get primaryIp =>
      $composableBuilder(column: $table.primaryIp, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<String> get specs =>
      $composableBuilder(column: $table.specs, builder: (column) => column);

  GeneratedColumn<String> get panelUrl =>
      $composableBuilder(column: $table.panelUrl, builder: (column) => column);

  GeneratedColumn<String> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> staticIpsRefs<T extends Object>(
    Expression<T> Function($$StaticIpsTableAnnotationComposer a) f,
  ) {
    final $$StaticIpsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableAnnotationComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> deployedAppsRefs<T extends Object>(
    Expression<T> Function($$DeployedAppsTableAnnotationComposer a) f,
  ) {
    final $$DeployedAppsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deployedApps,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeployedAppsTableAnnotationComposer(
            $db: $db,
            $table: $db.deployedApps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServersTable,
          Server,
          $$ServersTableFilterComposer,
          $$ServersTableOrderingComposer,
          $$ServersTableAnnotationComposer,
          $$ServersTableCreateCompanionBuilder,
          $$ServersTableUpdateCompanionBuilder,
          (Server, $$ServersTableReferences),
          Server,
          PrefetchHooks Function({bool staticIpsRefs, bool deployedAppsRefs})
        > {
  $$ServersTableTableManager(_$AppDatabase db, $ServersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> primaryIp = const Value.absent(),
                Value<String> region = const Value.absent(),
                Value<String> specs = const Value.absent(),
                Value<String?> panelUrl = const Value.absent(),
                Value<String?> openedOn = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ServersCompanion(
                id: id,
                guid: guid,
                name: name,
                provider: provider,
                primaryIp: primaryIp,
                region: region,
                specs: specs,
                panelUrl: panelUrl,
                openedOn: openedOn,
                expiryDate: expiryDate,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                required String name,
                Value<String> provider = const Value.absent(),
                Value<String> primaryIp = const Value.absent(),
                Value<String> region = const Value.absent(),
                Value<String> specs = const Value.absent(),
                Value<String?> panelUrl = const Value.absent(),
                Value<String?> openedOn = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => ServersCompanion.insert(
                id: id,
                guid: guid,
                name: name,
                provider: provider,
                primaryIp: primaryIp,
                region: region,
                specs: specs,
                panelUrl: panelUrl,
                openedOn: openedOn,
                expiryDate: expiryDate,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServersTable, Server>(table),
                  $$ServersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({staticIpsRefs = false, deployedAppsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (staticIpsRefs) db.staticIps,
                    if (deployedAppsRefs) db.deployedApps,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (staticIpsRefs)
                        await $_getPrefetchedDataByColumns<
                          Server,
                          $ServersTable,
                          StaticIp,
                          $StaticIpsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServersTableReferences
                              ._staticIpsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServersTableReferences(
                                db,
                                table,
                                p0,
                              ).staticIpsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'server_id',
                          typedResults: items,
                        ),
                      if (deployedAppsRefs)
                        await $_getPrefetchedDataByColumns<
                          Server,
                          $ServersTable,
                          DeployedApp,
                          $DeployedAppsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServersTableReferences
                              ._deployedAppsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServersTableReferences(
                                db,
                                table,
                                p0,
                              ).deployedAppsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'server_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ServersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServersTable,
      Server,
      $$ServersTableFilterComposer,
      $$ServersTableOrderingComposer,
      $$ServersTableAnnotationComposer,
      $$ServersTableCreateCompanionBuilder,
      $$ServersTableUpdateCompanionBuilder,
      (Server, $$ServersTableReferences),
      Server,
      PrefetchHooks Function({bool staticIpsRefs, bool deployedAppsRefs})
    >;
typedef $$DomainsTableCreateCompanionBuilder = DomainsCompanion Function({
  Value<int> id,
  Value<String> guid,
  required String name,
  Value<String> registrar,
  Value<String?> openedOn,
  Value<String?> expiryDate,
  Value<double?> fee,
  Value<String> currency,
  Value<String> billingCycle,
  Value<int?> creditCardId,
  Value<int?> staticIpId,
  Value<String> nameservers,
  Value<String?> mailInboxUrl,
  Value<String> mailboxEmails,
  Value<String> mailNotes,
  Value<String> registryStatus,
  Value<String> mailboxInvites,
  Value<String> notes,
  Value<bool> isDemo,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$DomainsTableUpdateCompanionBuilder = DomainsCompanion Function({
  Value<int> id,
  Value<String> guid,
  Value<String> name,
  Value<String> registrar,
  Value<String?> openedOn,
  Value<String?> expiryDate,
  Value<double?> fee,
  Value<String> currency,
  Value<String> billingCycle,
  Value<int?> creditCardId,
  Value<int?> staticIpId,
  Value<String> nameservers,
  Value<String?> mailInboxUrl,
  Value<String> mailboxEmails,
  Value<String> mailNotes,
  Value<String> registryStatus,
  Value<String> mailboxInvites,
  Value<String> notes,
  Value<bool> isDemo,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$DomainsTableReferences
    extends BaseReferences<_$AppDatabase, $DomainsTable, Domain> {
  $$DomainsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CreditCardsTable _creditCardIdTable(_$AppDatabase db) =>
      db.creditCards.createAlias('domains__credit_card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager? get creditCardId {
    final $_column = $_itemColumn<int>('credit_card_id');
    if ($_column == null) return null;
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_creditCardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StaticIpsTable _staticIpIdTable(_$AppDatabase db) =>
      db.staticIps.createAlias('domains__static_ip_id__static_ips__id');

  $$StaticIpsTableProcessedTableManager? get staticIpId {
    final $_column = $_itemColumn<int>('static_ip_id');
    if ($_column == null) return null;
    final manager = $$StaticIpsTableTableManager(
      $_db,
      $_db.staticIps,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_staticIpIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StaticIpsTable, List<StaticIp>>
  _staticIpsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.staticIps,
    aliasName: 'domains__id__static_ips__domain_id',
  );

  $$StaticIpsTableProcessedTableManager get staticIpsRefs {
    final manager = $$StaticIpsTableTableManager(
      $_db,
      $_db.staticIps,
    ).filter((f) => f.domainId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_staticIpsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ClaudeTeamsTable, List<ClaudeTeam>>
  _claudeTeamsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.claudeTeams,
    aliasName: 'domains__id__claude_teams__domain_id',
  );

  $$ClaudeTeamsTableProcessedTableManager get claudeTeamsRefs {
    final manager = $$ClaudeTeamsTableTableManager(
      $_db,
      $_db.claudeTeams,
    ).filter((f) => f.domainId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_claudeTeamsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DomainsTableFilterComposer
    extends Composer<_$AppDatabase, $DomainsTable> {
  $$DomainsTableFilterComposer({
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

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registrar => $composableBuilder(
    column: $table.registrar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameservers => $composableBuilder(
    column: $table.nameservers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mailInboxUrl => $composableBuilder(
    column: $table.mailInboxUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mailboxEmails => $composableBuilder(
    column: $table.mailboxEmails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mailNotes => $composableBuilder(
    column: $table.mailNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registryStatus => $composableBuilder(
    column: $table.registryStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mailboxInvites => $composableBuilder(
    column: $table.mailboxInvites,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditCardsTableFilterComposer get creditCardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaticIpsTableFilterComposer get staticIpId {
    final $$StaticIpsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.staticIpId,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableFilterComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> staticIpsRefs(
    Expression<bool> Function($$StaticIpsTableFilterComposer f) f,
  ) {
    final $$StaticIpsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.domainId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableFilterComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> claudeTeamsRefs(
    Expression<bool> Function($$ClaudeTeamsTableFilterComposer f) f,
  ) {
    final $$ClaudeTeamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claudeTeams,
      getReferencedColumn: (t) => t.domainId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaudeTeamsTableFilterComposer(
            $db: $db,
            $table: $db.claudeTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DomainsTableOrderingComposer
    extends Composer<_$AppDatabase, $DomainsTable> {
  $$DomainsTableOrderingComposer({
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

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registrar => $composableBuilder(
    column: $table.registrar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameservers => $composableBuilder(
    column: $table.nameservers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mailInboxUrl => $composableBuilder(
    column: $table.mailInboxUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mailboxEmails => $composableBuilder(
    column: $table.mailboxEmails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mailNotes => $composableBuilder(
    column: $table.mailNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registryStatus => $composableBuilder(
    column: $table.registryStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mailboxInvites => $composableBuilder(
    column: $table.mailboxInvites,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditCardsTableOrderingComposer get creditCardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaticIpsTableOrderingComposer get staticIpId {
    final $$StaticIpsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.staticIpId,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableOrderingComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DomainsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DomainsTable> {
  $$DomainsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get registrar =>
      $composableBuilder(column: $table.registrar, builder: (column) => column);

  GeneratedColumn<String> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameservers => $composableBuilder(
    column: $table.nameservers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mailInboxUrl => $composableBuilder(
    column: $table.mailInboxUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mailboxEmails => $composableBuilder(
    column: $table.mailboxEmails,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mailNotes =>
      $composableBuilder(column: $table.mailNotes, builder: (column) => column);

  GeneratedColumn<String> get registryStatus => $composableBuilder(
    column: $table.registryStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mailboxInvites => $composableBuilder(
    column: $table.mailboxInvites,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CreditCardsTableAnnotationComposer get creditCardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaticIpsTableAnnotationComposer get staticIpId {
    final $$StaticIpsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.staticIpId,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableAnnotationComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> staticIpsRefs<T extends Object>(
    Expression<T> Function($$StaticIpsTableAnnotationComposer a) f,
  ) {
    final $$StaticIpsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.domainId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableAnnotationComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> claudeTeamsRefs<T extends Object>(
    Expression<T> Function($$ClaudeTeamsTableAnnotationComposer a) f,
  ) {
    final $$ClaudeTeamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claudeTeams,
      getReferencedColumn: (t) => t.domainId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaudeTeamsTableAnnotationComposer(
            $db: $db,
            $table: $db.claudeTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DomainsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DomainsTable,
          Domain,
          $$DomainsTableFilterComposer,
          $$DomainsTableOrderingComposer,
          $$DomainsTableAnnotationComposer,
          $$DomainsTableCreateCompanionBuilder,
          $$DomainsTableUpdateCompanionBuilder,
          (Domain, $$DomainsTableReferences),
          Domain,
          PrefetchHooks Function({
            bool creditCardId,
            bool staticIpId,
            bool staticIpsRefs,
            bool claudeTeamsRefs,
          })
        > {
  $$DomainsTableTableManager(_$AppDatabase db, $DomainsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DomainsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DomainsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DomainsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> registrar = const Value.absent(),
                Value<String?> openedOn = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<int?> creditCardId = const Value.absent(),
                Value<int?> staticIpId = const Value.absent(),
                Value<String> nameservers = const Value.absent(),
                Value<String?> mailInboxUrl = const Value.absent(),
                Value<String> mailboxEmails = const Value.absent(),
                Value<String> mailNotes = const Value.absent(),
                Value<String> registryStatus = const Value.absent(),
                Value<String> mailboxInvites = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DomainsCompanion(
                id: id,
                guid: guid,
                name: name,
                registrar: registrar,
                openedOn: openedOn,
                expiryDate: expiryDate,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                creditCardId: creditCardId,
                staticIpId: staticIpId,
                nameservers: nameservers,
                mailInboxUrl: mailInboxUrl,
                mailboxEmails: mailboxEmails,
                mailNotes: mailNotes,
                registryStatus: registryStatus,
                mailboxInvites: mailboxInvites,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                required String name,
                Value<String> registrar = const Value.absent(),
                Value<String?> openedOn = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<int?> creditCardId = const Value.absent(),
                Value<int?> staticIpId = const Value.absent(),
                Value<String> nameservers = const Value.absent(),
                Value<String?> mailInboxUrl = const Value.absent(),
                Value<String> mailboxEmails = const Value.absent(),
                Value<String> mailNotes = const Value.absent(),
                Value<String> registryStatus = const Value.absent(),
                Value<String> mailboxInvites = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => DomainsCompanion.insert(
                id: id,
                guid: guid,
                name: name,
                registrar: registrar,
                openedOn: openedOn,
                expiryDate: expiryDate,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                creditCardId: creditCardId,
                staticIpId: staticIpId,
                nameservers: nameservers,
                mailInboxUrl: mailInboxUrl,
                mailboxEmails: mailboxEmails,
                mailNotes: mailNotes,
                registryStatus: registryStatus,
                mailboxInvites: mailboxInvites,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DomainsTable, Domain>(table),
                  $$DomainsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                creditCardId = false,
                staticIpId = false,
                staticIpsRefs = false,
                claudeTeamsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (staticIpsRefs) db.staticIps,
                    if (claudeTeamsRefs) db.claudeTeams,
                  ],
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
                        if (creditCardId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.creditCardId,
                            referencedTable: $$DomainsTableReferences
                                ._creditCardIdTable(db),
                            referencedColumn: $$DomainsTableReferences
                                ._creditCardIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (staticIpId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.staticIpId,
                            referencedTable: $$DomainsTableReferences
                                ._staticIpIdTable(db),
                            referencedColumn: $$DomainsTableReferences
                                ._staticIpIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (staticIpsRefs)
                        await $_getPrefetchedDataByColumns<
                          Domain,
                          $DomainsTable,
                          StaticIp,
                          $StaticIpsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DomainsTableReferences
                              ._staticIpsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DomainsTableReferences(
                                db,
                                table,
                                p0,
                              ).staticIpsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'domain_id',
                          typedResults: items,
                        ),
                      if (claudeTeamsRefs)
                        await $_getPrefetchedDataByColumns<
                          Domain,
                          $DomainsTable,
                          ClaudeTeam,
                          $ClaudeTeamsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DomainsTableReferences
                              ._claudeTeamsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DomainsTableReferences(
                                db,
                                table,
                                p0,
                              ).claudeTeamsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'domain_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DomainsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DomainsTable,
      Domain,
      $$DomainsTableFilterComposer,
      $$DomainsTableOrderingComposer,
      $$DomainsTableAnnotationComposer,
      $$DomainsTableCreateCompanionBuilder,
      $$DomainsTableUpdateCompanionBuilder,
      (Domain, $$DomainsTableReferences),
      Domain,
      PrefetchHooks Function({
        bool creditCardId,
        bool staticIpId,
        bool staticIpsRefs,
        bool claudeTeamsRefs,
      })
    >;
typedef $$StaticIpsTableCreateCompanionBuilder = StaticIpsCompanion Function({
  Value<int> id,
  Value<String> guid,
  required String address,
  Value<int?> port,
  Value<String> username,
  Value<String> password,
  Value<String> provider,
  Value<String> region,
  Value<String?> openedOn,
  Value<String?> expiryDate,
  Value<double?> fee,
  Value<String> currency,
  Value<String> billingCycle,
  Value<int?> serverId,
  Value<int?> domainId,
  Value<String> linkedEmail,
  Value<String> planType,
  Value<String> bandwidth,
  Value<String> protocol,
  Value<String> notes,
  Value<bool> isDemo,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$StaticIpsTableUpdateCompanionBuilder = StaticIpsCompanion Function({
  Value<int> id,
  Value<String> guid,
  Value<String> address,
  Value<int?> port,
  Value<String> username,
  Value<String> password,
  Value<String> provider,
  Value<String> region,
  Value<String?> openedOn,
  Value<String?> expiryDate,
  Value<double?> fee,
  Value<String> currency,
  Value<String> billingCycle,
  Value<int?> serverId,
  Value<int?> domainId,
  Value<String> linkedEmail,
  Value<String> planType,
  Value<String> bandwidth,
  Value<String> protocol,
  Value<String> notes,
  Value<bool> isDemo,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$StaticIpsTableReferences
    extends BaseReferences<_$AppDatabase, $StaticIpsTable, StaticIp> {
  $$StaticIpsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ServersTable _serverIdTable(_$AppDatabase db) =>
      db.servers.createAlias('static_ips__server_id__servers__id');

  $$ServersTableProcessedTableManager? get serverId {
    final $_column = $_itemColumn<int>('server_id');
    if ($_column == null) return null;
    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DomainsTable _domainIdTable(_$AppDatabase db) =>
      db.domains.createAlias('static_ips__domain_id__domains__id');

  $$DomainsTableProcessedTableManager? get domainId {
    final $_column = $_itemColumn<int>('domain_id');
    if ($_column == null) return null;
    final manager = $$DomainsTableTableManager(
      $_db,
      $_db.domains,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_domainIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DomainsTable, List<Domain>> _domainsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.domains,
    aliasName: 'static_ips__id__domains__static_ip_id',
  );

  $$DomainsTableProcessedTableManager get domainsRefs {
    final manager = $$DomainsTableTableManager(
      $_db,
      $_db.domains,
    ).filter((f) => f.staticIpId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_domainsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ClaudeTeamsTable, List<ClaudeTeam>>
  _claudeTeamsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.claudeTeams,
    aliasName: 'static_ips__id__claude_teams__static_ip_id',
  );

  $$ClaudeTeamsTableProcessedTableManager get claudeTeamsRefs {
    final manager = $$ClaudeTeamsTableTableManager(
      $_db,
      $_db.claudeTeams,
    ).filter((f) => f.staticIpId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_claudeTeamsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StaticIpsTableFilterComposer
    extends Composer<_$AppDatabase, $StaticIpsTable> {
  $$StaticIpsTableFilterComposer({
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

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedEmail => $composableBuilder(
    column: $table.linkedEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planType => $composableBuilder(
    column: $table.planType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bandwidth => $composableBuilder(
    column: $table.bandwidth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ServersTableFilterComposer get serverId {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DomainsTableFilterComposer get domainId {
    final $$DomainsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.domainId,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableFilterComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> domainsRefs(
    Expression<bool> Function($$DomainsTableFilterComposer f) f,
  ) {
    final $$DomainsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.staticIpId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableFilterComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> claudeTeamsRefs(
    Expression<bool> Function($$ClaudeTeamsTableFilterComposer f) f,
  ) {
    final $$ClaudeTeamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claudeTeams,
      getReferencedColumn: (t) => t.staticIpId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaudeTeamsTableFilterComposer(
            $db: $db,
            $table: $db.claudeTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StaticIpsTableOrderingComposer
    extends Composer<_$AppDatabase, $StaticIpsTable> {
  $$StaticIpsTableOrderingComposer({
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

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedEmail => $composableBuilder(
    column: $table.linkedEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planType => $composableBuilder(
    column: $table.planType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bandwidth => $composableBuilder(
    column: $table.bandwidth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServersTableOrderingComposer get serverId {
    final $$ServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableOrderingComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DomainsTableOrderingComposer get domainId {
    final $$DomainsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.domainId,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableOrderingComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StaticIpsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StaticIpsTable> {
  $$StaticIpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<int> get port =>
      $composableBuilder(column: $table.port, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get password =>
      $composableBuilder(column: $table.password, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<String> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedEmail => $composableBuilder(
    column: $table.linkedEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planType =>
      $composableBuilder(column: $table.planType, builder: (column) => column);

  GeneratedColumn<String> get bandwidth =>
      $composableBuilder(column: $table.bandwidth, builder: (column) => column);

  GeneratedColumn<String> get protocol =>
      $composableBuilder(column: $table.protocol, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ServersTableAnnotationComposer get serverId {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DomainsTableAnnotationComposer get domainId {
    final $$DomainsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.domainId,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableAnnotationComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> domainsRefs<T extends Object>(
    Expression<T> Function($$DomainsTableAnnotationComposer a) f,
  ) {
    final $$DomainsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.staticIpId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableAnnotationComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> claudeTeamsRefs<T extends Object>(
    Expression<T> Function($$ClaudeTeamsTableAnnotationComposer a) f,
  ) {
    final $$ClaudeTeamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claudeTeams,
      getReferencedColumn: (t) => t.staticIpId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaudeTeamsTableAnnotationComposer(
            $db: $db,
            $table: $db.claudeTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StaticIpsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StaticIpsTable,
          StaticIp,
          $$StaticIpsTableFilterComposer,
          $$StaticIpsTableOrderingComposer,
          $$StaticIpsTableAnnotationComposer,
          $$StaticIpsTableCreateCompanionBuilder,
          $$StaticIpsTableUpdateCompanionBuilder,
          (StaticIp, $$StaticIpsTableReferences),
          StaticIp,
          PrefetchHooks Function({
            bool serverId,
            bool domainId,
            bool domainsRefs,
            bool claudeTeamsRefs,
          })
        > {
  $$StaticIpsTableTableManager(_$AppDatabase db, $StaticIpsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StaticIpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StaticIpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StaticIpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<int?> port = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> password = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> region = const Value.absent(),
                Value<String?> openedOn = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<int?> domainId = const Value.absent(),
                Value<String> linkedEmail = const Value.absent(),
                Value<String> planType = const Value.absent(),
                Value<String> bandwidth = const Value.absent(),
                Value<String> protocol = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StaticIpsCompanion(
                id: id,
                guid: guid,
                address: address,
                port: port,
                username: username,
                password: password,
                provider: provider,
                region: region,
                openedOn: openedOn,
                expiryDate: expiryDate,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                serverId: serverId,
                domainId: domainId,
                linkedEmail: linkedEmail,
                planType: planType,
                bandwidth: bandwidth,
                protocol: protocol,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                required String address,
                Value<int?> port = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> password = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> region = const Value.absent(),
                Value<String?> openedOn = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<int?> domainId = const Value.absent(),
                Value<String> linkedEmail = const Value.absent(),
                Value<String> planType = const Value.absent(),
                Value<String> bandwidth = const Value.absent(),
                Value<String> protocol = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => StaticIpsCompanion.insert(
                id: id,
                guid: guid,
                address: address,
                port: port,
                username: username,
                password: password,
                provider: provider,
                region: region,
                openedOn: openedOn,
                expiryDate: expiryDate,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                serverId: serverId,
                domainId: domainId,
                linkedEmail: linkedEmail,
                planType: planType,
                bandwidth: bandwidth,
                protocol: protocol,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StaticIpsTable, StaticIp>(table),
                  $$StaticIpsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                serverId = false,
                domainId = false,
                domainsRefs = false,
                claudeTeamsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (domainsRefs) db.domains,
                    if (claudeTeamsRefs) db.claudeTeams,
                  ],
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
                        if (serverId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.serverId,
                            referencedTable: $$StaticIpsTableReferences
                                ._serverIdTable(db),
                            referencedColumn: $$StaticIpsTableReferences
                                ._serverIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (domainId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.domainId,
                            referencedTable: $$StaticIpsTableReferences
                                ._domainIdTable(db),
                            referencedColumn: $$StaticIpsTableReferences
                                ._domainIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (domainsRefs)
                        await $_getPrefetchedDataByColumns<
                          StaticIp,
                          $StaticIpsTable,
                          Domain,
                          $DomainsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StaticIpsTableReferences
                              ._domainsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StaticIpsTableReferences(
                                db,
                                table,
                                p0,
                              ).domainsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'static_ip_id',
                          typedResults: items,
                        ),
                      if (claudeTeamsRefs)
                        await $_getPrefetchedDataByColumns<
                          StaticIp,
                          $StaticIpsTable,
                          ClaudeTeam,
                          $ClaudeTeamsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StaticIpsTableReferences
                              ._claudeTeamsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StaticIpsTableReferences(
                                db,
                                table,
                                p0,
                              ).claudeTeamsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'static_ip_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StaticIpsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StaticIpsTable,
      StaticIp,
      $$StaticIpsTableFilterComposer,
      $$StaticIpsTableOrderingComposer,
      $$StaticIpsTableAnnotationComposer,
      $$StaticIpsTableCreateCompanionBuilder,
      $$StaticIpsTableUpdateCompanionBuilder,
      (StaticIp, $$StaticIpsTableReferences),
      StaticIp,
      PrefetchHooks Function({
        bool serverId,
        bool domainId,
        bool domainsRefs,
        bool claudeTeamsRefs,
      })
    >;
typedef $$DeployedAppsTableCreateCompanionBuilder =
    DeployedAppsCompanion Function({
      Value<int> id,
      Value<String> guid,
      required int serverId,
      required String name,
      Value<String?> url,
      Value<String> description,
      Value<String?> expiryDate,
      Value<double?> fee,
      Value<String?> currency,
      Value<String?> billingCycle,
      Value<String> notes,
      Value<bool> isDemo,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$DeployedAppsTableUpdateCompanionBuilder =
    DeployedAppsCompanion Function({
      Value<int> id,
      Value<String> guid,
      Value<int> serverId,
      Value<String> name,
      Value<String?> url,
      Value<String> description,
      Value<String?> expiryDate,
      Value<double?> fee,
      Value<String?> currency,
      Value<String?> billingCycle,
      Value<String> notes,
      Value<bool> isDemo,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$DeployedAppsTableReferences
    extends BaseReferences<_$AppDatabase, $DeployedAppsTable, DeployedApp> {
  $$DeployedAppsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ServersTable _serverIdTable(_$AppDatabase db) =>
      db.servers.createAlias('deployed_apps__server_id__servers__id');

  $$ServersTableProcessedTableManager get serverId {
    final $_column = $_itemColumn<int>('server_id')!;

    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeployedAppsTableFilterComposer
    extends Composer<_$AppDatabase, $DeployedAppsTable> {
  $$DeployedAppsTableFilterComposer({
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

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ServersTableFilterComposer get serverId {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeployedAppsTableOrderingComposer
    extends Composer<_$AppDatabase, $DeployedAppsTable> {
  $$DeployedAppsTableOrderingComposer({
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

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServersTableOrderingComposer get serverId {
    final $$ServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableOrderingComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeployedAppsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeployedAppsTable> {
  $$DeployedAppsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ServersTableAnnotationComposer get serverId {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeployedAppsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeployedAppsTable,
          DeployedApp,
          $$DeployedAppsTableFilterComposer,
          $$DeployedAppsTableOrderingComposer,
          $$DeployedAppsTableAnnotationComposer,
          $$DeployedAppsTableCreateCompanionBuilder,
          $$DeployedAppsTableUpdateCompanionBuilder,
          (DeployedApp, $$DeployedAppsTableReferences),
          DeployedApp,
          PrefetchHooks Function({bool serverId})
        > {
  $$DeployedAppsTableTableManager(_$AppDatabase db, $DeployedAppsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeployedAppsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeployedAppsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeployedAppsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<int> serverId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> billingCycle = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DeployedAppsCompanion(
                id: id,
                guid: guid,
                serverId: serverId,
                name: name,
                url: url,
                description: description,
                expiryDate: expiryDate,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                required int serverId,
                required String name,
                Value<String?> url = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> billingCycle = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => DeployedAppsCompanion.insert(
                id: id,
                guid: guid,
                serverId: serverId,
                name: name,
                url: url,
                description: description,
                expiryDate: expiryDate,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                notes: notes,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeployedAppsTable, DeployedApp>(table),
                  $$DeployedAppsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({serverId = false}) {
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
                    if (serverId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.serverId,
                        referencedTable: $$DeployedAppsTableReferences
                            ._serverIdTable(db),
                        referencedColumn: $$DeployedAppsTableReferences
                            ._serverIdTable(db)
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

typedef $$DeployedAppsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeployedAppsTable,
      DeployedApp,
      $$DeployedAppsTableFilterComposer,
      $$DeployedAppsTableOrderingComposer,
      $$DeployedAppsTableAnnotationComposer,
      $$DeployedAppsTableCreateCompanionBuilder,
      $$DeployedAppsTableUpdateCompanionBuilder,
      (DeployedApp, $$DeployedAppsTableReferences),
      DeployedApp,
      PrefetchHooks Function({bool serverId})
    >;
typedef $$ClaudeTeamsTableCreateCompanionBuilder =
    ClaudeTeamsCompanion Function({
      Value<int> id,
      Value<String> guid,
      required String account,
      Value<int> seatCount,
      Value<String> seatEmails,
      Value<int?> creditCardId,
      Value<String?> cardNumberOverride,
      Value<String?> openedOn,
      Value<int?> domainId,
      Value<int?> staticIpId,
      Value<double?> fee,
      Value<String> currency,
      Value<String?> expiryDate,
      Value<String> billingCycle,
      Value<String> notes,
      Value<String> status,
      Value<bool> isJoinedSeat,
      Value<String> seatInvitedAt,
      Value<String?> invitedAt,
      Value<String> notedMemberInvites,
      Value<String> workspaceName,
      Value<int> premiumSeatCount,
      Value<int> standardSeatCount,
      Value<bool> isDemo,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$ClaudeTeamsTableUpdateCompanionBuilder =
    ClaudeTeamsCompanion Function({
      Value<int> id,
      Value<String> guid,
      Value<String> account,
      Value<int> seatCount,
      Value<String> seatEmails,
      Value<int?> creditCardId,
      Value<String?> cardNumberOverride,
      Value<String?> openedOn,
      Value<int?> domainId,
      Value<int?> staticIpId,
      Value<double?> fee,
      Value<String> currency,
      Value<String?> expiryDate,
      Value<String> billingCycle,
      Value<String> notes,
      Value<String> status,
      Value<bool> isJoinedSeat,
      Value<String> seatInvitedAt,
      Value<String?> invitedAt,
      Value<String> notedMemberInvites,
      Value<String> workspaceName,
      Value<int> premiumSeatCount,
      Value<int> standardSeatCount,
      Value<bool> isDemo,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$ClaudeTeamsTableReferences
    extends BaseReferences<_$AppDatabase, $ClaudeTeamsTable, ClaudeTeam> {
  $$ClaudeTeamsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CreditCardsTable _creditCardIdTable(_$AppDatabase db) => db
      .creditCards
      .createAlias('claude_teams__credit_card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager? get creditCardId {
    final $_column = $_itemColumn<int>('credit_card_id');
    if ($_column == null) return null;
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_creditCardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DomainsTable _domainIdTable(_$AppDatabase db) =>
      db.domains.createAlias('claude_teams__domain_id__domains__id');

  $$DomainsTableProcessedTableManager? get domainId {
    final $_column = $_itemColumn<int>('domain_id');
    if ($_column == null) return null;
    final manager = $$DomainsTableTableManager(
      $_db,
      $_db.domains,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_domainIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StaticIpsTable _staticIpIdTable(_$AppDatabase db) =>
      db.staticIps.createAlias('claude_teams__static_ip_id__static_ips__id');

  $$StaticIpsTableProcessedTableManager? get staticIpId {
    final $_column = $_itemColumn<int>('static_ip_id');
    if ($_column == null) return null;
    final manager = $$StaticIpsTableTableManager(
      $_db,
      $_db.staticIps,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_staticIpIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ClaudeTeamsTableFilterComposer
    extends Composer<_$AppDatabase, $ClaudeTeamsTable> {
  $$ClaudeTeamsTableFilterComposer({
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

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seatCount => $composableBuilder(
    column: $table.seatCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seatEmails => $composableBuilder(
    column: $table.seatEmails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardNumberOverride => $composableBuilder(
    column: $table.cardNumberOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isJoinedSeat => $composableBuilder(
    column: $table.isJoinedSeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seatInvitedAt => $composableBuilder(
    column: $table.seatInvitedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invitedAt => $composableBuilder(
    column: $table.invitedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notedMemberInvites => $composableBuilder(
    column: $table.notedMemberInvites,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workspaceName => $composableBuilder(
    column: $table.workspaceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get premiumSeatCount => $composableBuilder(
    column: $table.premiumSeatCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get standardSeatCount => $composableBuilder(
    column: $table.standardSeatCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditCardsTableFilterComposer get creditCardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DomainsTableFilterComposer get domainId {
    final $$DomainsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.domainId,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableFilterComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaticIpsTableFilterComposer get staticIpId {
    final $$StaticIpsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.staticIpId,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableFilterComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClaudeTeamsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClaudeTeamsTable> {
  $$ClaudeTeamsTableOrderingComposer({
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

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seatCount => $composableBuilder(
    column: $table.seatCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seatEmails => $composableBuilder(
    column: $table.seatEmails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardNumberOverride => $composableBuilder(
    column: $table.cardNumberOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isJoinedSeat => $composableBuilder(
    column: $table.isJoinedSeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seatInvitedAt => $composableBuilder(
    column: $table.seatInvitedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invitedAt => $composableBuilder(
    column: $table.invitedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notedMemberInvites => $composableBuilder(
    column: $table.notedMemberInvites,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workspaceName => $composableBuilder(
    column: $table.workspaceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get premiumSeatCount => $composableBuilder(
    column: $table.premiumSeatCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get standardSeatCount => $composableBuilder(
    column: $table.standardSeatCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditCardsTableOrderingComposer get creditCardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DomainsTableOrderingComposer get domainId {
    final $$DomainsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.domainId,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableOrderingComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaticIpsTableOrderingComposer get staticIpId {
    final $$StaticIpsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.staticIpId,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableOrderingComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClaudeTeamsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClaudeTeamsTable> {
  $$ClaudeTeamsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<int> get seatCount =>
      $composableBuilder(column: $table.seatCount, builder: (column) => column);

  GeneratedColumn<String> get seatEmails => $composableBuilder(
    column: $table.seatEmails,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cardNumberOverride => $composableBuilder(
    column: $table.cardNumberOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => column);

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isJoinedSeat => $composableBuilder(
    column: $table.isJoinedSeat,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seatInvitedAt => $composableBuilder(
    column: $table.seatInvitedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invitedAt =>
      $composableBuilder(column: $table.invitedAt, builder: (column) => column);

  GeneratedColumn<String> get notedMemberInvites => $composableBuilder(
    column: $table.notedMemberInvites,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workspaceName => $composableBuilder(
    column: $table.workspaceName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get premiumSeatCount => $composableBuilder(
    column: $table.premiumSeatCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get standardSeatCount => $composableBuilder(
    column: $table.standardSeatCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CreditCardsTableAnnotationComposer get creditCardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DomainsTableAnnotationComposer get domainId {
    final $$DomainsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.domainId,
      referencedTable: $db.domains,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DomainsTableAnnotationComposer(
            $db: $db,
            $table: $db.domains,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StaticIpsTableAnnotationComposer get staticIpId {
    final $$StaticIpsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.staticIpId,
      referencedTable: $db.staticIps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StaticIpsTableAnnotationComposer(
            $db: $db,
            $table: $db.staticIps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClaudeTeamsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClaudeTeamsTable,
          ClaudeTeam,
          $$ClaudeTeamsTableFilterComposer,
          $$ClaudeTeamsTableOrderingComposer,
          $$ClaudeTeamsTableAnnotationComposer,
          $$ClaudeTeamsTableCreateCompanionBuilder,
          $$ClaudeTeamsTableUpdateCompanionBuilder,
          (ClaudeTeam, $$ClaudeTeamsTableReferences),
          ClaudeTeam,
          PrefetchHooks Function({
            bool creditCardId,
            bool domainId,
            bool staticIpId,
          })
        > {
  $$ClaudeTeamsTableTableManager(_$AppDatabase db, $ClaudeTeamsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClaudeTeamsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClaudeTeamsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClaudeTeamsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<int> seatCount = const Value.absent(),
                Value<String> seatEmails = const Value.absent(),
                Value<int?> creditCardId = const Value.absent(),
                Value<String?> cardNumberOverride = const Value.absent(),
                Value<String?> openedOn = const Value.absent(),
                Value<int?> domainId = const Value.absent(),
                Value<int?> staticIpId = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isJoinedSeat = const Value.absent(),
                Value<String> seatInvitedAt = const Value.absent(),
                Value<String?> invitedAt = const Value.absent(),
                Value<String> notedMemberInvites = const Value.absent(),
                Value<String> workspaceName = const Value.absent(),
                Value<int> premiumSeatCount = const Value.absent(),
                Value<int> standardSeatCount = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ClaudeTeamsCompanion(
                id: id,
                guid: guid,
                account: account,
                seatCount: seatCount,
                seatEmails: seatEmails,
                creditCardId: creditCardId,
                cardNumberOverride: cardNumberOverride,
                openedOn: openedOn,
                domainId: domainId,
                staticIpId: staticIpId,
                fee: fee,
                currency: currency,
                expiryDate: expiryDate,
                billingCycle: billingCycle,
                notes: notes,
                status: status,
                isJoinedSeat: isJoinedSeat,
                seatInvitedAt: seatInvitedAt,
                invitedAt: invitedAt,
                notedMemberInvites: notedMemberInvites,
                workspaceName: workspaceName,
                premiumSeatCount: premiumSeatCount,
                standardSeatCount: standardSeatCount,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                required String account,
                Value<int> seatCount = const Value.absent(),
                Value<String> seatEmails = const Value.absent(),
                Value<int?> creditCardId = const Value.absent(),
                Value<String?> cardNumberOverride = const Value.absent(),
                Value<String?> openedOn = const Value.absent(),
                Value<int?> domainId = const Value.absent(),
                Value<int?> staticIpId = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isJoinedSeat = const Value.absent(),
                Value<String> seatInvitedAt = const Value.absent(),
                Value<String?> invitedAt = const Value.absent(),
                Value<String> notedMemberInvites = const Value.absent(),
                Value<String> workspaceName = const Value.absent(),
                Value<int> premiumSeatCount = const Value.absent(),
                Value<int> standardSeatCount = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => ClaudeTeamsCompanion.insert(
                id: id,
                guid: guid,
                account: account,
                seatCount: seatCount,
                seatEmails: seatEmails,
                creditCardId: creditCardId,
                cardNumberOverride: cardNumberOverride,
                openedOn: openedOn,
                domainId: domainId,
                staticIpId: staticIpId,
                fee: fee,
                currency: currency,
                expiryDate: expiryDate,
                billingCycle: billingCycle,
                notes: notes,
                status: status,
                isJoinedSeat: isJoinedSeat,
                seatInvitedAt: seatInvitedAt,
                invitedAt: invitedAt,
                notedMemberInvites: notedMemberInvites,
                workspaceName: workspaceName,
                premiumSeatCount: premiumSeatCount,
                standardSeatCount: standardSeatCount,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClaudeTeamsTable, ClaudeTeam>(table),
                  $$ClaudeTeamsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({creditCardId = false, domainId = false, staticIpId = false}) {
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
                        if (creditCardId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.creditCardId,
                            referencedTable: $$ClaudeTeamsTableReferences
                                ._creditCardIdTable(db),
                            referencedColumn: $$ClaudeTeamsTableReferences
                                ._creditCardIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (domainId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.domainId,
                            referencedTable: $$ClaudeTeamsTableReferences
                                ._domainIdTable(db),
                            referencedColumn: $$ClaudeTeamsTableReferences
                                ._domainIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (staticIpId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.staticIpId,
                            referencedTable: $$ClaudeTeamsTableReferences
                                ._staticIpIdTable(db),
                            referencedColumn: $$ClaudeTeamsTableReferences
                                ._staticIpIdTable(db)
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

typedef $$ClaudeTeamsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClaudeTeamsTable,
      ClaudeTeam,
      $$ClaudeTeamsTableFilterComposer,
      $$ClaudeTeamsTableOrderingComposer,
      $$ClaudeTeamsTableAnnotationComposer,
      $$ClaudeTeamsTableCreateCompanionBuilder,
      $$ClaudeTeamsTableUpdateCompanionBuilder,
      (ClaudeTeam, $$ClaudeTeamsTableReferences),
      ClaudeTeam,
      PrefetchHooks Function({
        bool creditCardId,
        bool domainId,
        bool staticIpId,
      })
    >;
typedef $$SubscriptionsTableCreateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      Value<String> guid,
      required String name,
      Value<String> account,
      Value<int?> creditCardId,
      Value<double?> fee,
      Value<String> currency,
      Value<String> billingCycle,
      Value<String?> expiryDate,
      Value<String> notes,
      Value<String> status,
      Value<bool> isDemo,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$SubscriptionsTableUpdateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      Value<String> guid,
      Value<String> name,
      Value<String> account,
      Value<int?> creditCardId,
      Value<double?> fee,
      Value<String> currency,
      Value<String> billingCycle,
      Value<String?> expiryDate,
      Value<String> notes,
      Value<String> status,
      Value<bool> isDemo,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$SubscriptionsTableReferences
    extends BaseReferences<_$AppDatabase, $SubscriptionsTable, Subscription> {
  $$SubscriptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CreditCardsTable _creditCardIdTable(_$AppDatabase db) => db
      .creditCards
      .createAlias('subscriptions__credit_card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager? get creditCardId {
    final $_column = $_itemColumn<int>('credit_card_id');
    if ($_column == null) return null;
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_creditCardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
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

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditCardsTableFilterComposer get creditCardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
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

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditCardsTableOrderingComposer get creditCardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CreditCardsTableAnnotationComposer get creditCardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          Subscription,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (Subscription, $$SubscriptionsTableReferences),
          Subscription,
          PrefetchHooks Function({bool creditCardId})
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<int?> creditCardId = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SubscriptionsCompanion(
                id: id,
                guid: guid,
                name: name,
                account: account,
                creditCardId: creditCardId,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                expiryDate: expiryDate,
                notes: notes,
                status: status,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                required String name,
                Value<String> account = const Value.absent(),
                Value<int?> creditCardId = const Value.absent(),
                Value<double?> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> billingCycle = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => SubscriptionsCompanion.insert(
                id: id,
                guid: guid,
                name: name,
                account: account,
                creditCardId: creditCardId,
                fee: fee,
                currency: currency,
                billingCycle: billingCycle,
                expiryDate: expiryDate,
                notes: notes,
                status: status,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubscriptionsTable, Subscription>(table),
                  $$SubscriptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({creditCardId = false}) {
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
                    if (creditCardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.creditCardId,
                        referencedTable: $$SubscriptionsTableReferences
                            ._creditCardIdTable(db),
                        referencedColumn: $$SubscriptionsTableReferences
                            ._creditCardIdTable(db)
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

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      Subscription,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (Subscription, $$SubscriptionsTableReferences),
      Subscription,
      PrefetchHooks Function({bool creditCardId})
    >;
typedef $$LedgerEntriesTableCreateCompanionBuilder =
    LedgerEntriesCompanion Function({
      Value<int> id,
      Value<String> guid,
      required String type,
      required double amount,
      Value<String> currency,
      required String date,
      Value<String> category,
      Value<String?> linkedType,
      Value<int?> linkedId,
      Value<String> notes,
      Value<bool> autoGenerated,
      Value<String> cadence,
      Value<bool> isEstimate,
      Value<bool> isDemo,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$LedgerEntriesTableUpdateCompanionBuilder =
    LedgerEntriesCompanion Function({
      Value<int> id,
      Value<String> guid,
      Value<String> type,
      Value<double> amount,
      Value<String> currency,
      Value<String> date,
      Value<String> category,
      Value<String?> linkedType,
      Value<int?> linkedId,
      Value<String> notes,
      Value<bool> autoGenerated,
      Value<String> cadence,
      Value<bool> isEstimate,
      Value<bool> isDemo,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$LedgerEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableFilterComposer({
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

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedType => $composableBuilder(
    column: $table.linkedType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get linkedId => $composableBuilder(
    column: $table.linkedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoGenerated => $composableBuilder(
    column: $table.autoGenerated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cadence => $composableBuilder(
    column: $table.cadence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEstimate => $composableBuilder(
    column: $table.isEstimate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgerEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedType => $composableBuilder(
    column: $table.linkedType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get linkedId => $composableBuilder(
    column: $table.linkedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoGenerated => $composableBuilder(
    column: $table.autoGenerated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cadence => $composableBuilder(
    column: $table.cadence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEstimate => $composableBuilder(
    column: $table.isEstimate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgerEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get linkedType => $composableBuilder(
    column: $table.linkedType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get linkedId =>
      $composableBuilder(column: $table.linkedId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get autoGenerated => $composableBuilder(
    column: $table.autoGenerated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cadence =>
      $composableBuilder(column: $table.cadence, builder: (column) => column);

  GeneratedColumn<bool> get isEstimate => $composableBuilder(
    column: $table.isEstimate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LedgerEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LedgerEntriesTable,
          LedgerEntry,
          $$LedgerEntriesTableFilterComposer,
          $$LedgerEntriesTableOrderingComposer,
          $$LedgerEntriesTableAnnotationComposer,
          $$LedgerEntriesTableCreateCompanionBuilder,
          $$LedgerEntriesTableUpdateCompanionBuilder,
          (
            LedgerEntry,
            BaseReferences<_$AppDatabase, $LedgerEntriesTable, LedgerEntry>,
          ),
          LedgerEntry,
          PrefetchHooks Function()
        > {
  $$LedgerEntriesTableTableManager(_$AppDatabase db, $LedgerEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> linkedType = const Value.absent(),
                Value<int?> linkedId = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> autoGenerated = const Value.absent(),
                Value<String> cadence = const Value.absent(),
                Value<bool> isEstimate = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LedgerEntriesCompanion(
                id: id,
                guid: guid,
                type: type,
                amount: amount,
                currency: currency,
                date: date,
                category: category,
                linkedType: linkedType,
                linkedId: linkedId,
                notes: notes,
                autoGenerated: autoGenerated,
                cadence: cadence,
                isEstimate: isEstimate,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                required String type,
                required double amount,
                Value<String> currency = const Value.absent(),
                required String date,
                Value<String> category = const Value.absent(),
                Value<String?> linkedType = const Value.absent(),
                Value<int?> linkedId = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> autoGenerated = const Value.absent(),
                Value<String> cadence = const Value.absent(),
                Value<bool> isEstimate = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => LedgerEntriesCompanion.insert(
                id: id,
                guid: guid,
                type: type,
                amount: amount,
                currency: currency,
                date: date,
                category: category,
                linkedType: linkedType,
                linkedId: linkedId,
                notes: notes,
                autoGenerated: autoGenerated,
                cadence: cadence,
                isEstimate: isEstimate,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LedgerEntriesTable, LedgerEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LedgerEntriesTable,
                    LedgerEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LedgerEntriesTable,
      LedgerEntry,
      $$LedgerEntriesTableFilterComposer,
      $$LedgerEntriesTableOrderingComposer,
      $$LedgerEntriesTableAnnotationComposer,
      $$LedgerEntriesTableCreateCompanionBuilder,
      $$LedgerEntriesTableUpdateCompanionBuilder,
      (
        LedgerEntry,
        BaseReferences<_$AppDatabase, $LedgerEntriesTable, LedgerEntry>,
      ),
      LedgerEntry,
      PrefetchHooks Function()
    >;
typedef $$LedgerCategoriesTableTableCreateCompanionBuilder =
    LedgerCategoriesTableCompanion Function({
      Value<int> id,
      Value<String> guid,
      required String name,
      Value<String> appliesTo,
      Value<bool> isPreset,
      Value<bool> isDisabled,
      Value<int> sortOrder,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$LedgerCategoriesTableTableUpdateCompanionBuilder =
    LedgerCategoriesTableCompanion Function({
      Value<int> id,
      Value<String> guid,
      Value<String> name,
      Value<String> appliesTo,
      Value<bool> isPreset,
      Value<bool> isDisabled,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$LedgerCategoriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $LedgerCategoriesTableTable> {
  $$LedgerCategoriesTableTableFilterComposer({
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

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appliesTo => $composableBuilder(
    column: $table.appliesTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDisabled => $composableBuilder(
    column: $table.isDisabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgerCategoriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgerCategoriesTableTable> {
  $$LedgerCategoriesTableTableOrderingComposer({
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

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appliesTo => $composableBuilder(
    column: $table.appliesTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDisabled => $composableBuilder(
    column: $table.isDisabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgerCategoriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgerCategoriesTableTable> {
  $$LedgerCategoriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get appliesTo =>
      $composableBuilder(column: $table.appliesTo, builder: (column) => column);

  GeneratedColumn<bool> get isPreset =>
      $composableBuilder(column: $table.isPreset, builder: (column) => column);

  GeneratedColumn<bool> get isDisabled => $composableBuilder(
    column: $table.isDisabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LedgerCategoriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LedgerCategoriesTableTable,
          LedgerCategory,
          $$LedgerCategoriesTableTableFilterComposer,
          $$LedgerCategoriesTableTableOrderingComposer,
          $$LedgerCategoriesTableTableAnnotationComposer,
          $$LedgerCategoriesTableTableCreateCompanionBuilder,
          $$LedgerCategoriesTableTableUpdateCompanionBuilder,
          (
            LedgerCategory,
            BaseReferences<
              _$AppDatabase,
              $LedgerCategoriesTableTable,
              LedgerCategory
            >,
          ),
          LedgerCategory,
          PrefetchHooks Function()
        > {
  $$LedgerCategoriesTableTableTableManager(
    _$AppDatabase db,
    $LedgerCategoriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerCategoriesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LedgerCategoriesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LedgerCategoriesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> appliesTo = const Value.absent(),
                Value<bool> isPreset = const Value.absent(),
                Value<bool> isDisabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LedgerCategoriesTableCompanion(
                id: id,
                guid: guid,
                name: name,
                appliesTo: appliesTo,
                isPreset: isPreset,
                isDisabled: isDisabled,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                required String name,
                Value<String> appliesTo = const Value.absent(),
                Value<bool> isPreset = const Value.absent(),
                Value<bool> isDisabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => LedgerCategoriesTableCompanion.insert(
                id: id,
                guid: guid,
                name: name,
                appliesTo: appliesTo,
                isPreset: isPreset,
                isDisabled: isDisabled,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LedgerCategoriesTableTable, LedgerCategory>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LedgerCategoriesTableTable,
                    LedgerCategory
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerCategoriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LedgerCategoriesTableTable,
      LedgerCategory,
      $$LedgerCategoriesTableTableFilterComposer,
      $$LedgerCategoriesTableTableOrderingComposer,
      $$LedgerCategoriesTableTableAnnotationComposer,
      $$LedgerCategoriesTableTableCreateCompanionBuilder,
      $$LedgerCategoriesTableTableUpdateCompanionBuilder,
      (
        LedgerCategory,
        BaseReferences<
          _$AppDatabase,
          $LedgerCategoriesTableTable,
          LedgerCategory
        >,
      ),
      LedgerCategory,
      PrefetchHooks Function()
    >;
typedef $$SyncTombstonesTableCreateCompanionBuilder =
    SyncTombstonesCompanion Function({
      required String guid,
      required String entityType,
      required DateTime deletedAt,
      Value<int> rowid,
    });
typedef $$SyncTombstonesTableUpdateCompanionBuilder =
    SyncTombstonesCompanion Function({
      Value<String> guid,
      Value<String> entityType,
      Value<DateTime> deletedAt,
      Value<int> rowid,
    });

class $$SyncTombstonesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncTombstonesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncTombstonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$SyncTombstonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncTombstonesTable,
          SyncTombstone,
          $$SyncTombstonesTableFilterComposer,
          $$SyncTombstonesTableOrderingComposer,
          $$SyncTombstonesTableAnnotationComposer,
          $$SyncTombstonesTableCreateCompanionBuilder,
          $$SyncTombstonesTableUpdateCompanionBuilder,
          (
            SyncTombstone,
            BaseReferences<_$AppDatabase, $SyncTombstonesTable, SyncTombstone>,
          ),
          SyncTombstone,
          PrefetchHooks Function()
        > {
  $$SyncTombstonesTableTableManager(
    _$AppDatabase db,
    $SyncTombstonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncTombstonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncTombstonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncTombstonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> guid = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<DateTime> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncTombstonesCompanion(
                guid: guid,
                entityType: entityType,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String guid,
                required String entityType,
                required DateTime deletedAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncTombstonesCompanion.insert(
                guid: guid,
                entityType: entityType,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncTombstonesTable, SyncTombstone>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncTombstonesTable,
                    SyncTombstone
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncTombstonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncTombstonesTable,
      SyncTombstone,
      $$SyncTombstonesTableFilterComposer,
      $$SyncTombstonesTableOrderingComposer,
      $$SyncTombstonesTableAnnotationComposer,
      $$SyncTombstonesTableCreateCompanionBuilder,
      $$SyncTombstonesTableUpdateCompanionBuilder,
      (
        SyncTombstone,
        BaseReferences<_$AppDatabase, $SyncTombstonesTable, SyncTombstone>,
      ),
      SyncTombstone,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CreditCardsTableTableManager get creditCards =>
      $$CreditCardsTableTableManager(_db, _db.creditCards);
  $$ServersTableTableManager get servers =>
      $$ServersTableTableManager(_db, _db.servers);
  $$DomainsTableTableManager get domains =>
      $$DomainsTableTableManager(_db, _db.domains);
  $$StaticIpsTableTableManager get staticIps =>
      $$StaticIpsTableTableManager(_db, _db.staticIps);
  $$DeployedAppsTableTableManager get deployedApps =>
      $$DeployedAppsTableTableManager(_db, _db.deployedApps);
  $$ClaudeTeamsTableTableManager get claudeTeams =>
      $$ClaudeTeamsTableTableManager(_db, _db.claudeTeams);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
  $$LedgerEntriesTableTableManager get ledgerEntries =>
      $$LedgerEntriesTableTableManager(_db, _db.ledgerEntries);
  $$LedgerCategoriesTableTableTableManager get ledgerCategoriesTable =>
      $$LedgerCategoriesTableTableTableManager(_db, _db.ledgerCategoriesTable);
  $$SyncTombstonesTableTableManager get syncTombstones =>
      $$SyncTombstonesTableTableManager(_db, _db.syncTombstones);
}
