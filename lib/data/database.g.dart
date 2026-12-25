// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $HabitsTable extends Habits with TableInfo<$HabitsTable, Habit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<HabitType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<HabitType>($HabitsTable.$convertertype);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<int>, int> weekdays =
      GeneratedColumn<int>(
        'weekdays',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(WeekdaysConverter.everyDay),
      ).withConverter<Set<int>>($HabitsTable.$converterweekdays);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> onDay =
      GeneratedColumn<String>(
        'on_day',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($HabitsTable.$converteronDayn);
  static const VerificationMeta _reminderMeta = const VerificationMeta(
    'reminder',
  );
  @override
  late final GeneratedColumn<int> reminder = GeneratedColumn<int>(
    'reminder',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdOn =
      GeneratedColumn<String>(
        'created_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($HabitsTable.$convertercreatedOn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> archivedOn =
      GeneratedColumn<String>(
        'archived_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($HabitsTable.$converterarchivedOnn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    target,
    unit,
    weekdays,
    onDay,
    reminder,
    position,
    createdOn,
    archivedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Habit> instance, {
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
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('reminder')) {
      context.handle(
        _reminderMeta,
        reminder.isAcceptableOrUnknown(data['reminder']!, _reminderMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Habit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Habit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $HabitsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      weekdays: $HabitsTable.$converterweekdays.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}weekdays'],
        )!,
      ),
      onDay: $HabitsTable.$converteronDayn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}on_day'],
        ),
      ),
      reminder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      createdOn: $HabitsTable.$convertercreatedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_on'],
        )!,
      ),
      archivedOn: $HabitsTable.$converterarchivedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}archived_on'],
        ),
      ),
    );
  }

  @override
  $HabitsTable createAlias(String alias) {
    return $HabitsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<HabitType, String, String> $convertertype =
      const EnumNameConverter<HabitType>(HabitType.values);
  static TypeConverter<Set<int>, int> $converterweekdays =
      const WeekdaysConverter();
  static TypeConverter<DateTime, String> $converteronDay =
      const DateConverter();
  static TypeConverter<DateTime?, String?> $converteronDayn =
      NullAwareTypeConverter.wrap($converteronDay);
  static TypeConverter<DateTime, String> $convertercreatedOn =
      const DateConverter();
  static TypeConverter<DateTime, String> $converterarchivedOn =
      const DateConverter();
  static TypeConverter<DateTime?, String?> $converterarchivedOnn =
      NullAwareTypeConverter.wrap($converterarchivedOn);
}

class Habit extends DataClass implements Insertable<Habit> {
  final int id;
  final String name;
  final HabitType type;

  /// Minutes pour un minuteur, quantité pour un compteur, 1 pour une case.
  final int target;

  /// « pages », « verres »…
  final String? unit;
  final Set<int> weekdays;

  /// Une tâche à faire une seule fois, ce jour-là : [weekdays] ne compte pas.
  /// Null pour une habitude.
  final DateTime? onDay;

  /// Heure du rappel, en minutes depuis minuit.
  final int? reminder;

  /// Ordre d'affichage.
  final int position;
  final DateTime createdOn;

  /// On archive au lieu de supprimer, pour garder le carnet juste.
  final DateTime? archivedOn;
  const Habit({
    required this.id,
    required this.name,
    required this.type,
    required this.target,
    this.unit,
    required this.weekdays,
    this.onDay,
    this.reminder,
    required this.position,
    required this.createdOn,
    this.archivedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<String>($HabitsTable.$convertertype.toSql(type));
    }
    map['target'] = Variable<int>(target);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    {
      map['weekdays'] = Variable<int>(
        $HabitsTable.$converterweekdays.toSql(weekdays),
      );
    }
    if (!nullToAbsent || onDay != null) {
      map['on_day'] = Variable<String>(
        $HabitsTable.$converteronDayn.toSql(onDay),
      );
    }
    if (!nullToAbsent || reminder != null) {
      map['reminder'] = Variable<int>(reminder);
    }
    map['position'] = Variable<int>(position);
    {
      map['created_on'] = Variable<String>(
        $HabitsTable.$convertercreatedOn.toSql(createdOn),
      );
    }
    if (!nullToAbsent || archivedOn != null) {
      map['archived_on'] = Variable<String>(
        $HabitsTable.$converterarchivedOnn.toSql(archivedOn),
      );
    }
    return map;
  }

