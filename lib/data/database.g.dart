// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $EnvelopeGroupsTable extends EnvelopeGroups with TableInfo<$EnvelopeGroupsTable, EnvelopeGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnvelopeGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, sortOrder, archived];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'envelope_groups';
  @override
  VerificationContext validateIntegrity(Insertable<EnvelopeGroup> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta, archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EnvelopeGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnvelopeGroup(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      archived: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
    );
  }

  @override
  $EnvelopeGroupsTable createAlias(String alias) {
    return $EnvelopeGroupsTable(attachedDatabase, alias);
  }
}

class EnvelopeGroup extends DataClass implements Insertable<EnvelopeGroup> {
  final int id;
  final String name;
  final int sortOrder;
  final bool archived;
  const EnvelopeGroup({required this.id, required this.name, required this.sortOrder, required this.archived});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  EnvelopeGroupsCompanion toCompanion(bool nullToAbsent) {
    return EnvelopeGroupsCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
      archived: Value(archived),
    );
  }

  factory EnvelopeGroup.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnvelopeGroup(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  EnvelopeGroup copyWith({int? id, String? name, int? sortOrder, bool? archived}) => EnvelopeGroup(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
  );
  EnvelopeGroup copyWithCompanion(EnvelopeGroupsCompanion data) {
    return EnvelopeGroup(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopeGroup(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder, archived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnvelopeGroup &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.archived == this.archived);
}

class EnvelopeGroupsCompanion extends UpdateCompanion<EnvelopeGroup> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<bool> archived;
  const EnvelopeGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
  });
  EnvelopeGroupsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
  }) : name = Value(name);
  static Insertable<EnvelopeGroup> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archived != null) 'archived': archived,
    });
  }

  EnvelopeGroupsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<bool>? archived,
  }) {
    return EnvelopeGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      archived: archived ?? this.archived,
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
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopeGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $EnvelopesTable extends Envelopes with TableInfo<$EnvelopesTable, Envelope> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnvelopesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES envelope_groups (id)'),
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
  late final GeneratedColumnWithTypeConverter<EnvelopeMode, String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<EnvelopeMode>($EnvelopesTable.$convertermode);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _plannedMeta = const VerificationMeta('planned');
  @override
  late final GeneratedColumn<int> planned = GeneratedColumn<int>(
    'planned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, groupId, name, mode, sortOrder, archived, planned];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'envelopes';
  @override
  VerificationContext validateIntegrity(Insertable<Envelope> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta, groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta, archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    if (data.containsKey('planned')) {
      context.handle(_plannedMeta, planned.isAcceptableOrUnknown(data['planned']!, _plannedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Envelope map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Envelope(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      groupId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}group_id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      mode: $EnvelopesTable.$convertermode.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}mode'])!,
      ),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      archived: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
      planned: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}planned'])!,
    );
  }

  @override
  $EnvelopesTable createAlias(String alias) {
    return $EnvelopesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EnvelopeMode, String, String> $convertermode = const EnumNameConverter<EnvelopeMode>(
    EnvelopeMode.values,
  );
}

class Envelope extends DataClass implements Insertable<Envelope> {
  final int id;
  final int groupId;
  final String name;
  final EnvelopeMode mode;
  final int sortOrder;
  final bool archived;

  /// Planned allocation used at the next payday.
  final int planned;
  const Envelope({
    required this.id,
    required this.groupId,
    required this.name,
    required this.mode,
    required this.sortOrder,
    required this.archived,
    required this.planned,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['name'] = Variable<String>(name);
    {
      map['mode'] = Variable<String>($EnvelopesTable.$convertermode.toSql(mode));
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['archived'] = Variable<bool>(archived);
    map['planned'] = Variable<int>(planned);
    return map;
  }

  EnvelopesCompanion toCompanion(bool nullToAbsent) {
    return EnvelopesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      name: Value(name),
      mode: Value(mode),
      sortOrder: Value(sortOrder),
      archived: Value(archived),
      planned: Value(planned),
    );
  }

  factory Envelope.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Envelope(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      name: serializer.fromJson<String>(json['name']),
      mode: $EnvelopesTable.$convertermode.fromJson(serializer.fromJson<String>(json['mode'])),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archived: serializer.fromJson<bool>(json['archived']),
      planned: serializer.fromJson<int>(json['planned']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'name': serializer.toJson<String>(name),
      'mode': serializer.toJson<String>($EnvelopesTable.$convertermode.toJson(mode)),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archived': serializer.toJson<bool>(archived),
      'planned': serializer.toJson<int>(planned),
    };
  }

  Envelope copyWith({
    int? id,
    int? groupId,
    String? name,
    EnvelopeMode? mode,
    int? sortOrder,
    bool? archived,
    int? planned,
  }) => Envelope(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    name: name ?? this.name,
    mode: mode ?? this.mode,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
    planned: planned ?? this.planned,
  );
  Envelope copyWithCompanion(EnvelopesCompanion data) {
    return Envelope(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      mode: data.mode.present ? data.mode.value : this.mode,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archived: data.archived.present ? data.archived.value : this.archived,
      planned: data.planned.present ? data.planned.value : this.planned,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Envelope(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('mode: $mode, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('planned: $planned')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, groupId, name, mode, sortOrder, archived, planned);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Envelope &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.mode == this.mode &&
          other.sortOrder == this.sortOrder &&
          other.archived == this.archived &&
          other.planned == this.planned);
}

class EnvelopesCompanion extends UpdateCompanion<Envelope> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<String> name;
  final Value<EnvelopeMode> mode;
  final Value<int> sortOrder;
  final Value<bool> archived;
  final Value<int> planned;
  const EnvelopesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.mode = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.planned = const Value.absent(),
  });
  EnvelopesCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required String name,
    required EnvelopeMode mode,
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.planned = const Value.absent(),
  }) : groupId = Value(groupId),
       name = Value(name),
       mode = Value(mode);
  static Insertable<Envelope> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<String>? name,
    Expression<String>? mode,
    Expression<int>? sortOrder,
    Expression<bool>? archived,
    Expression<int>? planned,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (mode != null) 'mode': mode,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archived != null) 'archived': archived,
      if (planned != null) 'planned': planned,
    });
  }

  EnvelopesCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<String>? name,
    Value<EnvelopeMode>? mode,
    Value<int>? sortOrder,
    Value<bool>? archived,
    Value<int>? planned,
  }) {
    return EnvelopesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      mode: mode ?? this.mode,
      sortOrder: sortOrder ?? this.sortOrder,
      archived: archived ?? this.archived,
      planned: planned ?? this.planned,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>($EnvelopesTable.$convertermode.toSql(mode.value));
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (planned.present) {
      map['planned'] = Variable<int>(planned.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('mode: $mode, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('planned: $planned')
          ..write(')'))
        .toString();
  }
}

class $DestinationsTable extends Destinations with TableInfo<$DestinationsTable, Destination> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DestinationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, sortOrder, archived];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'destinations';
  @override
  VerificationContext validateIntegrity(Insertable<Destination> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta, archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Destination map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Destination(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      archived: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
    );
  }

  @override
  $DestinationsTable createAlias(String alias) {
    return $DestinationsTable(attachedDatabase, alias);
  }
}

