// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _surahNumberMeta = const VerificationMeta(
    'surahNumber',
  );
  @override
  late final GeneratedColumn<int> surahNumber = GeneratedColumn<int>(
    'surah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahNameMeta = const VerificationMeta(
    'surahName',
  );
  @override
  late final GeneratedColumn<String> surahName = GeneratedColumn<String>(
    'surah_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahNumberMeta = const VerificationMeta(
    'ayahNumber',
  );
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
    'ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surahNumber,
    surahName,
    ayahNumber,
    page,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_number')) {
      context.handle(
        _surahNumberMeta,
        surahNumber.isAcceptableOrUnknown(
          data['surah_number']!,
          _surahNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_surahNumberMeta);
    }
    if (data.containsKey('surah_name')) {
      context.handle(
        _surahNameMeta,
        surahName.isAcceptableOrUnknown(data['surah_name']!, _surahNameMeta),
      );
    } else if (isInserting) {
      context.missing(_surahNameMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
        _ayahNumberMeta,
        ayahNumber.isAcceptableOrUnknown(data['ayah_number']!, _ayahNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      surahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_number'],
      )!,
      surahName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surah_name'],
      )!,
      ayahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_number'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final int page;
  final String note;
  final DateTime createdAt;
  const Bookmark({
    required this.id,
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.page,
    required this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_number'] = Variable<int>(surahNumber);
    map['surah_name'] = Variable<String>(surahName);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['page'] = Variable<int>(page);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      surahNumber: Value(surahNumber),
      surahName: Value(surahName),
      ayahNumber: Value(ayahNumber),
      page: Value(page),
      note: Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      surahNumber: serializer.fromJson<int>(json['surahNumber']),
      surahName: serializer.fromJson<String>(json['surahName']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      page: serializer.fromJson<int>(json['page']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahNumber': serializer.toJson<int>(surahNumber),
      'surahName': serializer.toJson<String>(surahName),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'page': serializer.toJson<int>(page),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Bookmark copyWith({
    int? id,
    int? surahNumber,
    String? surahName,
    int? ayahNumber,
    int? page,
    String? note,
    DateTime? createdAt,
  }) => Bookmark(
    id: id ?? this.id,
    surahNumber: surahNumber ?? this.surahNumber,
    surahName: surahName ?? this.surahName,
    ayahNumber: ayahNumber ?? this.ayahNumber,
    page: page ?? this.page,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      surahNumber: data.surahNumber.present
          ? data.surahNumber.value
          : this.surahNumber,
      surahName: data.surahName.present ? data.surahName.value : this.surahName,
      ayahNumber: data.ayahNumber.present
          ? data.ayahNumber.value
          : this.ayahNumber,
      page: data.page.present ? data.page.value : this.page,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('surahName: $surahName, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('page: $page, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    surahNumber,
    surahName,
    ayahNumber,
    page,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.surahNumber == this.surahNumber &&
          other.surahName == this.surahName &&
          other.ayahNumber == this.ayahNumber &&
          other.page == this.page &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<int> surahNumber;
  final Value<String> surahName;
  final Value<int> ayahNumber;
  final Value<int> page;
  final Value<String> note;
  final Value<DateTime> createdAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.surahNumber = const Value.absent(),
    this.surahName = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.page = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required int page,
    this.note = const Value.absent(),
    required DateTime createdAt,
  }) : surahNumber = Value(surahNumber),
       surahName = Value(surahName),
       ayahNumber = Value(ayahNumber),
       page = Value(page),
       createdAt = Value(createdAt);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<int>? surahNumber,
    Expression<String>? surahName,
    Expression<int>? ayahNumber,
    Expression<int>? page,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahNumber != null) 'surah_number': surahNumber,
      if (surahName != null) 'surah_name': surahName,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (page != null) 'page': page,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<int>? surahNumber,
    Value<String>? surahName,
    Value<int>? ayahNumber,
    Value<int>? page,
    Value<String>? note,
    Value<DateTime>? createdAt,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      surahNumber: surahNumber ?? this.surahNumber,
      surahName: surahName ?? this.surahName,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      page: page ?? this.page,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahNumber.present) {
      map['surah_number'] = Variable<int>(surahNumber.value);
    }
    if (surahName.present) {
      map['surah_name'] = Variable<String>(surahName.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('surahName: $surahName, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('page: $page, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $KhatamTargetsTable extends KhatamTargets
    with TableInfo<$KhatamTargetsTable, KhatamTarget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatamTargetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalDaysMeta = const VerificationMeta(
    'totalDays',
  );
  @override
  late final GeneratedColumn<int> totalDays = GeneratedColumn<int>(
    'total_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frequencyPerDayMeta = const VerificationMeta(
    'frequencyPerDay',
  );
  @override
  late final GeneratedColumn<int> frequencyPerDay = GeneratedColumn<int>(
    'frequency_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startPageMeta = const VerificationMeta(
    'startPage',
  );
  @override
  late final GeneratedColumn<int> startPage = GeneratedColumn<int>(
    'start_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPagesMeta = const VerificationMeta(
    'totalPages',
  );
  @override
  late final GeneratedColumn<int> totalPages = GeneratedColumn<int>(
    'total_pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: Constant(false),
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
  List<GeneratedColumn> get $columns => [
    id,
    title,
    startDate,
    endDate,
    totalDays,
    frequencyPerDay,
    startPage,
    totalPages,
    isActive,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatam_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatamTarget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('total_days')) {
      context.handle(
        _totalDaysMeta,
        totalDays.isAcceptableOrUnknown(data['total_days']!, _totalDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_totalDaysMeta);
    }
    if (data.containsKey('frequency_per_day')) {
      context.handle(
        _frequencyPerDayMeta,
        frequencyPerDay.isAcceptableOrUnknown(
          data['frequency_per_day']!,
          _frequencyPerDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_frequencyPerDayMeta);
    }
    if (data.containsKey('start_page')) {
      context.handle(
        _startPageMeta,
        startPage.isAcceptableOrUnknown(data['start_page']!, _startPageMeta),
      );
    } else if (isInserting) {
      context.missing(_startPageMeta);
    }
    if (data.containsKey('total_pages')) {
      context.handle(
        _totalPagesMeta,
        totalPages.isAcceptableOrUnknown(data['total_pages']!, _totalPagesMeta),
      );
    } else if (isInserting) {
      context.missing(_totalPagesMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatamTarget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatamTarget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      )!,
      totalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_days'],
      )!,
      frequencyPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frequency_per_day'],
      )!,
      startPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_page'],
      )!,
      totalPages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pages'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $KhatamTargetsTable createAlias(String alias) {
    return $KhatamTargetsTable(attachedDatabase, alias);
  }
}

class KhatamTarget extends DataClass implements Insertable<KhatamTarget> {
  final int id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final int frequencyPerDay;
  final int startPage;
  final int totalPages;
  final bool isActive;
  final DateTime createdAt;
  const KhatamTarget({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.frequencyPerDay,
    required this.startPage,
    required this.totalPages,
    required this.isActive,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    map['total_days'] = Variable<int>(totalDays);
    map['frequency_per_day'] = Variable<int>(frequencyPerDay);
    map['start_page'] = Variable<int>(startPage);
    map['total_pages'] = Variable<int>(totalPages);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  KhatamTargetsCompanion toCompanion(bool nullToAbsent) {
    return KhatamTargetsCompanion(
      id: Value(id),
      title: Value(title),
      startDate: Value(startDate),
      endDate: Value(endDate),
      totalDays: Value(totalDays),
      frequencyPerDay: Value(frequencyPerDay),
      startPage: Value(startPage),
      totalPages: Value(totalPages),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory KhatamTarget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatamTarget(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
      totalDays: serializer.fromJson<int>(json['totalDays']),
      frequencyPerDay: serializer.fromJson<int>(json['frequencyPerDay']),
      startPage: serializer.fromJson<int>(json['startPage']),
      totalPages: serializer.fromJson<int>(json['totalPages']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
      'totalDays': serializer.toJson<int>(totalDays),
      'frequencyPerDay': serializer.toJson<int>(frequencyPerDay),
      'startPage': serializer.toJson<int>(startPage),
      'totalPages': serializer.toJson<int>(totalPages),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  KhatamTarget copyWith({
    int? id,
    String? title,
    DateTime? startDate,
    DateTime? endDate,
    int? totalDays,
    int? frequencyPerDay,
    int? startPage,
    int? totalPages,
    bool? isActive,
    DateTime? createdAt,
  }) => KhatamTarget(
    id: id ?? this.id,
    title: title ?? this.title,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    totalDays: totalDays ?? this.totalDays,
    frequencyPerDay: frequencyPerDay ?? this.frequencyPerDay,
    startPage: startPage ?? this.startPage,
    totalPages: totalPages ?? this.totalPages,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
  );
  KhatamTarget copyWithCompanion(KhatamTargetsCompanion data) {
    return KhatamTarget(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      totalDays: data.totalDays.present ? data.totalDays.value : this.totalDays,
      frequencyPerDay: data.frequencyPerDay.present
          ? data.frequencyPerDay.value
          : this.frequencyPerDay,
      startPage: data.startPage.present ? data.startPage.value : this.startPage,
      totalPages: data.totalPages.present
          ? data.totalPages.value
          : this.totalPages,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatamTarget(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('totalDays: $totalDays, ')
          ..write('frequencyPerDay: $frequencyPerDay, ')
          ..write('startPage: $startPage, ')
          ..write('totalPages: $totalPages, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    startDate,
    endDate,
    totalDays,
    frequencyPerDay,
    startPage,
    totalPages,
    isActive,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatamTarget &&
          other.id == this.id &&
          other.title == this.title &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.totalDays == this.totalDays &&
          other.frequencyPerDay == this.frequencyPerDay &&
          other.startPage == this.startPage &&
          other.totalPages == this.totalPages &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class KhatamTargetsCompanion extends UpdateCompanion<KhatamTarget> {
  final Value<int> id;
  final Value<String> title;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<int> totalDays;
  final Value<int> frequencyPerDay;
  final Value<int> startPage;
  final Value<int> totalPages;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  const KhatamTargetsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.totalDays = const Value.absent(),
    this.frequencyPerDay = const Value.absent(),
    this.startPage = const Value.absent(),
    this.totalPages = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  KhatamTargetsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    required int totalDays,
    required int frequencyPerDay,
    required int startPage,
    required int totalPages,
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       startDate = Value(startDate),
       endDate = Value(endDate),
       totalDays = Value(totalDays),
       frequencyPerDay = Value(frequencyPerDay),
       startPage = Value(startPage),
       totalPages = Value(totalPages);
  static Insertable<KhatamTarget> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<int>? totalDays,
    Expression<int>? frequencyPerDay,
    Expression<int>? startPage,
    Expression<int>? totalPages,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (totalDays != null) 'total_days': totalDays,
      if (frequencyPerDay != null) 'frequency_per_day': frequencyPerDay,
      if (startPage != null) 'start_page': startPage,
      if (totalPages != null) 'total_pages': totalPages,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  KhatamTargetsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<DateTime>? startDate,
    Value<DateTime>? endDate,
    Value<int>? totalDays,
    Value<int>? frequencyPerDay,
    Value<int>? startPage,
    Value<int>? totalPages,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
  }) {
    return KhatamTargetsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalDays: totalDays ?? this.totalDays,
      frequencyPerDay: frequencyPerDay ?? this.frequencyPerDay,
      startPage: startPage ?? this.startPage,
      totalPages: totalPages ?? this.totalPages,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (totalDays.present) {
      map['total_days'] = Variable<int>(totalDays.value);
    }
    if (frequencyPerDay.present) {
      map['frequency_per_day'] = Variable<int>(frequencyPerDay.value);
    }
    if (startPage.present) {
      map['start_page'] = Variable<int>(startPage.value);
    }
    if (totalPages.present) {
      map['total_pages'] = Variable<int>(totalPages.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatamTargetsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('totalDays: $totalDays, ')
          ..write('frequencyPerDay: $frequencyPerDay, ')
          ..write('startPage: $startPage, ')
          ..write('totalPages: $totalPages, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $KhatamSessionsTable extends KhatamSessions
    with TableInfo<$KhatamSessionsTable, KhatamSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KhatamSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<int> targetId = GeneratedColumn<int>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES khatam_targets (id)',
    ),
  );
  static const VerificationMeta _dayNumberMeta = const VerificationMeta(
    'dayNumber',
  );
  @override
  late final GeneratedColumn<int> dayNumber = GeneratedColumn<int>(
    'day_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionNumberMeta = const VerificationMeta(
    'sessionNumber',
  );
  @override
  late final GeneratedColumn<int> sessionNumber = GeneratedColumn<int>(
    'session_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionLabelMeta = const VerificationMeta(
    'sessionLabel',
  );
  @override
  late final GeneratedColumn<String> sessionLabel = GeneratedColumn<String>(
    'session_label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startPageMeta = const VerificationMeta(
    'startPage',
  );
  @override
  late final GeneratedColumn<int> startPage = GeneratedColumn<int>(
    'start_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endPageMeta = const VerificationMeta(
    'endPage',
  );
  @override
  late final GeneratedColumn<int> endPage = GeneratedColumn<int>(
    'end_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    id,
    targetId,
    dayNumber,
    sessionNumber,
    sessionLabel,
    startPage,
    endPage,
    status,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'khatam_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<KhatamSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('day_number')) {
      context.handle(
        _dayNumberMeta,
        dayNumber.isAcceptableOrUnknown(data['day_number']!, _dayNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_dayNumberMeta);
    }
    if (data.containsKey('session_number')) {
      context.handle(
        _sessionNumberMeta,
        sessionNumber.isAcceptableOrUnknown(
          data['session_number']!,
          _sessionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionNumberMeta);
    }
    if (data.containsKey('session_label')) {
      context.handle(
        _sessionLabelMeta,
        sessionLabel.isAcceptableOrUnknown(
          data['session_label']!,
          _sessionLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionLabelMeta);
    }
    if (data.containsKey('start_page')) {
      context.handle(
        _startPageMeta,
        startPage.isAcceptableOrUnknown(data['start_page']!, _startPageMeta),
      );
    } else if (isInserting) {
      context.missing(_startPageMeta);
    }
    if (data.containsKey('end_page')) {
      context.handle(
        _endPageMeta,
        endPage.isAcceptableOrUnknown(data['end_page']!, _endPageMeta),
      );
    } else if (isInserting) {
      context.missing(_endPageMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KhatamSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KhatamSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_id'],
      )!,
      dayNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_number'],
      )!,
      sessionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_number'],
      )!,
      sessionLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_label'],
      )!,
      startPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_page'],
      )!,
      endPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_page'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $KhatamSessionsTable createAlias(String alias) {
    return $KhatamSessionsTable(attachedDatabase, alias);
  }
}

class KhatamSession extends DataClass implements Insertable<KhatamSession> {
  final int id;
  final int targetId;
  final int dayNumber;
  final int sessionNumber;
  final String sessionLabel;
  final int startPage;
  final int endPage;
  final String status;
  final DateTime? completedAt;
  const KhatamSession({
    required this.id,
    required this.targetId,
    required this.dayNumber,
    required this.sessionNumber,
    required this.sessionLabel,
    required this.startPage,
    required this.endPage,
    required this.status,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['target_id'] = Variable<int>(targetId);
    map['day_number'] = Variable<int>(dayNumber);
    map['session_number'] = Variable<int>(sessionNumber);
    map['session_label'] = Variable<String>(sessionLabel);
    map['start_page'] = Variable<int>(startPage);
    map['end_page'] = Variable<int>(endPage);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  KhatamSessionsCompanion toCompanion(bool nullToAbsent) {
    return KhatamSessionsCompanion(
      id: Value(id),
      targetId: Value(targetId),
      dayNumber: Value(dayNumber),
      sessionNumber: Value(sessionNumber),
      sessionLabel: Value(sessionLabel),
      startPage: Value(startPage),
      endPage: Value(endPage),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory KhatamSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KhatamSession(
      id: serializer.fromJson<int>(json['id']),
      targetId: serializer.fromJson<int>(json['targetId']),
      dayNumber: serializer.fromJson<int>(json['dayNumber']),
      sessionNumber: serializer.fromJson<int>(json['sessionNumber']),
      sessionLabel: serializer.fromJson<String>(json['sessionLabel']),
      startPage: serializer.fromJson<int>(json['startPage']),
      endPage: serializer.fromJson<int>(json['endPage']),
      status: serializer.fromJson<String>(json['status']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'targetId': serializer.toJson<int>(targetId),
      'dayNumber': serializer.toJson<int>(dayNumber),
      'sessionNumber': serializer.toJson<int>(sessionNumber),
      'sessionLabel': serializer.toJson<String>(sessionLabel),
      'startPage': serializer.toJson<int>(startPage),
      'endPage': serializer.toJson<int>(endPage),
      'status': serializer.toJson<String>(status),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  KhatamSession copyWith({
    int? id,
    int? targetId,
    int? dayNumber,
    int? sessionNumber,
    String? sessionLabel,
    int? startPage,
    int? endPage,
    String? status,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => KhatamSession(
    id: id ?? this.id,
    targetId: targetId ?? this.targetId,
    dayNumber: dayNumber ?? this.dayNumber,
    sessionNumber: sessionNumber ?? this.sessionNumber,
    sessionLabel: sessionLabel ?? this.sessionLabel,
    startPage: startPage ?? this.startPage,
    endPage: endPage ?? this.endPage,
    status: status ?? this.status,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  KhatamSession copyWithCompanion(KhatamSessionsCompanion data) {
    return KhatamSession(
      id: data.id.present ? data.id.value : this.id,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      dayNumber: data.dayNumber.present ? data.dayNumber.value : this.dayNumber,
      sessionNumber: data.sessionNumber.present
          ? data.sessionNumber.value
          : this.sessionNumber,
      sessionLabel: data.sessionLabel.present
          ? data.sessionLabel.value
          : this.sessionLabel,
      startPage: data.startPage.present ? data.startPage.value : this.startPage,
      endPage: data.endPage.present ? data.endPage.value : this.endPage,
      status: data.status.present ? data.status.value : this.status,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KhatamSession(')
          ..write('id: $id, ')
          ..write('targetId: $targetId, ')
          ..write('dayNumber: $dayNumber, ')
          ..write('sessionNumber: $sessionNumber, ')
          ..write('sessionLabel: $sessionLabel, ')
          ..write('startPage: $startPage, ')
          ..write('endPage: $endPage, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    targetId,
    dayNumber,
    sessionNumber,
    sessionLabel,
    startPage,
    endPage,
    status,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KhatamSession &&
          other.id == this.id &&
          other.targetId == this.targetId &&
          other.dayNumber == this.dayNumber &&
          other.sessionNumber == this.sessionNumber &&
          other.sessionLabel == this.sessionLabel &&
          other.startPage == this.startPage &&
          other.endPage == this.endPage &&
          other.status == this.status &&
          other.completedAt == this.completedAt);
}

class KhatamSessionsCompanion extends UpdateCompanion<KhatamSession> {
  final Value<int> id;
  final Value<int> targetId;
  final Value<int> dayNumber;
  final Value<int> sessionNumber;
  final Value<String> sessionLabel;
  final Value<int> startPage;
  final Value<int> endPage;
  final Value<String> status;
  final Value<DateTime?> completedAt;
  const KhatamSessionsCompanion({
    this.id = const Value.absent(),
    this.targetId = const Value.absent(),
    this.dayNumber = const Value.absent(),
    this.sessionNumber = const Value.absent(),
    this.sessionLabel = const Value.absent(),
    this.startPage = const Value.absent(),
    this.endPage = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  KhatamSessionsCompanion.insert({
    this.id = const Value.absent(),
    required int targetId,
    required int dayNumber,
    required int sessionNumber,
    required String sessionLabel,
    required int startPage,
    required int endPage,
    required String status,
    this.completedAt = const Value.absent(),
  }) : targetId = Value(targetId),
       dayNumber = Value(dayNumber),
       sessionNumber = Value(sessionNumber),
       sessionLabel = Value(sessionLabel),
       startPage = Value(startPage),
       endPage = Value(endPage),
       status = Value(status);
  static Insertable<KhatamSession> custom({
    Expression<int>? id,
    Expression<int>? targetId,
    Expression<int>? dayNumber,
    Expression<int>? sessionNumber,
    Expression<String>? sessionLabel,
    Expression<int>? startPage,
    Expression<int>? endPage,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetId != null) 'target_id': targetId,
      if (dayNumber != null) 'day_number': dayNumber,
      if (sessionNumber != null) 'session_number': sessionNumber,
      if (sessionLabel != null) 'session_label': sessionLabel,
      if (startPage != null) 'start_page': startPage,
      if (endPage != null) 'end_page': endPage,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  KhatamSessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? targetId,
    Value<int>? dayNumber,
    Value<int>? sessionNumber,
    Value<String>? sessionLabel,
    Value<int>? startPage,
    Value<int>? endPage,
    Value<String>? status,
    Value<DateTime?>? completedAt,
  }) {
    return KhatamSessionsCompanion(
      id: id ?? this.id,
      targetId: targetId ?? this.targetId,
      dayNumber: dayNumber ?? this.dayNumber,
      sessionNumber: sessionNumber ?? this.sessionNumber,
      sessionLabel: sessionLabel ?? this.sessionLabel,
      startPage: startPage ?? this.startPage,
      endPage: endPage ?? this.endPage,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<int>(targetId.value);
    }
    if (dayNumber.present) {
      map['day_number'] = Variable<int>(dayNumber.value);
    }
    if (sessionNumber.present) {
      map['session_number'] = Variable<int>(sessionNumber.value);
    }
    if (sessionLabel.present) {
      map['session_label'] = Variable<String>(sessionLabel.value);
    }
    if (startPage.present) {
      map['start_page'] = Variable<int>(startPage.value);
    }
    if (endPage.present) {
      map['end_page'] = Variable<int>(endPage.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KhatamSessionsCompanion(')
          ..write('id: $id, ')
          ..write('targetId: $targetId, ')
          ..write('dayNumber: $dayNumber, ')
          ..write('sessionNumber: $sessionNumber, ')
          ..write('sessionLabel: $sessionLabel, ')
          ..write('startPage: $startPage, ')
          ..write('endPage: $endPage, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $KhatamTargetsTable khatamTargets = $KhatamTargetsTable(this);
  late final $KhatamSessionsTable khatamSessions = $KhatamSessionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    bookmarks,
    khatamTargets,
    khatamSessions,
  ];
}

typedef $$BookmarksTableCreateCompanionBuilder =
    BookmarksCompanion Function({
      Value<int> id,
      required int surahNumber,
      required String surahName,
      required int ayahNumber,
      required int page,
      Value<String> note,
      required DateTime createdAt,
    });
typedef $$BookmarksTableUpdateCompanionBuilder =
    BookmarksCompanion Function({
      Value<int> id,
      Value<int> surahNumber,
      Value<String> surahName,
      Value<int> ayahNumber,
      Value<int> page,
      Value<String> note,
      Value<DateTime> createdAt,
    });

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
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

  ColumnFilters<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surahName => $composableBuilder(
    column: $table.surahName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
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

  ColumnOrderings<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surahName => $composableBuilder(
    column: $table.surahName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get surahName =>
      $composableBuilder(column: $table.surahName, builder: (column) => column);

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
          Bookmark,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> surahNumber = const Value.absent(),
                Value<String> surahName = const Value.absent(),
                Value<int> ayahNumber = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                surahNumber: surahNumber,
                surahName: surahName,
                ayahNumber: ayahNumber,
                page: page,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int surahNumber,
                required String surahName,
                required int ayahNumber,
                required int page,
                Value<String> note = const Value.absent(),
                required DateTime createdAt,
              }) => BookmarksCompanion.insert(
                id: id,
                surahNumber: surahNumber,
                surahName: surahName,
                ayahNumber: ayahNumber,
                page: page,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Bookmark>(table),
                  BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>(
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

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
      Bookmark,
      PrefetchHooks Function()
    >;
typedef $$KhatamTargetsTableCreateCompanionBuilder =
    KhatamTargetsCompanion Function({
      Value<int> id,
      required String title,
      required DateTime startDate,
      required DateTime endDate,
      required int totalDays,
      required int frequencyPerDay,
      required int startPage,
      required int totalPages,
      Value<bool> isActive,
      Value<DateTime> createdAt,
    });
typedef $$KhatamTargetsTableUpdateCompanionBuilder =
    KhatamTargetsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<DateTime> startDate,
      Value<DateTime> endDate,
      Value<int> totalDays,
      Value<int> frequencyPerDay,
      Value<int> startPage,
      Value<int> totalPages,
      Value<bool> isActive,
      Value<DateTime> createdAt,
    });

final class $$KhatamTargetsTableReferences
    extends BaseReferences<_$AppDatabase, $KhatamTargetsTable, KhatamTarget> {
  $$KhatamTargetsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$KhatamSessionsTable, List<KhatamSession>>
  _khatamSessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.khatamSessions,
    aliasName: 'khatam_targets__id__khatam_sessions__target_id',
  );

  $$KhatamSessionsTableProcessedTableManager get khatamSessionsRefs {
    final manager = $$KhatamSessionsTableTableManager(
      $_db,
      $_db.khatamSessions,
    ).filter((f) => f.targetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_khatamSessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$KhatamTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $KhatamTargetsTable> {
  $$KhatamTargetsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalDays => $composableBuilder(
    column: $table.totalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frequencyPerDay => $composableBuilder(
    column: $table.frequencyPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> khatamSessionsRefs(
    Expression<bool> Function($$KhatamSessionsTableFilterComposer f) f,
  ) {
    final $$KhatamSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.khatamSessions,
      getReferencedColumn: (t) => t.targetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatamSessionsTableFilterComposer(
            $db: $db,
            $table: $db.khatamSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KhatamTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $KhatamTargetsTable> {
  $$KhatamTargetsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDays => $composableBuilder(
    column: $table.totalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frequencyPerDay => $composableBuilder(
    column: $table.frequencyPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KhatamTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KhatamTargetsTable> {
  $$KhatamTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get totalDays =>
      $composableBuilder(column: $table.totalDays, builder: (column) => column);

  GeneratedColumn<int> get frequencyPerDay => $composableBuilder(
    column: $table.frequencyPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startPage =>
      $composableBuilder(column: $table.startPage, builder: (column) => column);

  GeneratedColumn<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> khatamSessionsRefs<T extends Object>(
    Expression<T> Function($$KhatamSessionsTableAnnotationComposer a) f,
  ) {
    final $$KhatamSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.khatamSessions,
      getReferencedColumn: (t) => t.targetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatamSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.khatamSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KhatamTargetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KhatamTargetsTable,
          KhatamTarget,
          $$KhatamTargetsTableFilterComposer,
          $$KhatamTargetsTableOrderingComposer,
          $$KhatamTargetsTableAnnotationComposer,
          $$KhatamTargetsTableCreateCompanionBuilder,
          $$KhatamTargetsTableUpdateCompanionBuilder,
          (KhatamTarget, $$KhatamTargetsTableReferences),
          KhatamTarget,
          PrefetchHooks Function({bool khatamSessionsRefs})
        > {
  $$KhatamTargetsTableTableManager(_$AppDatabase db, $KhatamTargetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatamTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatamTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatamTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> endDate = const Value.absent(),
                Value<int> totalDays = const Value.absent(),
                Value<int> frequencyPerDay = const Value.absent(),
                Value<int> startPage = const Value.absent(),
                Value<int> totalPages = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => KhatamTargetsCompanion(
                id: id,
                title: title,
                startDate: startDate,
                endDate: endDate,
                totalDays: totalDays,
                frequencyPerDay: frequencyPerDay,
                startPage: startPage,
                totalPages: totalPages,
                isActive: isActive,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required DateTime startDate,
                required DateTime endDate,
                required int totalDays,
                required int frequencyPerDay,
                required int startPage,
                required int totalPages,
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => KhatamTargetsCompanion.insert(
                id: id,
                title: title,
                startDate: startDate,
                endDate: endDate,
                totalDays: totalDays,
                frequencyPerDay: frequencyPerDay,
                startPage: startPage,
                totalPages: totalPages,
                isActive: isActive,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KhatamTargetsTable, KhatamTarget>(table),
                  $$KhatamTargetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({khatamSessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (khatamSessionsRefs) db.khatamSessions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (khatamSessionsRefs)
                    await $_getPrefetchedDataByColumns<
                      KhatamTarget,
                      $KhatamTargetsTable,
                      KhatamSession,
                      $KhatamSessionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$KhatamTargetsTableReferences
                          ._khatamSessionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$KhatamTargetsTableReferences(
                            db,
                            table,
                            p0,
                          ).khatamSessionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'target_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$KhatamTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KhatamTargetsTable,
      KhatamTarget,
      $$KhatamTargetsTableFilterComposer,
      $$KhatamTargetsTableOrderingComposer,
      $$KhatamTargetsTableAnnotationComposer,
      $$KhatamTargetsTableCreateCompanionBuilder,
      $$KhatamTargetsTableUpdateCompanionBuilder,
      (KhatamTarget, $$KhatamTargetsTableReferences),
      KhatamTarget,
      PrefetchHooks Function({bool khatamSessionsRefs})
    >;
typedef $$KhatamSessionsTableCreateCompanionBuilder =
    KhatamSessionsCompanion Function({
      Value<int> id,
      required int targetId,
      required int dayNumber,
      required int sessionNumber,
      required String sessionLabel,
      required int startPage,
      required int endPage,
      required String status,
      Value<DateTime?> completedAt,
    });
typedef $$KhatamSessionsTableUpdateCompanionBuilder =
    KhatamSessionsCompanion Function({
      Value<int> id,
      Value<int> targetId,
      Value<int> dayNumber,
      Value<int> sessionNumber,
      Value<String> sessionLabel,
      Value<int> startPage,
      Value<int> endPage,
      Value<String> status,
      Value<DateTime?> completedAt,
    });

final class $$KhatamSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $KhatamSessionsTable, KhatamSession> {
  $$KhatamSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $KhatamTargetsTable _targetIdTable(_$AppDatabase db) => db
      .khatamTargets
      .createAlias('khatam_sessions__target_id__khatam_targets__id');

  $$KhatamTargetsTableProcessedTableManager get targetId {
    final $_column = $_itemColumn<int>('target_id')!;

    final manager = $$KhatamTargetsTableTableManager(
      $_db,
      $_db.khatamTargets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_targetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$KhatamSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $KhatamSessionsTable> {
  $$KhatamSessionsTableFilterComposer({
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

  ColumnFilters<int> get dayNumber => $composableBuilder(
    column: $table.dayNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionNumber => $composableBuilder(
    column: $table.sessionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionLabel => $composableBuilder(
    column: $table.sessionLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endPage => $composableBuilder(
    column: $table.endPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$KhatamTargetsTableFilterComposer get targetId {
    final $$KhatamTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetId,
      referencedTable: $db.khatamTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatamTargetsTableFilterComposer(
            $db: $db,
            $table: $db.khatamTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KhatamSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $KhatamSessionsTable> {
  $$KhatamSessionsTableOrderingComposer({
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

  ColumnOrderings<int> get dayNumber => $composableBuilder(
    column: $table.dayNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionNumber => $composableBuilder(
    column: $table.sessionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionLabel => $composableBuilder(
    column: $table.sessionLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endPage => $composableBuilder(
    column: $table.endPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$KhatamTargetsTableOrderingComposer get targetId {
    final $$KhatamTargetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetId,
      referencedTable: $db.khatamTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatamTargetsTableOrderingComposer(
            $db: $db,
            $table: $db.khatamTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KhatamSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KhatamSessionsTable> {
  $$KhatamSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dayNumber =>
      $composableBuilder(column: $table.dayNumber, builder: (column) => column);

  GeneratedColumn<int> get sessionNumber => $composableBuilder(
    column: $table.sessionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionLabel => $composableBuilder(
    column: $table.sessionLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startPage =>
      $composableBuilder(column: $table.startPage, builder: (column) => column);

  GeneratedColumn<int> get endPage =>
      $composableBuilder(column: $table.endPage, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$KhatamTargetsTableAnnotationComposer get targetId {
    final $$KhatamTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetId,
      referencedTable: $db.khatamTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KhatamTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.khatamTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KhatamSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KhatamSessionsTable,
          KhatamSession,
          $$KhatamSessionsTableFilterComposer,
          $$KhatamSessionsTableOrderingComposer,
          $$KhatamSessionsTableAnnotationComposer,
          $$KhatamSessionsTableCreateCompanionBuilder,
          $$KhatamSessionsTableUpdateCompanionBuilder,
          (KhatamSession, $$KhatamSessionsTableReferences),
          KhatamSession,
          PrefetchHooks Function({bool targetId})
        > {
  $$KhatamSessionsTableTableManager(
    _$AppDatabase db,
    $KhatamSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KhatamSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KhatamSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KhatamSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> targetId = const Value.absent(),
                Value<int> dayNumber = const Value.absent(),
                Value<int> sessionNumber = const Value.absent(),
                Value<String> sessionLabel = const Value.absent(),
                Value<int> startPage = const Value.absent(),
                Value<int> endPage = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => KhatamSessionsCompanion(
                id: id,
                targetId: targetId,
                dayNumber: dayNumber,
                sessionNumber: sessionNumber,
                sessionLabel: sessionLabel,
                startPage: startPage,
                endPage: endPage,
                status: status,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int targetId,
                required int dayNumber,
                required int sessionNumber,
                required String sessionLabel,
                required int startPage,
                required int endPage,
                required String status,
                Value<DateTime?> completedAt = const Value.absent(),
              }) => KhatamSessionsCompanion.insert(
                id: id,
                targetId: targetId,
                dayNumber: dayNumber,
                sessionNumber: sessionNumber,
                sessionLabel: sessionLabel,
                startPage: startPage,
                endPage: endPage,
                status: status,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KhatamSessionsTable, KhatamSession>(table),
                  $$KhatamSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({targetId = false}) {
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
                    if (targetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.targetId,
                                referencedTable: $$KhatamSessionsTableReferences
                                    ._targetIdTable(db),
                                referencedColumn:
                                    $$KhatamSessionsTableReferences
                                        ._targetIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$KhatamSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KhatamSessionsTable,
      KhatamSession,
      $$KhatamSessionsTableFilterComposer,
      $$KhatamSessionsTableOrderingComposer,
      $$KhatamSessionsTableAnnotationComposer,
      $$KhatamSessionsTableCreateCompanionBuilder,
      $$KhatamSessionsTableUpdateCompanionBuilder,
      (KhatamSession, $$KhatamSessionsTableReferences),
      KhatamSession,
      PrefetchHooks Function({bool targetId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$KhatamTargetsTableTableManager get khatamTargets =>
      $$KhatamTargetsTableTableManager(_db, _db.khatamTargets);
  $$KhatamSessionsTableTableManager get khatamSessions =>
      $$KhatamSessionsTableTableManager(_db, _db.khatamSessions);
}