  HabitsCompanion toCompanion(bool nullToAbsent) {
    return HabitsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      target: Value(target),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      weekdays: Value(weekdays),
      onDay: onDay == null && nullToAbsent
          ? const Value.absent()
          : Value(onDay),
      reminder: reminder == null && nullToAbsent
          ? const Value.absent()
          : Value(reminder),
      position: Value(position),
      createdOn: Value(createdOn),
      archivedOn: archivedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedOn),
    );
  }

  factory Habit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Habit(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: $HabitsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      target: serializer.fromJson<int>(json['target']),
      unit: serializer.fromJson<String?>(json['unit']),
      weekdays: serializer.fromJson<Set<int>>(json['weekdays']),
      onDay: serializer.fromJson<DateTime?>(json['onDay']),
      reminder: serializer.fromJson<int?>(json['reminder']),
      position: serializer.fromJson<int>(json['position']),
      createdOn: serializer.fromJson<DateTime>(json['createdOn']),
      archivedOn: serializer.fromJson<DateTime?>(json['archivedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(
        $HabitsTable.$convertertype.toJson(type),
      ),
      'target': serializer.toJson<int>(target),
      'unit': serializer.toJson<String?>(unit),
      'weekdays': serializer.toJson<Set<int>>(weekdays),
      'onDay': serializer.toJson<DateTime?>(onDay),
      'reminder': serializer.toJson<int?>(reminder),
      'position': serializer.toJson<int>(position),
      'createdOn': serializer.toJson<DateTime>(createdOn),
      'archivedOn': serializer.toJson<DateTime?>(archivedOn),
    };
  }

  Habit copyWith({
    int? id,
    String? name,
    HabitType? type,
    int? target,
    Value<String?> unit = const Value.absent(),
    Set<int>? weekdays,
    Value<DateTime?> onDay = const Value.absent(),
    Value<int?> reminder = const Value.absent(),
    int? position,
    DateTime? createdOn,
    Value<DateTime?> archivedOn = const Value.absent(),
  }) => Habit(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    target: target ?? this.target,
    unit: unit.present ? unit.value : this.unit,
    weekdays: weekdays ?? this.weekdays,
    onDay: onDay.present ? onDay.value : this.onDay,
    reminder: reminder.present ? reminder.value : this.reminder,
    position: position ?? this.position,
    createdOn: createdOn ?? this.createdOn,
    archivedOn: archivedOn.present ? archivedOn.value : this.archivedOn,
  );
  Habit copyWithCompanion(HabitsCompanion data) {
    return Habit(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      target: data.target.present ? data.target.value : this.target,
      unit: data.unit.present ? data.unit.value : this.unit,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      onDay: data.onDay.present ? data.onDay.value : this.onDay,
      reminder: data.reminder.present ? data.reminder.value : this.reminder,
      position: data.position.present ? data.position.value : this.position,
      createdOn: data.createdOn.present ? data.createdOn.value : this.createdOn,
      archivedOn: data.archivedOn.present
          ? data.archivedOn.value
          : this.archivedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Habit(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('target: $target, ')
          ..write('unit: $unit, ')
          ..write('weekdays: $weekdays, ')
          ..write('onDay: $onDay, ')
          ..write('reminder: $reminder, ')
          ..write('position: $position, ')
          ..write('createdOn: $createdOn, ')
          ..write('archivedOn: $archivedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    target,
    unit,
    weekdays,
    onDay,
    reminder,
    position,
    createdOn,
    archivedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Habit &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.target == this.target &&
          other.unit == this.unit &&
          other.weekdays == this.weekdays &&
          other.onDay == this.onDay &&
          other.reminder == this.reminder &&
          other.position == this.position &&
          other.createdOn == this.createdOn &&
          other.archivedOn == this.archivedOn);
}

class HabitsCompanion extends UpdateCompanion<Habit> {
  final Value<int> id;
  final Value<String> name;
  final Value<HabitType> type;
  final Value<int> target;
  final Value<String?> unit;
  final Value<Set<int>> weekdays;
  final Value<DateTime?> onDay;
  final Value<int?> reminder;
  final Value<int> position;
  final Value<DateTime> createdOn;
  final Value<DateTime?> archivedOn;
  const HabitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.target = const Value.absent(),
    this.unit = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.onDay = const Value.absent(),
    this.reminder = const Value.absent(),
    this.position = const Value.absent(),
    this.createdOn = const Value.absent(),
    this.archivedOn = const Value.absent(),
  });
  HabitsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required HabitType type,
    this.target = const Value.absent(),
    this.unit = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.onDay = const Value.absent(),
    this.reminder = const Value.absent(),
    required int position,
    required DateTime createdOn,
    this.archivedOn = const Value.absent(),
  }) : name = Value(name),
       type = Value(type),
       position = Value(position),
       createdOn = Value(createdOn);
  static Insertable<Habit> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? target,
    Expression<String>? unit,
    Expression<int>? weekdays,
    Expression<String>? onDay,
    Expression<int>? reminder,
    Expression<int>? position,
    Expression<String>? createdOn,
    Expression<String>? archivedOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (target != null) 'target': target,
      if (unit != null) 'unit': unit,
      if (weekdays != null) 'weekdays': weekdays,
      if (onDay != null) 'on_day': onDay,
      if (reminder != null) 'reminder': reminder,
      if (position != null) 'position': position,
      if (createdOn != null) 'created_on': createdOn,
      if (archivedOn != null) 'archived_on': archivedOn,
    });
  }

  HabitsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<HabitType>? type,
    Value<int>? target,
    Value<String?>? unit,
    Value<Set<int>>? weekdays,
    Value<DateTime?>? onDay,
    Value<int?>? reminder,
    Value<int>? position,
    Value<DateTime>? createdOn,
    Value<DateTime?>? archivedOn,
  }) {
    return HabitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      target: target ?? this.target,
      unit: unit ?? this.unit,
      weekdays: weekdays ?? this.weekdays,
      onDay: onDay ?? this.onDay,
      reminder: reminder ?? this.reminder,
      position: position ?? this.position,
      createdOn: createdOn ?? this.createdOn,
      archivedOn: archivedOn ?? this.archivedOn,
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
    if (type.present) {
      map['type'] = Variable<String>(
        $HabitsTable.$convertertype.toSql(type.value),
      );
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(
        $HabitsTable.$converterweekdays.toSql(weekdays.value),
      );
    }
    if (onDay.present) {
      map['on_day'] = Variable<String>(
        $HabitsTable.$converteronDayn.toSql(onDay.value),
      );
    }
    if (reminder.present) {
      map['reminder'] = Variable<int>(reminder.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (createdOn.present) {
      map['created_on'] = Variable<String>(
        $HabitsTable.$convertercreatedOn.toSql(createdOn.value),
      );
    }
    if (archivedOn.present) {
      map['archived_on'] = Variable<String>(
        $HabitsTable.$converterarchivedOnn.toSql(archivedOn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('target: $target, ')
          ..write('unit: $unit, ')
          ..write('weekdays: $weekdays, ')
          ..write('onDay: $onDay, ')
          ..write('reminder: $reminder, ')
          ..write('position: $position, ')
          ..write('createdOn: $createdOn, ')
          ..write('archivedOn: $archivedOn')
          ..write(')'))
        .toString();
  }
}

class $HabitLogsTable extends HabitLogs
    with TableInfo<$HabitLogsTable, HabitLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<int> habitId = GeneratedColumn<int>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES habits (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($HabitLogsTable.$converterdate);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  List<GeneratedColumn> get $columns => [habitId, date, value, completedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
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
  Set<GeneratedColumn> get $primaryKey => {habitId, date};
  @override
  HabitLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitLog(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habit_id'],
      )!,
      date: $HabitLogsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $HabitLogsTable createAlias(String alias) {
    return $HabitLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdate = const DateConverter();
}

class HabitLog extends DataClass implements Insertable<HabitLog> {
  final int habitId;
  final DateTime date;
  final int value;
  final DateTime? completedAt;
  const HabitLog({
    required this.habitId,
    required this.date,
    required this.value,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<int>(habitId);
    {
      map['date'] = Variable<String>(
        $HabitLogsTable.$converterdate.toSql(date),
      );
    }
    map['value'] = Variable<int>(value);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  HabitLogsCompanion toCompanion(bool nullToAbsent) {
    return HabitLogsCompanion(
      habitId: Value(habitId),
      date: Value(date),
      value: Value(value),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory HabitLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitLog(
      habitId: serializer.fromJson<int>(json['habitId']),
      date: serializer.fromJson<DateTime>(json['date']),
      value: serializer.fromJson<int>(json['value']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habitId': serializer.toJson<int>(habitId),
      'date': serializer.toJson<DateTime>(date),
      'value': serializer.toJson<int>(value),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  HabitLog copyWith({
    int? habitId,
    DateTime? date,
    int? value,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => HabitLog(
    habitId: habitId ?? this.habitId,
    date: date ?? this.date,
    value: value ?? this.value,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  HabitLog copyWithCompanion(HabitLogsCompanion data) {
    return HabitLog(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      date: data.date.present ? data.date.value : this.date,
      value: data.value.present ? data.value.value : this.value,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitLog(')
          ..write('habitId: $habitId, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(habitId, date, value, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitLog &&
          other.habitId == this.habitId &&
          other.date == this.date &&
          other.value == this.value &&
          other.completedAt == this.completedAt);
}

class HabitLogsCompanion extends UpdateCompanion<HabitLog> {
  final Value<int> habitId;
  final Value<DateTime> date;
  final Value<int> value;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const HabitLogsCompanion({
    this.habitId = const Value.absent(),
    this.date = const Value.absent(),
    this.value = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitLogsCompanion.insert({
    required int habitId,
    required DateTime date,
    this.value = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : habitId = Value(habitId),
       date = Value(date);
  static Insertable<HabitLog> custom({
    Expression<int>? habitId,
    Expression<String>? date,
    Expression<int>? value,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (date != null) 'date': date,
      if (value != null) 'value': value,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitLogsCompanion copyWith({
    Value<int>? habitId,
    Value<DateTime>? date,
    Value<int>? value,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return HabitLogsCompanion(
      habitId: habitId ?? this.habitId,
      date: date ?? this.date,
      value: value ?? this.value,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<int>(habitId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $HabitLogsTable.$converterdate.toSql(date.value),
      );
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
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
    return (StringBuffer('HabitLogsCompanion(')
          ..write('habitId: $habitId, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DaysTable extends Days with TableInfo<$DaysTable, Day> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DaysTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DaysTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<DayStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DayStatus>($DaysTable.$converterstatus);
  static const VerificationMeta _metersMeta = const VerificationMeta('meters');
  @override
  late final GeneratedColumn<int> meters = GeneratedColumn<int>(
    'meters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seedMeta = const VerificationMeta('seed');
  @override
  late final GeneratedColumn<int> seed = GeneratedColumn<int>(
    'seed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    status,
    meters,
    note,
    reason,
    seed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'days';
  @override
  VerificationContext validateIntegrity(
    Insertable<Day> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('meters')) {
      context.handle(
        _metersMeta,
        meters.isAcceptableOrUnknown(data['meters']!, _metersMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('seed')) {
      context.handle(
        _seedMeta,
        seed.isAcceptableOrUnknown(data['seed']!, _seedMeta),
      );
    } else if (isInserting) {
      context.missing(_seedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  Day map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Day(
      date: $DaysTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      status: $DaysTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      meters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meters'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      seed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed'],
      )!,
    );
  }

  @override
  $DaysTable createAlias(String alias) {
    return $DaysTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdate = const DateConverter();
  static JsonTypeConverter2<DayStatus, String, String> $converterstatus =
      const EnumNameConverter<DayStatus>(DayStatus.values);
}

class Day extends DataClass implements Insertable<Day> {
  final DateTime date;
  final DayStatus status;

  /// Mètres acquis ce jour-là.
  final int meters;

  /// Le mot laissé au bivouac.
  final String? note;

  /// Ce qui a coincé, un jour de halte. Pas encore demandé.
  final String? reason;

  /// Graine du terrain.
  final int seed;
  const Day({
    required this.date,
    required this.status,
    required this.meters,
    this.note,
    this.reason,
    required this.seed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['date'] = Variable<String>($DaysTable.$converterdate.toSql(date));
    }
    {
      map['status'] = Variable<String>(
        $DaysTable.$converterstatus.toSql(status),
      );
    }
    map['meters'] = Variable<int>(meters);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['seed'] = Variable<int>(seed);
    return map;
  }

  DaysCompanion toCompanion(bool nullToAbsent) {
    return DaysCompanion(
      date: Value(date),
      status: Value(status),
      meters: Value(meters),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      seed: Value(seed),
    );
  }

  factory Day.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Day(
      date: serializer.fromJson<DateTime>(json['date']),
      status: $DaysTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      meters: serializer.fromJson<int>(json['meters']),
      note: serializer.fromJson<String?>(json['note']),
      reason: serializer.fromJson<String?>(json['reason']),
      seed: serializer.fromJson<int>(json['seed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<DateTime>(date),
      'status': serializer.toJson<String>(
        $DaysTable.$converterstatus.toJson(status),
      ),
      'meters': serializer.toJson<int>(meters),
      'note': serializer.toJson<String?>(note),
      'reason': serializer.toJson<String?>(reason),
      'seed': serializer.toJson<int>(seed),
    };
  }

  Day copyWith({
    DateTime? date,
    DayStatus? status,
    int? meters,
    Value<String?> note = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    int? seed,
  }) => Day(
    date: date ?? this.date,
    status: status ?? this.status,
    meters: meters ?? this.meters,
    note: note.present ? note.value : this.note,
    reason: reason.present ? reason.value : this.reason,
    seed: seed ?? this.seed,
  );
  Day copyWithCompanion(DaysCompanion data) {
    return Day(
      date: data.date.present ? data.date.value : this.date,
      status: data.status.present ? data.status.value : this.status,
      meters: data.meters.present ? data.meters.value : this.meters,
      note: data.note.present ? data.note.value : this.note,
      reason: data.reason.present ? data.reason.value : this.reason,
      seed: data.seed.present ? data.seed.value : this.seed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Day(')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('meters: $meters, ')
          ..write('note: $note, ')
          ..write('reason: $reason, ')
          ..write('seed: $seed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, status, meters, note, reason, seed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Day &&
          other.date == this.date &&
          other.status == this.status &&
          other.meters == this.meters &&
          other.note == this.note &&
          other.reason == this.reason &&
          other.seed == this.seed);
}

class DaysCompanion extends UpdateCompanion<Day> {
  final Value<DateTime> date;
  final Value<DayStatus> status;
  final Value<int> meters;
  final Value<String?> note;
  final Value<String?> reason;
  final Value<int> seed;
  final Value<int> rowid;
  const DaysCompanion({
    this.date = const Value.absent(),
    this.status = const Value.absent(),
    this.meters = const Value.absent(),
    this.note = const Value.absent(),
    this.reason = const Value.absent(),
    this.seed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DaysCompanion.insert({
    required DateTime date,
    required DayStatus status,
    this.meters = const Value.absent(),
    this.note = const Value.absent(),
    this.reason = const Value.absent(),
    required int seed,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       status = Value(status),
       seed = Value(seed);
  static Insertable<Day> custom({
    Expression<String>? date,
    Expression<String>? status,
    Expression<int>? meters,
    Expression<String>? note,
    Expression<String>? reason,
    Expression<int>? seed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (status != null) 'status': status,
      if (meters != null) 'meters': meters,
      if (note != null) 'note': note,
      if (reason != null) 'reason': reason,
      if (seed != null) 'seed': seed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DaysCompanion copyWith({
    Value<DateTime>? date,
    Value<DayStatus>? status,
    Value<int>? meters,
    Value<String?>? note,
    Value<String?>? reason,
    Value<int>? seed,
    Value<int>? rowid,
  }) {
    return DaysCompanion(
      date: date ?? this.date,
      status: status ?? this.status,
      meters: meters ?? this.meters,
      note: note ?? this.note,
      reason: reason ?? this.reason,
      seed: seed ?? this.seed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(
        $DaysTable.$converterdate.toSql(date.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $DaysTable.$converterstatus.toSql(status.value),
      );
    }
    if (meters.present) {
      map['meters'] = Variable<int>(meters.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (seed.present) {
      map['seed'] = Variable<int>(seed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DaysCompanion(')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('meters: $meters, ')
          ..write('note: $note, ')
          ..write('reason: $reason, ')
          ..write('seed: $seed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TimerRunsTable extends TimerRuns
    with TableInfo<$TimerRunsTable, TimerRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimerRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<int> habitId = GeneratedColumn<int>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES habits (id)',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pausedSecondsMeta = const VerificationMeta(
    'pausedSeconds',
  );
  @override
  late final GeneratedColumn<int> pausedSeconds = GeneratedColumn<int>(
    'paused_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    habitId,
    startedAt,
    pausedSeconds,
    pausedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timer_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimerRun> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('paused_seconds')) {
      context.handle(
        _pausedSecondsMeta,
        pausedSeconds.isAcceptableOrUnknown(
          data['paused_seconds']!,
          _pausedSecondsMeta,
        ),
      );
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {habitId};
  @override
  TimerRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimerRun(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habit_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      pausedSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_seconds'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
    );
  }

  @override
  $TimerRunsTable createAlias(String alias) {
    return $TimerRunsTable(attachedDatabase, alias);
  }
}

class TimerRun extends DataClass implements Insertable<TimerRun> {
  final int habitId;
  final DateTime startedAt;
  final int pausedSeconds;
  final DateTime? pausedAt;
  const TimerRun({
    required this.habitId,
    required this.startedAt,
    required this.pausedSeconds,
    this.pausedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<int>(habitId);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['paused_seconds'] = Variable<int>(pausedSeconds);
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    return map;
  }

  TimerRunsCompanion toCompanion(bool nullToAbsent) {
    return TimerRunsCompanion(
      habitId: Value(habitId),
      startedAt: Value(startedAt),
      pausedSeconds: Value(pausedSeconds),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
    );
  }

  factory TimerRun.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimerRun(
      habitId: serializer.fromJson<int>(json['habitId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      pausedSeconds: serializer.fromJson<int>(json['pausedSeconds']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habitId': serializer.toJson<int>(habitId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'pausedSeconds': serializer.toJson<int>(pausedSeconds),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
    };
  }

  TimerRun copyWith({
    int? habitId,
    DateTime? startedAt,
    int? pausedSeconds,
    Value<DateTime?> pausedAt = const Value.absent(),
  }) => TimerRun(
    habitId: habitId ?? this.habitId,
    startedAt: startedAt ?? this.startedAt,
    pausedSeconds: pausedSeconds ?? this.pausedSeconds,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
  );
  TimerRun copyWithCompanion(TimerRunsCompanion data) {
    return TimerRun(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      pausedSeconds: data.pausedSeconds.present
          ? data.pausedSeconds.value
          : this.pausedSeconds,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimerRun(')
          ..write('habitId: $habitId, ')
          ..write('startedAt: $startedAt, ')
          ..write('pausedSeconds: $pausedSeconds, ')
          ..write('pausedAt: $pausedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(habitId, startedAt, pausedSeconds, pausedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimerRun &&
          other.habitId == this.habitId &&
          other.startedAt == this.startedAt &&
          other.pausedSeconds == this.pausedSeconds &&
          other.pausedAt == this.pausedAt);
}

class TimerRunsCompanion extends UpdateCompanion<TimerRun> {
  final Value<int> habitId;
  final Value<DateTime> startedAt;
  final Value<int> pausedSeconds;
  final Value<DateTime?> pausedAt;
  const TimerRunsCompanion({
    this.habitId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.pausedSeconds = const Value.absent(),
    this.pausedAt = const Value.absent(),
  });
  TimerRunsCompanion.insert({
    this.habitId = const Value.absent(),
    required DateTime startedAt,
    this.pausedSeconds = const Value.absent(),
    this.pausedAt = const Value.absent(),
  }) : startedAt = Value(startedAt);
  static Insertable<TimerRun> custom({
    Expression<int>? habitId,
    Expression<DateTime>? startedAt,
    Expression<int>? pausedSeconds,
    Expression<DateTime>? pausedAt,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (startedAt != null) 'started_at': startedAt,
      if (pausedSeconds != null) 'paused_seconds': pausedSeconds,
      if (pausedAt != null) 'paused_at': pausedAt,
    });
  }

  TimerRunsCompanion copyWith({
    Value<int>? habitId,
    Value<DateTime>? startedAt,
    Value<int>? pausedSeconds,
    Value<DateTime?>? pausedAt,
  }) {
    return TimerRunsCompanion(
      habitId: habitId ?? this.habitId,
      startedAt: startedAt ?? this.startedAt,
      pausedSeconds: pausedSeconds ?? this.pausedSeconds,
      pausedAt: pausedAt ?? this.pausedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<int>(habitId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (pausedSeconds.present) {
      map['paused_seconds'] = Variable<int>(pausedSeconds.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimerRunsCompanion(')
          ..write('habitId: $habitId, ')
          ..write('startedAt: $startedAt, ')
          ..write('pausedSeconds: $pausedSeconds, ')
          ..write('pausedAt: $pausedAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, Settings> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstLaunchMeta = const VerificationMeta(
    'firstLaunch',
  );
  @override
  late final GeneratedColumn<bool> firstLaunch = GeneratedColumn<bool>(
    'first_launch',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("first_launch" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _remindersMeta = const VerificationMeta(
    'reminders',
  );
  @override
  late final GeneratedColumn<bool> reminders = GeneratedColumn<bool>(
    'reminders',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminders" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _grainMeta = const VerificationMeta('grain');
  @override
  late final GeneratedColumn<double> grain = GeneratedColumn<double>(
    'grain',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.25),
  );
  static const VerificationMeta _soundMeta = const VerificationMeta('sound');
  @override
  late final GeneratedColumn<bool> sound = GeneratedColumn<bool>(
    'sound',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sound" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    firstLaunch,
    reminders,
    grain,
    sound,
    name,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Settings> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('first_launch')) {
      context.handle(
        _firstLaunchMeta,
        firstLaunch.isAcceptableOrUnknown(
          data['first_launch']!,
          _firstLaunchMeta,
        ),
      );
    }
    if (data.containsKey('reminders')) {
      context.handle(
        _remindersMeta,
        reminders.isAcceptableOrUnknown(data['reminders']!, _remindersMeta),
      );
    }
    if (data.containsKey('grain')) {
      context.handle(
        _grainMeta,
        grain.isAcceptableOrUnknown(data['grain']!, _grainMeta),
      );
    }
    if (data.containsKey('sound')) {
      context.handle(
        _soundMeta,
        sound.isAcceptableOrUnknown(data['sound']!, _soundMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Settings map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Settings(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      firstLaunch: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}first_launch'],
      )!,
      reminders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminders'],
      )!,
      grain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grain'],
      )!,
      sound: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sound'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
    );
  }

  @override
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }
}

class Settings extends DataClass implements Insertable<Settings> {
  final int id;
  final bool firstLaunch;
  final bool reminders;

  /// Pixels logiques par pixel tramé.
  final double grain;
  final bool sound;

  /// Le prénom écrit dans le profil. Null tant qu'il est vide.
  final String? name;
  const Settings({
    required this.id,
    required this.firstLaunch,
    required this.reminders,
    required this.grain,
    required this.sound,
    this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['first_launch'] = Variable<bool>(firstLaunch);
    map['reminders'] = Variable<bool>(reminders);
    map['grain'] = Variable<double>(grain);
    map['sound'] = Variable<bool>(sound);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(
      id: Value(id),
      firstLaunch: Value(firstLaunch),
      reminders: Value(reminders),
      grain: Value(grain),
      sound: Value(sound),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
    );
  }

  factory Settings.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Settings(
      id: serializer.fromJson<int>(json['id']),
      firstLaunch: serializer.fromJson<bool>(json['firstLaunch']),
      reminders: serializer.fromJson<bool>(json['reminders']),
      grain: serializer.fromJson<double>(json['grain']),
      sound: serializer.fromJson<bool>(json['sound']),
      name: serializer.fromJson<String?>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'firstLaunch': serializer.toJson<bool>(firstLaunch),
      'reminders': serializer.toJson<bool>(reminders),
      'grain': serializer.toJson<double>(grain),
      'sound': serializer.toJson<bool>(sound),
      'name': serializer.toJson<String?>(name),
    };
  }

  Settings copyWith({
    int? id,
    bool? firstLaunch,
    bool? reminders,
    double? grain,
    bool? sound,
    Value<String?> name = const Value.absent(),
  }) => Settings(
    id: id ?? this.id,
    firstLaunch: firstLaunch ?? this.firstLaunch,
    reminders: reminders ?? this.reminders,
    grain: grain ?? this.grain,
    sound: sound ?? this.sound,
    name: name.present ? name.value : this.name,
  );
  Settings copyWithCompanion(SettingsTableCompanion data) {
    return Settings(
      id: data.id.present ? data.id.value : this.id,
      firstLaunch: data.firstLaunch.present
          ? data.firstLaunch.value
          : this.firstLaunch,
      reminders: data.reminders.present ? data.reminders.value : this.reminders,
      grain: data.grain.present ? data.grain.value : this.grain,
      sound: data.sound.present ? data.sound.value : this.sound,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Settings(')
          ..write('id: $id, ')
          ..write('firstLaunch: $firstLaunch, ')
          ..write('reminders: $reminders, ')
          ..write('grain: $grain, ')
          ..write('sound: $sound, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, firstLaunch, reminders, grain, sound, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Settings &&
          other.id == this.id &&
          other.firstLaunch == this.firstLaunch &&
          other.reminders == this.reminders &&
          other.grain == this.grain &&
          other.sound == this.sound &&
          other.name == this.name);
}

class SettingsTableCompanion extends UpdateCompanion<Settings> {
  final Value<int> id;
  final Value<bool> firstLaunch;
  final Value<bool> reminders;
  final Value<double> grain;
  final Value<bool> sound;
  final Value<String?> name;
  const SettingsTableCompanion({
    this.id = const Value.absent(),
    this.firstLaunch = const Value.absent(),
    this.reminders = const Value.absent(),
    this.grain = const Value.absent(),
    this.sound = const Value.absent(),
    this.name = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.firstLaunch = const Value.absent(),
    this.reminders = const Value.absent(),
    this.grain = const Value.absent(),
    this.sound = const Value.absent(),
    this.name = const Value.absent(),
  });
  static Insertable<Settings> custom({
    Expression<int>? id,
    Expression<bool>? firstLaunch,
    Expression<bool>? reminders,
    Expression<double>? grain,
    Expression<bool>? sound,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (firstLaunch != null) 'first_launch': firstLaunch,
      if (reminders != null) 'reminders': reminders,
      if (grain != null) 'grain': grain,
      if (sound != null) 'sound': sound,
      if (name != null) 'name': name,
    });
  }

  SettingsTableCompanion copyWith({
    Value<int>? id,
    Value<bool>? firstLaunch,
    Value<bool>? reminders,
    Value<double>? grain,
    Value<bool>? sound,
    Value<String?>? name,
  }) {
    return SettingsTableCompanion(
      id: id ?? this.id,
      firstLaunch: firstLaunch ?? this.firstLaunch,
      reminders: reminders ?? this.reminders,
      grain: grain ?? this.grain,
      sound: sound ?? this.sound,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (firstLaunch.present) {
      map['first_launch'] = Variable<bool>(firstLaunch.value);
    }
    if (reminders.present) {
      map['reminders'] = Variable<bool>(reminders.value);
    }
    if (grain.present) {
      map['grain'] = Variable<double>(grain.value);
    }
    if (sound.present) {
      map['sound'] = Variable<bool>(sound.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('firstLaunch: $firstLaunch, ')
          ..write('reminders: $reminders, ')
          ..write('grain: $grain, ')
          ..write('sound: $sound, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

abstract class _$KairnoDatabase extends GeneratedDatabase {
  _$KairnoDatabase(QueryExecutor e) : super(e);
  $KairnoDatabaseManager get managers => $KairnoDatabaseManager(this);
  late final $HabitsTable habits = $HabitsTable(this);
  late final $HabitLogsTable habitLogs = $HabitLogsTable(this);
  late final $DaysTable days = $DaysTable(this);
  late final $TimerRunsTable timerRuns = $TimerRunsTable(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    habits,
    habitLogs,
    days,
    timerRuns,
    settingsTable,
  ];
}

typedef $$HabitsTableCreateCompanionBuilder = HabitsCompanion Function({
  Value<int> id,
  required String name,
  required HabitType type,
  Value<int> target,
  Value<String?> unit,
  Value<Set<int>> weekdays,
  Value<DateTime?> onDay,
  Value<int?> reminder,
  required int position,
  required DateTime createdOn,
  Value<DateTime?> archivedOn,
});
typedef $$HabitsTableUpdateCompanionBuilder = HabitsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<HabitType> type,
  Value<int> target,
  Value<String?> unit,
  Value<Set<int>> weekdays,
  Value<DateTime?> onDay,
  Value<int?> reminder,
  Value<int> position,
  Value<DateTime> createdOn,
  Value<DateTime?> archivedOn,
});

final class $$HabitsTableReferences
    extends BaseReferences<_$KairnoDatabase, $HabitsTable, Habit> {
  $$HabitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HabitLogsTable, List<HabitLog>>
  _habitLogsRefsTable(_$KairnoDatabase db) => MultiTypedResultKey.fromTable(
    db.habitLogs,
    aliasName: 'habits__id__habit_logs__habit_id',
  );

  $$HabitLogsTableProcessedTableManager get habitLogsRefs {
    final manager = $$HabitLogsTableTableManager(
      $_db,
      $_db.habitLogs,
    ).filter((f) => f.habitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_habitLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TimerRunsTable, List<TimerRun>>
  _timerRunsRefsTable(_$KairnoDatabase db) => MultiTypedResultKey.fromTable(
    db.timerRuns,
    aliasName: 'habits__id__timer_runs__habit_id',
  );

  $$TimerRunsTableProcessedTableManager get timerRunsRefs {
    final manager = $$TimerRunsTableTableManager(
      $_db,
      $_db.timerRuns,
    ).filter((f) => f.habitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_timerRunsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HabitsTableFilterComposer
    extends Composer<_$KairnoDatabase, $HabitsTable> {
  $$HabitsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<HabitType, HabitType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<int>, Set<int>, int> get weekdays =>
      $composableBuilder(
        column: $table.weekdays,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get onDay =>
      $composableBuilder(
        column: $table.onDay,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get createdOn =>
      $composableBuilder(
        column: $table.createdOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get archivedOn =>
      $composableBuilder(
        column: $table.archivedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> habitLogsRefs(
    Expression<bool> Function($$HabitLogsTableFilterComposer f) f,
  ) {
    final $$HabitLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.habitLogs,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitLogsTableFilterComposer(
            $db: $db,
            $table: $db.habitLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> timerRunsRefs(
    Expression<bool> Function($$TimerRunsTableFilterComposer f) f,
  ) {
    final $$TimerRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timerRuns,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimerRunsTableFilterComposer(
            $db: $db,
            $table: $db.timerRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HabitsTableOrderingComposer
    extends Composer<_$KairnoDatabase, $HabitsTable> {
  $$HabitsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get onDay => $composableBuilder(
    column: $table.onDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedOn => $composableBuilder(
    column: $table.archivedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitsTableAnnotationComposer
    extends Composer<_$KairnoDatabase, $HabitsTable> {
  $$HabitsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<HabitType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<int>, int> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get onDay =>
      $composableBuilder(column: $table.onDay, builder: (column) => column);

  GeneratedColumn<int> get reminder =>
      $composableBuilder(column: $table.reminder, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get createdOn =>
      $composableBuilder(column: $table.createdOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get archivedOn =>
      $composableBuilder(
        column: $table.archivedOn,
        builder: (column) => column,
      );

  Expression<T> habitLogsRefs<T extends Object>(
    Expression<T> Function($$HabitLogsTableAnnotationComposer a) f,
  ) {
    final $$HabitLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.habitLogs,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.habitLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> timerRunsRefs<T extends Object>(
    Expression<T> Function($$TimerRunsTableAnnotationComposer a) f,
  ) {
    final $$TimerRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timerRuns,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimerRunsTableAnnotationComposer(
            $db: $db,
            $table: $db.timerRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HabitsTableTableManager
    extends
        RootTableManager<
          _$KairnoDatabase,
          $HabitsTable,
          Habit,
          $$HabitsTableFilterComposer,
          $$HabitsTableOrderingComposer,
          $$HabitsTableAnnotationComposer,
          $$HabitsTableCreateCompanionBuilder,
          $$HabitsTableUpdateCompanionBuilder,
          (Habit, $$HabitsTableReferences),
          Habit,
          PrefetchHooks Function({bool habitLogsRefs, bool timerRunsRefs})
        > {
  $$HabitsTableTableManager(_$KairnoDatabase db, $HabitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<HabitType> type = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<Set<int>> weekdays = const Value.absent(),
                Value<DateTime?> onDay = const Value.absent(),
                Value<int?> reminder = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime> createdOn = const Value.absent(),
                Value<DateTime?> archivedOn = const Value.absent(),
              }) => HabitsCompanion(
                id: id,
                name: name,
                type: type,
                target: target,
                unit: unit,
                weekdays: weekdays,
                onDay: onDay,
                reminder: reminder,
                position: position,
                createdOn: createdOn,
                archivedOn: archivedOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required HabitType type,
                Value<int> target = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<Set<int>> weekdays = const Value.absent(),
                Value<DateTime?> onDay = const Value.absent(),
                Value<int?> reminder = const Value.absent(),
                required int position,
                required DateTime createdOn,
                Value<DateTime?> archivedOn = const Value.absent(),
              }) => HabitsCompanion.insert(
                id: id,
                name: name,
                type: type,
                target: target,
                unit: unit,
                weekdays: weekdays,
                onDay: onDay,
                reminder: reminder,
                position: position,
                createdOn: createdOn,
                archivedOn: archivedOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitsTable, Habit>(table),
                  $$HabitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({habitLogsRefs = false, timerRunsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (habitLogsRefs) db.habitLogs,
                    if (timerRunsRefs) db.timerRuns,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (habitLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Habit,
                          $HabitsTable,
                          HabitLog,
                          $HabitLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$HabitsTableReferences
                              ._habitLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HabitsTableReferences(
                                db,
                                table,
                                p0,
                              ).habitLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'habit_id',
                          typedResults: items,
                        ),
                      if (timerRunsRefs)
                        await $_getPrefetchedDataByColumns<
                          Habit,
                          $HabitsTable,
                          TimerRun,
                          $TimerRunsTable
                        >(
                          currentTable: table,
                          referencedTable: $$HabitsTableReferences
                              ._timerRunsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HabitsTableReferences(
                                db,
                                table,
                                p0,
                              ).timerRunsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'habit_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$HabitsTableProcessedTableManager =
    ProcessedTableManager<
      _$KairnoDatabase,
      $HabitsTable,
      Habit,
      $$HabitsTableFilterComposer,
      $$HabitsTableOrderingComposer,
      $$HabitsTableAnnotationComposer,
      $$HabitsTableCreateCompanionBuilder,
      $$HabitsTableUpdateCompanionBuilder,
      (Habit, $$HabitsTableReferences),
      Habit,
      PrefetchHooks Function({bool habitLogsRefs, bool timerRunsRefs})
    >;
typedef $$HabitLogsTableCreateCompanionBuilder = HabitLogsCompanion Function({
  required int habitId,
  required DateTime date,
  Value<int> value,
  Value<DateTime?> completedAt,
  Value<int> rowid,
});
typedef $$HabitLogsTableUpdateCompanionBuilder = HabitLogsCompanion Function({
  Value<int> habitId,
  Value<DateTime> date,
  Value<int> value,
  Value<DateTime?> completedAt,
  Value<int> rowid,
});

final class $$HabitLogsTableReferences
    extends BaseReferences<_$KairnoDatabase, $HabitLogsTable, HabitLog> {
  $$HabitLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HabitsTable _habitIdTable(_$KairnoDatabase db) =>
      db.habits.createAlias('habit_logs__habit_id__habits__id');

  $$HabitsTableProcessedTableManager get habitId {
    final $_column = $_itemColumn<int>('habit_id')!;

    final manager = $$HabitsTableTableManager(
      $_db,
      $_db.habits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_habitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HabitLogsTableFilterComposer
    extends Composer<_$KairnoDatabase, $HabitLogsTable> {
  $$HabitLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$HabitsTableFilterComposer get habitId {
    final $$HabitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableFilterComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitLogsTableOrderingComposer
    extends Composer<_$KairnoDatabase, $HabitLogsTable> {
  $$HabitLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$HabitsTableOrderingComposer get habitId {
    final $$HabitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableOrderingComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitLogsTableAnnotationComposer
    extends Composer<_$KairnoDatabase, $HabitLogsTable> {
  $$HabitLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$HabitsTableAnnotationComposer get habitId {
    final $$HabitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableAnnotationComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitLogsTableTableManager
    extends
        RootTableManager<
          _$KairnoDatabase,
          $HabitLogsTable,
          HabitLog,
          $$HabitLogsTableFilterComposer,
          $$HabitLogsTableOrderingComposer,
          $$HabitLogsTableAnnotationComposer,
          $$HabitLogsTableCreateCompanionBuilder,
          $$HabitLogsTableUpdateCompanionBuilder,
          (HabitLog, $$HabitLogsTableReferences),
          HabitLog,
          PrefetchHooks Function({bool habitId})
        > {
  $$HabitLogsTableTableManager(_$KairnoDatabase db, $HabitLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> habitId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitLogsCompanion(
                habitId: habitId,
                date: date,
                value: value,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int habitId,
                required DateTime date,
                Value<int> value = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitLogsCompanion.insert(
                habitId: habitId,
                date: date,
                value: value,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitLogsTable, HabitLog>(table),
                  $$HabitLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitId = false}) {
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
                    if (habitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.habitId,
                        referencedTable: $$HabitLogsTableReferences
                            ._habitIdTable(db),
                        referencedColumn: $$HabitLogsTableReferences
                            ._habitIdTable(db)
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

typedef $$HabitLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$KairnoDatabase,
      $HabitLogsTable,
      HabitLog,
      $$HabitLogsTableFilterComposer,
      $$HabitLogsTableOrderingComposer,
      $$HabitLogsTableAnnotationComposer,
      $$HabitLogsTableCreateCompanionBuilder,
      $$HabitLogsTableUpdateCompanionBuilder,
      (HabitLog, $$HabitLogsTableReferences),
      HabitLog,
      PrefetchHooks Function({bool habitId})
    >;
typedef $$DaysTableCreateCompanionBuilder = DaysCompanion Function({
  required DateTime date,
  required DayStatus status,
  Value<int> meters,
  Value<String?> note,
  Value<String?> reason,
  required int seed,
  Value<int> rowid,
});
typedef $$DaysTableUpdateCompanionBuilder = DaysCompanion Function({
  Value<DateTime> date,
  Value<DayStatus> status,
  Value<int> meters,
  Value<String?> note,
  Value<String?> reason,
  Value<int> seed,
  Value<int> rowid,
});

class $$DaysTableFilterComposer extends Composer<_$KairnoDatabase, $DaysTable> {
  $$DaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DayStatus, DayStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get meters => $composableBuilder(
    column: $table.meters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DaysTableOrderingComposer
    extends Composer<_$KairnoDatabase, $DaysTable> {
  $$DaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get meters => $composableBuilder(
    column: $table.meters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DaysTableAnnotationComposer
    extends Composer<_$KairnoDatabase, $DaysTable> {
  $$DaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DayStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get meters =>
      $composableBuilder(column: $table.meters, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);
}

class $$DaysTableTableManager
    extends
        RootTableManager<
          _$KairnoDatabase,
          $DaysTable,
          Day,
          $$DaysTableFilterComposer,
          $$DaysTableOrderingComposer,
          $$DaysTableAnnotationComposer,
          $$DaysTableCreateCompanionBuilder,
          $$DaysTableUpdateCompanionBuilder,
          (Day, BaseReferences<_$KairnoDatabase, $DaysTable, Day>),
          Day,
          PrefetchHooks Function()
        > {
  $$DaysTableTableManager(_$KairnoDatabase db, $DaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> date = const Value.absent(),
                Value<DayStatus> status = const Value.absent(),
                Value<int> meters = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> seed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DaysCompanion(
                date: date,
                status: status,
                meters: meters,
                note: note,
                reason: reason,
                seed: seed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime date,
                required DayStatus status,
                Value<int> meters = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                required int seed,
                Value<int> rowid = const Value.absent(),
              }) => DaysCompanion.insert(
                date: date,
                status: status,
                meters: meters,
                note: note,
                reason: reason,
                seed: seed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DaysTable, Day>(table),
                  BaseReferences<_$KairnoDatabase, $DaysTable, Day>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DaysTableProcessedTableManager =
    ProcessedTableManager<
      _$KairnoDatabase,
      $DaysTable,
      Day,
      $$DaysTableFilterComposer,
      $$DaysTableOrderingComposer,
      $$DaysTableAnnotationComposer,
      $$DaysTableCreateCompanionBuilder,
      $$DaysTableUpdateCompanionBuilder,
      (Day, BaseReferences<_$KairnoDatabase, $DaysTable, Day>),
      Day,
      PrefetchHooks Function()
    >;
typedef $$TimerRunsTableCreateCompanionBuilder = TimerRunsCompanion Function({
  Value<int> habitId,
  required DateTime startedAt,
  Value<int> pausedSeconds,
  Value<DateTime?> pausedAt,
});
typedef $$TimerRunsTableUpdateCompanionBuilder = TimerRunsCompanion Function({
  Value<int> habitId,
  Value<DateTime> startedAt,
  Value<int> pausedSeconds,
  Value<DateTime?> pausedAt,
});

final class $$TimerRunsTableReferences
    extends BaseReferences<_$KairnoDatabase, $TimerRunsTable, TimerRun> {
  $$TimerRunsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HabitsTable _habitIdTable(_$KairnoDatabase db) =>
      db.habits.createAlias('timer_runs__habit_id__habits__id');

  $$HabitsTableProcessedTableManager get habitId {
    final $_column = $_itemColumn<int>('habit_id')!;

    final manager = $$HabitsTableTableManager(
      $_db,
      $_db.habits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_habitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TimerRunsTableFilterComposer
    extends Composer<_$KairnoDatabase, $TimerRunsTable> {
  $$TimerRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedSeconds => $composableBuilder(
    column: $table.pausedSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$HabitsTableFilterComposer get habitId {
    final $$HabitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableFilterComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimerRunsTableOrderingComposer
    extends Composer<_$KairnoDatabase, $TimerRunsTable> {
  $$TimerRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedSeconds => $composableBuilder(
    column: $table.pausedSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$HabitsTableOrderingComposer get habitId {
    final $$HabitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableOrderingComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimerRunsTableAnnotationComposer
    extends Composer<_$KairnoDatabase, $TimerRunsTable> {
  $$TimerRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get pausedSeconds => $composableBuilder(
    column: $table.pausedSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  $$HabitsTableAnnotationComposer get habitId {
    final $$HabitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableAnnotationComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimerRunsTableTableManager
    extends
        RootTableManager<
          _$KairnoDatabase,
          $TimerRunsTable,
          TimerRun,
          $$TimerRunsTableFilterComposer,
          $$TimerRunsTableOrderingComposer,
          $$TimerRunsTableAnnotationComposer,
          $$TimerRunsTableCreateCompanionBuilder,
          $$TimerRunsTableUpdateCompanionBuilder,
          (TimerRun, $$TimerRunsTableReferences),
          TimerRun,
          PrefetchHooks Function({bool habitId})
        > {
  $$TimerRunsTableTableManager(_$KairnoDatabase db, $TimerRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimerRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimerRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimerRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> habitId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> pausedSeconds = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
              }) => TimerRunsCompanion(
                habitId: habitId,
                startedAt: startedAt,
                pausedSeconds: pausedSeconds,
                pausedAt: pausedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> habitId = const Value.absent(),
                required DateTime startedAt,
                Value<int> pausedSeconds = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
              }) => TimerRunsCompanion.insert(
                habitId: habitId,
                startedAt: startedAt,
                pausedSeconds: pausedSeconds,
                pausedAt: pausedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimerRunsTable, TimerRun>(table),
                  $$TimerRunsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitId = false}) {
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
                    if (habitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.habitId,
                        referencedTable: $$TimerRunsTableReferences
                            ._habitIdTable(db),
                        referencedColumn: $$TimerRunsTableReferences
                            ._habitIdTable(db)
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

typedef $$TimerRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$KairnoDatabase,
      $TimerRunsTable,
      TimerRun,
      $$TimerRunsTableFilterComposer,
      $$TimerRunsTableOrderingComposer,
      $$TimerRunsTableAnnotationComposer,
      $$TimerRunsTableCreateCompanionBuilder,
      $$TimerRunsTableUpdateCompanionBuilder,
      (TimerRun, $$TimerRunsTableReferences),
      TimerRun,
      PrefetchHooks Function({bool habitId})
    >;
typedef $$SettingsTableTableCreateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<int> id,
      Value<bool> firstLaunch,
      Value<bool> reminders,
      Value<double> grain,
      Value<bool> sound,
      Value<String?> name,
    });
typedef $$SettingsTableTableUpdateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<int> id,
      Value<bool> firstLaunch,
      Value<bool> reminders,
      Value<double> grain,
      Value<bool> sound,
      Value<String?> name,
    });

class $$SettingsTableTableFilterComposer
    extends Composer<_$KairnoDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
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

  ColumnFilters<bool> get firstLaunch => $composableBuilder(
    column: $table.firstLaunch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminders => $composableBuilder(
    column: $table.reminders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grain => $composableBuilder(
    column: $table.grain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sound => $composableBuilder(
    column: $table.sound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableTableOrderingComposer
    extends Composer<_$KairnoDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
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

  ColumnOrderings<bool> get firstLaunch => $composableBuilder(
    column: $table.firstLaunch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminders => $composableBuilder(
    column: $table.reminders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grain => $composableBuilder(
    column: $table.grain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sound => $composableBuilder(
    column: $table.sound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$KairnoDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get firstLaunch => $composableBuilder(
    column: $table.firstLaunch,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminders =>
      $composableBuilder(column: $table.reminders, builder: (column) => column);

  GeneratedColumn<double> get grain =>
      $composableBuilder(column: $table.grain, builder: (column) => column);

  GeneratedColumn<bool> get sound =>
      $composableBuilder(column: $table.sound, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$SettingsTableTableTableManager
    extends
        RootTableManager<
          _$KairnoDatabase,
          $SettingsTableTable,
          Settings,
          $$SettingsTableTableFilterComposer,
          $$SettingsTableTableOrderingComposer,
          $$SettingsTableTableAnnotationComposer,
          $$SettingsTableTableCreateCompanionBuilder,
          $$SettingsTableTableUpdateCompanionBuilder,
          (
            Settings,
            BaseReferences<_$KairnoDatabase, $SettingsTableTable, Settings>,
          ),
          Settings,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableTableManager(
    _$KairnoDatabase db,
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
                Value<int> id = const Value.absent(),
                Value<bool> firstLaunch = const Value.absent(),
                Value<bool> reminders = const Value.absent(),
                Value<double> grain = const Value.absent(),
                Value<bool> sound = const Value.absent(),
                Value<String?> name = const Value.absent(),
              }) => SettingsTableCompanion(
                id: id,
                firstLaunch: firstLaunch,
                reminders: reminders,
                grain: grain,
                sound: sound,
                name: name,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> firstLaunch = const Value.absent(),
                Value<bool> reminders = const Value.absent(),
                Value<double> grain = const Value.absent(),
                Value<bool> sound = const Value.absent(),
                Value<String?> name = const Value.absent(),
              }) => SettingsTableCompanion.insert(
                id: id,
                firstLaunch: firstLaunch,
                reminders: reminders,
                grain: grain,
                sound: sound,
                name: name,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTableTable, Settings>(table),
                  BaseReferences<
                    _$KairnoDatabase,
                    $SettingsTableTable,
                    Settings
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$KairnoDatabase,
      $SettingsTableTable,
      Settings,
      $$SettingsTableTableFilterComposer,
      $$SettingsTableTableOrderingComposer,
      $$SettingsTableTableAnnotationComposer,
      $$SettingsTableTableCreateCompanionBuilder,
      $$SettingsTableTableUpdateCompanionBuilder,
      (
        Settings,
        BaseReferences<_$KairnoDatabase, $SettingsTableTable, Settings>,
      ),
      Settings,
      PrefetchHooks Function()
    >;

class $KairnoDatabaseManager {
  final _$KairnoDatabase _db;
  $KairnoDatabaseManager(this._db);
  $$HabitsTableTableManager get habits =>
      $$HabitsTableTableManager(_db, _db.habits);
  $$HabitLogsTableTableManager get habitLogs =>
      $$HabitLogsTableTableManager(_db, _db.habitLogs);
  $$DaysTableTableManager get days => $$DaysTableTableManager(_db, _db.days);
  $$TimerRunsTableTableManager get timerRuns =>
      $$TimerRunsTableTableManager(_db, _db.timerRuns);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
}