class Destination extends DataClass implements Insertable<Destination> {
  final int id;
  final String name;
  final int sortOrder;
  final bool archived;
  const Destination({required this.id, required this.name, required this.sortOrder, required this.archived});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  DestinationsCompanion toCompanion(bool nullToAbsent) {
    return DestinationsCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
      archived: Value(archived),
    );
  }

  factory Destination.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Destination(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  Destination copyWith({int? id, String? name, int? sortOrder, bool? archived}) => Destination(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
  );
  Destination copyWithCompanion(DestinationsCompanion data) {
    return Destination(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Destination(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder, archived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Destination &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.archived == this.archived);
}

class DestinationsCompanion extends UpdateCompanion<Destination> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<bool> archived;
  const DestinationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
  });
  DestinationsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Destination> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archived != null) 'archived': archived,
    });
  }

  DestinationsCompanion copyWith({Value<int>? id, Value<String>? name, Value<int>? sortOrder, Value<bool>? archived}) {
    return DestinationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      archived: archived ?? this.archived,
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
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DestinationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $CyclesTable extends Cycles with TableInfo<$CyclesTable, Cycle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CyclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta('closedAt');
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CycleStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<CycleStatus>($CyclesTable.$converterstatus);
  static const VerificationMeta _baseSalaryMeta = const VerificationMeta('baseSalary');
  @override
  late final GeneratedColumn<int> baseSalary = GeneratedColumn<int>(
    'base_salary',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reserveInMeta = const VerificationMeta('reserveIn');
  @override
  late final GeneratedColumn<int> reserveIn = GeneratedColumn<int>(
    'reserve_in',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deficitFromSalaryMeta = const VerificationMeta('deficitFromSalary');
  @override
  late final GeneratedColumn<int> deficitFromSalary = GeneratedColumn<int>(
    'deficit_from_salary',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _previousCycleIdMeta = const VerificationMeta('previousCycleId');
  @override
  late final GeneratedColumn<int> previousCycleId = GeneratedColumn<int>(
    'previous_cycle_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    closedAt,
    status,
    baseSalary,
    reserveIn,
    deficitFromSalary,
    previousCycleId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycles';
  @override
  VerificationContext validateIntegrity(Insertable<Cycle> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(_closedAtMeta, closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta));
    }
    if (data.containsKey('base_salary')) {
      context.handle(_baseSalaryMeta, baseSalary.isAcceptableOrUnknown(data['base_salary']!, _baseSalaryMeta));
    }
    if (data.containsKey('reserve_in')) {
      context.handle(_reserveInMeta, reserveIn.isAcceptableOrUnknown(data['reserve_in']!, _reserveInMeta));
    }
    if (data.containsKey('deficit_from_salary')) {
      context.handle(
        _deficitFromSalaryMeta,
        deficitFromSalary.isAcceptableOrUnknown(data['deficit_from_salary']!, _deficitFromSalaryMeta),
      );
    }
    if (data.containsKey('previous_cycle_id')) {
      context.handle(
        _previousCycleIdMeta,
        previousCycleId.isAcceptableOrUnknown(data['previous_cycle_id']!, _previousCycleIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cycle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cycle(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
      closedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}closed_at']),
      status: $CyclesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      baseSalary: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}base_salary'])!,
      reserveIn: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}reserve_in'])!,
      deficitFromSalary: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deficit_from_salary'],
      )!,
      previousCycleId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}previous_cycle_id']),
    );
  }

  @override
  $CyclesTable createAlias(String alias) {
    return $CyclesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CycleStatus, String, String> $converterstatus = const EnumNameConverter<CycleStatus>(
    CycleStatus.values,
  );
}

class Cycle extends DataClass implements Insertable<Cycle> {
  final int id;
  final DateTime startedAt;
  final DateTime? closedAt;
  final CycleStatus status;
  final int baseSalary;

  /// Reserve carried over from the previous cycle.
  final int reserveIn;

  /// Previous deficits charged to this cycle's salary (lowers the allocation limit).
  final int deficitFromSalary;

  /// The cycle closed when this one was opened. Used to undo a payday.
  final int? previousCycleId;
  const Cycle({
    required this.id,
    required this.startedAt,
    this.closedAt,
    required this.status,
    required this.baseSalary,
    required this.reserveIn,
    required this.deficitFromSalary,
    this.previousCycleId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    {
      map['status'] = Variable<String>($CyclesTable.$converterstatus.toSql(status));
    }
    map['base_salary'] = Variable<int>(baseSalary);
    map['reserve_in'] = Variable<int>(reserveIn);
    map['deficit_from_salary'] = Variable<int>(deficitFromSalary);
    if (!nullToAbsent || previousCycleId != null) {
      map['previous_cycle_id'] = Variable<int>(previousCycleId);
    }
    return map;
  }

  CyclesCompanion toCompanion(bool nullToAbsent) {
    return CyclesCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      closedAt: closedAt == null && nullToAbsent ? const Value.absent() : Value(closedAt),
      status: Value(status),
      baseSalary: Value(baseSalary),
      reserveIn: Value(reserveIn),
      deficitFromSalary: Value(deficitFromSalary),
      previousCycleId: previousCycleId == null && nullToAbsent ? const Value.absent() : Value(previousCycleId),
    );
  }

  factory Cycle.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cycle(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      status: $CyclesTable.$converterstatus.fromJson(serializer.fromJson<String>(json['status'])),
      baseSalary: serializer.fromJson<int>(json['baseSalary']),
      reserveIn: serializer.fromJson<int>(json['reserveIn']),
      deficitFromSalary: serializer.fromJson<int>(json['deficitFromSalary']),
      previousCycleId: serializer.fromJson<int?>(json['previousCycleId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'status': serializer.toJson<String>($CyclesTable.$converterstatus.toJson(status)),
      'baseSalary': serializer.toJson<int>(baseSalary),
      'reserveIn': serializer.toJson<int>(reserveIn),
      'deficitFromSalary': serializer.toJson<int>(deficitFromSalary),
      'previousCycleId': serializer.toJson<int?>(previousCycleId),
    };
  }

  Cycle copyWith({
    int? id,
    DateTime? startedAt,
    Value<DateTime?> closedAt = const Value.absent(),
    CycleStatus? status,
    int? baseSalary,
    int? reserveIn,
    int? deficitFromSalary,
    Value<int?> previousCycleId = const Value.absent(),
  }) => Cycle(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    status: status ?? this.status,
    baseSalary: baseSalary ?? this.baseSalary,
    reserveIn: reserveIn ?? this.reserveIn,
    deficitFromSalary: deficitFromSalary ?? this.deficitFromSalary,
    previousCycleId: previousCycleId.present ? previousCycleId.value : this.previousCycleId,
  );
  Cycle copyWithCompanion(CyclesCompanion data) {
    return Cycle(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      status: data.status.present ? data.status.value : this.status,
      baseSalary: data.baseSalary.present ? data.baseSalary.value : this.baseSalary,
      reserveIn: data.reserveIn.present ? data.reserveIn.value : this.reserveIn,
      deficitFromSalary: data.deficitFromSalary.present ? data.deficitFromSalary.value : this.deficitFromSalary,
      previousCycleId: data.previousCycleId.present ? data.previousCycleId.value : this.previousCycleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cycle(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('status: $status, ')
          ..write('baseSalary: $baseSalary, ')
          ..write('reserveIn: $reserveIn, ')
          ..write('deficitFromSalary: $deficitFromSalary, ')
          ..write('previousCycleId: $previousCycleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, startedAt, closedAt, status, baseSalary, reserveIn, deficitFromSalary, previousCycleId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cycle &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.closedAt == this.closedAt &&
          other.status == this.status &&
          other.baseSalary == this.baseSalary &&
          other.reserveIn == this.reserveIn &&
          other.deficitFromSalary == this.deficitFromSalary &&
          other.previousCycleId == this.previousCycleId);
}

class CyclesCompanion extends UpdateCompanion<Cycle> {
  final Value<int> id;
  final Value<DateTime> startedAt;
  final Value<DateTime?> closedAt;
  final Value<CycleStatus> status;
  final Value<int> baseSalary;
  final Value<int> reserveIn;
  final Value<int> deficitFromSalary;
  final Value<int?> previousCycleId;
  const CyclesCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.baseSalary = const Value.absent(),
    this.reserveIn = const Value.absent(),
    this.deficitFromSalary = const Value.absent(),
    this.previousCycleId = const Value.absent(),
  });
  CyclesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startedAt,
    this.closedAt = const Value.absent(),
    required CycleStatus status,
    this.baseSalary = const Value.absent(),
    this.reserveIn = const Value.absent(),
    this.deficitFromSalary = const Value.absent(),
    this.previousCycleId = const Value.absent(),
  }) : startedAt = Value(startedAt),
       status = Value(status);
  static Insertable<Cycle> custom({
    Expression<int>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? closedAt,
    Expression<String>? status,
    Expression<int>? baseSalary,
    Expression<int>? reserveIn,
    Expression<int>? deficitFromSalary,
    Expression<int>? previousCycleId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (status != null) 'status': status,
      if (baseSalary != null) 'base_salary': baseSalary,
      if (reserveIn != null) 'reserve_in': reserveIn,
      if (deficitFromSalary != null) 'deficit_from_salary': deficitFromSalary,
      if (previousCycleId != null) 'previous_cycle_id': previousCycleId,
    });
  }

  CyclesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? startedAt,
    Value<DateTime?>? closedAt,
    Value<CycleStatus>? status,
    Value<int>? baseSalary,
    Value<int>? reserveIn,
    Value<int>? deficitFromSalary,
    Value<int?>? previousCycleId,
  }) {
    return CyclesCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      closedAt: closedAt ?? this.closedAt,
      status: status ?? this.status,
      baseSalary: baseSalary ?? this.baseSalary,
      reserveIn: reserveIn ?? this.reserveIn,
      deficitFromSalary: deficitFromSalary ?? this.deficitFromSalary,
      previousCycleId: previousCycleId ?? this.previousCycleId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>($CyclesTable.$converterstatus.toSql(status.value));
    }
    if (baseSalary.present) {
      map['base_salary'] = Variable<int>(baseSalary.value);
    }
    if (reserveIn.present) {
      map['reserve_in'] = Variable<int>(reserveIn.value);
    }
    if (deficitFromSalary.present) {
      map['deficit_from_salary'] = Variable<int>(deficitFromSalary.value);
    }
    if (previousCycleId.present) {
      map['previous_cycle_id'] = Variable<int>(previousCycleId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CyclesCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('status: $status, ')
          ..write('baseSalary: $baseSalary, ')
          ..write('reserveIn: $reserveIn, ')
          ..write('deficitFromSalary: $deficitFromSalary, ')
          ..write('previousCycleId: $previousCycleId')
          ..write(')'))
        .toString();
  }
}

class $SalaryItemsTable extends SalaryItems with TableInfo<$SalaryItemsTable, SalaryItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalaryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _cycleIdMeta = const VerificationMeta('cycleId');
  @override
  late final GeneratedColumn<int> cycleId = GeneratedColumn<int>(
    'cycle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cycles (id)'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SalaryItemType, String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<SalaryItemType>($SalaryItemsTable.$convertertype);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, cycleId, type, name, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'salary_items';
  @override
  VerificationContext validateIntegrity(Insertable<SalaryItem> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cycle_id')) {
      context.handle(_cycleIdMeta, cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta));
    } else if (isInserting) {
      context.missing(_cycleIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta, amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SalaryItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SalaryItem(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cycleId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cycle_id'])!,
      type: $SalaryItemsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      ),
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      amount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
    );
  }

  @override
  $SalaryItemsTable createAlias(String alias) {
    return $SalaryItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SalaryItemType, String, String> $convertertype = const EnumNameConverter<SalaryItemType>(
    SalaryItemType.values,
  );
}

class SalaryItem extends DataClass implements Insertable<SalaryItem> {
  final int id;
  final int cycleId;
  final SalaryItemType type;
  final String name;
  final int amount;
  const SalaryItem({
    required this.id,
    required this.cycleId,
    required this.type,
    required this.name,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cycle_id'] = Variable<int>(cycleId);
    {
      map['type'] = Variable<String>($SalaryItemsTable.$convertertype.toSql(type));
    }
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  SalaryItemsCompanion toCompanion(bool nullToAbsent) {
    return SalaryItemsCompanion(
      id: Value(id),
      cycleId: Value(cycleId),
      type: Value(type),
      name: Value(name),
      amount: Value(amount),
    );
  }

  factory SalaryItem.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SalaryItem(
      id: serializer.fromJson<int>(json['id']),
      cycleId: serializer.fromJson<int>(json['cycleId']),
      type: $SalaryItemsTable.$convertertype.fromJson(serializer.fromJson<String>(json['type'])),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cycleId': serializer.toJson<int>(cycleId),
      'type': serializer.toJson<String>($SalaryItemsTable.$convertertype.toJson(type)),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<int>(amount),
    };
  }

  SalaryItem copyWith({int? id, int? cycleId, SalaryItemType? type, String? name, int? amount}) => SalaryItem(
    id: id ?? this.id,
    cycleId: cycleId ?? this.cycleId,
    type: type ?? this.type,
    name: name ?? this.name,
    amount: amount ?? this.amount,
  );
  SalaryItem copyWithCompanion(SalaryItemsCompanion data) {
    return SalaryItem(
      id: data.id.present ? data.id.value : this.id,
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SalaryItem(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cycleId, type, name, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SalaryItem &&
          other.id == this.id &&
          other.cycleId == this.cycleId &&
          other.type == this.type &&
          other.name == this.name &&
          other.amount == this.amount);
}

class SalaryItemsCompanion extends UpdateCompanion<SalaryItem> {
  final Value<int> id;
  final Value<int> cycleId;
  final Value<SalaryItemType> type;
  final Value<String> name;
  final Value<int> amount;
  const SalaryItemsCompanion({
    this.id = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
  });
  SalaryItemsCompanion.insert({
    this.id = const Value.absent(),
    required int cycleId,
    required SalaryItemType type,
    required String name,
    required int amount,
  }) : cycleId = Value(cycleId),
       type = Value(type),
       name = Value(name),
       amount = Value(amount);
  static Insertable<SalaryItem> custom({
    Expression<int>? id,
    Expression<int>? cycleId,
    Expression<String>? type,
    Expression<String>? name,
    Expression<int>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cycleId != null) 'cycle_id': cycleId,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
    });
  }

  SalaryItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? cycleId,
    Value<SalaryItemType>? type,
    Value<String>? name,
    Value<int>? amount,
  }) {
    return SalaryItemsCompanion(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      type: type ?? this.type,
      name: name ?? this.name,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cycleId.present) {
      map['cycle_id'] = Variable<int>(cycleId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>($SalaryItemsTable.$convertertype.toSql(type.value));
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalaryItemsCompanion(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

class $AllocationsTable extends Allocations with TableInfo<$AllocationsTable, Allocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _cycleIdMeta = const VerificationMeta('cycleId');
  @override
  late final GeneratedColumn<int> cycleId = GeneratedColumn<int>(
    'cycle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cycles (id)'),
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta('envelopeId');
  @override
  late final GeneratedColumn<int> envelopeId = GeneratedColumn<int>(
    'envelope_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES envelopes (id)'),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, cycleId, envelopeId, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocations';
  @override
  VerificationContext validateIntegrity(Insertable<Allocation> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cycle_id')) {
      context.handle(_cycleIdMeta, cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta));
    } else if (isInserting) {
      context.missing(_cycleIdMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(_envelopeIdMeta, envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta));
    } else if (isInserting) {
      context.missing(_envelopeIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta, amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {cycleId, envelopeId},
  ];
  @override
  Allocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Allocation(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cycleId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cycle_id'])!,
      envelopeId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}envelope_id'])!,
      amount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
    );
  }

  @override
  $AllocationsTable createAlias(String alias) {
    return $AllocationsTable(attachedDatabase, alias);
  }
}

class Allocation extends DataClass implements Insertable<Allocation> {
  final int id;
  final int cycleId;
  final int envelopeId;
  final int amount;
  const Allocation({required this.id, required this.cycleId, required this.envelopeId, required this.amount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cycle_id'] = Variable<int>(cycleId);
    map['envelope_id'] = Variable<int>(envelopeId);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  AllocationsCompanion toCompanion(bool nullToAbsent) {
    return AllocationsCompanion(
      id: Value(id),
      cycleId: Value(cycleId),
      envelopeId: Value(envelopeId),
      amount: Value(amount),
    );
  }

  factory Allocation.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Allocation(
      id: serializer.fromJson<int>(json['id']),
      cycleId: serializer.fromJson<int>(json['cycleId']),
      envelopeId: serializer.fromJson<int>(json['envelopeId']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cycleId': serializer.toJson<int>(cycleId),
      'envelopeId': serializer.toJson<int>(envelopeId),
      'amount': serializer.toJson<int>(amount),
    };
  }

  Allocation copyWith({int? id, int? cycleId, int? envelopeId, int? amount}) => Allocation(
    id: id ?? this.id,
    cycleId: cycleId ?? this.cycleId,
    envelopeId: envelopeId ?? this.envelopeId,
    amount: amount ?? this.amount,
  );
  Allocation copyWithCompanion(AllocationsCompanion data) {
    return Allocation(
      id: data.id.present ? data.id.value : this.id,
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      envelopeId: data.envelopeId.present ? data.envelopeId.value : this.envelopeId,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Allocation(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cycleId, envelopeId, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Allocation &&
          other.id == this.id &&
          other.cycleId == this.cycleId &&
          other.envelopeId == this.envelopeId &&
          other.amount == this.amount);
}

class AllocationsCompanion extends UpdateCompanion<Allocation> {
  final Value<int> id;
  final Value<int> cycleId;
  final Value<int> envelopeId;
  final Value<int> amount;
  const AllocationsCompanion({
    this.id = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.amount = const Value.absent(),
  });
  AllocationsCompanion.insert({
    this.id = const Value.absent(),
    required int cycleId,
    required int envelopeId,
    required int amount,
  }) : cycleId = Value(cycleId),
       envelopeId = Value(envelopeId),
       amount = Value(amount);
  static Insertable<Allocation> custom({
    Expression<int>? id,
    Expression<int>? cycleId,
    Expression<int>? envelopeId,
    Expression<int>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cycleId != null) 'cycle_id': cycleId,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (amount != null) 'amount': amount,
    });
  }

  AllocationsCompanion copyWith({Value<int>? id, Value<int>? cycleId, Value<int>? envelopeId, Value<int>? amount}) {
    return AllocationsCompanion(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      envelopeId: envelopeId ?? this.envelopeId,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cycleId.present) {
      map['cycle_id'] = Variable<int>(cycleId.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<int>(envelopeId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationsCompanion(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, Expense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _cycleIdMeta = const VerificationMeta('cycleId');
  @override
  late final GeneratedColumn<int> cycleId = GeneratedColumn<int>(
    'cycle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cycles (id)'),
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta('envelopeId');
  @override
  late final GeneratedColumn<int> envelopeId = GeneratedColumn<int>(
    'envelope_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES envelopes (id)'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExpenseKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ExpenseKind>($ExpensesTable.$converterkind);
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, cycleId, envelopeId, date, amount, note, kind, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(Insertable<Expense> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cycle_id')) {
      context.handle(_cycleIdMeta, cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta));
    } else if (isInserting) {
      context.missing(_cycleIdMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(_envelopeIdMeta, envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta));
    } else if (isInserting) {
      context.missing(_envelopeIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta, amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Expense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Expense(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cycleId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cycle_id'])!,
      envelopeId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}envelope_id'])!,
      date: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      amount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      kind: $ExpensesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExpenseKind, String, String> $converterkind = const EnumNameConverter<ExpenseKind>(
    ExpenseKind.values,
  );
}

class Expense extends DataClass implements Insertable<Expense> {
  final int id;
  final int cycleId;
  final int envelopeId;
  final DateTime date;

  /// Positive = money out. Adjustments may be negative.
  final int amount;
  final String note;
  final ExpenseKind kind;
  final DateTime createdAt;
  const Expense({
    required this.id,
    required this.cycleId,
    required this.envelopeId,
    required this.date,
    required this.amount,
    required this.note,
    required this.kind,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cycle_id'] = Variable<int>(cycleId);
    map['envelope_id'] = Variable<int>(envelopeId);
    map['date'] = Variable<DateTime>(date);
    map['amount'] = Variable<int>(amount);
    map['note'] = Variable<String>(note);
    {
      map['kind'] = Variable<String>($ExpensesTable.$converterkind.toSql(kind));
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      cycleId: Value(cycleId),
      envelopeId: Value(envelopeId),
      date: Value(date),
      amount: Value(amount),
      note: Value(note),
      kind: Value(kind),
      createdAt: Value(createdAt),
    );
  }

  factory Expense.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Expense(
      id: serializer.fromJson<int>(json['id']),
      cycleId: serializer.fromJson<int>(json['cycleId']),
      envelopeId: serializer.fromJson<int>(json['envelopeId']),
      date: serializer.fromJson<DateTime>(json['date']),
      amount: serializer.fromJson<int>(json['amount']),
      note: serializer.fromJson<String>(json['note']),
      kind: $ExpensesTable.$converterkind.fromJson(serializer.fromJson<String>(json['kind'])),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cycleId': serializer.toJson<int>(cycleId),
      'envelopeId': serializer.toJson<int>(envelopeId),
      'date': serializer.toJson<DateTime>(date),
      'amount': serializer.toJson<int>(amount),
      'note': serializer.toJson<String>(note),
      'kind': serializer.toJson<String>($ExpensesTable.$converterkind.toJson(kind)),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Expense copyWith({
    int? id,
    int? cycleId,
    int? envelopeId,
    DateTime? date,
    int? amount,
    String? note,
    ExpenseKind? kind,
    DateTime? createdAt,
  }) => Expense(
    id: id ?? this.id,
    cycleId: cycleId ?? this.cycleId,
    envelopeId: envelopeId ?? this.envelopeId,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    note: note ?? this.note,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
  );
  Expense copyWithCompanion(ExpensesCompanion data) {
    return Expense(
      id: data.id.present ? data.id.value : this.id,
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      envelopeId: data.envelopeId.present ? data.envelopeId.value : this.envelopeId,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Expense(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cycleId, envelopeId, date, amount, note, kind, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.id == this.id &&
          other.cycleId == this.cycleId &&
          other.envelopeId == this.envelopeId &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.note == this.note &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt);
}

class ExpensesCompanion extends UpdateCompanion<Expense> {
  final Value<int> id;
  final Value<int> cycleId;
  final Value<int> envelopeId;
  final Value<DateTime> date;
  final Value<int> amount;
  final Value<String> note;
  final Value<ExpenseKind> kind;
  final Value<DateTime> createdAt;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.id = const Value.absent(),
    required int cycleId,
    required int envelopeId,
    required DateTime date,
    required int amount,
    this.note = const Value.absent(),
    required ExpenseKind kind,
    required DateTime createdAt,
  }) : cycleId = Value(cycleId),
       envelopeId = Value(envelopeId),
       date = Value(date),
       amount = Value(amount),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<Expense> custom({
    Expression<int>? id,
    Expression<int>? cycleId,
    Expression<int>? envelopeId,
    Expression<DateTime>? date,
    Expression<int>? amount,
    Expression<String>? note,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cycleId != null) 'cycle_id': cycleId,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ExpensesCompanion copyWith({
    Value<int>? id,
    Value<int>? cycleId,
    Value<int>? envelopeId,
    Value<DateTime>? date,
    Value<int>? amount,
    Value<String>? note,
    Value<ExpenseKind>? kind,
    Value<DateTime>? createdAt,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      envelopeId: envelopeId ?? this.envelopeId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cycleId.present) {
      map['cycle_id'] = Variable<int>(cycleId.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<int>(envelopeId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($ExpensesTable.$converterkind.toSql(kind.value));
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MovementsTable extends Movements with TableInfo<$MovementsTable, Movement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _cycleIdMeta = const VerificationMeta('cycleId');
  @override
  late final GeneratedColumn<int> cycleId = GeneratedColumn<int>(
    'cycle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cycles (id)'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MovementKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<MovementKind>($MovementsTable.$converterkind);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromEnvelopeIdMeta = const VerificationMeta('fromEnvelopeId');
  @override
  late final GeneratedColumn<int> fromEnvelopeId = GeneratedColumn<int>(
    'from_envelope_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES envelopes (id)'),
  );
  static const VerificationMeta _toEnvelopeIdMeta = const VerificationMeta('toEnvelopeId');
  @override
  late final GeneratedColumn<int> toEnvelopeId = GeneratedColumn<int>(
    'to_envelope_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES envelopes (id)'),
  );
  static const VerificationMeta _destinationIdMeta = const VerificationMeta('destinationId');
  @override
  late final GeneratedColumn<int> destinationId = GeneratedColumn<int>(
    'destination_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES destinations (id)'),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fromPaydayMeta = const VerificationMeta('fromPayday');
  @override
  late final GeneratedColumn<bool> fromPayday = GeneratedColumn<bool>(
    'from_payday',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("from_payday" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cycleId,
    kind,
    date,
    fromEnvelopeId,
    toEnvelopeId,
    destinationId,
    amount,
    note,
    fromPayday,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movements';
  @override
  VerificationContext validateIntegrity(Insertable<Movement> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cycle_id')) {
      context.handle(_cycleIdMeta, cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta));
    } else if (isInserting) {
      context.missing(_cycleIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('from_envelope_id')) {
      context.handle(
        _fromEnvelopeIdMeta,
        fromEnvelopeId.isAcceptableOrUnknown(data['from_envelope_id']!, _fromEnvelopeIdMeta),
      );
    }
    if (data.containsKey('to_envelope_id')) {
      context.handle(_toEnvelopeIdMeta, toEnvelopeId.isAcceptableOrUnknown(data['to_envelope_id']!, _toEnvelopeIdMeta));
    }
    if (data.containsKey('destination_id')) {
      context.handle(
        _destinationIdMeta,
        destinationId.isAcceptableOrUnknown(data['destination_id']!, _destinationIdMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta, amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('from_payday')) {
      context.handle(_fromPaydayMeta, fromPayday.isAcceptableOrUnknown(data['from_payday']!, _fromPaydayMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Movement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Movement(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cycleId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cycle_id'])!,
      kind: $MovementsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      date: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      fromEnvelopeId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}from_envelope_id']),
      toEnvelopeId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}to_envelope_id']),
      destinationId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}destination_id']),
      amount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      fromPayday: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}from_payday'])!,
    );
  }

  @override
  $MovementsTable createAlias(String alias) {
    return $MovementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MovementKind, String, String> $converterkind = const EnumNameConverter<MovementKind>(
    MovementKind.values,
  );
}

class Movement extends DataClass implements Insertable<Movement> {
  final int id;
  final int cycleId;
  final MovementKind kind;
  final DateTime date;
  final int? fromEnvelopeId;
  final int? toEnvelopeId;
  final int? destinationId;
  final int amount;
  final String note;

  /// Created by the payday process (removed when the payday is undone).
  final bool fromPayday;
  const Movement({
    required this.id,
    required this.cycleId,
    required this.kind,
    required this.date,
    this.fromEnvelopeId,
    this.toEnvelopeId,
    this.destinationId,
    required this.amount,
    required this.note,
    required this.fromPayday,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cycle_id'] = Variable<int>(cycleId);
    {
      map['kind'] = Variable<String>($MovementsTable.$converterkind.toSql(kind));
    }
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || fromEnvelopeId != null) {
      map['from_envelope_id'] = Variable<int>(fromEnvelopeId);
    }
    if (!nullToAbsent || toEnvelopeId != null) {
      map['to_envelope_id'] = Variable<int>(toEnvelopeId);
    }
    if (!nullToAbsent || destinationId != null) {
      map['destination_id'] = Variable<int>(destinationId);
    }
    map['amount'] = Variable<int>(amount);
    map['note'] = Variable<String>(note);
    map['from_payday'] = Variable<bool>(fromPayday);
    return map;
  }

  MovementsCompanion toCompanion(bool nullToAbsent) {
    return MovementsCompanion(
      id: Value(id),
      cycleId: Value(cycleId),
      kind: Value(kind),
      date: Value(date),
      fromEnvelopeId: fromEnvelopeId == null && nullToAbsent ? const Value.absent() : Value(fromEnvelopeId),
      toEnvelopeId: toEnvelopeId == null && nullToAbsent ? const Value.absent() : Value(toEnvelopeId),
      destinationId: destinationId == null && nullToAbsent ? const Value.absent() : Value(destinationId),
      amount: Value(amount),
      note: Value(note),
      fromPayday: Value(fromPayday),
    );
  }

  factory Movement.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Movement(
      id: serializer.fromJson<int>(json['id']),
      cycleId: serializer.fromJson<int>(json['cycleId']),
      kind: $MovementsTable.$converterkind.fromJson(serializer.fromJson<String>(json['kind'])),
      date: serializer.fromJson<DateTime>(json['date']),
      fromEnvelopeId: serializer.fromJson<int?>(json['fromEnvelopeId']),
      toEnvelopeId: serializer.fromJson<int?>(json['toEnvelopeId']),
      destinationId: serializer.fromJson<int?>(json['destinationId']),
      amount: serializer.fromJson<int>(json['amount']),
      note: serializer.fromJson<String>(json['note']),
      fromPayday: serializer.fromJson<bool>(json['fromPayday']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cycleId': serializer.toJson<int>(cycleId),
      'kind': serializer.toJson<String>($MovementsTable.$converterkind.toJson(kind)),
      'date': serializer.toJson<DateTime>(date),
      'fromEnvelopeId': serializer.toJson<int?>(fromEnvelopeId),
      'toEnvelopeId': serializer.toJson<int?>(toEnvelopeId),
      'destinationId': serializer.toJson<int?>(destinationId),
      'amount': serializer.toJson<int>(amount),
      'note': serializer.toJson<String>(note),
      'fromPayday': serializer.toJson<bool>(fromPayday),
    };
  }

  Movement copyWith({
    int? id,
    int? cycleId,
    MovementKind? kind,
    DateTime? date,
    Value<int?> fromEnvelopeId = const Value.absent(),
    Value<int?> toEnvelopeId = const Value.absent(),
    Value<int?> destinationId = const Value.absent(),
    int? amount,
    String? note,
    bool? fromPayday,
  }) => Movement(
    id: id ?? this.id,
    cycleId: cycleId ?? this.cycleId,
    kind: kind ?? this.kind,
    date: date ?? this.date,
    fromEnvelopeId: fromEnvelopeId.present ? fromEnvelopeId.value : this.fromEnvelopeId,
    toEnvelopeId: toEnvelopeId.present ? toEnvelopeId.value : this.toEnvelopeId,
    destinationId: destinationId.present ? destinationId.value : this.destinationId,
    amount: amount ?? this.amount,
    note: note ?? this.note,
    fromPayday: fromPayday ?? this.fromPayday,
  );
  Movement copyWithCompanion(MovementsCompanion data) {
    return Movement(
      id: data.id.present ? data.id.value : this.id,
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      date: data.date.present ? data.date.value : this.date,
      fromEnvelopeId: data.fromEnvelopeId.present ? data.fromEnvelopeId.value : this.fromEnvelopeId,
      toEnvelopeId: data.toEnvelopeId.present ? data.toEnvelopeId.value : this.toEnvelopeId,
      destinationId: data.destinationId.present ? data.destinationId.value : this.destinationId,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
      fromPayday: data.fromPayday.present ? data.fromPayday.value : this.fromPayday,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Movement(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('fromEnvelopeId: $fromEnvelopeId, ')
          ..write('toEnvelopeId: $toEnvelopeId, ')
          ..write('destinationId: $destinationId, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('fromPayday: $fromPayday')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, cycleId, kind, date, fromEnvelopeId, toEnvelopeId, destinationId, amount, note, fromPayday);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Movement &&
          other.id == this.id &&
          other.cycleId == this.cycleId &&
          other.kind == this.kind &&
          other.date == this.date &&
          other.fromEnvelopeId == this.fromEnvelopeId &&
          other.toEnvelopeId == this.toEnvelopeId &&
          other.destinationId == this.destinationId &&
          other.amount == this.amount &&
          other.note == this.note &&
          other.fromPayday == this.fromPayday);
}

class MovementsCompanion extends UpdateCompanion<Movement> {
  final Value<int> id;
  final Value<int> cycleId;
  final Value<MovementKind> kind;
  final Value<DateTime> date;
  final Value<int?> fromEnvelopeId;
  final Value<int?> toEnvelopeId;
  final Value<int?> destinationId;
  final Value<int> amount;
  final Value<String> note;
  final Value<bool> fromPayday;
  const MovementsCompanion({
    this.id = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.date = const Value.absent(),
    this.fromEnvelopeId = const Value.absent(),
    this.toEnvelopeId = const Value.absent(),
    this.destinationId = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
    this.fromPayday = const Value.absent(),
  });
  MovementsCompanion.insert({
    this.id = const Value.absent(),
    required int cycleId,
    required MovementKind kind,
    required DateTime date,
    this.fromEnvelopeId = const Value.absent(),
    this.toEnvelopeId = const Value.absent(),
    this.destinationId = const Value.absent(),
    required int amount,
    this.note = const Value.absent(),
    this.fromPayday = const Value.absent(),
  }) : cycleId = Value(cycleId),
       kind = Value(kind),
       date = Value(date),
       amount = Value(amount);
  static Insertable<Movement> custom({
    Expression<int>? id,
    Expression<int>? cycleId,
    Expression<String>? kind,
    Expression<DateTime>? date,
    Expression<int>? fromEnvelopeId,
    Expression<int>? toEnvelopeId,
    Expression<int>? destinationId,
    Expression<int>? amount,
    Expression<String>? note,
    Expression<bool>? fromPayday,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cycleId != null) 'cycle_id': cycleId,
      if (kind != null) 'kind': kind,
      if (date != null) 'date': date,
      if (fromEnvelopeId != null) 'from_envelope_id': fromEnvelopeId,
      if (toEnvelopeId != null) 'to_envelope_id': toEnvelopeId,
      if (destinationId != null) 'destination_id': destinationId,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
      if (fromPayday != null) 'from_payday': fromPayday,
    });
  }

  MovementsCompanion copyWith({
    Value<int>? id,
    Value<int>? cycleId,
    Value<MovementKind>? kind,
    Value<DateTime>? date,
    Value<int?>? fromEnvelopeId,
    Value<int?>? toEnvelopeId,
    Value<int?>? destinationId,
    Value<int>? amount,
    Value<String>? note,
    Value<bool>? fromPayday,
  }) {
    return MovementsCompanion(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      kind: kind ?? this.kind,
      date: date ?? this.date,
      fromEnvelopeId: fromEnvelopeId ?? this.fromEnvelopeId,
      toEnvelopeId: toEnvelopeId ?? this.toEnvelopeId,
      destinationId: destinationId ?? this.destinationId,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      fromPayday: fromPayday ?? this.fromPayday,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cycleId.present) {
      map['cycle_id'] = Variable<int>(cycleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($MovementsTable.$converterkind.toSql(kind.value));
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (fromEnvelopeId.present) {
      map['from_envelope_id'] = Variable<int>(fromEnvelopeId.value);
    }
    if (toEnvelopeId.present) {
      map['to_envelope_id'] = Variable<int>(toEnvelopeId.value);
    }
    if (destinationId.present) {
      map['destination_id'] = Variable<int>(destinationId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (fromPayday.present) {
      map['from_payday'] = Variable<bool>(fromPayday.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovementsCompanion(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('fromEnvelopeId: $fromEnvelopeId, ')
          ..write('toEnvelopeId: $toEnvelopeId, ')
          ..write('destinationId: $destinationId, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('fromPayday: $fromPayday')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  VerificationContext validateIntegrity(Insertable<Setting> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  Setting copyWith({String? key, String? value}) => Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({required String key, required String value, this.rowid = const Value.absent()})
    : key = Value(key),
      value = Value(value);
  static Insertable<Setting> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $EnvelopeGroupsTable envelopeGroups = $EnvelopeGroupsTable(this);
  late final $EnvelopesTable envelopes = $EnvelopesTable(this);
  late final $DestinationsTable destinations = $DestinationsTable(this);
  late final $CyclesTable cycles = $CyclesTable(this);
  late final $SalaryItemsTable salaryItems = $SalaryItemsTable(this);
  late final $AllocationsTable allocations = $AllocationsTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $MovementsTable movements = $MovementsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    envelopeGroups,
    envelopes,
    destinations,
    cycles,
    salaryItems,
    allocations,
    expenses,
    movements,
    settings,
  ];
}

typedef $$EnvelopeGroupsTableCreateCompanionBuilder = EnvelopeGroupsCompanion Function({
  Value<int> id,
  required String name,
  Value<int> sortOrder,
  Value<bool> archived,
});
typedef $$EnvelopeGroupsTableUpdateCompanionBuilder = EnvelopeGroupsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> sortOrder,
  Value<bool> archived,
});

final class $$EnvelopeGroupsTableReferences extends BaseReferences<_$AppDatabase, $EnvelopeGroupsTable, EnvelopeGroup> {
  $$EnvelopeGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EnvelopesTable, List<Envelope>> _envelopesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.envelopes, aliasName: 'envelope_groups__id__envelopes__group_id');

  $$EnvelopesTableProcessedTableManager get envelopesRefs {
    final manager = $$EnvelopesTableTableManager(
      $_db,
      $_db.envelopes,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_envelopesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$EnvelopeGroupsTableFilterComposer extends Composer<_$AppDatabase, $EnvelopeGroupsTable> {
  $$EnvelopeGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnFilters(column));

  Expression<bool> envelopesRefs(Expression<bool> Function($$EnvelopesTableFilterComposer f) f) {
    final $$EnvelopesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.groupId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableFilterComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EnvelopeGroupsTableOrderingComposer extends Composer<_$AppDatabase, $EnvelopeGroupsTable> {
  $$EnvelopeGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnOrderings(column));
}

class $$EnvelopeGroupsTableAnnotationComposer extends Composer<_$AppDatabase, $EnvelopeGroupsTable> {
  $$EnvelopeGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get archived => $composableBuilder(column: $table.archived, builder: (column) => column);

  Expression<T> envelopesRefs<T extends Object>(Expression<T> Function($$EnvelopesTableAnnotationComposer a) f) {
    final $$EnvelopesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.groupId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableAnnotationComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EnvelopeGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EnvelopeGroupsTable,
          EnvelopeGroup,
          $$EnvelopeGroupsTableFilterComposer,
          $$EnvelopeGroupsTableOrderingComposer,
          $$EnvelopeGroupsTableAnnotationComposer,
          $$EnvelopeGroupsTableCreateCompanionBuilder,
          $$EnvelopeGroupsTableUpdateCompanionBuilder,
          (EnvelopeGroup, $$EnvelopeGroupsTableReferences),
          EnvelopeGroup,
          PrefetchHooks Function({bool envelopesRefs})
        > {
  $$EnvelopeGroupsTableTableManager(_$AppDatabase db, $EnvelopeGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$EnvelopeGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$EnvelopeGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$EnvelopeGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> archived = const Value.absent(),
          }) => EnvelopeGroupsCompanion(id: id, name: name, sortOrder: sortOrder, archived: archived),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<int> sortOrder = const Value.absent(),
            Value<bool> archived = const Value.absent(),
          }) => EnvelopeGroupsCompanion.insert(id: id, name: name, sortOrder: sortOrder, archived: archived),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EnvelopeGroupsTable, EnvelopeGroup>(table),
                  $$EnvelopeGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({envelopesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (envelopesRefs) db.envelopes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (envelopesRefs)
                    await $_getPrefetchedDataByColumns<EnvelopeGroup, $EnvelopeGroupsTable, Envelope, $EnvelopesTable>(
                      currentTable: table,
                      referencedTable: $$EnvelopeGroupsTableReferences._envelopesRefsTable(db),
                      managerFromTypedResult: (p0) => $$EnvelopeGroupsTableReferences(db, table, p0).envelopesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EnvelopeGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EnvelopeGroupsTable,
      EnvelopeGroup,
      $$EnvelopeGroupsTableFilterComposer,
      $$EnvelopeGroupsTableOrderingComposer,
      $$EnvelopeGroupsTableAnnotationComposer,
      $$EnvelopeGroupsTableCreateCompanionBuilder,
      $$EnvelopeGroupsTableUpdateCompanionBuilder,
      (EnvelopeGroup, $$EnvelopeGroupsTableReferences),
      EnvelopeGroup,
      PrefetchHooks Function({bool envelopesRefs})
    >;
typedef $$EnvelopesTableCreateCompanionBuilder = EnvelopesCompanion Function({
  Value<int> id,
  required int groupId,
  required String name,
  required EnvelopeMode mode,
  Value<int> sortOrder,
  Value<bool> archived,
  Value<int> planned,
});
typedef $$EnvelopesTableUpdateCompanionBuilder = EnvelopesCompanion Function({
  Value<int> id,
  Value<int> groupId,
  Value<String> name,
  Value<EnvelopeMode> mode,
  Value<int> sortOrder,
  Value<bool> archived,
  Value<int> planned,
});

final class $$EnvelopesTableReferences extends BaseReferences<_$AppDatabase, $EnvelopesTable, Envelope> {
  $$EnvelopesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EnvelopeGroupsTable _groupIdTable(_$AppDatabase db) =>
      db.envelopeGroups.createAlias('envelopes__group_id__envelope_groups__id');

  $$EnvelopeGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$EnvelopeGroupsTableTableManager(
      $_db,
      $_db.envelopeGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$AllocationsTable, List<Allocation>> _allocationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.allocations, aliasName: 'envelopes__id__allocations__envelope_id');

  $$AllocationsTableProcessedTableManager get allocationsRefs {
    final manager = $$AllocationsTableTableManager(
      $_db,
      $_db.allocations,
    ).filter((f) => f.envelopeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_allocationsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.expenses, aliasName: 'envelopes__id__expenses__envelope_id');

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.envelopeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MovementsTable, List<Movement>> _outgoingMovementsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.movements, aliasName: 'envelopes__id__movements__from_envelope_id');

  $$MovementsTableProcessedTableManager get outgoingMovements {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.fromEnvelopeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outgoingMovementsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MovementsTable, List<Movement>> _incomingMovementsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.movements, aliasName: 'envelopes__id__movements__to_envelope_id');

  $$MovementsTableProcessedTableManager get incomingMovements {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.toEnvelopeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_incomingMovementsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$EnvelopesTableFilterComposer extends Composer<_$AppDatabase, $EnvelopesTable> {
  $$EnvelopesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<EnvelopeMode, EnvelopeMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get planned =>
      $composableBuilder(column: $table.planned, builder: (column) => ColumnFilters(column));

  $$EnvelopeGroupsTableFilterComposer get groupId {
    final $$EnvelopeGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.envelopeGroups,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopeGroupsTableFilterComposer(
            $db: $db,
            $table: $db.envelopeGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> allocationsRefs(Expression<bool> Function($$AllocationsTableFilterComposer f) f) {
    final $$AllocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.envelopeId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AllocationsTableFilterComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesRefs(Expression<bool> Function($$ExpensesTableFilterComposer f) f) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.envelopeId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outgoingMovements(Expression<bool> Function($$MovementsTableFilterComposer f) f) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.fromEnvelopeId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomingMovements(Expression<bool> Function($$MovementsTableFilterComposer f) f) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.toEnvelopeId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EnvelopesTableOrderingComposer extends Composer<_$AppDatabase, $EnvelopesTable> {
  $$EnvelopesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get planned =>
      $composableBuilder(column: $table.planned, builder: (column) => ColumnOrderings(column));

  $$EnvelopeGroupsTableOrderingComposer get groupId {
    final $$EnvelopeGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.envelopeGroups,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopeGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.envelopeGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EnvelopesTableAnnotationComposer extends Composer<_$AppDatabase, $EnvelopesTable> {
  $$EnvelopesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EnvelopeMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get archived => $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get planned => $composableBuilder(column: $table.planned, builder: (column) => column);

  $$EnvelopeGroupsTableAnnotationComposer get groupId {
    final $$EnvelopeGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.envelopeGroups,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopeGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.envelopeGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> allocationsRefs<T extends Object>(Expression<T> Function($$AllocationsTableAnnotationComposer a) f) {
    final $$AllocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.envelopeId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AllocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensesRefs<T extends Object>(Expression<T> Function($$ExpensesTableAnnotationComposer a) f) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.envelopeId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outgoingMovements<T extends Object>(Expression<T> Function($$MovementsTableAnnotationComposer a) f) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.fromEnvelopeId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incomingMovements<T extends Object>(Expression<T> Function($$MovementsTableAnnotationComposer a) f) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.toEnvelopeId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EnvelopesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EnvelopesTable,
          Envelope,
          $$EnvelopesTableFilterComposer,
          $$EnvelopesTableOrderingComposer,
          $$EnvelopesTableAnnotationComposer,
          $$EnvelopesTableCreateCompanionBuilder,
          $$EnvelopesTableUpdateCompanionBuilder,
          (Envelope, $$EnvelopesTableReferences),
          Envelope,
          PrefetchHooks Function({
            bool groupId,
            bool allocationsRefs,
            bool expensesRefs,
            bool outgoingMovements,
            bool incomingMovements,
          })
        > {
  $$EnvelopesTableTableManager(_$AppDatabase db, $EnvelopesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$EnvelopesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$EnvelopesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$EnvelopesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<EnvelopeMode> mode = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> planned = const Value.absent(),
              }) => EnvelopesCompanion(
                id: id,
                groupId: groupId,
                name: name,
                mode: mode,
                sortOrder: sortOrder,
                archived: archived,
                planned: planned,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required String name,
                required EnvelopeMode mode,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> planned = const Value.absent(),
              }) => EnvelopesCompanion.insert(
                id: id,
                groupId: groupId,
                name: name,
                mode: mode,
                sortOrder: sortOrder,
                archived: archived,
                planned: planned,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$EnvelopesTable, Envelope>(table), $$EnvelopesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback:
              ({
                groupId = false,
                allocationsRefs = false,
                expensesRefs = false,
                outgoingMovements = false,
                incomingMovements = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (allocationsRefs) db.allocations,
                    if (expensesRefs) db.expenses,
                    if (outgoingMovements) db.movements,
                    if (incomingMovements) db.movements,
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
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$EnvelopesTableReferences._groupIdTable(db),
                            referencedColumn: $$EnvelopesTableReferences._groupIdTable(db).id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (allocationsRefs)
                        await $_getPrefetchedDataByColumns<Envelope, $EnvelopesTable, Allocation, $AllocationsTable>(
                          currentTable: table,
                          referencedTable: $$EnvelopesTableReferences._allocationsRefsTable(db),
                          managerFromTypedResult: (p0) => $$EnvelopesTableReferences(db, table, p0).allocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'envelope_id',
                          typedResults: items,
                        ),
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<Envelope, $EnvelopesTable, Expense, $ExpensesTable>(
                          currentTable: table,
                          referencedTable: $$EnvelopesTableReferences._expensesRefsTable(db),
                          managerFromTypedResult: (p0) => $$EnvelopesTableReferences(db, table, p0).expensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'envelope_id',
                          typedResults: items,
                        ),
                      if (outgoingMovements)
                        await $_getPrefetchedDataByColumns<Envelope, $EnvelopesTable, Movement, $MovementsTable>(
                          currentTable: table,
                          referencedTable: $$EnvelopesTableReferences._outgoingMovementsTable(db),
                          managerFromTypedResult: (p0) => $$EnvelopesTableReferences(db, table, p0).outgoingMovements,
                          currentColumn: 'id',
                          referencedColumn: 'from_envelope_id',
                          typedResults: items,
                        ),
                      if (incomingMovements)
                        await $_getPrefetchedDataByColumns<Envelope, $EnvelopesTable, Movement, $MovementsTable>(
                          currentTable: table,
                          referencedTable: $$EnvelopesTableReferences._incomingMovementsTable(db),
                          managerFromTypedResult: (p0) => $$EnvelopesTableReferences(db, table, p0).incomingMovements,
                          currentColumn: 'id',
                          referencedColumn: 'to_envelope_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EnvelopesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EnvelopesTable,
      Envelope,
      $$EnvelopesTableFilterComposer,
      $$EnvelopesTableOrderingComposer,
      $$EnvelopesTableAnnotationComposer,
      $$EnvelopesTableCreateCompanionBuilder,
      $$EnvelopesTableUpdateCompanionBuilder,
      (Envelope, $$EnvelopesTableReferences),
      Envelope,
      PrefetchHooks Function({
        bool groupId,
        bool allocationsRefs,
        bool expensesRefs,
        bool outgoingMovements,
        bool incomingMovements,
      })
    >;
typedef $$DestinationsTableCreateCompanionBuilder = DestinationsCompanion Function({
  Value<int> id,
  required String name,
  Value<int> sortOrder,
  Value<bool> archived,
});
typedef $$DestinationsTableUpdateCompanionBuilder = DestinationsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> sortOrder,
  Value<bool> archived,
});

final class $$DestinationsTableReferences extends BaseReferences<_$AppDatabase, $DestinationsTable, Destination> {
  $$DestinationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MovementsTable, List<Movement>> _movementsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.movements, aliasName: 'destinations__id__movements__destination_id');

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.destinationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$DestinationsTableFilterComposer extends Composer<_$AppDatabase, $DestinationsTable> {
  $$DestinationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnFilters(column));

  Expression<bool> movementsRefs(Expression<bool> Function($$MovementsTableFilterComposer f) f) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.destinationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DestinationsTableOrderingComposer extends Composer<_$AppDatabase, $DestinationsTable> {
  $$DestinationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnOrderings(column));
}

class $$DestinationsTableAnnotationComposer extends Composer<_$AppDatabase, $DestinationsTable> {
  $$DestinationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get archived => $composableBuilder(column: $table.archived, builder: (column) => column);

  Expression<T> movementsRefs<T extends Object>(Expression<T> Function($$MovementsTableAnnotationComposer a) f) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.destinationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DestinationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DestinationsTable,
          Destination,
          $$DestinationsTableFilterComposer,
          $$DestinationsTableOrderingComposer,
          $$DestinationsTableAnnotationComposer,
          $$DestinationsTableCreateCompanionBuilder,
          $$DestinationsTableUpdateCompanionBuilder,
          (Destination, $$DestinationsTableReferences),
          Destination,
          PrefetchHooks Function({bool movementsRefs})
        > {
  $$DestinationsTableTableManager(_$AppDatabase db, $DestinationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$DestinationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$DestinationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$DestinationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> archived = const Value.absent(),
          }) => DestinationsCompanion(id: id, name: name, sortOrder: sortOrder, archived: archived),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<int> sortOrder = const Value.absent(),
            Value<bool> archived = const Value.absent(),
          }) => DestinationsCompanion.insert(id: id, name: name, sortOrder: sortOrder, archived: archived),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$DestinationsTable, Destination>(table), $$DestinationsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({movementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (movementsRefs) db.movements],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (movementsRefs)
                    await $_getPrefetchedDataByColumns<Destination, $DestinationsTable, Movement, $MovementsTable>(
                      currentTable: table,
                      referencedTable: $$DestinationsTableReferences._movementsRefsTable(db),
                      managerFromTypedResult: (p0) => $$DestinationsTableReferences(db, table, p0).movementsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'destination_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DestinationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DestinationsTable,
      Destination,
      $$DestinationsTableFilterComposer,
      $$DestinationsTableOrderingComposer,
      $$DestinationsTableAnnotationComposer,
      $$DestinationsTableCreateCompanionBuilder,
      $$DestinationsTableUpdateCompanionBuilder,
      (Destination, $$DestinationsTableReferences),
      Destination,
      PrefetchHooks Function({bool movementsRefs})
    >;
typedef $$CyclesTableCreateCompanionBuilder = CyclesCompanion Function({
  Value<int> id,
  required DateTime startedAt,
  Value<DateTime?> closedAt,
  required CycleStatus status,
  Value<int> baseSalary,
  Value<int> reserveIn,
  Value<int> deficitFromSalary,
  Value<int?> previousCycleId,
});
typedef $$CyclesTableUpdateCompanionBuilder = CyclesCompanion Function({
  Value<int> id,
  Value<DateTime> startedAt,
  Value<DateTime?> closedAt,
  Value<CycleStatus> status,
  Value<int> baseSalary,
  Value<int> reserveIn,
  Value<int> deficitFromSalary,
  Value<int?> previousCycleId,
});

final class $$CyclesTableReferences extends BaseReferences<_$AppDatabase, $CyclesTable, Cycle> {
  $$CyclesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SalaryItemsTable, List<SalaryItem>> _salaryItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.salaryItems, aliasName: 'cycles__id__salary_items__cycle_id');

  $$SalaryItemsTableProcessedTableManager get salaryItemsRefs {
    final manager = $$SalaryItemsTableTableManager(
      $_db,
      $_db.salaryItems,
    ).filter((f) => f.cycleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_salaryItemsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AllocationsTable, List<Allocation>> _allocationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.allocations, aliasName: 'cycles__id__allocations__cycle_id');

  $$AllocationsTableProcessedTableManager get allocationsRefs {
    final manager = $$AllocationsTableTableManager(
      $_db,
      $_db.allocations,
    ).filter((f) => f.cycleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_allocationsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.expenses, aliasName: 'cycles__id__expenses__cycle_id');

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.cycleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MovementsTable, List<Movement>> _movementsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.movements, aliasName: 'cycles__id__movements__cycle_id');

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.cycleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CyclesTableFilterComposer extends Composer<_$AppDatabase, $CyclesTable> {
  $$CyclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<CycleStatus, CycleStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get baseSalary =>
      $composableBuilder(column: $table.baseSalary, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reserveIn =>
      $composableBuilder(column: $table.reserveIn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deficitFromSalary =>
      $composableBuilder(column: $table.deficitFromSalary, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get previousCycleId =>
      $composableBuilder(column: $table.previousCycleId, builder: (column) => ColumnFilters(column));

  Expression<bool> salaryItemsRefs(Expression<bool> Function($$SalaryItemsTableFilterComposer f) f) {
    final $$SalaryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.salaryItems,
      getReferencedColumn: (t) => t.cycleId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$SalaryItemsTableFilterComposer(
            $db: $db,
            $table: $db.salaryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> allocationsRefs(Expression<bool> Function($$AllocationsTableFilterComposer f) f) {
    final $$AllocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.cycleId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AllocationsTableFilterComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesRefs(Expression<bool> Function($$ExpensesTableFilterComposer f) f) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.cycleId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movementsRefs(Expression<bool> Function($$MovementsTableFilterComposer f) f) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.cycleId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CyclesTableOrderingComposer extends Composer<_$AppDatabase, $CyclesTable> {
  $$CyclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get baseSalary =>
      $composableBuilder(column: $table.baseSalary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reserveIn =>
      $composableBuilder(column: $table.reserveIn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deficitFromSalary =>
      $composableBuilder(column: $table.deficitFromSalary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get previousCycleId =>
      $composableBuilder(column: $table.previousCycleId, builder: (column) => ColumnOrderings(column));
}

class $$CyclesTableAnnotationComposer extends Composer<_$AppDatabase, $CyclesTable> {
  $$CyclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt => $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CycleStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get baseSalary => $composableBuilder(column: $table.baseSalary, builder: (column) => column);

  GeneratedColumn<int> get reserveIn => $composableBuilder(column: $table.reserveIn, builder: (column) => column);

  GeneratedColumn<int> get deficitFromSalary =>
      $composableBuilder(column: $table.deficitFromSalary, builder: (column) => column);

  GeneratedColumn<int> get previousCycleId =>
      $composableBuilder(column: $table.previousCycleId, builder: (column) => column);

  Expression<T> salaryItemsRefs<T extends Object>(Expression<T> Function($$SalaryItemsTableAnnotationComposer a) f) {
    final $$SalaryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.salaryItems,
      getReferencedColumn: (t) => t.cycleId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$SalaryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.salaryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> allocationsRefs<T extends Object>(Expression<T> Function($$AllocationsTableAnnotationComposer a) f) {
    final $$AllocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocations,
      getReferencedColumn: (t) => t.cycleId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AllocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.allocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensesRefs<T extends Object>(Expression<T> Function($$ExpensesTableAnnotationComposer a) f) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.cycleId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movementsRefs<T extends Object>(Expression<T> Function($$MovementsTableAnnotationComposer a) f) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.cycleId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CyclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CyclesTable,
          Cycle,
          $$CyclesTableFilterComposer,
          $$CyclesTableOrderingComposer,
          $$CyclesTableAnnotationComposer,
          $$CyclesTableCreateCompanionBuilder,
          $$CyclesTableUpdateCompanionBuilder,
          (Cycle, $$CyclesTableReferences),
          Cycle,
          PrefetchHooks Function({bool salaryItemsRefs, bool allocationsRefs, bool expensesRefs, bool movementsRefs})
        > {
  $$CyclesTableTableManager(_$AppDatabase db, $CyclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CyclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CyclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CyclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<CycleStatus> status = const Value.absent(),
                Value<int> baseSalary = const Value.absent(),
                Value<int> reserveIn = const Value.absent(),
                Value<int> deficitFromSalary = const Value.absent(),
                Value<int?> previousCycleId = const Value.absent(),
              }) => CyclesCompanion(
                id: id,
                startedAt: startedAt,
                closedAt: closedAt,
                status: status,
                baseSalary: baseSalary,
                reserveIn: reserveIn,
                deficitFromSalary: deficitFromSalary,
                previousCycleId: previousCycleId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> closedAt = const Value.absent(),
                required CycleStatus status,
                Value<int> baseSalary = const Value.absent(),
                Value<int> reserveIn = const Value.absent(),
                Value<int> deficitFromSalary = const Value.absent(),
                Value<int?> previousCycleId = const Value.absent(),
              }) => CyclesCompanion.insert(
                id: id,
                startedAt: startedAt,
                closedAt: closedAt,
                status: status,
                baseSalary: baseSalary,
                reserveIn: reserveIn,
                deficitFromSalary: deficitFromSalary,
                previousCycleId: previousCycleId,
              ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$CyclesTable, Cycle>(table), $$CyclesTableReferences(db, table, e))).toList(),
          prefetchHooksCallback:
              ({salaryItemsRefs = false, allocationsRefs = false, expensesRefs = false, movementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (salaryItemsRefs) db.salaryItems,
                    if (allocationsRefs) db.allocations,
                    if (expensesRefs) db.expenses,
                    if (movementsRefs) db.movements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (salaryItemsRefs)
                        await $_getPrefetchedDataByColumns<Cycle, $CyclesTable, SalaryItem, $SalaryItemsTable>(
                          currentTable: table,
                          referencedTable: $$CyclesTableReferences._salaryItemsRefsTable(db),
                          managerFromTypedResult: (p0) => $$CyclesTableReferences(db, table, p0).salaryItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cycle_id',
                          typedResults: items,
                        ),
                      if (allocationsRefs)
                        await $_getPrefetchedDataByColumns<Cycle, $CyclesTable, Allocation, $AllocationsTable>(
                          currentTable: table,
                          referencedTable: $$CyclesTableReferences._allocationsRefsTable(db),
                          managerFromTypedResult: (p0) => $$CyclesTableReferences(db, table, p0).allocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cycle_id',
                          typedResults: items,
                        ),
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<Cycle, $CyclesTable, Expense, $ExpensesTable>(
                          currentTable: table,
                          referencedTable: $$CyclesTableReferences._expensesRefsTable(db),
                          managerFromTypedResult: (p0) => $$CyclesTableReferences(db, table, p0).expensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cycle_id',
                          typedResults: items,
                        ),
                      if (movementsRefs)
                        await $_getPrefetchedDataByColumns<Cycle, $CyclesTable, Movement, $MovementsTable>(
                          currentTable: table,
                          referencedTable: $$CyclesTableReferences._movementsRefsTable(db),
                          managerFromTypedResult: (p0) => $$CyclesTableReferences(db, table, p0).movementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cycle_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CyclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CyclesTable,
      Cycle,
      $$CyclesTableFilterComposer,
      $$CyclesTableOrderingComposer,
      $$CyclesTableAnnotationComposer,
      $$CyclesTableCreateCompanionBuilder,
      $$CyclesTableUpdateCompanionBuilder,
      (Cycle, $$CyclesTableReferences),
      Cycle,
      PrefetchHooks Function({bool salaryItemsRefs, bool allocationsRefs, bool expensesRefs, bool movementsRefs})
    >;
typedef $$SalaryItemsTableCreateCompanionBuilder = SalaryItemsCompanion Function({
  Value<int> id,
  required int cycleId,
  required SalaryItemType type,
  required String name,
  required int amount,
});
typedef $$SalaryItemsTableUpdateCompanionBuilder = SalaryItemsCompanion Function({
  Value<int> id,
  Value<int> cycleId,
  Value<SalaryItemType> type,
  Value<String> name,
  Value<int> amount,
});

final class $$SalaryItemsTableReferences extends BaseReferences<_$AppDatabase, $SalaryItemsTable, SalaryItem> {
  $$SalaryItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CyclesTable _cycleIdTable(_$AppDatabase db) => db.cycles.createAlias('salary_items__cycle_id__cycles__id');

  $$CyclesTableProcessedTableManager get cycleId {
    final $_column = $_itemColumn<int>('cycle_id')!;

    final manager = $$CyclesTableTableManager($_db, $_db.cycles).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cycleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SalaryItemsTableFilterComposer extends Composer<_$AppDatabase, $SalaryItemsTable> {
  $$SalaryItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SalaryItemType, SalaryItemType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnFilters(column));

  $$CyclesTableFilterComposer get cycleId {
    final $$CyclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableFilterComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalaryItemsTableOrderingComposer extends Composer<_$AppDatabase, $SalaryItemsTable> {
  $$SalaryItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnOrderings(column));

  $$CyclesTableOrderingComposer get cycleId {
    final $$CyclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableOrderingComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalaryItemsTableAnnotationComposer extends Composer<_$AppDatabase, $SalaryItemsTable> {
  $$SalaryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SalaryItemType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amount => $composableBuilder(column: $table.amount, builder: (column) => column);

  $$CyclesTableAnnotationComposer get cycleId {
    final $$CyclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableAnnotationComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalaryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SalaryItemsTable,
          SalaryItem,
          $$SalaryItemsTableFilterComposer,
          $$SalaryItemsTableOrderingComposer,
          $$SalaryItemsTableAnnotationComposer,
          $$SalaryItemsTableCreateCompanionBuilder,
          $$SalaryItemsTableUpdateCompanionBuilder,
          (SalaryItem, $$SalaryItemsTableReferences),
          SalaryItem,
          PrefetchHooks Function({bool cycleId})
        > {
  $$SalaryItemsTableTableManager(_$AppDatabase db, $SalaryItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SalaryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SalaryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SalaryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> cycleId = const Value.absent(),
            Value<SalaryItemType> type = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> amount = const Value.absent(),
          }) => SalaryItemsCompanion(id: id, cycleId: cycleId, type: type, name: name, amount: amount),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int cycleId,
            required SalaryItemType type,
            required String name,
            required int amount,
          }) => SalaryItemsCompanion.insert(id: id, cycleId: cycleId, type: type, name: name, amount: amount),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable<$SalaryItemsTable, SalaryItem>(table), $$SalaryItemsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({cycleId = false}) {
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
                    if (cycleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cycleId,
                        referencedTable: $$SalaryItemsTableReferences._cycleIdTable(db),
                        referencedColumn: $$SalaryItemsTableReferences._cycleIdTable(db).id,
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

typedef $$SalaryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SalaryItemsTable,
      SalaryItem,
      $$SalaryItemsTableFilterComposer,
      $$SalaryItemsTableOrderingComposer,
      $$SalaryItemsTableAnnotationComposer,
      $$SalaryItemsTableCreateCompanionBuilder,
      $$SalaryItemsTableUpdateCompanionBuilder,
      (SalaryItem, $$SalaryItemsTableReferences),
      SalaryItem,
      PrefetchHooks Function({bool cycleId})
    >;
typedef $$AllocationsTableCreateCompanionBuilder = AllocationsCompanion Function({
  Value<int> id,
  required int cycleId,
  required int envelopeId,
  required int amount,
});
typedef $$AllocationsTableUpdateCompanionBuilder = AllocationsCompanion Function({
  Value<int> id,
  Value<int> cycleId,
  Value<int> envelopeId,
  Value<int> amount,
});

final class $$AllocationsTableReferences extends BaseReferences<_$AppDatabase, $AllocationsTable, Allocation> {
  $$AllocationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CyclesTable _cycleIdTable(_$AppDatabase db) => db.cycles.createAlias('allocations__cycle_id__cycles__id');

  $$CyclesTableProcessedTableManager get cycleId {
    final $_column = $_itemColumn<int>('cycle_id')!;

    final manager = $$CyclesTableTableManager($_db, $_db.cycles).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cycleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $EnvelopesTable _envelopeIdTable(_$AppDatabase db) =>
      db.envelopes.createAlias('allocations__envelope_id__envelopes__id');

  $$EnvelopesTableProcessedTableManager get envelopeId {
    final $_column = $_itemColumn<int>('envelope_id')!;

    final manager = $$EnvelopesTableTableManager($_db, $_db.envelopes).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_envelopeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AllocationsTableFilterComposer extends Composer<_$AppDatabase, $AllocationsTable> {
  $$AllocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnFilters(column));

  $$CyclesTableFilterComposer get cycleId {
    final $$CyclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableFilterComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableFilterComposer get envelopeId {
    final $$EnvelopesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.envelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableFilterComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AllocationsTableOrderingComposer extends Composer<_$AppDatabase, $AllocationsTable> {
  $$AllocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnOrderings(column));

  $$CyclesTableOrderingComposer get cycleId {
    final $$CyclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableOrderingComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableOrderingComposer get envelopeId {
    final $$EnvelopesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.envelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableOrderingComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AllocationsTableAnnotationComposer extends Composer<_$AppDatabase, $AllocationsTable> {
  $$AllocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount => $composableBuilder(column: $table.amount, builder: (column) => column);

  $$CyclesTableAnnotationComposer get cycleId {
    final $$CyclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableAnnotationComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableAnnotationComposer get envelopeId {
    final $$EnvelopesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.envelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableAnnotationComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AllocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AllocationsTable,
          Allocation,
          $$AllocationsTableFilterComposer,
          $$AllocationsTableOrderingComposer,
          $$AllocationsTableAnnotationComposer,
          $$AllocationsTableCreateCompanionBuilder,
          $$AllocationsTableUpdateCompanionBuilder,
          (Allocation, $$AllocationsTableReferences),
          Allocation,
          PrefetchHooks Function({bool cycleId, bool envelopeId})
        > {
  $$AllocationsTableTableManager(_$AppDatabase db, $AllocationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AllocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AllocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AllocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> cycleId = const Value.absent(),
            Value<int> envelopeId = const Value.absent(),
            Value<int> amount = const Value.absent(),
          }) => AllocationsCompanion(id: id, cycleId: cycleId, envelopeId: envelopeId, amount: amount),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int cycleId,
            required int envelopeId,
            required int amount,
          }) => AllocationsCompanion.insert(id: id, cycleId: cycleId, envelopeId: envelopeId, amount: amount),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable<$AllocationsTable, Allocation>(table), $$AllocationsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({cycleId = false, envelopeId = false}) {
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
                    if (cycleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cycleId,
                        referencedTable: $$AllocationsTableReferences._cycleIdTable(db),
                        referencedColumn: $$AllocationsTableReferences._cycleIdTable(db).id,
                      ) as T;
                    }
                    if (envelopeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.envelopeId,
                        referencedTable: $$AllocationsTableReferences._envelopeIdTable(db),
                        referencedColumn: $$AllocationsTableReferences._envelopeIdTable(db).id,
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

typedef $$AllocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AllocationsTable,
      Allocation,
      $$AllocationsTableFilterComposer,
      $$AllocationsTableOrderingComposer,
      $$AllocationsTableAnnotationComposer,
      $$AllocationsTableCreateCompanionBuilder,
      $$AllocationsTableUpdateCompanionBuilder,
      (Allocation, $$AllocationsTableReferences),
      Allocation,
      PrefetchHooks Function({bool cycleId, bool envelopeId})
    >;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  Value<int> id,
  required int cycleId,
  required int envelopeId,
  required DateTime date,
  required int amount,
  Value<String> note,
  required ExpenseKind kind,
  required DateTime createdAt,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<int> id,
  Value<int> cycleId,
  Value<int> envelopeId,
  Value<DateTime> date,
  Value<int> amount,
  Value<String> note,
  Value<ExpenseKind> kind,
  Value<DateTime> createdAt,
});

final class $$ExpensesTableReferences extends BaseReferences<_$AppDatabase, $ExpensesTable, Expense> {
  $$ExpensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CyclesTable _cycleIdTable(_$AppDatabase db) => db.cycles.createAlias('expenses__cycle_id__cycles__id');

  $$CyclesTableProcessedTableManager get cycleId {
    final $_column = $_itemColumn<int>('cycle_id')!;

    final manager = $$CyclesTableTableManager($_db, $_db.cycles).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cycleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $EnvelopesTable _envelopeIdTable(_$AppDatabase db) =>
      db.envelopes.createAlias('expenses__envelope_id__envelopes__id');

  $$EnvelopesTableProcessedTableManager get envelopeId {
    final $_column = $_itemColumn<int>('envelope_id')!;

    final manager = $$EnvelopesTableTableManager($_db, $_db.envelopes).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_envelopeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ExpensesTableFilterComposer extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<ExpenseKind, ExpenseKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$CyclesTableFilterComposer get cycleId {
    final $$CyclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableFilterComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableFilterComposer get envelopeId {
    final $$EnvelopesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.envelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableFilterComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableOrderingComposer extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$CyclesTableOrderingComposer get cycleId {
    final $$CyclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableOrderingComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableOrderingComposer get envelopeId {
    final $$EnvelopesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.envelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableOrderingComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableAnnotationComposer extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amount => $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ExpenseKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CyclesTableAnnotationComposer get cycleId {
    final $$CyclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableAnnotationComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableAnnotationComposer get envelopeId {
    final $$EnvelopesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.envelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableAnnotationComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          Expense,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (Expense, $$ExpensesTableReferences),
          Expense,
          PrefetchHooks Function({bool cycleId, bool envelopeId})
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cycleId = const Value.absent(),
                Value<int> envelopeId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<ExpenseKind> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                cycleId: cycleId,
                envelopeId: envelopeId,
                date: date,
                amount: amount,
                note: note,
                kind: kind,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cycleId,
                required int envelopeId,
                required DateTime date,
                required int amount,
                Value<String> note = const Value.absent(),
                required ExpenseKind kind,
                required DateTime createdAt,
              }) => ExpensesCompanion.insert(
                id: id,
                cycleId: cycleId,
                envelopeId: envelopeId,
                date: date,
                amount: amount,
                note: note,
                kind: kind,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$ExpensesTable, Expense>(table), $$ExpensesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({cycleId = false, envelopeId = false}) {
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
                    if (cycleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cycleId,
                        referencedTable: $$ExpensesTableReferences._cycleIdTable(db),
                        referencedColumn: $$ExpensesTableReferences._cycleIdTable(db).id,
                      ) as T;
                    }
                    if (envelopeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.envelopeId,
                        referencedTable: $$ExpensesTableReferences._envelopeIdTable(db),
                        referencedColumn: $$ExpensesTableReferences._envelopeIdTable(db).id,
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

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      Expense,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (Expense, $$ExpensesTableReferences),
      Expense,
      PrefetchHooks Function({bool cycleId, bool envelopeId})
    >;
typedef $$MovementsTableCreateCompanionBuilder = MovementsCompanion Function({
  Value<int> id,
  required int cycleId,
  required MovementKind kind,
  required DateTime date,
  Value<int?> fromEnvelopeId,
  Value<int?> toEnvelopeId,
  Value<int?> destinationId,
  required int amount,
  Value<String> note,
  Value<bool> fromPayday,
});
typedef $$MovementsTableUpdateCompanionBuilder = MovementsCompanion Function({
  Value<int> id,
  Value<int> cycleId,
  Value<MovementKind> kind,
  Value<DateTime> date,
  Value<int?> fromEnvelopeId,
  Value<int?> toEnvelopeId,
  Value<int?> destinationId,
  Value<int> amount,
  Value<String> note,
  Value<bool> fromPayday,
});

final class $$MovementsTableReferences extends BaseReferences<_$AppDatabase, $MovementsTable, Movement> {
  $$MovementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CyclesTable _cycleIdTable(_$AppDatabase db) => db.cycles.createAlias('movements__cycle_id__cycles__id');

  $$CyclesTableProcessedTableManager get cycleId {
    final $_column = $_itemColumn<int>('cycle_id')!;

    final manager = $$CyclesTableTableManager($_db, $_db.cycles).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cycleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $EnvelopesTable _fromEnvelopeIdTable(_$AppDatabase db) =>
      db.envelopes.createAlias('movements__from_envelope_id__envelopes__id');

  $$EnvelopesTableProcessedTableManager? get fromEnvelopeId {
    final $_column = $_itemColumn<int>('from_envelope_id');
    if ($_column == null) return null;
    final manager = $$EnvelopesTableTableManager($_db, $_db.envelopes).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fromEnvelopeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $EnvelopesTable _toEnvelopeIdTable(_$AppDatabase db) =>
      db.envelopes.createAlias('movements__to_envelope_id__envelopes__id');

  $$EnvelopesTableProcessedTableManager? get toEnvelopeId {
    final $_column = $_itemColumn<int>('to_envelope_id');
    if ($_column == null) return null;
    final manager = $$EnvelopesTableTableManager($_db, $_db.envelopes).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toEnvelopeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $DestinationsTable _destinationIdTable(_$AppDatabase db) =>
      db.destinations.createAlias('movements__destination_id__destinations__id');

  $$DestinationsTableProcessedTableManager? get destinationId {
    final $_column = $_itemColumn<int>('destination_id');
    if ($_column == null) return null;
    final manager = $$DestinationsTableTableManager($_db, $_db.destinations).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_destinationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MovementsTableFilterComposer extends Composer<_$AppDatabase, $MovementsTable> {
  $$MovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<MovementKind, MovementKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get fromPayday =>
      $composableBuilder(column: $table.fromPayday, builder: (column) => ColumnFilters(column));

  $$CyclesTableFilterComposer get cycleId {
    final $$CyclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableFilterComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableFilterComposer get fromEnvelopeId {
    final $$EnvelopesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromEnvelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableFilterComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableFilterComposer get toEnvelopeId {
    final $$EnvelopesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toEnvelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableFilterComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableFilterComposer get destinationId {
    final $$DestinationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DestinationsTableFilterComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovementsTableOrderingComposer extends Composer<_$AppDatabase, $MovementsTable> {
  $$MovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get fromPayday =>
      $composableBuilder(column: $table.fromPayday, builder: (column) => ColumnOrderings(column));

  $$CyclesTableOrderingComposer get cycleId {
    final $$CyclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableOrderingComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableOrderingComposer get fromEnvelopeId {
    final $$EnvelopesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromEnvelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableOrderingComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableOrderingComposer get toEnvelopeId {
    final $$EnvelopesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toEnvelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableOrderingComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableOrderingComposer get destinationId {
    final $$DestinationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DestinationsTableOrderingComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovementsTableAnnotationComposer extends Composer<_$AppDatabase, $MovementsTable> {
  $$MovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MovementKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amount => $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get fromPayday => $composableBuilder(column: $table.fromPayday, builder: (column) => column);

  $$CyclesTableAnnotationComposer get cycleId {
    final $$CyclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CyclesTableAnnotationComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableAnnotationComposer get fromEnvelopeId {
    final $$EnvelopesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromEnvelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableAnnotationComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvelopesTableAnnotationComposer get toEnvelopeId {
    final $$EnvelopesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toEnvelopeId,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EnvelopesTableAnnotationComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DestinationsTableAnnotationComposer get destinationId {
    final $$DestinationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationId,
      referencedTable: $db.destinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DestinationsTableAnnotationComposer(
            $db: $db,
            $table: $db.destinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MovementsTable,
          Movement,
          $$MovementsTableFilterComposer,
          $$MovementsTableOrderingComposer,
          $$MovementsTableAnnotationComposer,
          $$MovementsTableCreateCompanionBuilder,
          $$MovementsTableUpdateCompanionBuilder,
          (Movement, $$MovementsTableReferences),
          Movement,
          PrefetchHooks Function({bool cycleId, bool fromEnvelopeId, bool toEnvelopeId, bool destinationId})
        > {
  $$MovementsTableTableManager(_$AppDatabase db, $MovementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$MovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cycleId = const Value.absent(),
                Value<MovementKind> kind = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int?> fromEnvelopeId = const Value.absent(),
                Value<int?> toEnvelopeId = const Value.absent(),
                Value<int?> destinationId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool> fromPayday = const Value.absent(),
              }) => MovementsCompanion(
                id: id,
                cycleId: cycleId,
                kind: kind,
                date: date,
                fromEnvelopeId: fromEnvelopeId,
                toEnvelopeId: toEnvelopeId,
                destinationId: destinationId,
                amount: amount,
                note: note,
                fromPayday: fromPayday,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cycleId,
                required MovementKind kind,
                required DateTime date,
                Value<int?> fromEnvelopeId = const Value.absent(),
                Value<int?> toEnvelopeId = const Value.absent(),
                Value<int?> destinationId = const Value.absent(),
                required int amount,
                Value<String> note = const Value.absent(),
                Value<bool> fromPayday = const Value.absent(),
              }) => MovementsCompanion.insert(
                id: id,
                cycleId: cycleId,
                kind: kind,
                date: date,
                fromEnvelopeId: fromEnvelopeId,
                toEnvelopeId: toEnvelopeId,
                destinationId: destinationId,
                amount: amount,
                note: note,
                fromPayday: fromPayday,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$MovementsTable, Movement>(table), $$MovementsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback:
              ({cycleId = false, fromEnvelopeId = false, toEnvelopeId = false, destinationId = false}) {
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
                        if (cycleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cycleId,
                            referencedTable: $$MovementsTableReferences._cycleIdTable(db),
                            referencedColumn: $$MovementsTableReferences._cycleIdTable(db).id,
                          ) as T;
                        }
                        if (fromEnvelopeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fromEnvelopeId,
                            referencedTable: $$MovementsTableReferences._fromEnvelopeIdTable(db),
                            referencedColumn: $$MovementsTableReferences._fromEnvelopeIdTable(db).id,
                          ) as T;
                        }
                        if (toEnvelopeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.toEnvelopeId,
                            referencedTable: $$MovementsTableReferences._toEnvelopeIdTable(db),
                            referencedColumn: $$MovementsTableReferences._toEnvelopeIdTable(db).id,
                          ) as T;
                        }
                        if (destinationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.destinationId,
                            referencedTable: $$MovementsTableReferences._destinationIdTable(db),
                            referencedColumn: $$MovementsTableReferences._destinationIdTable(db).id,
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

typedef $$MovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MovementsTable,
      Movement,
      $$MovementsTableFilterComposer,
      $$MovementsTableOrderingComposer,
      $$MovementsTableAnnotationComposer,
      $$MovementsTableCreateCompanionBuilder,
      $$MovementsTableUpdateCompanionBuilder,
      (Movement, $$MovementsTableReferences),
      Movement,
      PrefetchHooks Function({bool cycleId, bool fromEnvelopeId, bool toEnvelopeId, bool destinationId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableOrderingComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableAnnotationComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$EnvelopeGroupsTableTableManager get envelopeGroups => $$EnvelopeGroupsTableTableManager(_db, _db.envelopeGroups);
  $$EnvelopesTableTableManager get envelopes => $$EnvelopesTableTableManager(_db, _db.envelopes);
  $$DestinationsTableTableManager get destinations => $$DestinationsTableTableManager(_db, _db.destinations);
  $$CyclesTableTableManager get cycles => $$CyclesTableTableManager(_db, _db.cycles);
  $$SalaryItemsTableTableManager get salaryItems => $$SalaryItemsTableTableManager(_db, _db.salaryItems);
  $$AllocationsTableTableManager get allocations => $$AllocationsTableTableManager(_db, _db.allocations);
  $$ExpensesTableTableManager get expenses => $$ExpensesTableTableManager(_db, _db.expenses);
  $$MovementsTableTableManager get movements => $$MovementsTableTableManager(_db, _db.movements);
  $$SettingsTableTableManager get settings => $$SettingsTableTableManager(_db, _db.settings);
}
